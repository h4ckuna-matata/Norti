import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api.dart';
import '../core/api/generated/api.dart';
import 'chat_socket.dart';

// >------------------------------------------------------------------- Constants
const pageSize = 50;

/// A message the server has not confirmed yet. [key] is local only.
typedef Outgoing = ({int key, String body, ArtworkSummary? artwork, bool failed});

/// One conversation: confirmed messages newest first, outgoing ones in the order they were sent.
class Chat {
  const Chat({required this.sent, this.outgoing = const [], required this.hasOlder});

  final List<MessageOut> sent;
  final List<Outgoing> outgoing;
  final bool hasOlder;

  Chat copyWith({List<MessageOut>? sent, List<Outgoing>? outgoing, bool? hasOlder}) =>
      Chat(sent: sent ?? this.sent, outgoing: outgoing ?? this.outgoing, hasOlder: hasOlder ?? this.hasOlder);
}

/// Union of two message lists by id, newest first.
List<MessageOut> mergeMessages(List<MessageOut> a, List<MessageOut> b) {
  final byId = {for (final m in [...a, ...b]) m.id: m};
  return byId.values.toList()..sort((x, y) => y.id.compareTo(x.id));
}

/// The other person in a message between [meId] and someone.
String otherOf(MessageOut message, String meId) => message.senderId == meId ? message.recipientId : message.senderId;

/// Adds a confirmed message; drops the first pending one it confirms (same body), if any.
Chat addConfirmed(Chat chat, MessageOut message, String meId) {
  final i = message.senderId == meId ? chat.outgoing.indexWhere((o) => !o.failed && o.body == message.body) : -1;
  return chat.copyWith(
    sent: mergeMessages(chat.sent, [message]),
    outgoing: i < 0 ? null : ([...chat.outgoing]..removeAt(i)),
  );
}

/// Messages with one profile, by profile id. Live via the chat socket.
final chatProvider = AsyncNotifierProvider.autoDispose.family<ChatNotifier, Chat, String>(ChatNotifier.new);

class ChatNotifier extends AsyncNotifier<Chat> {
  ChatNotifier(this.profileId);

  final String profileId;
  var _nextKey = 0;
  var _loadingOlder = false;

  @override
  Future<Chat> build() async {
    final me = await ref.watch(meProvider.future);
    final sub = ref.watch(chatSocketProvider).listen((m) => _onSocket(m, me.id));
    ref.onDispose(sub.cancel);
    final page = await _fetch();
    return Chat(sent: page, hasOlder: page.length == pageSize);
  }

  /// Next older page; does nothing while one is loading or when there is none.
  Future<void> loadOlder() async {
    final chat = state.value;
    if (chat == null || !chat.hasOlder || chat.sent.isEmpty || _loadingOlder) return;
    _loadingOlder = true;
    try {
      final page = await _fetch(beforeId: chat.sent.last.id);
      _update((c) => c.copyWith(sent: mergeMessages(c.sent, page), hasOlder: page.length == pageSize));
    } catch (_) {
      // The next scroll to the top tries again.
    } finally {
      _loadingOlder = false;
    }
  }

  /// Shows the message at once as pending, then as sent or failed.
  Future<void> send(String body, {ArtworkSummary? artwork}) {
    final item = (key: _nextKey++, body: body, artwork: artwork, failed: false);
    _update((c) => c.copyWith(outgoing: [...c.outgoing, item]));
    return _post(item);
  }

  Future<void> retry(Outgoing failed) {
    final item = (key: failed.key, body: failed.body, artwork: failed.artwork, failed: false);
    _setOutgoing(item);
    return _post(item);
  }

  Future<void> _post(Outgoing item) async {
    try {
      final message = await ref.read(apiProvider).chats.sendMessage(
        profileId: profileId,
        body: MessageCreate(body: item.body, artworkId: item.artwork?.id),
      );
      _update((c) => c.copyWith(
        sent: mergeMessages(c.sent, [message]),
        outgoing: c.outgoing.where((o) => o.key != item.key).toList(),
      ));
    } catch (_) {
      _setOutgoing((key: item.key, body: item.body, artwork: item.artwork, failed: true));
    }
  }

  void _setOutgoing(Outgoing item) =>
      _update((c) => c.copyWith(outgoing: [for (final o in c.outgoing) o.key == item.key ? item : o]));

  Future<void> _onSocket(MessageOut? message, String meId) async {
    if (message == null) {
      final page = await _fetch();
      _update((c) => c.copyWith(sent: mergeMessages(c.sent, page)));
    } else if (otherOf(message, meId) == profileId) {
      _update((c) => addConfirmed(c, message, meId));
    }
  }

  Future<List<MessageOut>> _fetch({int? beforeId}) =>
      ref.read(apiProvider).chats.listMessages(profileId: profileId, beforeId: beforeId, limit: pageSize);

  void _update(Chat Function(Chat chat) change) {
    final chat = ref.mounted ? state.value : null;
    if (chat != null) state = AsyncData(change(chat));
  }
}
