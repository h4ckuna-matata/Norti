import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api/generated/api.dart';
import '../ui/ui.dart';
import 'artwork_format.dart';
import 'artwork_label.dart';
import 'dominant_color.dart';
import 'feed_provider.dart';
import 'zoomable_artwork.dart';

/// One artwork filling the screen, with a thin header and footer on top.
class ArtworkPage extends ConsumerWidget {
  const ArtworkPage({
    super.key,
    required this.work,
    required this.index,
    required this.count,
    required this.chromeHidden,
    required this.zoomed,
    required this.onToggleChrome,
    required this.onZoomChanged,
  });

  final ArtworkOut work;
  final int index;
  final int count;
  final bool chromeHidden;
  final bool zoomed;
  final VoidCallback onToggleChrome;
  final ValueChanged<bool> onZoomChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final top = MediaQuery.viewPaddingOf(context).top;
    final image = ref.watch(artworkImageProvider(work));
    final blur = artworkBlurOf(work);
    // The blur's color is ready at once; the full image's, a truer pick, replaces it when decoded.
    Color? colorOf(ImageProvider? i) => i == null ? null : ref.watch(dominantColorProvider(i)).value;
    final background = colorOf(image) ?? colorOf(blur) ?? context.colors.paper;
    final colors = onColor(background);
    final visible = !chromeHidden && !zoomed;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (colors.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
        systemNavigationBarColor: background,
        systemNavigationBarIconBrightness: colors.dark ? Brightness.light : Brightness.dark,
      ),
      child: AnimatedContainer(
        duration: Motion.fade,
        color: background,
        child: Stack(children: [
          AnimatedPadding(
            duration: Motion.grow,
            curve: Curves.easeOut,
            padding: chromeHidden ? EdgeInsets.zero : EdgeInsets.only(top: top + headerHeight, bottom: footerHeightOf(context)),
            child: image == null
                ? GestureDetector(behavior: HitTestBehavior.opaque, onTap: onToggleChrome)
                : ZoomableArtwork(
                    image: feedImageOf(context, image),
                    placeholder: blur,
                    label: titleOf(context.l10n, work),
                    onTap: onToggleChrome,
                    onZoomChanged: onZoomChanged,
                  ),
          ),
          FadeVisibility(visible: visible, child: ArtworkHeader(work: work, index: index, count: count, top: top, on: colors)),
          Positioned(left: 0, right: 0, bottom: 0, child: FadeVisibility(visible: visible, child: ArtworkFooter(work: work, on: colors))),
        ]),
      ),
    );
  }
}
