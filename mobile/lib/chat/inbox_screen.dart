import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_drawer.dart';
import '../core/api.dart';
import '../core/api/generated/api.dart';
import '../profile/profile_provider.dart';
import '../ui/ui.dart';
import 'chat_format.dart';
import 'conversations_provider.dart';

/// All conversations, newest first; pull down to refresh.
class InboxScreen extends ConsumerWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meId = ref.watch(meProvider).value?.id ?? '';
    return Scaffold(
      drawer: const AppDrawer(current: '/chats'),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                MenuButton(color: context.colors.ink),
                Text(context.l10n.chatInboxTitle, style: context.display(24, weight: 600)),
              ],
            ),
            Expanded(
              child: AsyncView(
                value: ref.watch(conversationsProvider),
                isEmpty: (list) => list.isEmpty,
                emptyText: context.l10n.chatInboxEmpty,
                data: (list) => RefreshIndicator(
                  color: context.colors.ink,
                  onRefresh: () => ref.refresh(conversationsProvider.future),
                  child: ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (context, i) => _ConversationTile(conversation: list[i], meId: meId),
                  ),
                ),
                onRetry: () => ref.invalidate(conversationsProvider),
                errorText: context.l10n.chatInboxError,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConversationTile extends ConsumerWidget {
  const _ConversationTile({required this.conversation, required this.meId});

  final ConversationOut conversation;
  final String meId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = conversation.profile;
    final last = conversation.lastMessage;
    return InkWell(
      onTap: () => context.push('/chats/${profile.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.xl, vertical: Space.m),
        child: Row(
          spacing: Space.m,
          children: [
            Avatar(name: profile.displayName, image: ref.watch(mediaImageProvider(profile.avatarUrl))),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Row(
                    spacing: Space.s,
                    children: [
                      Expanded(
                        child: Text(
                          profile.displayName,
                          style: context.display(16, weight: 600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(shortTime(last.createdAt, DateTime.now(), context.l10n), style: context.mono(11)),
                    ],
                  ),
                  Text(previewOf(last, meId, context.l10n), style: context.mono(12), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
