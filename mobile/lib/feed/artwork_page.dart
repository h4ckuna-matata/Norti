import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api/generated/api.dart';
import '../ui/ui.dart';
import 'artwork_format.dart';
import 'detail_sheet.dart';
import 'dominant_color.dart';
import 'feed_provider.dart';
import 'zoomable_artwork.dart';

// >------------------------------------------------------------------- Constants
const headerHeight = 64.0;
const footerHeight = 120.0;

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
    final background = image == null ? paper : ref.watch(dominantColorProvider(image)).value ?? paper;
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
            padding: chromeHidden ? EdgeInsets.zero : EdgeInsets.only(top: top + headerHeight, bottom: footerHeight),
            child: image == null
                ? GestureDetector(behavior: HitTestBehavior.opaque, onTap: onToggleChrome)
                : ZoomableArtwork(
                    image: image,
                    label: titleOf(work),
                    onTap: onToggleChrome,
                    onZoomChanged: onZoomChanged,
                  ),
          ),
          FadeVisibility(visible: visible, child: _Header(work: work, index: index, count: count, top: top, on: colors)),
          Positioned(left: 0, right: 0, bottom: 0, child: FadeVisibility(visible: visible, child: _Footer(work: work, on: colors))),
          ..._arrows(top, visible, colors.main),
        ]),
      ),
    );
  }

  List<Widget> _arrows(double top, bool visible, Color color) {
    Widget arrow(VoidCallback? onTap, IconData icon, String tooltip) => FadeVisibility(
      visible: visible && onTap != null,
      child: AppIconButton(icon: icon, tooltip: tooltip, onPressed: onTap, color: color.withValues(alpha: 0.6)),
    );
    return [
      Positioned(left: 0, top: 0, bottom: 0, child: Center(child: arrow(nav.prevWork, Icons.chevron_left, 'Poprzednia praca'))),
      Positioned(right: 0, top: 0, bottom: 0, child: Center(child: arrow(nav.nextWork, Icons.chevron_right, 'Następna praca'))),
      Positioned(left: 0, right: 0, top: top + headerHeight - 8, child: Center(child: arrow(nav.prevArtist, Icons.expand_less, 'Poprzedni artysta'))),
      Positioned(left: 0, right: 0, bottom: footerHeight - 8, child: Center(child: arrow(nav.nextArtist, Icons.expand_more, 'Następny artysta'))),
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.work, required this.index, required this.count, required this.top, required this.on});

  final ArtworkOut work;
  final int index;
  final int count;
  final double top;
  final OnColor on;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(Space.xl, top + Space.l, Space.xl, 0),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(work.artist.displayName, style: display(16, weight: 600).copyWith(color: on.main)),
          Text('@${work.artist.username}', style: mono(11, color: on.soft)),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.only(top: Space.s),
        child: PageDots(count: count, index: index, color: on.main),
      ),
    ]),
  );
}

class _Footer extends StatelessWidget {
  const _Footer({required this.work, required this.on});

  final ArtworkOut work;
  final OnColor on;

  @override
  Widget build(BuildContext context) {
    final tags = work.tags.take(2).map((t) => '#$t').join(' ');
    Widget action(IconData icon, String tooltip) =>
        // AR, wallpaper and chat come later; the buttons only show the layout.
        AppIconButton(icon: icon, tooltip: tooltip, onPressed: () {}, color: on.main);
    return SizedBox(
      height: footerHeight,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.xl, 10, Space.s, 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showDetailSheet(context, work),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, spacing: 3, children: [
                  Text('${sizeLine(work)}  $tags'.toUpperCase(),
                      style: mono(11, color: on.accent).copyWith(letterSpacing: 1), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(titleOf(work), style: display(22, weight: 600).copyWith(color: on.main), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(priceLine(work), style: mono(12, color: on.soft)),
                ]),
              ),
            ),
          ),
          action(Icons.view_in_ar_outlined, 'Zobacz na ścianie'),
          action(Icons.wallpaper_outlined, 'Ustaw jako tapetę'),
          action(Icons.chat_bubble_outline, 'Napisz do autora'),
        ]),
      ),
    );
  }
}
