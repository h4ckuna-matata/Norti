import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../ui/ui.dart';

// >------------------------------------------------------------------- Constants
const _maxScale = 5.0;
const _doubleTapScale = 2.5;
// Pan slop is twice this, so one finger never starts the zoom; a pinch still does (it uses scale slop).
const _pinchOnly = DeviceGestureSettings(touchSlop: double.infinity);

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
  var _fingers = 0;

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

  void _countFinger(int by) {
    _fingers += by;
    _reportZoom();
  }

  // A second finger locks the pagers at once: otherwise a pinch with one finger still is a page swipe.
  void _reportZoom() {
    final zoomed = _fingers > 1 || _transform.value.getMaxScaleOnAxis() > 1.01;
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
    // Zoomed, a tap only zooms back out.
    onTap: _zoomed ? _toggleZoom : widget.onTap,
    onDoubleTapDown: (d) => _tapAt = d.localPosition,
    onDoubleTap: _toggleZoom,
    // At 1× a one-finger drag must turn the page. panEnabled alone is not enough: the zoom still claims
    // the gesture after 36 px, the pager after 18 px, and a fast finger passes both in one touch event,
    // which the zoom (deeper in the tree) sees first.
    child: Listener(
      onPointerDown: (_) => _countFinger(1),
      onPointerUp: (_) => _countFinger(-1),
      onPointerCancel: (_) => _countFinger(-1),
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(gestureSettings: _zoomed ? null : _pinchOnly),
        child: InteractiveViewer(
          transformationController: _transform,
          maxScale: _maxScale,
          panEnabled: _zoomed,
          child: TrueColors(
            child: SizedBox.expand(
              child: Image(
                image: widget.image,
                fit: BoxFit.contain,
                semanticLabel: widget.label,
                frameBuilder: _withPlaceholder,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
