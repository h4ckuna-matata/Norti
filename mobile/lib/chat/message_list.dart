import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/api/generated/api.dart';
import '../feed/detail_sheet.dart';
import '../feed/feed_provider.dart';
import '../profile/profile_provider.dart';
import '../ui/ui.dart';
import 'chat_format.dart';
import 'chat_provider.dart';
import 'message_bubble.dart';

// >------------------------------------------------------------------- Constants
const _loadOlderAhead = 10; // lines from the top at which the older page starts loading

/// Bubbles bottom-up with day separators; loads older pages near the top,
/// jumps to the bottom when you send.
class MessageList extends ConsumerStatefulWidget {
  const MessageList({super.key, required this.chat, required this.meId, required this.profileId});

  final Chat chat;
  final String meId;
  final String profileId;

  @override
  ConsumerState<MessageList> createState() => _MessageListState();
}

class _MessageListState extends ConsumerState<MessageList> {
  final _scroll = ScrollController();

  @override
  void didUpdateWidget(MessageList old) {
    super.didUpdateWidget(old);
    if (widget.chat.outgoing.length > old.chat.outgoing.length && _scroll.hasClients) {
      _scroll.animateTo(0, duration: Motion.grow, curve: Curves.easeOut);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _openArtwork(ArtworkSummary artwork) async {
    try {
      final work = await ref.read(artworkProvider(artwork.id).future);
      if (mounted) showDetailSheet(context, work);
    } catch (_) {
      // Deleted or offline: the thumbnail stays as it is.
    }
  }

  Future<void> _setArtworkStatus(ArtworkSummary artwork, ArtworkStatus status) async {
    final sold = status == ArtworkStatus.sold;
    final l = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(sold ? l.chatConfirmSoldTitle : l.chatConfirmReserveTitle),
        content: Text(sold ? l.chatConfirmSoldBody : l.chatConfirmReserveBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l.commonCancel)),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(sold ? l.chatMarkSold : l.chatReserve)),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;

    try {
      await ref.read(apiProvider).artworks.updateArtwork(
        artworkId: artwork.id,
        body: ArtworkUpdate(status: status),
      );
      ref.invalidate(chatProvider(widget.profileId));
      ref.invalidate(feedProvider);
      ref.invalidate(artworkProvider(artwork.id));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(sold ? l.chatMarkedSold : l.chatReserved)),
      );
    } on DioException catch (error) {
      if (!mounted) return;
      final message = switch (error.response?.statusCode) {
        403 => l.chatStatusForbidden,
        404 => l.chatStatusGone,
        _ => l.chatStatusError,
      };
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final chat = widget.chat;
    final lines = chatLines(chat, widget.meId, now);
    final notifier = ref.read(chatProvider(widget.profileId).notifier);
    final myName = ref.watch(meProvider).value?.displayName ?? '';
    final theirName = ref.watch(profileProvider(widget.profileId)).value?.displayName ?? '';
    return ListView.builder(
      controller: _scroll,
      reverse: true,
      padding: const EdgeInsets.fromLTRB(Space.l, Space.m, Space.l, Space.m),
      itemCount: lines.length + (chat.hasOlder ? 1 : 0),
      itemBuilder: (context, i) {
        if (i >= lines.length - _loadOlderAhead) notifier.loadOlder();
        if (i == lines.length) return const _OlderSpinner();
        final line = lines[i];
        final newer = i > 0 ? lines[i - 1] : null;
        final older = i + 1 < lines.length ? lines[i + 1] : null;
        final newDay = older == null ? !chat.hasOlder : !sameDay(line.at, older.at);
        final joinsOlder = older != null && !newDay && sameGroup(line, older);
        final showTime = newer == null || !sameGroup(line, newer) || !sameDay(line.at, newer.at);
        return Column(children: [
          if (newDay) _DaySeparator(dayLabel(line.at, now, context.l10n)),
          Padding(
            padding: EdgeInsets.only(top: joinsOlder ? 3 : Space.m),
            child: MessageBubble(
              line: line,
              senderName: line.mine ? myName : theirName,
              showTime: showTime,
              onArtworkTap: _openArtwork,
              onRetry: () => notifier.retry(line.pending!),
              onSetArtworkStatus: _setArtworkStatus,
            ),
          ),
        ]);
      },
    );
  }
}

class _DaySeparator extends StatelessWidget {
  const _DaySeparator(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.xl, bottom: Space.xs),
    child: Text(label.toUpperCase(), style: context.mono(11).copyWith(letterSpacing: 1)),
  );
}

class _OlderSpinner extends StatelessWidget {
  const _OlderSpinner();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(Space.l),
    child: Center(child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))),
  );
}
