import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Bottom sheet with a thin top border, inside the safe area; the screen behind stays undimmed.
Future<T?> showAppSheet<T>(BuildContext context, Widget child) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  barrierColor: Colors.transparent,
  builder: (_) => SafeArea(
    // Container, not DecoratedBox: it also pads the child by the border width.
    child: Container(
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: ink))),
      child: child,
    ),
  ),
);
