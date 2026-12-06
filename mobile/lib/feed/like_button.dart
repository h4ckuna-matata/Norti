import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/api/generated/api.dart';
import '../ui/ui.dart';
import 'artwork_format.dart';

final likeStatusProvider = FutureProvider.autoDispose.family<BuyRequestStatus, String>(
  (ref, artworkId) =>
      ref.watch(apiProvider).chats.getBuyRequestStatus(artworkId: artworkId, kind: MessageKind.like),
);

/// Sends a "like" chat message about [work] to its artist, once; then opens that chat.
class LikeButton extends ConsumerStatefulWidget {
  const LikeButton({super.key, required this.work});

  final ArtworkOut work;

  @override
  ConsumerState<LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends ConsumerState<LikeButton> {
  var _sending = false;

  Future<void> _like() async {
    if (_sending) return;
    setState(() => _sending = true);
    final work = widget.work;
    try {
      await ref.read(apiProvider).chats.sendMessage(
        profileId: work.artist.id,
        body: MessageCreate(kind: MessageKind.like, artworkId: work.id, body: context.l10n.chatLikeMessage),
      );
      ref.invalidate(likeStatusProvider(work.id));
      if (!mounted) return;
      final router = GoRouter.of(context);
      Navigator.pop(context);
      router.push(chatAboutWork(work));
    } on DioException catch (error) {
      ref.invalidate(likeStatusProvider(work.id));
      if (!mounted) return;
      final message = error.response?.statusCode == 409 ? context.l10n.feedLikeAlreadySent : context.l10n.feedLikeFailed;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final sent = ref.watch(likeStatusProvider(widget.work.id)).value?.sent ?? false;
    return AppButton(
      label: sent ? t.feedLiked : t.feedLike,
      kind: AppButtonKind.quiet,
      onPressed: sent || _sending ? null : _like,
    );
  }
}
