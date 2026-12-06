import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../profile/profile_provider.dart';
import '../ui/ui.dart';
import 'chat_provider.dart';
import 'composer.dart';
import 'message_list.dart';

/// Conversation with one profile; [artworkId] starts pinned to the first message.
class ChatScreen extends ConsumerWidget {
  const ChatScreen({super.key, required this.profileId, this.artworkId});

  final String profileId;
  final String? artworkId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final self = ref.watch(meProvider).value?.id == profileId;
    final provider = chatProvider(profileId);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _ChatHeader(profileId: profileId),
            Expanded(
              child: self
                  ? Center(child: Text('To Twój profil. Nie możesz pisać do siebie.', style: context.mono(13)))
                  : AsyncView(
                      value: ref.watch(provider),
                      isEmpty: (chat) => chat.sent.isEmpty && chat.outgoing.isEmpty,
                      emptyText: 'Napisz pierwszą wiadomość.',
                      data: (chat) =>
                          MessageList(chat: chat, meId: ref.watch(meProvider).requireValue.id, profileId: profileId),
                      onRetry: () => ref.invalidate(provider),
                      errorText: 'Nie udało się pobrać wiadomości. Spróbuj ponownie.',
                    ),
            ),
            if (!self)
              Composer(
                pinnedArtworkId: artworkId,
                onSend: (body, artwork) => ref.read(provider.notifier).send(body, artwork: artwork),
              ),
          ],
        ),
      ),
    );
  }
}

/// Back button, then who you write to; tap opens their profile.
class _ChatHeader extends ConsumerWidget {
  const _ChatHeader({required this.profileId});

  final String profileId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider(profileId)).value;
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.colors.ink)),
      ),
      padding: const EdgeInsets.only(right: Space.xl, bottom: Space.xs),
      child: Row(
        children: [
          AppIconButton(icon: Icons.arrow_back, tooltip: 'Wróć', onPressed: () => Navigator.pop(context), color: context.colors.ink),
          if (profile != null)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => context.push('/profile/$profileId'),
                child: Row(
                  spacing: Space.m,
                  children: [
                    Avatar(
                      name: profile.displayName,
                      size: 36,
                      image: ref.watch(mediaImageProvider(profile.avatarUrl)),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.displayName,
                            style: context.display(16, weight: 600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text('@${profile.username}', style: context.mono(11)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
