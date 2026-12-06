import 'dart:io';
import 'dart:math';

import 'package:artapp/upload/corners.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opencv_dart/opencv_dart.dart' as cv;

void main() {
  const quad = [Offset(150, 200), Offset(750, 250), Offset(700, 1000), Offset(200, 950)];

  test('orderCorners returns TL, TR, BR, BL from shuffled points', () {
    expect(orderCorners([quad[2], quad[0], quad[3], quad[1]]), quad);
  });

  test('outputSize averages opposite edges', () {
    const rect = [Offset(0, 0), Offset(400, 0), Offset(400, 300), Offset(0, 300)];
    expect(outputSize(rect), (400, 300));
  });

  test('insetCorners keeps 10% margins', () {
    expect(insetCorners(1000, 800), const [Offset(100, 80), Offset(900, 80), Offset(900, 720), Offset(100, 720)]);
  });

  test('finds and straightens a light skewed quad on a dark background, off the UI isolate', () async {
    final image = cv.Mat.zeros(1200, 900, cv.MatType.CV_8UC3);
    cv.fillPoly(image, _poly(quad), cv.Scalar.all(230));

    final photo = await preparePhotoInBackground(_save(image));
    expect((photo.width, photo.height), (900, 1200));
    _expectNear(photo.corners, quad);

    final scan = await straightenInBackground(photo, photo.corners);
    final (width, height) = outputSize(quad);
    expect(scan.width, closeTo(width, width * 0.03));
    expect(scan.height, closeTo(height, height * 0.03));
    expect(scan.file.existsSync(), isTrue);
  });

  // A red painting is nearly as bright as a grey floor, and floor lines and paint strokes touch its edge.
  test('finds a colored painting on grey with lines touching its edges', () {
    final image = cv.Mat.zeros(1200, 900, cv.MatType.CV_8UC3);
    image.setTo(cv.Scalar.all(120));
    for (var y = 40; y < 1200; y += 90) {
      cv.line(image, cv.Point(0, y), cv.Point(899, y + 20), cv.Scalar.all(95), thickness: 6);
    }
    cv.fillPoly(image, _poly(quad), cv.Scalar(60, 90, 170, 0));
    cv.line(image, cv.Point(400, 600), cv.Point(380, 980), cv.Scalar(200, 220, 40, 0), thickness: 12);
    cv.line(image, cv.Point(300, 400), cv.Point(160, 420), cv.Scalar(20, 20, 20, 0), thickness: 10);

    _expectNear(preparePhoto(_save(image)).corners, quad);
  });

  // Lens distortion or a wavy sheet bends an edge, so the hull has a fifth point.
  test('finds a quad with one bulging edge', () {
    final image = cv.Mat.zeros(1200, 900, cv.MatType.CV_8UC3);
    cv.fillPoly(image, _poly([quad[0], quad[1], const Offset(790, 625), quad[2], quad[3]]), cv.Scalar.all(230));
    _expectNear(preparePhoto(_save(image)).corners, quad);
  });

  test('finds a tightly framed quad with one corner at the photo edge', () {
    const tight = [Offset(6, 200), Offset(750, 250), Offset(700, 1000), Offset(200, 950)];
    final image = cv.Mat.zeros(1200, 900, cv.MatType.CV_8UC3);
    cv.fillPoly(image, _poly(tight), cv.Scalar.all(230));
    _expectNear(preparePhoto(_save(image)).corners, tight);
  });

  // Light falling from one side defeats a single global threshold.
  test('finds a light sheet on a slightly darker, unevenly lit, noisy wall', () {
    final wall = cv.Mat.zeros(1200, 900, cv.MatType.CV_8UC3);
    for (var y = 0; y < 1200; y++) {
      cv.line(wall, cv.Point(0, y), cv.Point(899, y), cv.Scalar.all(150 + y * 60 / 1200));
    }
    final sheet = cv.Mat.zeros(1200, 900, cv.MatType.CV_8UC3);
    cv.fillPoly(sheet, _poly(quad), cv.Scalar.all(15));
    final image = cv.add(cv.add(wall, sheet), _speckles());
    _expectNear(preparePhoto(_save(image)).corners, quad);
  });

  test('finds a small quad shot from further away', () {
    const small = [Offset(300, 400), Offset(620, 420), Offset(600, 830), Offset(310, 810)];
    final image = cv.Mat.zeros(1200, 900, cv.MatType.CV_8UC3);
    cv.fillPoly(image, _poly(small), cv.Scalar.all(230));
    _expectNear(preparePhoto(_save(image)).corners, small);
  });

  test('ignores a table running past the photo edges', () {
    final image = cv.Mat.zeros(1200, 900, cv.MatType.CV_8UC3);
    cv.fillPoly(image, _poly(const [Offset(0, 700), Offset(899, 650), Offset(899, 1199), Offset(0, 1199)]),
        cv.Scalar.all(230));
    expect(preparePhoto(_save(image)).corners, insetCorners(900, 1200));
  });

  test('a photo without a clear shape falls back to the inset rectangle', () {
    final image = cv.Mat.zeros(1200, 900, cv.MatType.CV_8UC3);
    image.setTo(cv.Scalar.all(128));
    expect(preparePhoto(_save(image)).corners, insetCorners(900, 1200));
  });
}

cv.VecVecPoint _poly(List<Offset> points) =>
    cv.VecVecPoint.fromList([[for (final p in points) cv.Point(p.dx.round(), p.dy.round())]]);

// Faint dots all over, like wall texture and sensor noise: added on top of a picture.
cv.Mat _speckles() {
  final dots = cv.Mat.zeros(1200, 900, cv.MatType.CV_8UC3);
  final random = Random(1);
  for (var i = 0; i < 4000; i++) {
    final shade = random.nextInt(12).toDouble();
    cv.circle(dots, cv.Point(random.nextInt(900), random.nextInt(1200)), 1 + random.nextInt(3), cv.Scalar.all(shade),
        thickness: -1);
  }
  return dots;
}

String _save(cv.Mat image) {
  final path = '${Directory.systemTemp.createTempSync('corners').path}/photo.jpg';
  cv.imwrite(path, image);
  return path;
}

void _expectNear(List<Offset> found, List<Offset> expected) {
  for (var i = 0; i < 4; i++) {
    expect((found[i] - expected[i]).distance, lessThan(12), reason: 'corner $i of $found');
  }
}
