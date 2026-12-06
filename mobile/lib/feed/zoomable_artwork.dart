import 'package:material_ui/material_ui.dart';

import '../ui/ui.dart';

// >------------------------------------------------------------------- Constants
const _maxScale = 5.0;
const _doubleTapScale = 2.5;

/// Artwork image with pinch and double-tap zoom. Reports when it leaves or returns to 1×.
class ZoomableArtwork extends StatefulWidget {
  const ZoomableArtwork({
    super.key,
    required this.image,
    required this.label,
    required this.onTap,
    required this.onZoomChanged,
    this.placeholder,
  });

  final ImageProvider image;

  /// Shown, stretched to the same box, until [image] has its first frame.
  final ImageProvider? placeholder;
  final String label;
  final VoidCallback onTap;
  final ValueChanged<bool> onZoomChanged;

  @override
  State<ZoomableArtwork> createState() => _ZoomableArtworkState();
}

class _ZoomableArtworkState extends State<ZoomableArtwork> with SingleTickerProviderStateMixin {
  final _transform = TransformationController();
  late final _animation = AnimationController(vsync: this, duration: Motion.fade);
  var _zoomed = false;
  var _tapAt = Offset.zero;

  @override
  void initState() {
    super.initState();
    _transform.addListener(_reportZoom);
  }

  @override
  void dispose() {
    _animation.dispose();
    _transform.dispose();
    super.dispose();
  }

  void _reportZoom() {
    final zoomed = _transform.value.getMaxScaleOnAxis() > 1.01;
    if (zoomed == _zoomed) return;
    setState(() => _zoomed = zoomed);
    widget.onZoomChanged(zoomed);
  }

  void _toggleZoom() {
    final end = _zoomed
        ? Matrix4.identity()
        : (Matrix4.identity()
          ..translateByDouble(-_tapAt.dx * (_doubleTapScale - 1), -_tapAt.dy * (_doubleTapScale - 1), 0, 1)
          ..scaleByDouble(_doubleTapScale, _doubleTapScale, 1, 1));
    final tween = Matrix4Tween(begin: _transform.value, end: end)
        .chain(CurveTween(curve: Curves.easeOut))
        .animate(_animation);
    void step() => _transform.value = tween.value;
    tween.addListener(step);
    _animation.forward(from: 0).whenComplete(() => tween.removeListener(step));
  }

  Widget _withPlaceholder(BuildContext context, Widget child, int? frame, bool sync) {
    final placeholder = widget.placeholder;
    if (sync || placeholder == null) return child;
    return Stack(
      fit: StackFit.expand,
      children: [
        Image(image: placeholder, fit: BoxFit.contain, gaplessPlayback: true),
        AnimatedOpacity(opacity: frame == null ? 0 : 1, duration: Motion.fade, child: child),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: widget.onTap,
    onDoubleTapDown: (d) => _tapAt = d.localPosition,
    onDoubleTap: _toggleZoom,
    // Pan only when zoomed, so at 1× a one-finger drag still turns the page.
    child: InteractiveViewer(
      transformationController: _transform,
      maxScale: _maxScale,
      panEnabled: _zoomed,
      child: SizedBox.expand(
        child: Image(
          image: widget.image,
          fit: BoxFit.contain,
          semanticLabel: widget.label,
          frameBuilder: _withPlaceholder,
        ),
      ),
    ),
  );
}
