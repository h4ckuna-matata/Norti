import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api/generated/api.dart';
import '../feed/artwork_format.dart';
import '../feed/feed_provider.dart';
import '../ui/ui.dart';
import 'artwork_thumb.dart';

// >------------------------------------------------------------------- Constants
const _maxChars = 2000; // backend MAX_BODY_CHARS

/// Text field and send button. A pinned artwork goes with the next message, then unpins.
class Composer extends ConsumerStatefulWidget {
  const Composer({super.key, required this.onSend, this.pinnedArtworkId});

  final void Function(String body, ArtworkSummary? artwork) onSend;
  final String? pinnedArtworkId;

  @override
  ConsumerState<Composer> createState() => _ComposerState();
}

class _ComposerState extends ConsumerState<Composer> {
  final _text = TextEditingController();
  late String? _pinned = widget.pinnedArtworkId;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send(ArtworkOut? work) {
    final body = _text.text.trim();
    if (body.isEmpty) return;
    final pinned = _pinned;
    // Sent with just the id if the artwork has not loaded yet.
    widget.onSend(body, pinned == null ? null : ArtworkSummary(
      id: pinned,
      thumbnailUrl: work?.thumbnailUrl,
      blurhash: work?.blurhash,
      price: work?.price,
      status: work?.status ?? ArtworkStatus.available,
    ));
    _text.clear();
    setState(() => _pinned = null);
  }

  @override
  Widget build(BuildContext context) {
    final pinned = _pinned;
    final work = pinned == null ? null : ref.watch(artworkProvider(pinned)).value;
    return Container(
      decoration: BoxDecoration(border: Border(top: BorderSide(color: context.colors.ink))),
      padding: const EdgeInsets.fromLTRB(Space.l, Space.s, Space.xs, Space.s),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (work != null) _PinnedArtwork(work: work, onRemove: () => setState(() => _pinned = null)),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: TextField(
              controller: _text,
              minLines: 1,
              maxLines: 5,
              maxLength: _maxChars,
              textCapitalization: TextCapitalization.sentences,
              style: context.display(15).copyWith(height: 1.3),
              decoration: InputDecoration(hintText: context.l10n.chatInputHint, counterText: '', border: InputBorder.none),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: _text,
            builder: (context, value, _) => AppIconButton(
              icon: Icons.arrow_upward,
              tooltip: context.l10n.chatSend,
              onPressed: value.text.trim().isEmpty ? null : () => _send(work),
            ),
          ),
        ]),
      ]),
    );
  }
}

class _PinnedArtwork extends StatelessWidget {
  const _PinnedArtwork({required this.work, required this.onRemove});

  final ArtworkOut work;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Row(spacing: Space.m, children: [
    ArtworkThumb(path: work.thumbnailUrl, size: 44),
    Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.l10n.chatPinnedArtwork.toUpperCase(), style: context.mono(10, color: context.colors.accent).copyWith(letterSpacing: 1)),
        Text(titleOf(context.l10n, work), style: context.display(15, weight: 600), maxLines: 1, overflow: TextOverflow.ellipsis),
      ]),
    ),
    AppIconButton(icon: Icons.close, tooltip: context.l10n.chatUnpinArtwork, onPressed: onRemove, color: context.colors.ink),
  ]);
}
