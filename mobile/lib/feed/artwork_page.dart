import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../core/api/generated/api.dart';
import 'artwork_format.dart';
import 'detail_sheet.dart';
import 'dominant_color.dart';
import 'feed_provider.dart';
import 'zoomable_artwork.dart';

// >------------------------------------------------------------------- Constants
const headerHeight = 64.0;
const footerHeight = 120.0;
const _fade = Duration(milliseconds: 250);
const _grow = Duration(milliseconds: 300);
const _accentOnDark = Color(0xFFB4BAFF);

/// Arrow actions; null hides the arrow (no page in that direction).
typedef FeedNav = ({VoidCallback? prevWork, VoidCallback? nextWork, VoidCallback? prevArtist, VoidCallback? nextArtist});

/// Text colors that stay readable on a given background.
typedef _Ink = ({Color main, Color soft, Color accent});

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
    final dark = isDark(background);
    final _Ink colors = dark
        ? (main: paper, soft: paper.withValues(alpha: 0.75), accent: _accentOnDark)
        : (main: ink, soft: inkSoft, accent: accent);
    final hidden = chromeHidden || zoomed;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: AnimatedContainer(
        duration: _fade,
        color: background,
        child: Stack(children: [
          AnimatedPadding(
            duration: _grow,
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
          _Chrome(hidden: hidden, child: _Header(work: work, index: index, count: count, top: top, ink: colors)),
          Positioned(left: 0, right: 0, bottom: 0, child: _Chrome(hidden: hidden, child: _Footer(work: work, ink: colors))),
          ..._arrows(top, hidden, colors.main),
        ]),
      ),
    );
  }

  List<Widget> _arrows(double top, bool hidden, Color color) {
    Widget arrow(VoidCallback? onTap, IconData icon, String tooltip) => _Chrome(
      hidden: hidden || onTap == null,
      child: IconButton(onPressed: onTap, tooltip: tooltip, icon: Icon(icon, color: color.withValues(alpha: 0.6))),
    );
    return [
      Positioned(left: 0, top: 0, bottom: 0, child: Center(child: arrow(nav.prevWork, Icons.chevron_left, 'Poprzednia praca'))),
      Positioned(right: 0, top: 0, bottom: 0, child: Center(child: arrow(nav.nextWork, Icons.chevron_right, 'Następna praca'))),
      Positioned(left: 0, right: 0, top: top + headerHeight - 8, child: Center(child: arrow(nav.prevArtist, Icons.expand_less, 'Poprzedni artysta'))),
      Positioned(left: 0, right: 0, bottom: footerHeight - 8, child: Center(child: arrow(nav.nextArtist, Icons.expand_more, 'Następny artysta'))),
    ];
  }
}

class _Chrome extends StatelessWidget {
  const _Chrome({required this.hidden, required this.child});

  final bool hidden;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: hidden,
    child: AnimatedOpacity(opacity: hidden ? 0 : 1, duration: _fade, child: child),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.work, required this.index, required this.count, required this.top, required this.ink});

  final ArtworkOut work;
  final int index;
  final int count;
  final double top;
  final _Ink ink;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(20, top + 16, 20, 0),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(work.artist.displayName, style: display(16, weight: 600).copyWith(color: ink.main)),
          Text('@${work.artist.username}', style: mono(11, color: ink.soft)),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Semantics(
          label: '${index + 1} z $count',
          child: Row(children: [
            for (var i = 0; i < count; i++)
              Container(
                width: 5,
                height: 5,
                margin: const EdgeInsets.only(left: 5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ink.main.withValues(alpha: i == index ? 1 : 0.25),
                ),
              ),
          ]),
        ),
      ),
    ]),
  );
}

class _Footer extends StatelessWidget {
  const _Footer({required this.work, required this.ink});

  final ArtworkOut work;
  final _Ink ink;

  @override
  Widget build(BuildContext context) {
    final tags = work.tags.take(2).map((t) => '#$t').join(' ');
    Widget action(IconData icon, String tooltip) =>
        // AR, wallpaper and chat come later; the buttons only show the layout.
        IconButton(onPressed: () {}, tooltip: tooltip, icon: Icon(icon, color: ink.main));
    return SizedBox(
      height: footerHeight,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 8, 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showDetailSheet(context, work),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, spacing: 3, children: [
                  Text('${sizeLine(work)}  $tags'.toUpperCase(),
                      style: mono(11, color: ink.accent).copyWith(letterSpacing: 1), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(titleOf(work), style: display(22, weight: 600).copyWith(color: ink.main), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(priceLine(work), style: mono(12, color: ink.soft)),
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
