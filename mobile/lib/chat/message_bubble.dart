import 'package:material_ui/material_ui.dart';

import '../core/api/generated/api.dart';
import '../ui/ui.dart';
import 'artwork_thumb.dart';
import 'chat_format.dart';

// >------------------------------------------------------------------- Constants
const _maxWidthShare = 0.75;
const _thumbSize = 180.0;

/// One message: dark on the right when mine, outlined on the left otherwise.
/// Pending ones are faded; failed ones offer a retry.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.line,
    required this.showTime,
    required this.onArtworkTap,
    required this.onRetry,
    required this.onSetArtworkStatus,
  });

  final ChatLine line;
  final bool showTime;
  final ValueChanged<ArtworkSummary> onArtworkTap;
  final VoidCallback onRetry;
  final void Function(ArtworkSummary artwork, ArtworkStatus status) onSetArtworkStatus;

  @override
  Widget build(BuildContext context) {
    final failed = line.pending?.failed ?? false;
    final sending = line.pending != null && !failed;
    final artwork = line.artwork;
    final purchaseRequest = line.kind == MessageKind.buyRequest;
    final bubble = Container(
      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * _maxWidthShare),
      decoration: BoxDecoration(
        color: line.mine ? context.colors.ink : context.colors.paper,
        border: Border.all(color: purchaseRequest ? context.colors.accent : context.colors.ink, width: purchaseRequest ? 2 : 1),
      ),
      padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: 10),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, spacing: Space.s, children: [
        if (purchaseRequest)
          Row(spacing: Space.xs, children: [
            Icon(Icons.shopping_bag_outlined, size: 15, color: line.mine ? context.colors.accentOnInk : context.colors.accent),
            Text(context.l10n.chatPurchaseInquiry.toUpperCase(), style: context.mono(10, color: line.mine ? context.colors.accentOnInk : context.colors.accent)),
          ]),
        if (artwork != null)
          GestureDetector(
            onTap: () => onArtworkTap(artwork),
            child: ArtworkThumb(path: artwork.thumbnailUrl, size: _thumbSize),
          ),
        Text(messageText(line.kind, line.body, artwork, context.l10n), style: context.display(15).copyWith(color: line.mine ? context.colors.paper : context.colors.ink, height: 1.3)),
      ]),
    );
    return Align(
      alignment: line.mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: line.mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Opacity(opacity: sending ? 0.5 : 1, child: bubble),
          if (!line.mine &&
              purchaseRequest &&
              artwork != null &&
              artwork.status == ArtworkStatus.available)
            Padding(
              padding: const EdgeInsets.only(top: Space.xs),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                AppButton(
                  label: context.l10n.chatReserve,
                  kind: AppButtonKind.quiet,
                  onPressed: () => onSetArtworkStatus(artwork, ArtworkStatus.reserved),
                ),
                AppButton(
                  label: context.l10n.chatMarkSold,
                  kind: AppButtonKind.quiet,
                  onPressed: () => onSetArtworkStatus(artwork, ArtworkStatus.sold),
                ),
              ]),
            ),
          if (failed)
            GestureDetector(
              onTap: onRetry,
              child: _Note(context.l10n.chatNotSent, color: context.colors.accent),
            )
          else if (showTime)
            _Note(sending ? context.l10n.chatSending : clock(line.at)),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text, {this.color});

  final String text;
  final Color? color; // null: soft ink

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.only(top: Space.xs), child: Text(text, style: context.mono(11, color: color)));
}
