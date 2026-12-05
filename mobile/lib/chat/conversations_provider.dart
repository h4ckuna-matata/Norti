import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api.dart';
import '../core/api/generated/api.dart';
import 'chat_provider.dart';
import 'chat_socket.dart';

/// Moves the conversation with [message] to the top with it as the last message.
/// Null when it is a new conversation: the list does not know that profile yet.
List<ConversationOut>? bumpConversation(List<ConversationOut> list, MessageOut message, String meId) {
  final other = otherOf(message, meId);
  final i = list.indexWhere((c) => c.profile.id == other);
  if (i < 0) return null;
  return [list[i].copyWith(lastMessage: message), ...list.where((c) => c.profile.id != other)];
}

/// The inbox, newest conversation first. Live via the chat socket.
final conversationsProvider =
    AsyncNotifierProvider<ConversationsNotifier, List<ConversationOut>>(ConversationsNotifier.new);

class ConversationsNotifier extends AsyncNotifier<List<ConversationOut>> {
  @override
  Future<List<ConversationOut>> build() async {
    final me = await ref.watch(meProvider.future);
    final sub = ref.watch(chatSocketProvider).listen((m) => _onSocket(m, me.id));
    ref.onDispose(sub.cancel);
    return ref.read(apiProvider).chats.listConversations();
  }

  void _onSocket(MessageOut? message, String meId) {
    final list = state.value;
    if (list == null) return;
    final bumped = message == null ? null : bumpConversation(list, message, meId);
    bumped == null ? ref.invalidateSelf() : state = AsyncData(bumped);
  }
}
