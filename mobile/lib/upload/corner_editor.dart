import 'package:material_ui/material_ui.dart';

import '../ui/ui.dart';
import 'corners.dart';

// >------------------------------------------------------------------- Constants

const _handle = 44.0;

/// The photo with 4 draggable corners; corners are kept in image pixels.
class CornerEditor extends StatefulWidget {
  const CornerEditor({super.key, required this.photo, required this.busy, required this.onBack, required this.onConfirm});

  final Photo photo;
  final bool busy;
  final VoidCallback onBack;
  final ValueChanged<List<Offset>> onConfirm;

  @override
  State<CornerEditor> createState() => _CornerEditorState();
}

class _CornerEditorState extends State<CornerEditor> {
  late final _corners = [...widget.photo.corners];

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Space.l, Space.s, Space.l, Space.xl),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: Space.l, children: [
      AppIconButton(icon: Icons.arrow_back, tooltip: 'Wróć', onPressed: widget.busy ? null : widget.onBack),
      Text('Przesuń rogi na rogi pracy', style: mono(12)),
      Expanded(child: LayoutBuilder(builder: (context, box) => _editor(box.biggest))),
      widget.busy
          ? const Center(child: CircularProgressIndicator(color: ink))
          : AppButton(label: 'Wyprostuj', onPressed: () => widget.onConfirm(_corners)),
    ]),
  );

  // Maps image pixels to the fitted photo inside the box, and drags back by the same scale.
  Widget _editor(Size box) {
    final photo = widget.photo;
    final image = Size(photo.width.toDouble(), photo.height.toDouble());
    final fitted = applyBoxFit(BoxFit.contain, image, box).destination;
    final scale = fitted.width / image.width;
    final origin = Offset((box.width - fitted.width) / 2, (box.height - fitted.height) / 2);
    final view = [for (final c in _corners) origin + c * scale];
    final photoRect = origin & fitted;
    return Stack(clipBehavior: Clip.none, children: [
      Positioned.fromRect(rect: photoRect, child: Image.file(photo.file, fit: BoxFit.fill)),
      Positioned.fill(child: CustomPaint(painter: _QuadPainter(photoRect, view))),
      for (var i = 0; i < 4; i++)
        Positioned(
          left: view[i].dx - _handle / 2,
          top: view[i].dy - _handle / 2,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanUpdate: (d) => setState(() {
              final moved = _corners[i] + d.delta / scale;
              _corners[i] = Offset(moved.dx.clamp(0, image.width), moved.dy.clamp(0, image.height));
            }),
            child: const SizedBox.square(
              dimension: _handle,
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: accentOnDark,
                    shape: BoxShape.circle,
                    border: Border.fromBorderSide(BorderSide(color: ink, width: 1.5)),
                  ),
                  child: SizedBox.square(dimension: 20),
                ),
              ),
            ),
          ),
        ),
    ]);
  }
}

class _QuadPainter extends CustomPainter {
  _QuadPainter(this.photo, this.corners);

  final Rect photo;
  final List<Offset> corners;

  @override
  void paint(Canvas canvas, Size size) {
    final quad = Path()..addPolygon(corners, true);
    final outside = Path.combine(PathOperation.difference, Path()..addRect(photo), quad);
    canvas.drawPath(outside, Paint()..color = scrim);
    canvas.drawPath(quad, Paint()
      ..color = accentOnDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(_QuadPainter old) => old.corners != corners;
}
