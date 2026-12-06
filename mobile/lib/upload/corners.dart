import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:ui' show Offset;

import 'package:opencv_dart/opencv_dart.dart' as cv;

// >------------------------------------------------------------------- Constants

const _detectEdge = 800;
const _minAreaShare = 0.1;
const _maxAreaShare = 0.95;
const _borderPx = 8; // at the 800 px detection size
const _epsilons = [0.01, 0.02, 0.03, 0.05, 0.08]; // of the hull perimeter, tightest first
const _insetShare = 0.1;
const _jpegQuality = 92;

typedef ScannedImage = ({File file, int width, int height});
typedef Photo = ({File file, int width, int height, List<Offset> corners});

// Plain (non-async) top-level functions, so the isolate closures capture only their arguments:
// a closure made inside an async method or a State drags unsendable objects along and fails.

/// [preparePhoto] off the UI thread.
Future<Photo> preparePhotoInBackground(String path) => Isolate.run(() => preparePhoto(path));

/// [straighten] off the UI thread.
Future<ScannedImage> straightenInBackground(Photo photo, List<Offset> corners) =>
    Isolate.run(() => straighten(photo, corners));

/// In: path of a picked photo. Out: an upright copy (EXIF rotation applied, so every later step
/// sees the same pixels), its size and suggested corners (TL, TR, BR, BL). Heavy: run in an isolate.
Photo preparePhoto(String path) {
  final image = cv.imread(path);
  if (image.isEmpty) throw const FileSystemException('Cannot read photo');
  final file = File('$path.upright.jpg');
  cv.imwrite(file.path, image, params: cv.VecI32.fromList([cv.IMWRITE_JPEG_QUALITY, _jpegQuality]));
  final corners = detectCorners(image) ?? insetCorners(image.cols, image.rows);
  return (file: file, width: image.cols, height: image.rows, corners: corners);
}

/// In: a color image. Out: corners of the largest 4-sided (hull of a) shape covering 10-95% of the
/// image with at most one corner on its border, in image pixels (TL, TR, BR, BL), or null when there is none.
List<Offset>? detectCorners(cv.Mat image) {
  final scale = _detectEdge / max(image.cols, image.rows);
  final small = cv.resize(image, ((image.cols * scale).round(), (image.rows * scale).round()),
      interpolation: cv.INTER_AREA);
  final quad = _largestQuad(_masks(small), small.cols, small.rows);
  if (quad == null) return null;
  return orderCorners([for (final p in quad) Offset(p.x / scale, p.y / scale)]);
}

// Edges per color channel (gray alone loses e.g. a red painting on a grey floor), plus Otsu
// thresholds both ways (light work on dark background, and dark work on light), plus low-threshold
// gray edges for faint contrast under uneven light (light paper on a light wall).
List<cv.Mat> _masks(cv.Mat small) {
  final kernel = cv.getStructuringElement(cv.MORPH_RECT, (5, 5));
  final gray = cv.gaussianBlur(cv.cvtColor(small, cv.COLOR_BGR2GRAY), (5, 5), 0);
  final channels = [for (final c in cv.split(small)) cv.gaussianBlur(c, (5, 5), 0)];
  final edges = channels.map((c) => cv.canny(c, 30, 90)).reduce(cv.bitwiseOR);
  return [
    cv.morphologyEx(edges, cv.MORPH_CLOSE, kernel, iterations: 2),
    cv.morphologyEx(cv.canny(gray, 10, 30), cv.MORPH_CLOSE, kernel, iterations: 2),
    cv.threshold(gray, 0, 255, cv.THRESH_BINARY | cv.THRESH_OTSU).$2,
    cv.threshold(gray, 0, 255, cv.THRESH_BINARY_INV | cv.THRESH_OTSU).$2,
  ];
}

List<cv.Point>? _largestQuad(List<cv.Mat> masks, int width, int height) {
  final area = width * height;
  List<cv.Point>? best;
  var bestArea = area * _minAreaShare;
  for (final mask in masks) {
    final (contours, _) = cv.findContours(mask, cv.RETR_LIST, cv.CHAIN_APPROX_SIMPLE);
    for (final contour in contours) {
      // The hull fills notches where strokes of the work touch its edge.
      final hull = cv.VecPoint.fromMat(cv.convexHull(contour));
      final quad = _toQuad(hull);
      if (quad == null) continue;
      final quadArea = cv.contourArea(quad);
      if (quadArea < bestArea || quadArea > area * _maxAreaShare) continue;
      // Two corners on the border: a wall, table or floor running out of the frame.
      if (quad.where((p) => _onBorder(p, width, height)).length > 1) continue;
      best = quad.toList();
      bestArea = quadArea;
    }
  }
  return best;
}

// Bent edges or a stroke on the edge add hull points; a looser fit drops them.
cv.VecPoint? _toQuad(cv.VecPoint hull) {
  final perimeter = cv.arcLength(hull, true);
  for (final epsilon in _epsilons) {
    final quad = cv.approxPolyDP(hull, epsilon * perimeter, true);
    if (quad.length == 4) return quad;
  }
  return null;
}

bool _onBorder(cv.Point p, int width, int height) =>
    p.x <= _borderPx || p.y <= _borderPx || p.x >= width - 1 - _borderPx || p.y >= height - 1 - _borderPx;

/// In: image size. Out: a rectangle inset 10% from the edges (TL, TR, BR, BL).
List<Offset> insetCorners(int width, int height) {
  final dx = width * _insetShare, dy = height * _insetShare;
  return [Offset(dx, dy), Offset(width - dx, dy), Offset(width - dx, height - dy), Offset(dx, height - dy)];
}

/// In: any 4 points. Out: the same points ordered TL, TR, BR, BL.
List<Offset> orderCorners(List<Offset> points) {
  Offset by(double Function(Offset) key) => points.reduce((a, b) => key(a) <= key(b) ? a : b);
  return [by((p) => p.dx + p.dy), by((p) => p.dy - p.dx), by((p) => -p.dx - p.dy), by((p) => p.dx - p.dy)];
}

/// In: corners TL, TR, BR, BL. Out: straightened size, averaging opposite edges.
(int, int) outputSize(List<Offset> c) {
  final width = ((c[1] - c[0]).distance + (c[2] - c[3]).distance) / 2;
  final height = ((c[3] - c[0]).distance + (c[2] - c[1]).distance) / 2;
  return (width.round(), height.round());
}

/// In: the upright photo and corners (TL, TR, BR, BL). Out: the straightened JPEG and its size.
/// Heavy: run in an isolate.
ScannedImage straighten(Photo photo, List<Offset> corners) {
  final (width, height) = outputSize(corners);
  final src = cv.VecPoint2f.fromList([for (final c in corners) cv.Point2f(c.dx, c.dy)]);
  final dst = cv.VecPoint2f.fromList([
    cv.Point2f(0, 0),
    cv.Point2f(width.toDouble(), 0),
    cv.Point2f(width.toDouble(), height.toDouble()),
    cv.Point2f(0, height.toDouble()),
  ]);
  final matrix = cv.getPerspectiveTransform2f(src, dst);
  final warped = cv.warpPerspective(cv.imread(photo.file.path), matrix, (width, height));
  final file = File(photo.file.path.replaceFirst('.upright.jpg', '.straight.jpg'));
  cv.imwrite(file.path, warped, params: cv.VecI32.fromList([cv.IMWRITE_JPEG_QUALITY, _jpegQuality]));
  return (file: file, width: width, height: height);
}
