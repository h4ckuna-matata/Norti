import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

final appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: accent, surface: paper),
  scaffoldBackgroundColor: paper,
  fontFamily: 'Bricolage',
  bottomSheetTheme: const BottomSheetThemeData(backgroundColor: paper, shape: RoundedRectangleBorder()),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(backgroundColor: ink, foregroundColor: paper, shape: const RoundedRectangleBorder()),
  ),
  iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: ink)),
);
