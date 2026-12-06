import 'dart:math';

import '../../core/api/generated/api.dart';
import '../../ui/ui.dart';

typedef ThemePreset = ({
  String id,
  ProfileThemeFont font,
  String bg,
  String text,
  String accent,
  ProfileThemeTexture texture,
});

const themePresets = <ThemePreset>[
  (
    id: 'paper',
    font: ProfileThemeFont.bricolage,
    bg: '#EFEEEA',
    text: '#121212',
    accent: '#2F3BFF',
    texture: ProfileThemeTexture.none,
  ),
  (
    id: 'terracotta',
    font: ProfileThemeFont.fraunces,
    bg: '#F3EADB',
    text: '#3B2416',
    accent: '#C2522D',
    texture: ProfileThemeTexture.grain,
  ),
  (
    id: 'night',
    font: ProfileThemeFont.unbounded,
    bg: '#0E0E10',
    text: '#F2F2F2',
    accent: '#C6FF3D',
    texture: ProfileThemeTexture.grid,
  ),
  (
    id: 'pink',
    font: ProfileThemeFont.caveat,
    bg: '#FBE7EC',
    text: '#5A1F33',
    accent: '#E0457B',
    texture: ProfileThemeTexture.dots,
  ),
  (
    id: 'arcade',
    font: ProfileThemeFont.pixel,
    bg: '#1B1F5E',
    text: '#FFE45C',
    accent: '#FF6FB5',
    texture: ProfileThemeTexture.grid,
  ),
  (
    id: 'sage',
    font: ProfileThemeFont.instrumentSerif,
    bg: '#E4E9E1',
    text: '#1F3324',
    accent: '#3E7B4F',
    texture: ProfileThemeTexture.none,
  ),
  (
    id: 'ink',
    font: ProfileThemeFont.syne,
    bg: '#101A2B',
    text: '#E8ECF5',
    accent: '#5B8CFF',
    texture: ProfileThemeTexture.grain,
  ),
  (
    id: 'sketchbook',
    font: ProfileThemeFont.plexMono,
    bg: '#FAF8F2',
    text: '#2B2B2B',
    accent: '#E4572E',
    texture: ProfileThemeTexture.grid,
  ),
  (
    id: 'mustard',
    font: ProfileThemeFont.syne,
    bg: '#F2C94C',
    text: '#1E1A12',
    accent: '#1E1A12',
    texture: ProfileThemeTexture.dots,
  ),
  (
    id: 'lavender',
    font: ProfileThemeFont.fraunces,
    bg: '#E9E4F7',
    text: '#2E2350',
    accent: '#7A5AF8',
    texture: ProfileThemeTexture.none,
  ),
  (
    id: 'red',
    font: ProfileThemeFont.unbounded,
    bg: '#D7263D',
    text: '#FFF4E8',
    accent: '#FFF4E8',
    texture: ProfileThemeTexture.none,
  ),
  (
    id: 'graphite',
    font: ProfileThemeFont.instrumentSerif,
    bg: '#2A2A28',
    text: '#EDE6D6',
    accent: '#D9A441',
    texture: ProfileThemeTexture.grain,
  ),
];

/// In: the texts and a preset. Out: the preset's name.
String presetName(AppLocalizations t, ThemePreset p) => switch (p.id) {
  'paper' => t.profilePresetPaper,
  'terracotta' => t.profilePresetTerracotta,
  'night' => t.profilePresetNight,
  'pink' => t.profilePresetPink,
  'arcade' => t.profilePresetArcade,
  'sage' => t.profilePresetSage,
  'ink' => t.profilePresetInk,
  'sketchbook' => t.profilePresetSketchbook,
  'mustard' => t.profilePresetMustard,
  'lavender' => t.profilePresetLavender,
  'red' => t.profilePresetRed,
  'graphite' => t.profilePresetGraphite,
  _ => p.id,
};

ProfileTheme applyPreset(ProfileTheme theme, ThemePreset p) =>
    theme.copyWith(font: p.font, bgColor: p.bg, textColor: p.text, accentColor: p.accent, texture: p.texture);

bool usesPreset(ProfileTheme theme, ThemePreset p) =>
    theme.font == p.font && theme.bgColor == p.bg && theme.textColor == p.text && theme.accentColor == p.accent;

/// A surprise look: preset colors with a random font, shapes and gallery layout. Sections stay.
ProfileTheme randomTheme(ProfileTheme theme, [Random? random]) {
  final r = random ?? Random();
  T pick<T>(List<T> items) => items[r.nextInt(items.length)];
  return applyPreset(theme, pick(themePresets)).copyWith(
    font: pick(ProfileThemeFont.values),
    avatarShape: pick(ProfileThemeAvatarShape.values),
    artworkShape: pick(ProfileThemeArtworkShape.values),
    galleryLayout: pick(ProfileThemeGalleryLayout.values),
    galleryColumns: 2 + r.nextInt(2),
    galleryGap: pick([0, 4, 8, 12]),
  );
}
