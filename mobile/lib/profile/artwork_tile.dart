import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api/generated/api.dart';
import '../feed/artwork_format.dart';
import '../ui/ui.dart';
import 'artwork_viewer.dart';
import 'profile_provider.dart';
import 'profile_shapes.dart';
import 'profile_style.dart';

// >------------------------------------------------------------------- Constants
const _revealStep = Duration(milliseconds: 45);
const _revealMaxDelay = Duration(milliseconds: 500);
const _reveal = Duration(milliseconds: 520);

/// Width / height of a work: from the image when known, else from its size in cm.
double aspectOf(ArtworkOut work) {
  final (w, h) = (work.imageWidthPx, work.imageHeightPx);
  if (w != null && h != null && h > 0) return w / h;
  return work.widthCm / work.heightCm;
}

/// One work cut to the profile's artwork shape; tap opens it full screen.
/// [heroScope] keeps hero tags unique when a work shows in two sections.
class ArtworkTile extends ConsumerWidget {
  const ArtworkTile({
    super.key,
    required this.work,
    required this.style,
    required this.heroScope,
    this.full = false,
    this.index = 0,
  });

  final ArtworkOut work;
  final ProfileStyle style;
  final String heroScope;
  final bool full;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final path = full ? work.imageUrl : work.thumbnailUrl ?? work.imageUrl;
    final image = ref.watch(mediaImageProvider(path));
    final tag = '$heroScope-${work.id}';
    return _Reveal(
      index: index,
      child: Semantics(
        button: true,
        label: titleOf(context.l10n, work),
        child: GestureDetector(
          onTap: () => openArtwork(context, work: work, style: style, heroTag: tag),
          child: Hero(
            tag: tag,
            child: PathClip(
              path: (size) => artworkPath(style.theme.artworkShape, size),
              child: ColoredBox(
                color: style.line,
                child: image == null ? const SizedBox.expand() : TrueColors(child: _FadeInImage(image: image)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FadeInImage extends StatelessWidget {
  const _FadeInImage({required this.image});

  final ImageProvider image;

  @override
  Widget build(BuildContext context) => Image(
    image: image,
    fit: BoxFit.cover,
    width: double.infinity,
    height: double.infinity,
    gaplessPlayback: true,
    errorBuilder: (_, _, _) => const SizedBox.expand(),
    frameBuilder: (_, child, frame, sync) => sync
        ? child
        : AnimatedOpacity(opacity: frame == null ? 0 : 1, duration: _reveal, curve: Curves.easeOut, child: child),
  );
}

/// Slides and fades in once, a little later for each next [index].
class _Reveal extends StatefulWidget {
  const _Reveal({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> {
  var _shown = false;

  @override
  void initState() {
    super.initState();
    final delay = _revealStep * widget.index;
    Future.delayed(delay > _revealMaxDelay ? _revealMaxDelay : delay, () {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  Widget build(BuildContext context) => AnimatedSlide(
    offset: _shown ? Offset.zero : const Offset(0, 0.08),
    duration: _reveal,
    curve: Curves.easeOutCubic,
    child: AnimatedOpacity(opacity: _shown ? 1 : 0, duration: _reveal, curve: Curves.easeOut, child: widget.child),
  );
}
