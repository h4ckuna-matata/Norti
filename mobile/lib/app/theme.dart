import 'package:material_ui/material_ui.dart';

// >------------------------------------------------------------------- Constants
const paper = Color(0xFFEFEEEA);
const ink = Color(0xFF121212);
const inkSoft = Color(0xFF3A3A36);
const accent = Color(0xFF2F3BFF);

// Bricolage is a variable font: weight goes through the 'wght' axis.
TextStyle display(double size, {double weight = 400}) => TextStyle(
  fontFamily: 'Bricolage',
  fontSize: size,
  height: 1.1,
  color: ink,
  fontVariations: [FontVariation.weight(weight)],
);

TextStyle mono(double size, {Color color = inkSoft}) =>
    TextStyle(fontFamily: 'PlexMono', fontSize: size, color: color);

final appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: accent, surface: paper),
  scaffoldBackgroundColor: paper,
  fontFamily: 'Bricolage',
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: paper,
    shape: RoundedRectangleBorder(),
  ),
);
