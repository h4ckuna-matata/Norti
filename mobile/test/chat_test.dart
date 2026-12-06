import 'package:artapp/app/app.dart';
import 'package:artapp/chat/chat_format.dart';
import 'package:artapp/chat/chat_provider.dart';
import 'package:artapp/chat/conversations_provider.dart';
import 'package:artapp/core/api.dart';
import 'package:artapp/core/api/generated/api.dart';
import 'package:artapp/l10n/app_localizations.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

// >------------------------------------------------------------------- Constants
const _me = 'me';
const _ola = 'ola';
final _now = DateTime(2026, 12, 5, 18);

MessageOut _msg(int id, String from, String body, DateTime at, {String? artworkId}) => MessageOut(
  id: id,
  senderId: from,
  recipientId: from == _me ? _ola : _me,
  body: body,
  kind: MessageKind.text,
  artwork: artworkId == null ? null : ArtworkSummary(
    id: artworkId,
    thumbnailUrl: null,
    blurhash: null,
    price: null,
    status: ArtworkStatus.available,
  ),
  createdAt: at,
);

Map<String, Object?> _profile(String id, String name) => {
  'id': id, 'username': name.split(' ').first.toLowerCase(), 'display_name': name, 'avatar_url': null,
  'banner_url': null, 'bio': null, 'headline': null, 'affiliation': null, 'open_for_commissions': false,
  'links': <String>[], 'theme': <String, Object?>{}, 'home_city_id': null, 'followers_count': 0,
  'created_at': '2026-01-01T00:00:00Z',
};

/// Newest first, like the API. Fixed past dates keep the golden stable.
final _thread = [
  _msg(6, _me, 'Super, to do zobaczenia w sobotę!', DateTime(2025, 3, 5, 9, 12)),
  _msg(5, _ola, 'Może być w sobotę koło 12 pod ASP?', DateTime(2025, 3, 5, 9, 10)),
  _msg(4, _me, 'Tak, mogę odebrać osobiście w Krakowie.', DateTime(2025, 3, 4, 21, 3)),
  _msg(3, _ola, 'Jasne, a odbiór osobisty wchodzi w grę?', DateTime(2025, 3, 4, 20, 41)),
  _msg(2, _me, 'Jest jeszcze dostępna?', DateTime(2025, 3, 4, 20, 30)),
  _msg(1, _me, 'Dzień dobry! Pytam o tę pracę.', DateTime(2025, 3, 4, 20, 29), artworkId: 'w1'),
];

/// Dio that answers from fixtures instead of the network.
Dio _fakeDio() => Dio()
  ..interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
    final data = switch (options.path) {
      '/auth/me' => _profile(_me, 'Ja'),
      '/profiles/$_ola' => _profile(_ola, 'Ola Nowak'),
      '/chats/$_ola/messages' => [for (final m in _thread) m.toJson()],
      '/chats' => [
        {'profile': _profile(_ola, 'Ola Nowak'), 'last_message': _thread.first.toJson()},
        {'profile': _profile('jan', 'Jan Kowalski'), 'last_message': _msg(7, 'jan', 'Ile kosztuje wysyłka do Gdańska?', DateTime(2025, 2, 1, 12)).toJson()},
      ],
      _ => throw StateError('unexpected ${options.path}'),
    };
    handler.resolve(Response(requestOptions: options, data: data, statusCode: 200));
  }));

Map<String, Object?> _buyRequest(String status) => {
  'id': 42,
  'sender_id': _ola,
  'recipient_id': _me,
  'body': 'Would you consider selling this piece for 180 zł?',
  'kind': 'buy_request',
  'artwork': {
    'id': 'w1',
    'thumbnail_url': null,
    'blurhash': null,
    'price': 180,
    'status': status,
  },
  'created_at': '2026-12-05T18:00:00Z',
};

Dio _buyRequestDio(List<String> updates) {
  var status = 'available';
  return Dio()..interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
    final data = switch ((options.method, options.path)) {
      ('GET', '/auth/me') => _profile(_me, 'Ja'),
      ('GET', '/profiles/$_ola') => _profile(_ola, 'Ola Nowak'),
      ('GET', '/chats/$_ola/messages') => [_buyRequest(status)],
      ('PATCH', '/artworks/w1') => (() {
        status = (options.data as Map<String, dynamic>)['status'] as String;
        updates.add(status);
        return {
          'id': 'w1',
          'artist': _profile(_me, 'Ja'),
          'city_id': 1,
          'image_url': null,
          'thumbnail_url': null,
          'image_width_px': null,
          'image_height_px': null,
          'blurhash': null,
          'description': 'Artwork',
          'width_cm': 20,
          'height_cm': 30,
          'price': 180,
          'status': status,
          'pin_order': null,
          'created_at': '2026-12-01T00:00:00Z',
          'tags': [],
        };
      })(),
      _ => throw StateError('unexpected ${options.method} ${options.path}'),
    };
    handler.resolve(Response(requestOptions: options, data: data, statusCode: 200));
  }));
}

Future<void> _pumpAt(WidgetTester tester, String location, {Dio? dio}) async {
  usePhoneScreen(tester);
  await tester.pumpWidget(ProviderScope(
    overrides: [dioProvider.overrideWithValue(dio ?? _fakeDio())],
    child: App(initialLocation: location),
  ));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFonts);

  test('mergeMessages keeps one copy per id, newest first', () {
    final merged = mergeMessages([_thread[0], _thread[2]], [_thread[1], _thread[0]]);
    expect(merged.map((m) => m.id), [6, 5, 4]);
  });

  test('a confirmed own message replaces its pending copy', () {
    final chat = Chat(sent: [_thread[1]], hasOlder: false, outgoing: [
      (key: 0, body: 'Super, to do zobaczenia w sobotę!', artwork: null, failed: false),
      (key: 1, body: 'Drugie', artwork: null, failed: false),
    ]);
    final after = addConfirmed(chat, _thread[0], _me);
    expect(after.sent.map((m) => m.id), [6, 5]);
    expect(after.outgoing.map((o) => o.key), [1]);
  });

  test('bumpConversation moves the chat to the top, null for a new person', () {
    final ola = ConversationOut(profile: const ArtistSummary(id: _ola, username: 'ola', displayName: 'Ola', avatarUrl: null), lastMessage: _thread[3]);
    final jan = ConversationOut(profile: const ArtistSummary(id: 'jan', username: 'jan', displayName: 'Jan', avatarUrl: null), lastMessage: _thread[5]);
    final bumped = bumpConversation([jan, ola], _thread[0], _me)!;
    expect(bumped.map((c) => c.profile.id), [_ola, 'jan']);
    expect(bumped.first.lastMessage.id, 6);
    expect(bumpConversation([jan], _thread[0], _me), isNull);
  });

  test('day and inbox labels', () async {
    await initializeDateFormatting('pl');
    final l = lookupAppLocalizations(const Locale('pl'));
    expect(dayLabel(DateTime(2026, 12, 5, 8), _now, l), 'Dziś');
    expect(dayLabel(DateTime(2026, 12, 4, 23), _now, l), 'Wczoraj');
    expect(dayLabel(DateTime(2026, 3, 1), _now, l), '1 marca');
    expect(dayLabel(DateTime(2025, 12, 31), _now, l), '31 grudnia 2025');
    expect(shortTime(DateTime(2026, 12, 5, 9, 5), _now, l), '09:05');
    expect(shortTime(DateTime(2026, 12, 4), _now, l), 'wczoraj');
    expect(shortTime(DateTime(2026, 3, 1), _now, l), '1.03');
  });

  test('chatLines puts pending messages below the sent ones', () {
    final chat = Chat(sent: _thread, hasOlder: false, outgoing: [(key: 0, body: 'nowa', artwork: null, failed: true)]);
    final lines = chatLines(chat, _me, _now);
    expect(lines.first.body, 'nowa');
    expect(lines.first.pending!.failed, isTrue);
    expect(lines[2].mine, isFalse);
  });

  testWidgets('chat screen', (tester) async {
    await _pumpAt(tester, '/chats/$_ola');
    await expectLater(find.byType(App), matchesGoldenFile('goldens/5_chat.png'));
  });

  testWidgets('inbox', (tester) async {
    await _pumpAt(tester, '/chats');
    await expectLater(find.byType(App), matchesGoldenFile('goldens/6_inbox.png'));
  });

  testWidgets('seller can reserve a requested artwork', (tester) async {
    final updates = <String>[];
    await _pumpAt(tester, '/chats/$_ola', dio: _buyRequestDio(updates));

    expect(find.text('ZAPYTANIE O ZAKUP'), findsOneWidget);
    // The stored body is English; the offer shows in the reader's language.
    expect(find.text('Czy rozważysz sprzedaż tej pracy za 180 zł?'), findsOneWidget);
    expect(find.text('Zarezerwuj'), findsOneWidget);
    expect(find.text('Oznacz jako sprzedaną'), findsOneWidget);

    await tester.tap(find.text('Zarezerwuj'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Zarezerwuj')));
    await tester.pumpAndSettle();

    expect(updates, ['reserved']);
    expect(find.text('Zarezerwuj'), findsNothing);
    expect(find.text('Oznacz jako sprzedaną'), findsNothing);
  });

  testWidgets('seller can mark a requested artwork as sold', (tester) async {
    final updates = <String>[];
    await _pumpAt(tester, '/chats/$_ola', dio: _buyRequestDio(updates));

    await tester.tap(find.text('Oznacz jako sprzedaną'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Oznacz jako sprzedaną')));
    await tester.pumpAndSettle();

    expect(updates, ['sold']);
    expect(find.text('Zarezerwuj'), findsNothing);
    expect(find.text('Oznacz jako sprzedaną'), findsNothing);
  });

  testWidgets('drawer switches from the inbox to the feed', (tester) async {
    await _pumpAt(tester, '/chats');
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Prace'));
    await tester.pumpAndSettle();
    expect(find.text('Wiadomości'), findsNothing);
  });
}
