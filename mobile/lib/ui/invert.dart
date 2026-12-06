import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../accessibility/a11y_settings.dart';

// >------------------------------------------------------------------- Constants
/// Inverts red, green and blue; keeps alpha.
const invertFilter = ColorFilter.matrix([
  -1, 0, 0, 0, 255, //
  0, -1, 0, 0, 255, //
  0, 0, -1, 0, 255, //
  0, 0, 0, 1, 0, //
]);

/// Inverts [child] once more under the app-wide inversion, so photos and artworks keep their true colors.
class TrueColors extends ConsumerWidget {
  const TrueColors({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(a11yProvider.select((s) => s.invert)) ? ColorFiltered(colorFilter: invertFilter, child: child) : child;
}
