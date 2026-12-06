import 'dart:math';

import '../../core/api/generated/api.dart';

typedef ThemePreset = ({
  String name,
  ProfileThemeFont font,
  String bg,
  String text,
  String accent,
  ProfileThemeTexture texture,
});

const themePresets = <ThemePreset>[
  (
    name: 'Papier',
    font: ProfileThemeFont.bricolage,
    bg: '#EFEEEA',
    text: '#121212',
    accent: '#2F3BFF',
    texture: ProfileThemeTexture.none,
  ),
  (
    name: 'Terakota',
    font: ProfileThemeFont.fraunces,
    bg: '#F3EADB',
    text: '#3B2416',
    accent: '#C2522D',
    texture: ProfileThemeTexture.grain,
  ),
  (
    name: 'Noc',
    font: ProfileThemeFont.unbounded,
    bg: '#0E0E10',
    text: '#F2F2F2',
    accent: '#C6FF3D',
    texture: ProfileThemeTexture.grid,
  ),
  (
    name: 'Róż',
    font: ProfileThemeFont.caveat,
    bg: '#FBE7EC',
    text: '#5A1F33',
    accent: '#E0457B',
    texture: ProfileThemeTexture.dots,
  ),
  (
    name: 'Arcade',
    font: ProfileThemeFont.pixel,
    bg: '#1B1F5E',
    text: '#FFE45C',
    accent: '#FF6FB5',
    texture: ProfileThemeTexture.grid,
  ),
  (
    name: 'Szałwia',
    font: ProfileThemeFont.instrumentSerif,
    bg: '#E4E9E1',
    text: '#1F3324',
    accent: '#3E7B4F',
    texture: ProfileThemeTexture.none,
  ),
  (
    name: 'Atrament',
    font: ProfileThemeFont.syne,
    bg: '#101A2B',
    text: '#E8ECF5',
    accent: '#5B8CFF',
    texture: ProfileThemeTexture.grain,
  ),
  (
    name: 'Szkicownik',
    font: ProfileThemeFont.plexMono,
    bg: '#FAF8F2',
    text: '#2B2B2B',
    accent: '#E4572E',
    texture: ProfileThemeTexture.grid,
  ),
  (
    name: 'Musztarda',
    font: ProfileThemeFont.syne,
    bg: '#F2C94C',
    text: '#1E1A12',
    accent: '#1E1A12',
    texture: ProfileThemeTexture.dots,
  ),
  (
    name: 'Lawenda',
    font: ProfileThemeFont.fraunces,
    bg: '#E9E4F7',
    text: '#2E2350',
    accent: '#7A5AF8',
    texture: ProfileThemeTexture.none,
  ),
  (
    name: 'Czerwień',
    font: ProfileThemeFont.unbounded,
    bg: '#D7263D',
    text: '#FFF4E8',
    accent: '#FFF4E8',
    texture: ProfileThemeTexture.none,
  ),
  (
    name: 'Grafit',
    font: ProfileThemeFont.instrumentSerif,
    bg: '#2A2A28',
    text: '#EDE6D6',
    accent: '#D9A441',
    texture: ProfileThemeTexture.grain,
  ),
];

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
