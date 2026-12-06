import 'package:material_ui/material_ui.dart';

import 'palette.dart';

import 'app_sheet.dart';
import 'l10n.dart';
import 'tokens.dart';

// >------------------------------------------------------------------- Constants
const _boxHeight = 180.0;
const _hueHeight = 28.0;
const _thumb = 22.0;
final _hexPattern = RegExp(r'^#?([0-9a-fA-F]{6})$');

/// Sheet with a saturation/brightness box, a hue bar and a hex field.
/// Every change goes to [onChanged] at once, so the screen behind previews it live.
Future<void> showColorPicker(
  BuildContext context, {
  required String title,
  required Color initial,
  required ValueChanged<Color> onChanged,
}) => showAppSheet<void>(context, _ColorPicker(title: title, initial: initial, onChanged: onChanged));

class _ColorPicker extends StatefulWidget {
  const _ColorPicker({required this.title, required this.initial, required this.onChanged});

  final String title;
  final Color initial;
  final ValueChanged<Color> onChanged;

  @override
  State<_ColorPicker> createState() => _ColorPickerState();
}

class _ColorPickerState extends State<_ColorPicker> {
  late var _hsv = HSVColor.fromColor(widget.initial);
  late final _hex = TextEditingController(text: colorHex(widget.initial));

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  void _set(HSVColor hsv, {bool fromField = false}) {
    setState(() => _hsv = hsv);
    if (!fromField) _hex.text = colorHex(hsv.toColor());
    widget.onChanged(hsv.toColor());
  }

  void _onBox(Offset p, Size size) =>
      _set(_hsv.withSaturation((p.dx / size.width).clamp(0, 1)).withValue(1 - (p.dy / size.height).clamp(0, 1)));

  void _onHue(Offset p, double width) => _set(_hsv.withHue((p.dx / width).clamp(0, 1) * 359.9));

  void _onHex(String text) {
    final match = _hexPattern.firstMatch(text.trim());
    if (match != null) _set(HSVColor.fromColor(hexColor('#${match[1]}')), fromField: true);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(Space.xl, Space.l, Space.xl, Space.l + MediaQuery.viewInsetsOf(context).bottom),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.title, style: context.display(20, weight: 600)),
        const SizedBox(height: Space.l),
        LayoutBuilder(
          builder: (context, box) {
            final size = Size(box.maxWidth, _boxHeight);
            return GestureDetector(
              onPanDown: (d) => _onBox(d.localPosition, size),
              onPanUpdate: (d) => _onBox(d.localPosition, size),
              child: CustomPaint(size: size, painter: _BoxPainter(_hsv)),
            );
          },
        ),
        const SizedBox(height: Space.l),
        LayoutBuilder(
          builder: (context, box) => GestureDetector(
            onPanDown: (d) => _onHue(d.localPosition, box.maxWidth),
            onPanUpdate: (d) => _onHue(d.localPosition, box.maxWidth),
            child: CustomPaint(size: Size(box.maxWidth, _hueHeight), painter: _HuePainter(_hsv.hue)),
          ),
        ),
        const SizedBox(height: Space.l),
        Row(
          spacing: Space.m,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _hsv.toColor(),
                border: Border.all(color: context.colors.ink.withValues(alpha: 0.2)),
              ),
            ),
            Expanded(
              child: TextField(
                controller: _hex,
                onChanged: _onHex,
                style: context.mono(16, color: context.colors.ink),
                decoration: const InputDecoration(labelText: 'HEX', isDense: true),
              ),
            ),
            FilledButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.commonDone)),
          ],
        ),
      ],
    ),
  );
}

/// "#RRGGBB" to an opaque color.
Color hexColor(String hex) => Color(int.parse(hex.substring(1), radix: 16) | 0xFF000000);

String colorHex(Color color) => '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

class _BoxPainter extends CustomPainter {
  _BoxPainter(this.hsv);

  final HSVColor hsv;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final pure = HSVColor.fromAHSV(1, hsv.hue, 1, 1).toColor();
    canvas.drawRect(rect, Paint()..shader = LinearGradient(colors: [Colors.white, pure]).createShader(rect));
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black],
        ).createShader(rect),
    );
    _drawThumb(canvas, Offset(hsv.saturation * size.width, (1 - hsv.value) * size.height), hsv.toColor());
  }

  @override
  bool shouldRepaint(_BoxPainter old) => old.hsv != hsv;
}

class _HuePainter extends CustomPainter {
  _HuePainter(this.hue);

  final double hue;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final colors = [for (var h = 0; h <= 360; h += 60) HSVColor.fromAHSV(1, h % 360, 1, 1).toColor()];
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(size.height / 2)),
      Paint()..shader = LinearGradient(colors: colors).createShader(rect),
    );
    _drawThumb(canvas, Offset(hue / 360 * size.width, size.height / 2), HSVColor.fromAHSV(1, hue, 1, 1).toColor());
  }

  @override
  bool shouldRepaint(_HuePainter old) => old.hue != hue;
}

void _drawThumb(Canvas canvas, Offset at, Color color) {
  canvas.drawCircle(at, _thumb / 2 + 1, Paint()..color = Colors.black26);
  canvas.drawCircle(at, _thumb / 2, Paint()..color = Colors.white);
  canvas.drawCircle(at, _thumb / 2 - 3, Paint()..color = color);
}
