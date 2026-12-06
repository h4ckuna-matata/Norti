import 'dart:io';

import 'package:artapp/core/api.dart';
import 'package:artapp/core/api/generated/api.dart';
import 'package:artapp/profile/edit/edit_preview.dart';
import 'package:artapp/profile/edit/profile_edit_screen.dart';
import 'package:artapp/profile/profile_provider.dart';
import 'package:artapp/profile/profile_view.dart';
import 'package:artapp/ui/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fixtures.dart';
import 'helpers.dart';

// Bytes read up front: file reads never finish inside a test's fake clock.
final _images = <String, ImageProvider>{
  for (final file in Directory('test/fixtures').listSync().whereType<File>())
    file.path: MemoryImage(file.readAsBytesSync()),
};

ProfileOut profileWith(ProfileTheme theme, {String? avatar, String? banner}) => ProfileOut(
  id: 'a1',
  username: 'alex',
  displayName: 'Alex Morgan',
  avatarUrl: avatar,
  bannerUrl: banner,
  bio: 'Malarka z Krakowa. Szkicuję codziennie, maluję olejem, kiedy mam cierpliwość.',
  headline: 'Olej, kurz i powolne popołudnia',
  affiliation: 'ASP Kraków · II rok',
  openForCommissions: true,
  links: ['https://alex.art', 'https://instagram.com/alex'],
  theme: theme,
  homeCityId: null,
  followersCount: 0,
  createdAt: DateTime.utc(2026, 12, 1),
);

/// Every fixture work as Alex's; the first two pinned.
final profileWorks = [
  for (final (i, w) in fixtureArtworks.indexed) w.copyWith(pinOrder: i < 2 ? 1 - i : null),
];

Future<void> pumpProfile(WidgetTester tester, ProfileOut profile) =>
    _pump(tester, ProfileView(profile: profile, works: profileWorks));

Future<void> pumpEditor(WidgetTester tester, ProfileOut profile) =>
    _pump(tester, SafeArea(child: ProfileEditor(page: (profile: profile, works: profileWorks))));

Future<void> _pump(WidgetTester tester, Widget body) async {
  usePhoneScreen(tester);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      mediaImageProvider.overrideWith((ref, path) => path == null ? null : _images[path]),
      meProvider.overrideWith((ref) => Future.error('offline')),
    ],
    child: MaterialApp(theme: appLight, home: Scaffold(backgroundColor: const Color(0xFFEFEEEA), body: body)),
  ));
  await settleProfile(tester);
}

/// Waits out reveal animations and decodes images. pumpAndSettle would never end: the badge pulses.
Future<void> settleProfile(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 2));
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  await tester.pump(const Duration(seconds: 2));
}

const _themes = {
  'default': ProfileTheme(),
  'fraunces_masonry': ProfileTheme(
    font: ProfileThemeFont.fraunces,
    bgColor: '#F3EADB',
    textColor: '#3B2416',
    accentColor: '#C2522D',
    texture: ProfileThemeTexture.grain,
    avatarShape: ProfileThemeAvatarShape.arch,
    artworkShape: ProfileThemeArtworkShape.arch,
    galleryLayout: ProfileThemeGalleryLayout.masonry,
    sections: [ProfileThemeSectionsItem.gallery, ProfileThemeSectionsItem.bio],
  ),
  'unbounded_dark': ProfileTheme(
    font: ProfileThemeFont.unbounded,
    bgColor: '#0E0E10',
    textColor: '#F2F2F2',
    accentColor: '#C6FF3D',
    texture: ProfileThemeTexture.grid,
    avatarShape: ProfileThemeAvatarShape.hexagon,
    galleryColumns: 3,
    galleryGap: 2,
    sections: [ProfileThemeSectionsItem.pinned, ProfileThemeSectionsItem.forSale],
  ),
  'caveat_blob': ProfileTheme(
    font: ProfileThemeFont.caveat,
    bgColor: '#FBE7EC',
    textColor: '#5A1F33',
    accentColor: '#E0457B',
    texture: ProfileThemeTexture.dots,
    avatarShape: ProfileThemeAvatarShape.blob,
    artworkShape: ProfileThemeArtworkShape.rounded,
    sections: [ProfileThemeSectionsItem.bio, ProfileThemeSectionsItem.links],
  ),
};

void main() {
  setUpAll(loadAppFonts);

  for (final MapEntry(key: name, value: theme) in _themes.entries) {
    testWidgets('profile looks right: $name', (tester) async {
      final images = name == 'default' ? (null, null) : ('test/fixtures/visit.jpg', 'test/fixtures/twilight.jpg');
      await pumpProfile(tester, profileWith(theme, avatar: images.$1, banner: images.$2));
      expect(find.text('Alex Morgan'), findsOneWidget);
      await expectLater(find.byType(ProfileView), matchesGoldenFile('goldens/profile_$name.png'));
    });
  }

  testWidgets('hides sections the artist switched off', (tester) async {
    await pumpProfile(tester, profileWith(const ProfileTheme(sections: [ProfileThemeSectionsItem.links])));
    expect(find.text('LINKI'), findsOneWidget);
    expect(find.text('GALERIA'), findsNothing);
    expect(find.text('O MNIE'), findsNothing);
  });

  testWidgets('editor: picking a preset restyles the preview and marks unsaved changes', (tester) async {
    await pumpEditor(tester, profileWith(const ProfileTheme(), avatar: 'test/fixtures/visit.jpg', banner: 'test/fixtures/twilight.jpg'));
    expect(find.text('Wszystko zapisane'), findsOneWidget);
    await expectLater(find.byType(ProfileEditor), matchesGoldenFile('goldens/profile_edit_text.png'));

    await tester.tap(find.text('Styl'));
    await settleProfile(tester);
    await tester.tap(find.text('Terakota'));
    await settleProfile(tester);
    expect(find.text('Niezapisane zmiany'), findsOneWidget);
    await expectLater(find.byType(ProfileEditor), matchesGoldenFile('goldens/profile_edit_style.png'));

    await tester.tap(find.text('Galeria').last);
    await settleProfile(tester);
    await tester.pump(const Duration(seconds: 1)); // the preview's scroll starts on the tab's last frame
    final preview = find.descendant(of: find.byType(EditPreview), matching: find.byType(Scrollable)).first;
    expect(tester.state<ScrollableState>(preview).position.pixels, greaterThan(0)); // scrolled to the gallery
    await expectLater(find.byType(ProfileEditor), matchesGoldenFile('goldens/profile_edit_gallery.png'));

    await tester.tap(find.byTooltip('Cofnij zmiany'));
    await settleProfile(tester);
    expect(find.text('Wszystko zapisane'), findsOneWidget);
  });
}
