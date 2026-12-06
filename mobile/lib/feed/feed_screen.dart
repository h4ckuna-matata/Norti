import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_drawer.dart';
import '../core/api/generated/api.dart';
import '../ui/ui.dart';
import 'artwork_page.dart';
import 'feed_prefetch.dart';
import 'feed_provider.dart';
import 'page_physics.dart';

// >------------------------------------------------------------------- Constants
// AlwaysScrollable so an artist with one work still bounces sideways.
const _bounce = BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
const _locked = NeverScrollableScrollPhysics();
const _turnDuration = Duration(milliseconds: 350);
// Dark gutter between pages, seen only mid-swipe, as in Photos.
const _gap = 16.0;

class FeedScreen extends ConsumerWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(feedProvider);
    // Artwork headers carry the menu button; without artworks it needs its own.
    final hasWorks = feed.value?.isNotEmpty ?? false;
    return Scaffold(
      drawer: const AppDrawer(current: '/'),
      body: Stack(children: [
        AsyncView(
          value: feed,
          isEmpty: (artists) => artists.isEmpty,
          data: (artists) => RefreshIndicator(
            color: context.colors.ink,
            onRefresh: () => ref.refresh(feedProvider.future),
            // A new city starts the feed from its first artist.
            child: FeedView(key: ValueKey(ref.watch(feedCityProvider)?.id), artists: artists),
          ),
          onRetry: () => ref.invalidate(feedProvider),
          errorText: 'Nie udało się pobrać prac. Spróbuj ponownie.',
        ),
        if (!hasWorks) SafeArea(child: MenuButton(color: context.colors.ink)),
      ]),
    );
  }
}

/// Vertical swipe changes the artist, horizontal swipe their works. Zoom locks both.
class FeedView extends ConsumerStatefulWidget {
  const FeedView({super.key, required this.artists});

  final List<ArtistFeed> artists;

  @override
  ConsumerState<FeedView> createState() => _FeedViewState();
}

class _FeedViewState extends ConsumerState<FeedView> {
  final _artists = PageController();
  final _physics = FluidPagePhysics(parent: _bounce);
  final _positions = <String, int>{};
  var _chromeHidden = false;
  var _zoomed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _prefetchAround(0));
  }

  @override
  void dispose() {
    _artists.dispose();
    super.dispose();
  }

  void _prefetchAround(int artist) {
    if (!mounted || artist >= widget.artists.length) return;
    prefetchAround(context, ref, widget.artists, artist, (feed) => _positions[feed.artist.id] ?? 0);
  }

  void _turnArtist(int by) =>
      _artists.animateToPage(_artists.page!.round() + by, duration: _turnDuration, curve: Curves.easeOutCubic);

  bool _onScroll(ScrollNotification n) {
    // Flutter blocks touches to a pager's pages while it settles, so a side swipe right after an
    // artist swipe was lost. Let them through, as iOS does; a drag itself still blocks them.
    if (n is ScrollUpdateNotification && n.depth == 0 && n.dragDetails == null) {
      _artists.position.context.setIgnorePointer(false);
    }
    // Prefetch once a swipe (either axis) has settled, so decoding never competes with the animation.
    if (n is ScrollEndNotification && _artists.hasClients) _prefetchAround(_artists.page!.round());
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.artists.length;
    return ColoredBox(
      color: OnPhoto.dark, // backdrop behind artworks, dark in both themes
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: _Gapped(axis: Axis.vertical, child: _artistPager(count)),
      ),
    );
  }

  Widget _artistPager(int count) => PageView.builder(
      controller: _artists,
      scrollDirection: Axis.vertical,
      pageSnapping: false,
      physics: _zoomed ? _locked : _physics,
      itemCount: count,
      itemBuilder: (context, i) {
        final feed = widget.artists[i];
        return _gapAfter(Axis.vertical, _ArtistWorks(
          key: ValueKey(feed.artist.id),
          feed: feed,
          initialPage: _positions[feed.artist.id] ?? 0,
          onPageChanged: (page) => _positions[feed.artist.id] = page,
          locked: _zoomed,
          pageBuilder: (work, index, workCount, works) => ArtworkPage(
            work: work,
            index: index,
            count: workCount,
            chromeHidden: _chromeHidden,
            zoomed: _zoomed,
            onToggleChrome: () => setState(() => _chromeHidden = !_chromeHidden),
            // Leaving the zoom also leaves the full-screen view.
            onZoomChanged: (zoomed) => setState(() {
              _zoomed = zoomed;
              if (!zoomed) _chromeHidden = false;
            }),
            nav: (
              prevWork: works.prev,
              nextWork: works.next,
              prevArtist: i > 0 ? () => _turnArtist(-1) : null,
              nextArtist: i < count - 1 ? () => _turnArtist(1) : null,
            ),
          ),
        ));
      },
    );
}

/// Arrow actions inside one artist; null when there is no page that way.
typedef WorksNav = ({VoidCallback? prev, VoidCallback? next});

/// One artist's works as a horizontal pager that remembers its position.
class _ArtistWorks extends StatefulWidget {
  const _ArtistWorks({
    super.key,
    required this.feed,
    required this.initialPage,
    required this.onPageChanged,
    required this.locked,
    required this.pageBuilder,
  });

  final ArtistFeed feed;
  final int initialPage;
  final ValueChanged<int> onPageChanged;
  final bool locked;
  final Widget Function(ArtworkOut work, int index, int count, WorksNav works) pageBuilder;

  @override
  State<_ArtistWorks> createState() => _ArtistWorksState();
}

class _ArtistWorksState extends State<_ArtistWorks> {
  late final _controller = PageController(initialPage: widget.initialPage);
  final _physics = FluidPagePhysics(parent: _bounce);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _turnWork(int to) => _controller.animateToPage(to, duration: _turnDuration, curve: Curves.easeOutCubic);

  @override
  Widget build(BuildContext context) {
    final works = widget.feed.works;
    return _Gapped(
      axis: Axis.horizontal,
      child: PageView.builder(
        controller: _controller,
        pageSnapping: false,
        physics: widget.locked ? _locked : _physics,
        onPageChanged: widget.onPageChanged,
        itemCount: works.length,
        itemBuilder: (context, i) => _gapAfter(Axis.horizontal, widget.pageBuilder(works[i], i, works.length, (
          prev: i > 0 ? () => _turnWork(i - 1) : null,
          next: i < works.length - 1 ? () => _turnWork(i + 1) : null,
        ))),
      ),
    );
  }
}

/// In: a pager. Out: the pager made [_gap] longer than its box along [axis], so with [_gapAfter]
/// on each page the pages snap a gap apart while the one on screen still fills the box exactly.
class _Gapped extends StatelessWidget {
  const _Gapped({required this.axis, required this.child});

  final Axis axis;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
    final horizontal = axis == Axis.horizontal;
    final width = box.maxWidth + (horizontal ? _gap : 0);
    final height = box.maxHeight + (horizontal ? 0 : _gap);
    return OverflowBox(
      alignment: Alignment.topLeft,
      minWidth: width,
      maxWidth: width,
      minHeight: height,
      maxHeight: height,
      child: child,
    );
  });
}

Widget _gapAfter(Axis axis, Widget page) =>
    Padding(padding: axis == Axis.horizontal ? const EdgeInsets.only(right: _gap) : const EdgeInsets.only(bottom: _gap), child: page);
