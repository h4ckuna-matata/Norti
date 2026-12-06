import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../accessibility/a11y_settings.dart';
import '../core/api/generated/api.dart';
import '../ui/ui.dart';

/// Font family and a size factor that evens out how big each face looks.
typedef ProfileFont = ({String family, String label, double scale, bool variable});

const profileFonts = <ProfileThemeFont, ProfileFont>{
  ProfileThemeFont.bricolage: (family: 'Bricolage', label: 'Bricolage', scale: 1, variable: true),
  ProfileThemeFont.plexMono: (family: 'PlexMono', label: 'Plex Mono', scale: 0.88, variable: false),
  ProfileThemeFont.fraunces: (family: 'Fraunces', label: 'Fraunces', scale: 1, variable: true),
  ProfileThemeFont.instrumentSerif: (family: 'InstrumentSerif', label: 'Instrument', scale: 1.12, variable: false),
  ProfileThemeFont.caveat: (family: 'Caveat', label: 'Caveat', scale: 1.3, variable: true),
  ProfileThemeFont.unbounded: (family: 'Unbounded', label: 'Unbounded', scale: 0.86, variable: true),
  ProfileThemeFont.syne: (family: 'Syne', label: 'Syne', scale: 1, variable: true),
  ProfileThemeFont.pixel: (family: 'Pixelify', label: 'Pixel', scale: 0.96, variable: true),
};

/// WCAG contrast ratio, 1 (none) to 21 (black on white).
double contrastRatio(Color a, Color b) {
  final (la, lb) = (a.computeLuminance(), b.computeLuminance());
  return (la > lb ? la + 0.05 : lb + 0.05) / (la > lb ? lb + 0.05 : la + 0.05);
}

/// Colors and text styles of one profile, ready to paint. Lerps, so theme changes can animate.
class ProfileStyle {
  const ProfileStyle({required this.theme, required this.bg, required this.text, required this.accent});

  factory ProfileStyle.of(ProfileTheme theme) => ProfileStyle(
    theme: theme,
    bg: hexColor(theme.bgColor),
    text: hexColor(theme.textColor),
    accent: hexColor(theme.accentColor),
  );

  /// The artist's layout and shapes in the app's own colors and font, so dark mode and the like apply.
  factory ProfileStyle.plain(ProfileTheme theme, AppColors c) => ProfileStyle(
    theme: theme.copyWith(font: ProfileThemeFont.bricolage, texture: ProfileThemeTexture.none),
    bg: c.paper,
    text: c.ink,
    accent: c.accent,
  );

  final ProfileTheme theme;
  final Color bg;
  final Color text;
  final Color accent;

  Color get soft => text.withValues(alpha: 0.62);
  Color get line => text.withValues(alpha: 0.14);

  /// Readable text on the accent color (buttons, badges).
  Color get onAccent => accent.computeLuminance() > 0.45 ? const Color(0xFF111111) : Colors.white;

  ProfileFont get font => profileFonts[theme.font]!;

  TextStyle heading(double size, {double weight = 600, Color? color}) => _style(size, weight, color ?? text, 1.05);

  TextStyle body(double size, {double weight = 400, Color? color}) => _style(size, weight, color ?? text, 1.4);

  TextStyle label(double size, {Color? color}) =>
      TextStyle(fontFamily: 'PlexMono', fontSize: size, color: color ?? soft, letterSpacing: 0.4);

  TextStyle _style(double size, double weight, Color color, double height) => TextStyle(
    fontFamily: font.family,
    fontSize: size * font.scale,
    height: height,
    color: color,
    fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
    fontVariations: font.variable ? [FontVariation.weight(weight)] : null,
  );

  static ProfileStyle lerp(ProfileStyle a, ProfileStyle b, double t) => ProfileStyle(
    theme: b.theme,
    bg: Color.lerp(a.bg, b.bg, t)!,
    text: Color.lerp(a.text, b.text, t)!,
    accent: Color.lerp(a.accent, b.accent, t)!,
  );
}

class ProfileStyleTween extends Tween<ProfileStyle> {
  ProfileStyleTween({super.begin, super.end});

  @override
  ProfileStyle lerp(double t) => ProfileStyle.lerp(begin!, end!, t);
}

/// Rebuilds [builder] with colors easing from the old theme to [theme]; plain when the a11y setting asks.
class AnimatedProfileStyle extends ConsumerWidget {
  const AnimatedProfileStyle({super.key, required this.theme, required this.builder, this.allowPlain = true});

  final ProfileTheme theme;
  final bool allowPlain;
  final Widget Function(BuildContext context, ProfileStyle style) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => TweenAnimationBuilder<ProfileStyle>(
    tween: ProfileStyleTween(
      end: allowPlain && ref.watch(a11yProvider).plainProfiles ? ProfileStyle.plain(theme, context.colors) : ProfileStyle.of(theme),
    ),
    duration: const Duration(milliseconds: 420),
    curve: Curves.easeOutCubic,
    builder: (context, style, _) => builder(context, style),
  );
}
