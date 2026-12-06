import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/api/generated/api.dart';

// >------------------------------------------------------------------- Constants
const _artworkRadius = 18.0;
// Radii of the blob's 8 lobes, as a share of the half size; fixed so the blob never jumps.
const _blobLobes = [0.98, 0.86, 0.97, 0.82, 1.0, 0.88, 0.94, 0.84];

/// Outline of an avatar in a [size] box.
Path avatarPath(ProfileThemeAvatarShape shape, Size size) {
  final rect = Offset.zero & size;
  return switch (shape) {
    ProfileThemeAvatarShape.circle => Path()..addOval(rect),
    ProfileThemeAvatarShape.square => Path()..addRect(rect),
    ProfileThemeAvatarShape.rounded =>
      Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(size.shortestSide * 0.28))),
    ProfileThemeAvatarShape.arch => archPath(size),
    ProfileThemeAvatarShape.hexagon => _polygon(size, 6),
    ProfileThemeAvatarShape.blob => _blob(size),
  };
}

/// Outline of an artwork tile in a [size] box.
Path artworkPath(ProfileThemeArtworkShape shape, Size size) => switch (shape) {
  ProfileThemeArtworkShape.sharp => Path()..addRect(Offset.zero & size),
  ProfileThemeArtworkShape.rounded =>
    Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(_artworkRadius))),
  ProfileThemeArtworkShape.arch => archPath(size),
};

/// Rectangle with a half-circle top, like a church window.
Path archPath(Size size) {
  final r = min(size.width / 2, size.height);
  return Path()
    ..moveTo(0, size.height)
    ..lineTo(0, r)
    ..arcToPoint(Offset(size.width, r), radius: Radius.elliptical(size.width / 2, r))
    ..lineTo(size.width, size.height)
    ..close();
}

Path _polygon(Size size, int sides) {
  final c = size.center(Offset.zero);
  final r = size.shortestSide / 2;
  final path = Path();
  for (var i = 0; i < sides; i++) {
    final a = -pi / 2 + i * 2 * pi / sides;
    final p = c + Offset(cos(a), sin(a)) * r;
    i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
  }
  return path..close();
}

/// Smooth closed curve through the lobe points (Catmull-Rom turned into cubic Béziers).
Path _blob(Size size) {
  final c = size.center(Offset.zero);
  final r = size.shortestSide / 2;
  final n = _blobLobes.length;
  final points = [for (var i = 0; i < n; i++) c + Offset(cos(i * 2 * pi / n), sin(i * 2 * pi / n)) * r * _blobLobes[i]];
  final path = Path()..moveTo(points[0].dx, points[0].dy);
  for (var i = 0; i < n; i++) {
    final (p0, p1, p2, p3) = (points[(i - 1 + n) % n], points[i], points[(i + 1) % n], points[(i + 2) % n]);
    final c1 = p1 + (p2 - p0) / 6;
    final c2 = p2 - (p3 - p1) / 6;
    path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
  }
  return path..close();
}

/// Clips its child to a path built for the child's size.
class PathClip extends StatelessWidget {
  const PathClip({super.key, required this.path, required this.child});

  final Path Function(Size size) path;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipPath(clipper: _Clipper(path), child: child);
}

class _Clipper extends CustomClipper<Path> {
  _Clipper(this.path);

  final Path Function(Size size) path;

  @override
  Path getClip(Size size) => path(size);

  @override
  bool shouldReclip(_Clipper old) => true;
}

/// Background pattern of a profile, drawn in [color].
class TexturePainter extends CustomPainter {
  TexturePainter(this.texture, this.color);

  final ProfileThemeTexture texture;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    switch (texture) {
      case ProfileThemeTexture.none:
        return;
      case ProfileThemeTexture.grain:
        // Fixed seed: the grain must not crawl when the page rebuilds.
        final random = Random(7);
        final count = (size.width * size.height / 90).round();
        for (var i = 0; i < count; i++) {
          paint.color = color.withValues(alpha: color.a * random.nextDouble());
          canvas.drawCircle(Offset(random.nextDouble() * size.width, random.nextDouble() * size.height), 0.7, paint);
        }
      case ProfileThemeTexture.dots:
        for (var y = 9.0; y < size.height; y += 18) {
          for (var x = 9.0; x < size.width; x += 18) {
            canvas.drawCircle(Offset(x, y), 1.3, paint);
          }
        }
      case ProfileThemeTexture.grid:
        paint.strokeWidth = 0.6;
        for (var x = 0.0; x < size.width; x += 24) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
        }
        for (var y = 0.0; y < size.height; y += 24) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
        }
    }
  }

  @override
  bool shouldRepaint(TexturePainter old) => old.texture != texture || old.color != color;
}
