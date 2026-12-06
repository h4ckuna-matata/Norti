import 'package:material_ui/material_ui.dart';

/// The app's own colors, light or dark, read with `context.colors`.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.paper,
    required this.ink,
    required this.inkSoft,
    required this.accent,
    required this.accentOnInk,
    required this.warning,
    required this.onWarning,
  });

  final Color paper;
  final Color ink;
  final Color inkSoft;
  final Color accent;
  final Color accentOnInk; // accent on an ink fill, e.g. my chat bubble
  final Color warning;
  final Color onWarning;

  @override
  AppColors copyWith({
    Color? paper,
    Color? ink,
    Color? inkSoft,
    Color? accent,
    Color? accentOnInk,
    Color? warning,
    Color? onWarning,
  }) => AppColors(
    paper: paper ?? this.paper,
    ink: ink ?? this.ink,
    inkSoft: inkSoft ?? this.inkSoft,
    accent: accent ?? this.accent,
    accentOnInk: accentOnInk ?? this.accentOnInk,
    warning: warning ?? this.warning,
    onWarning: onWarning ?? this.onWarning,
  );

  @override
  AppColors lerp(AppColors? other, double t) => other == null
      ? this
      : AppColors(
          paper: Color.lerp(paper, other.paper, t)!,
          ink: Color.lerp(ink, other.ink, t)!,
          inkSoft: Color.lerp(inkSoft, other.inkSoft, t)!,
          accent: Color.lerp(accent, other.accent, t)!,
          accentOnInk: Color.lerp(accentOnInk, other.accentOnInk, t)!,
          warning: Color.lerp(warning, other.warning, t)!,
          onWarning: Color.lerp(onWarning, other.onWarning, t)!,
        );
}

// >------------------------------------------------------------------- Constants
const lightColors = AppColors(
  paper: OnPhoto.light,
  ink: OnPhoto.dark,
  inkSoft: OnPhoto.darkSoft,
  accent: OnPhoto.accentOnLight,
  accentOnInk: OnPhoto.accentOnDark,
  warning: Color(0xFFFFF1D6),
  onWarning: Color(0xFF8A5A00),
);

const darkColors = AppColors(
  paper: Color(0xFF161614),
  ink: Color(0xFFECEBE6),
  inkSoft: Color(0xFFB5B3AC),
  accent: OnPhoto.accentOnDark,
  accentOnInk: OnPhoto.accentOnLight,
  warning: Color(0xFF3A2E14),
  onWarning: Color(0xFFFFC861),
);

/// Fixed colors for things drawn over photos, scans and artworks: the light or dark theme does not reach there.
abstract final class OnPhoto {
  static const light = Color(0xFFEFEEEA);
  static const dark = Color(0xFF121212);
  static const darkSoft = Color(0xFF3A3A36);
  static const accentOnLight = Color(0xFF2F3BFF);
  static const accentOnDark = Color(0xFFB4BAFF);
  static const scrim = Color(0x9E121212); // dark at 62%
}

extension AppColorsOf on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
