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

/// Arrow actions; null hides the arrow (no page in that direction).
typedef FeedNav = ({VoidCallback? prevWork, VoidCallback? nextWork, VoidCallback? prevArtist, VoidCallback? nextArtist});

/// One artwork filling the screen, with a thin header, footer and arrows on top.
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
    required this.nav,
  });

  final ArtworkOut work;
  final int index;
  final int count;
  final bool chromeHidden;
  final bool zoomed;
  final VoidCallback onToggleChrome;
  final ValueChanged<bool> onZoomChanged;
  final FeedNav nav;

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
      value: colors.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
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
                    label: titleOf(work),
                    onTap: onToggleChrome,
                    onZoomChanged: onZoomChanged,
                  ),
          ),
          FadeVisibility(visible: visible, child: ArtworkHeader(work: work, index: index, count: count, top: top, on: colors)),
          Positioned(left: 0, right: 0, bottom: 0, child: FadeVisibility(visible: visible, child: ArtworkFooter(work: work, on: colors))),
          ..._arrows(top, footerHeightOf(context), visible, colors.main),
        ]),
      ),
    );
  }

  List<Widget> _arrows(double top, double footer, bool visible, Color color) {
    Widget arrow(VoidCallback? onTap, IconData icon, String tooltip) => FadeVisibility(
      visible: visible && onTap != null,
      child: AppIconButton(icon: icon, tooltip: tooltip, onPressed: onTap, color: color.withValues(alpha: 0.6)),
    );
    return [
      Positioned(left: 0, top: 0, bottom: 0, child: Center(child: arrow(nav.prevWork, Icons.chevron_left, 'Poprzednia praca'))),
      Positioned(right: 0, top: 0, bottom: 0, child: Center(child: arrow(nav.nextWork, Icons.chevron_right, 'Następna praca'))),
      Positioned(left: 0, right: 0, top: top + headerHeight - 8, child: Center(child: arrow(nav.prevArtist, Icons.expand_less, 'Poprzedni artysta'))),
      Positioned(left: 0, right: 0, bottom: footer - 8, child: Center(child: arrow(nav.nextArtist, Icons.expand_more, 'Następny artysta'))),
    ];
  }
}
