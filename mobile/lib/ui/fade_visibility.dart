import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Fades the child in and out; a hidden child ignores taps.
class FadeVisibility extends StatelessWidget {
  const FadeVisibility({super.key, required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: !visible,
    child: AnimatedOpacity(opacity: visible ? 1 : 0, duration: Motion.fade, child: child),
  );
}
