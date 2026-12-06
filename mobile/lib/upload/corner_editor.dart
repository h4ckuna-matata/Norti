import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../ui/ui.dart';
import 'corners.dart';

// >------------------------------------------------------------------- Constants

const _handle = 44.0;
const _loupe = 128.0;
const _coarseZoom = 2.0; // loupe zoom over the editor view while the finger moves fast
const _finePixel = 8.0; // size of one photo pixel in the precise loupe: 16 x 16 pixels visible
const _fineStep = 4.0; // finger px per photo pixel in precise mode
const _settle = Duration(milliseconds: 500); // this long without fast moves switches to precise mode
const _slowSpeed = 150.0; // px/s; any faster move restarts the settle wait
const _jerkSpeed = 600.0; // px/s; a move this fast leaves precise mode
const _lift = 56.0; // gap between the dragged corner (under the finger) and the loupe
const _headroom = 80.0; // the loupe may cover the header above the editor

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
  int? _active;
  Offset _drag = Offset.zero; // unrounded position of the dragged corner, so small moves add up
  bool _fine = false;
  Timer? _settleTimer;
  Duration? _lastMove;

  @override
  void dispose() {
    _settleTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Space.l, Space.s, Space.l, Space.xl),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: Space.l, children: [
      AppIconButton(icon: Icons.arrow_back, tooltip: context.l10n.commonBack, onPressed: widget.busy ? null : widget.onBack),
      Text(context.l10n.uploadCornersHint, style: context.mono(12)),
      Expanded(child: LayoutBuilder(builder: (context, box) => _editor(box.biggest))),
      widget.busy
          ? const Center(child: CircularProgressIndicator())
          : AppButton(label: context.l10n.uploadStraighten, onPressed: () => widget.onConfirm(_corners)),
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
            onPanStart: (_) => _start(i),
            onPanEnd: (_) => _end(),
            onPanCancel: _end,
            onPanUpdate: (d) => _move(i, d, scale, image),
            child: const SizedBox.square(
              dimension: _handle,
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: OnPhoto.accentOnDark,
                    shape: BoxShape.circle,
                    border: Border.fromBorderSide(BorderSide(color: OnPhoto.dark, width: 1.5)),
                  ),
                  child: SizedBox.square(dimension: 20),
                ),
              ),
            ),
          ),
        ),
      if (_active != null) _loupeAt(_corners[_active!], view[_active!], image, box, scale),
    ]);
  }

  void _start(int i) => setState(() {
    _active = i;
    _drag = _corners[i];
    _fine = false;
    _lastMove = null;
    _waitForSettle();
  });

  void _end() {
    _settleTimer?.cancel();
    setState(() => _active = null);
  }

  void _waitForSettle() {
    _settleTimer?.cancel();
    _settleTimer = Timer(_settle, () => setState(() => _fine = true));
  }

  // In: one finger move. Fast moves follow the finger; once it settles, a photo pixel per _fineStep px.
  void _move(int i, DragUpdateDetails d, double scale, Size image) => setState(() {
    if (_speed(d) > (_fine ? _jerkSpeed : _slowSpeed)) {
      _fine = false;
      _waitForSettle();
    }
    final moved = _drag + d.delta / (_fine ? _fineStep : scale);
    _drag = Offset(moved.dx.clamp(0, image.width), moved.dy.clamp(0, image.height));
    _corners[i] = Offset(_drag.dx.roundToDouble(), _drag.dy.roundToDouble());
  });

  // In: a move with its timestamp. Out: finger speed in px/s, 0 when it cannot be told.
  double _speed(DragUpdateDetails d) {
    final now = d.sourceTimeStamp;
    final last = _lastMove;
    _lastMove = now;
    if (now == null || last == null || now <= last) return 0;
    return d.delta.distance / ((now - last).inMicroseconds / 1e6);
  }

  // The photo around the dragged corner, above the finger (below it when there is no room):
  // a slight zoom while moving fast, single pixels on a grid in precise mode.
  Widget _loupeAt(Offset corner, Offset onScreen, Size image, Size box, double scale) {
    final pixel = _fine ? _finePixel : scale * _coarseZoom;
    Offset zoomed(Offset p) => (p - corner) * pixel + const Offset(_loupe / 2, _loupe / 2);
    final rect = Rect.fromPoints(zoomed(Offset.zero), zoomed(Offset(image.width, image.height)));
    final above = onScreen.dy - _lift - _loupe;
    return Positioned(
      left: (onScreen.dx - _loupe / 2).clamp(0, box.width - _loupe),
      top: above >= -_headroom ? above : onScreen.dy + _lift,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: OnPhoto.dark,
            shape: BoxShape.circle,
            border: Border.fromBorderSide(BorderSide(color: OnPhoto.accentOnDark, width: 2)),
          ),
          child: ClipOval(
            child: SizedBox.square(
              dimension: _loupe,
              child: Stack(children: [
                Positioned.fromRect(
                  rect: rect,
                  child: Image.file(
                    widget.photo.file,
                    fit: BoxFit.fill,
                    filterQuality: _fine ? FilterQuality.none : FilterQuality.medium,
                  ),
                ),
                Positioned.fill(child: CustomPaint(painter: _QuadPainter(rect, [for (final c in _corners) zoomed(c)]))),
                if (_fine) const Positioned.fill(child: CustomPaint(painter: _GridPainter())),
              ]),
            ),
          ),
        ),
      ),
    );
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
    canvas.drawPath(outside, Paint()..color = OnPhoto.scrim);
    canvas.drawPath(quad, Paint()
      ..color = OnPhoto.accentOnDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(_QuadPainter old) => old.corners != corners;
}

// Lines between photo pixels, and a cross on the corner (which sits on a pixel boundary).
class _GridPainter extends CustomPainter {
  const _GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = OnPhoto.light.withValues(alpha: 0.25)
      ..strokeWidth = 0.5;
    for (var x = size.width / 2 % _finePixel; x < size.width; x += _finePixel) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = size.height / 2 % _finePixel; y < size.height; y += _finePixel) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final cross = Paint()
      ..color = OnPhoto.light
      ..strokeWidth = 1.5;
    final c = size.center(Offset.zero);
    canvas.drawLine(c - const Offset(_finePixel * 1.5, 0), c + const Offset(_finePixel * 1.5, 0), cross);
    canvas.drawLine(c - const Offset(0, _finePixel * 1.5), c + const Offset(0, _finePixel * 1.5), cross);
  }

  @override
  bool shouldRepaint(_GridPainter old) => false;
}
