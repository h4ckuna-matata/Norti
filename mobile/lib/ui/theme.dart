import 'package:material_ui/material_ui.dart';

import 'palette.dart';

final appLight = buildTheme(lightColors, Brightness.light);
final appDark = buildTheme(darkColors, Brightness.dark);

/// In: a palette and its brightness. Out: the app's ThemeData built from them.
ThemeData buildTheme(AppColors c, Brightness brightness) {
  final base = ThemeData(brightness: brightness, fontFamily: 'Bricolage');
  return ThemeData(
    brightness: brightness,
    colorScheme: ColorScheme.fromSeed(
      seedColor: c.ink,
      dynamicSchemeVariant: DynamicSchemeVariant.monochrome, // black and white, no tint
      brightness: brightness,
      primary: c.ink,
      onPrimary: c.paper,
      surface: c.paper,
    ),
    extensions: [c],
    scaffoldBackgroundColor: c.paper,
    canvasColor: c.paper,
    fontFamily: 'Bricolage',
    textTheme: base.textTheme.apply(bodyColor: c.ink, displayColor: c.ink),
    iconTheme: IconThemeData(color: c.ink),
    drawerTheme: DrawerThemeData(backgroundColor: c.paper, shape: const RoundedRectangleBorder()),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: c.paper, shape: const RoundedRectangleBorder()),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.ink,
      linearTrackColor: c.ink.withValues(alpha: 0.12),
      refreshBackgroundColor: c.paper,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.ink,
        foregroundColor: c.paper,
        shape: const RoundedRectangleBorder(),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: c.ink)),
  );
}
