import 'dart:io';

import 'package:artapp/app/app.dart';
import 'package:artapp/core/api/generated/api.dart';
import 'package:artapp/feed/artwork_format.dart';
import 'package:artapp/feed/dominant_color.dart';
import 'package:artapp/feed/feed_provider.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fixtures.dart';

// >------------------------------------------------------------------- Constants
const _screen = Size(390, 844);
const _center = Offset(195, 400);

// Image decoding never finishes inside a test's fake clock, so colors are computed up front.
final _colors = <ImageProvider, Color>{};

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    loader.addFont(File(path).readAsBytes().then((b) => ByteData.sublistView(b)));
  }
  await loader.load();
}

/// Shows the app on a phone-sized screen with fixture data and decoded images.
Future<void> _pumpFeed(WidgetTester tester) async {
  tester.view.physicalSize = _screen * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      feedProvider.overrideWith((ref) async => groupByArtist(fixtureArtworks)),
      artworkImageProvider.overrideWith((ref, work) => _imageOf(work)),
      dominantColorProvider.overrideWith((ref, image) async => _colors[image]!),
    ],
    child: const App(),
  ));
  await _settle(tester);
}

/// Settles animations and waits for the fixture images to decode.
Future<void> _settle(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      final image = (element.widget as Image).image;
      await precacheImage(image, element);
    }
  });
  await tester.pumpAndSettle();
}

/// Single tap on the image: waits out the double-tap window first.
Future<void> _tapImage(WidgetTester tester) async {
  await tester.tapAt(_center);
  await tester.pump(kDoubleTapTimeout);
  await _settle(tester);
}

Future<void> _doubleTapImage(WidgetTester tester) async {
  await tester.tapAt(_center);
  await tester.pump(const Duration(milliseconds: 50));
  await tester.tapAt(_center);
  await _settle(tester);
}

Future<void> _swipe(WidgetTester tester, Offset by) async {
  await tester.dragFrom(_center, by);
  await _settle(tester);
}

// Bytes read up front: file reads never finish inside a test's fake clock.
final _images = {
  for (final work in fixtureArtworks) work.id: MemoryImage(File(work.imageUrl!).readAsBytesSync()),
};

ImageProvider _imageOf(ArtworkOut work) => _images[work.id]!;

double _chromeOpacity(WidgetTester tester) =>
    tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity).first).opacity;

void main() {
  setUpAll(() async {
    await _loadFont('Bricolage', ['assets/fonts/BricolageGrotesque.ttf']);
    await _loadFont('PlexMono', ['assets/fonts/IBMPlexMono-Regular.ttf', 'assets/fonts/IBMPlexMono-Medium.ttf']);
    final flutterRoot = Platform.environment['FLUTTER_ROOT']!;
    await _loadFont('MaterialIcons', ['$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
    for (final work in fixtureArtworks) {
      final image = _imageOf(work);
      _colors[image] = await dominantColorOf(image);
    }
  });

  testWidgets('starts with the first work of the first artist', (tester) async {
    await _pumpFeed(tester);
    expect(find.text('Alex Morgan'), findsOneWidget);
    expect(find.text('Xiantang Estuary'), findsOneWidget);
    await expectLater(find.byType(App), matchesGoldenFile('goldens/1_feed.png'));
  });

  testWidgets('horizontal swipe shows the same artist\'s next work', (tester) async {
    await _pumpFeed(tester);
    await _swipe(tester, const Offset(-300, 0));
    expect(find.text('Alex Morgan'), findsOneWidget);
    expect(find.text('Returning from a Banquet'), findsOneWidget);
  });

  testWidgets('vertical swipe shows the next artist', (tester) async {
    await _pumpFeed(tester);
    await _swipe(tester, const Offset(0, -500));
    expect(find.text('Taylor Kim'), findsOneWidget);
    expect(find.text('The Visit'), findsOneWidget);
    await expectLater(find.byType(App), matchesGoldenFile('goldens/4_dark_background.png'));
  });

  testWidgets('returning to an artist restores their last work', (tester) async {
    await _pumpFeed(tester);
    await _swipe(tester, const Offset(-300, 0));
    await _swipe(tester, const Offset(0, -500));
    await _swipe(tester, const Offset(0, 500));
    expect(find.text('Returning from a Banquet'), findsOneWidget);
  });

  testWidgets('artist with one work stays on it after a side swipe', (tester) async {
    await _pumpFeed(tester);
    await _swipe(tester, const Offset(0, -500));
    await _swipe(tester, const Offset(0, -500));
    await _swipe(tester, const Offset(-300, 0));
    expect(find.text('Twilight'), findsOneWidget);
  });

  testWidgets('tap on the image hides and shows the chrome', (tester) async {
    await _pumpFeed(tester);
    await _swipe(tester, const Offset(0, -500));
    await _swipe(tester, const Offset(-300, 0));
    await _tapImage(tester);
    expect(_chromeOpacity(tester), 0);
    await expectLater(find.byType(App), matchesGoldenFile('goldens/2_chrome_hidden.png'));
    await _tapImage(tester);
    expect(_chromeOpacity(tester), 1);
  });

  testWidgets('tap on the label opens details', (tester) async {
    await _pumpFeed(tester);
    await _swipe(tester, const Offset(-300, 0));
    await _swipe(tester, const Offset(-300, 0));
    await tester.tap(find.text('Porte de la Reine'));
    await _settle(tester);
    expect(find.text('wymiary'), findsOneWidget);
    expect(find.text('Napisz do autora'), findsOneWidget);
    await expectLater(find.byType(App), matchesGoldenFile('goldens/3_details.png'));
  });

  testWidgets('arrows move between works and artists', (tester) async {
    await _pumpFeed(tester);
    await tester.tap(find.byTooltip('Następna praca'));
    await _settle(tester);
    expect(find.text('Returning from a Banquet'), findsOneWidget);
    await tester.tap(find.byTooltip('Następny artysta'));
    await _settle(tester);
    expect(find.text('The Visit'), findsOneWidget);
    await tester.tap(find.byTooltip('Poprzedni artysta'));
    await _settle(tester);
    expect(find.text('Returning from a Banquet'), findsOneWidget);
  });

  testWidgets('double tap zooms in, locks swiping, and zooms back out', (tester) async {
    await _pumpFeed(tester);
    await _doubleTapImage(tester);
    expect(_chromeOpacity(tester), 0);
    await _swipe(tester, const Offset(-300, 0));
    expect(find.text('Xiantang Estuary'), findsOneWidget);
    await _doubleTapImage(tester);
    expect(_chromeOpacity(tester), 1);
    await _swipe(tester, const Offset(-300, 0));
    expect(find.text('Returning from a Banquet'), findsOneWidget);
  });

  test('dominant color is the most common color, not the average', () {
    // 3 navy pixels and 1 orange: the average would be a grey-brown.
    final rgba = Uint8List.fromList([
      for (var i = 0; i < 3; i++) ...[0x1F, 0x2A, 0x44, 255],
      0xE8, 0x62, 0x2C, 255,
    ]);
    expect(dominantOf(rgba), const Color(0xFF1F2A44));
    expect(isDark(dominantOf(rgba)), isTrue);
  });

  group('format', () {
    final work = fixtureArtworks.first;

    test('price line joins price and status', () {
      expect(priceLine(work), '180 zł · dostępna');
      expect(priceLine(work.copyWith(price: null)), 'dostępna');
    });

    test('size line drops .0', () => expect(sizeLine(work.copyWith(widthCm: 21.5)), '21.5 × 30 cm'));

    test('title falls back when description is empty', () {
      expect(titleOf(work.copyWith(description: '')), 'Bez tytułu');
    });
  });
}
