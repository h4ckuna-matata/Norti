import 'dart:io';

import 'package:artapp/app/app.dart';
import 'package:artapp/core/api.dart';
import 'package:artapp/core/api/generated/api.dart';
import 'package:dio/dio.dart';
import 'package:artapp/feed/artwork_format.dart';
import 'package:artapp/feed/artwork_label.dart';
import 'package:artapp/feed/dominant_color.dart';
import 'package:artapp/feed/feed_provider.dart';
import 'package:artapp/ui/ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixtures.dart';
import 'helpers.dart';

// >------------------------------------------------------------------- Constants
const _center = Offset(195, 400);

// Image decoding never finishes inside a test's fake clock, so colors are computed up front.
final _colors = <ImageProvider, Color>{};

/// Shows the app on a phone-sized screen with fixture data and decoded images.
Future<void> _pumpFeed(WidgetTester tester, {Api? api, ProfileOut? me}) async {
  usePhoneScreen(tester);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      feedProvider.overrideWith((ref) async => groupByArtist(fixtureArtworks)),
      artworkImageProvider.overrideWith((ref, work) => _imageOf(work)),
      dominantColorProvider.overrideWith((ref, image) async => _colors[image]!),
      meProvider.overrideWith((ref) => me == null ? Future.error('offline') : Future.value(me)),
      if (api != null) apiProvider.overrideWithValue(api),
      if (api != null) tokenProvider.overrideWith(() => TokenNotifier('test-token')),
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

/// Fast short flick: the finger passes every slop in one touch event, as a quick real swipe does.
/// [WidgetTester.dragFrom] hides that by stepping over the slop first.
Future<void> _flick(WidgetTester tester, Offset by) async {
  final finger = await tester.startGesture(_center);
  for (final ms in [8, 16]) {
    await finger.moveBy(by, timeStamp: Duration(milliseconds: ms));
    await tester.pump(const Duration(milliseconds: 8));
  }
  await finger.up(timeStamp: const Duration(milliseconds: 24));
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
    await loadAppFonts();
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

  testWidgets('many artworks keep the artist name on one line', (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(ProviderScope(
      overrides: [cityNameProvider.overrideWith((ref, id) => 'Kraków')],
      child: MaterialApp(
        theme: appLight,
        home: Scaffold(
          body: ArtworkHeader(
            work: fixtureArtworks.first,
            index: 0,
            count: 100,
            top: 0,
            on: onColor(OnPhoto.light),
          ),
        ),
      ),
    ));

    expect(find.text('1/100'), findsOneWidget);
    expect(tester.widget<Text>(find.text('Alex Morgan')).maxLines, 1);
    expect(find.text('Kraków'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wallpaper action sends the shown artwork image to Android', (
    tester,
  ) async {
    const channel = MethodChannel('artapp/wallpaper');
    final calls = <MethodCall>[];
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return null;
        });

    await _pumpFeed(tester);
    await tester.tap(find.byTooltip('Ustaw jako tapetę'));
    await tester.pumpAndSettle();

    expect(calls.single.method, 'setCurrent');
    expect(
      calls.single.arguments['imageUrl'],
      'http://localhost:8000/media/test/fixtures/estuary.jpg',
    );
    expect(find.text('Wallpaper updated.'), findsOneWidget);
  });

  testWidgets('drawer opens wallpaper settings', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await _pumpFeed(tester);
    await tester.tap(find.byTooltip('Menu').hitTestable().first);
    await _settle(tester);
    await tester.tap(find.text('Wallpaper settings'));
    await tester.pump(const Duration(milliseconds: 300)); // the drawer closes before it pushes
    await tester.pump();
    // Settings load through a platform channel, which needs real time to answer.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await _settle(tester);
    expect(find.text('Change wallpaper automatically'), findsOneWidget);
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

  testWidgets('side swipe works while the artist swipe is still settling', (tester) async {
    await _pumpFeed(tester);
    await tester.dragFrom(_center, const Offset(0, -500));
    // A few frames into the settle; the artist page is still moving.
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await _swipe(tester, const Offset(-300, 0));
    expect(find.text('Taylor Kim'), findsOneWidget);
    expect(find.text('The Visit'), findsNothing);
  });

  for (final (axis, by, shows) in [
    ('side', const Offset(-60, 0), 'Returning from a Banquet'),
    ('artist', const Offset(0, -60), 'The Visit'),
  ]) {
    testWidgets('fast short $axis flick turns the page', (tester) async {
      await _pumpFeed(tester);
      await _flick(tester, by);
      await _settle(tester);
      expect(find.text(shows), findsOneWidget);
    });
  }

  testWidgets('a second flick while the first still settles turns one more page', (tester) async {
    await _pumpFeed(tester);
    await _flick(tester, const Offset(-60, 0));
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 16));
    await _flick(tester, const Offset(-60, 0));
    await _settle(tester);
    expect(find.text('Porte de la Reine'), findsOneWidget);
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

  testWidgets('offers to buy an available artwork through the artist chat', (
    tester,
  ) async {
    final requests = <Map<String, dynamic>>[];
    final offer = {
      'id': 42,
      'sender_id': 'buyer',
      'recipient_id': 'a1',
      'body': 'Would you consider selling this piece for 180 zł?',
      'kind': 'buy_request',
      'artwork': {
        'id': 'w1',
        'thumbnail_url': null,
        'blurhash': null,
        'price': 180,
        'status': 'available',
      },
      'created_at': '2026-12-05T18:00:00Z',
    };
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final data = switch ((options.method, options.path)) {
              ('GET', '/chats/buy-requests/w1') => {'sent': false},
              ('POST', '/chats/a1/messages') => (() {
                requests.add(Map<String, dynamic>.from(options.data as Map));
                return offer;
              })(),
              ('GET', '/chats/a1/messages') => [offer],
              ('GET', '/profiles/a1') => {
                'id': 'a1',
                'username': 'alex',
                'display_name': 'Alex Morgan',
                'avatar_url': null,
                'banner_url': null,
                'bio': null,
                'headline': null,
                'affiliation': null,
                'open_for_commissions': false,
                'links': <String>[],
                'theme': <String, Object?>{},
                'home_city_id': null,
                'followers_count': 0,
                'created_at': '2026-12-01T00:00:00Z',
              },
              _ => throw StateError(
                'unexpected ${options.method} ${options.path}',
              ),
            };
            handler.resolve(
              Response(requestOptions: options, data: data, statusCode: 200),
            );
          },
        ),
      );
    final me = ProfileOut(
      id: 'buyer',
      username: 'buyer',
      displayName: 'Buyer',
      avatarUrl: null,
      bannerUrl: null,
      bio: null,
      headline: null,
      affiliation: null,
      openForCommissions: false,
      links: const [],
      theme: const ProfileTheme(),
      homeCityId: null,
      followersCount: 0,
      createdAt: DateTime.utc(2026, 12, 1),
    );

    await _pumpFeed(tester, api: Api(dio), me: me);
    await tester.tap(find.text('Xiantang Estuary'));
    await _settle(tester);
    await tester.tap(find.text('Offer to buy'));
    await _settle(tester);

    expect(requests, [
      {
        'kind': 'buy_request',
        'artwork_id': 'w1',
        'body': 'Would you consider selling this piece for 180 zł?',
      },
    ]);
    expect(find.text('PURCHASE INQUIRY'), findsOneWidget);
    expect(find.text('Would you consider selling this piece for 180 zł?'), findsOneWidget);
    expect(find.text('Alex Morgan'), findsOneWidget);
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

  testWidgets('a tap while zoomed zooms out and shows the chrome', (tester) async {
    await _pumpFeed(tester);
    await _tapImage(tester);
    await _doubleTapImage(tester);
    await _tapImage(tester);
    expect(_chromeOpacity(tester), 1);
    await _swipe(tester, const Offset(-300, 0));
    expect(find.text('Returning from a Banquet'), findsOneWidget);
  });

  testWidgets('pinch zooms in and locks swiping', (tester) async {
    await _pumpFeed(tester);
    final left = await tester.startGesture(_center - const Offset(40, 0));
    final right = await tester.startGesture(_center + const Offset(40, 0), pointer: 2);
    for (var i = 1; i <= 5; i++) {
      await left.moveBy(const Offset(-15, 0), timeStamp: Duration(milliseconds: 16 * i));
      await right.moveBy(const Offset(15, 0), timeStamp: Duration(milliseconds: 16 * i));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await left.up();
    await right.up();
    await _settle(tester);
    expect(_chromeOpacity(tester), 0);
    await _swipe(tester, const Offset(-300, 0));
    expect(find.text('Xiantang Estuary'), findsOneWidget);
  });

  testWidgets('one-sided pinch zooms instead of turning the page', (tester) async {
    await _pumpFeed(tester);
    final still = await tester.startGesture(_center - const Offset(40, 0));
    await tester.pump();
    final moving = await tester.startGesture(_center + const Offset(40, 0), pointer: 2);
    await tester.pump();
    for (var i = 1; i <= 5; i++) {
      await moving.moveBy(const Offset(25, 0), timeStamp: Duration(milliseconds: 16 * i));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await still.up();
    await moving.up();
    await _settle(tester);
    expect(find.text('Xiantang Estuary'), findsOneWidget);
    expect(_chromeOpacity(tester), 0);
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

    test('description drops the title line', () {
      expect(descriptionOf(work.copyWith(description: 'Title\nOil on canvas.\n')), 'Oil on canvas.');
      expect(descriptionOf(work.copyWith(description: 'Title')), '');
    });

    test('tags line prefixes each tag with #', () {
      expect(tagsLine(['oil', 'study']), '#oil #study');
      expect(tagsLine([]), '');
    });
  });
}
