import 'package:artapp/app/app.dart';
import 'package:artapp/chat/chat_format.dart';
import 'package:artapp/chat/chat_provider.dart';
import 'package:artapp/chat/conversations_provider.dart';
import 'package:artapp/core/api.dart';
import 'package:artapp/core/api/generated/api.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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
  artwork: artworkId == null ? null : ArtworkSummary(id: artworkId, thumbnailUrl: null, blurhash: null),
  createdAt: at,
);

Map<String, Object?> _profile(String id, String name) => {
  'id': id, 'username': name.split(' ').first.toLowerCase(), 'display_name': name, 'avatar_url': null,
  'banner_url': null, 'bio': null, 'headline': null, 'affiliation': null, 'open_for_commissions': false,
  'links': <String>[], 'theme': <String, Object?>{}, 'created_at': '2026-01-01T00:00:00Z',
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

Future<void> _pumpAt(WidgetTester tester, String location) async {
  usePhoneScreen(tester);
  await tester.pumpWidget(ProviderScope(overrides: [dioProvider.overrideWithValue(_fakeDio())], child: App(initialLocation: location)));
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

  test('day and inbox labels', () {
    expect(dayLabel(DateTime(2026, 12, 5, 8), _now), 'Dziś');
    expect(dayLabel(DateTime(2026, 12, 4, 23), _now), 'Wczoraj');
    expect(dayLabel(DateTime(2026, 3, 1), _now), '1 marca');
    expect(dayLabel(DateTime(2025, 12, 31), _now), '31 grudnia 2025');
    expect(shortTime(DateTime(2026, 12, 5, 9, 5), _now), '09:05');
    expect(shortTime(DateTime(2026, 12, 4), _now), 'wczoraj');
    expect(shortTime(DateTime(2026, 3, 1), _now), '1.03');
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

  testWidgets('drawer switches from the inbox to the feed', (tester) async {
    await _pumpAt(tester, '/chats');
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Artworks'));
    await tester.pumpAndSettle();
    expect(find.text('Wiadomości'), findsNothing);
  });
}
