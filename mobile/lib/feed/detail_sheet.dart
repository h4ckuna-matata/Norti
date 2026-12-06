import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/api/generated/api.dart';
import '../ui/ui.dart';
import 'artwork_format.dart';
import 'like_button.dart';

Future<void> showDetailSheet(BuildContext context, ArtworkOut work) =>
    showAppSheet(context, DetailSheet(work: work));

final buyRequestStatusProvider = FutureProvider.autoDispose.family<BuyRequestStatus, String>(
  (ref, artworkId) => ref.watch(apiProvider).chats.getBuyRequestStatus(artworkId: artworkId),
);

/// Everything the API knows about one artwork.
class DetailSheet extends ConsumerWidget {
  const DetailSheet({super.key, required this.work});

  final ArtworkOut work;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rest = descriptionOf(work);
    final meId = ref.watch(meProvider).value?.id;
    final city = ref.watch(cityNameProvider(work.cityId));
    final t = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.xl, Space.s, Space.s, Space.xl),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, spacing: Space.m, children: [
        Row(children: [
          Expanded(child: Text(titleOf(t, work), style: context.display(20, weight: 600))),
          AppIconButton(icon: Icons.close, tooltip: t.commonClose, onPressed: () => Navigator.pop(context), color: context.colors.ink),
        ]),
        Padding(
          padding: const EdgeInsets.only(right: Space.m),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 6, children: [
            InfoRow(label: t.feedDetailArtist, value: work.artist.displayName),
            if (city != null) InfoRow(label: t.feedDetailCity, value: city),
            InfoRow(label: t.feedDetailSize, value: sizeLine(work)),
            InfoRow(label: t.feedDetailPrice, value: priceLine(t, work)),
            if (work.tags.isNotEmpty) InfoRow(label: t.feedDetailTags, value: tagsLine(work.tags)),
            if (rest.isNotEmpty) InfoRow(label: t.feedDetailDescription, value: rest),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.only(right: Space.m),
          child: AppButton(label: t.feedMessageArtist, onPressed: () {
            final router = GoRouter.of(context);
            Navigator.pop(context);
            router.push(chatAboutWork(work));
          }),
        ),
        if (work.status == ArtworkStatus.available && meId != work.artist.id)
          Padding(
            padding: const EdgeInsets.only(right: Space.m),
            child: _BuyRequestButton(work: work),
          ),
        if (meId != null && meId != work.artist.id)
          Padding(
            padding: const EdgeInsets.only(right: Space.m),
            child: LikeButton(work: work),
          ),
      ]),
    );
  }
}

class _BuyRequestButton extends ConsumerStatefulWidget {
  const _BuyRequestButton({required this.work});

  final ArtworkOut work;

  @override
  ConsumerState<_BuyRequestButton> createState() => _BuyRequestButtonState();
}

class _BuyRequestButtonState extends ConsumerState<_BuyRequestButton> {
  var _sending = false;

  Future<void> _sendOffer() async {
    if (_sending) return;
    setState(() => _sending = true);
    try {
      await ref.read(apiProvider).chats.sendMessage(
        profileId: widget.work.artist.id,
        body: MessageCreate(
          kind: MessageKind.buyRequest,
          artworkId: widget.work.id,
          body: widget.work.price == null
              ? context.l10n.feedOfferMessage
              : context.l10n.feedOfferMessageWithPrice('${widget.work.price}'),
        ),
      );
      ref.invalidate(buyRequestStatusProvider(widget.work.id));
      if (!mounted) return;
      final router = GoRouter.of(context);
      Navigator.pop(context);
      router.push('/chats/${widget.work.artist.id}?artwork=${widget.work.id}');
    } on DioException catch (error) {
      ref.invalidate(buyRequestStatusProvider(widget.work.id));
      if (!mounted) return;
      final message = switch (error.response?.statusCode) {
        400 => context.l10n.feedOfferUnavailable,
        409 => context.l10n.feedOfferAlreadySent,
        _ => context.l10n.feedOfferFailed,
      };
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    if (ref.watch(tokenProvider) == null) {
      return AppButton(
        label: t.feedOfferSignIn,
        onPressed: () => GoRouter.of(context).push('/login'),
      );
    }

    final status = ref.watch(buyRequestStatusProvider(widget.work.id));
    return status.when(
      data: (request) => AppButton(
        label: request.sent ? t.feedOfferSent : t.feedOfferToBuy,
        onPressed: request.sent || _sending ? null : _sendOffer,
      ),
      loading: () =>
          AppButton(label: t.feedOfferChecking, onPressed: null),
      error: (_, _) => AppButton(
        label: t.feedOfferCheckFailed,
        kind: AppButtonKind.quiet,
        onPressed: () =>
            ref.invalidate(buyRequestStatusProvider(widget.work.id)),
      ),
    );
  }
}
