import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_drawer.dart';
import '../core/api/generated/api.dart';
import '../ui/ui.dart';
import 'artwork_page.dart';
import 'feed_prefetch.dart';
import 'feed_provider.dart';
import 'feed_tip.dart';
import 'page_physics.dart';

// >------------------------------------------------------------------- Constants
// AlwaysScrollable so an artist with one work still bounces sideways.
const _bounce = BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
const _locked = NeverScrollableScrollPhysics();
// Dark gutter between pages, seen only mid-swipe, as in Photos.
const _gap = 16.0;
// Tutorial nudge on every app start (hackathon demo), showing both swipe axes.
const _peekDelay = Duration(milliseconds: 700);
const _peekLeg = Duration(milliseconds: 450);
const _peekShare = 0.18; // of a page
const _tipTime = Duration(seconds: 4);
var _peekShown = false; // once per app run, not per FeedView (a city change rebuilds it)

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
          errorText: context.l10n.feedLoadFailed,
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
  // The first artist's works, reachable for the tutorial nudge; keyed by id so a refresh can't move it.
  final _firstWorks = GlobalKey<_ArtistWorksState>();
  late final _firstId = widget.artists.first.artist.id;
  var _tipVisible = false;

  @override
  void initState() {
    super.initState();
    if (!_peekShown) {
      _peekShown = true;
      _tutorial();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _prefetchAround(0));
  }

  @override
  void dispose() {
    _artists.dispose();
    super.dispose();
  }

  /// Nudges down and back, then the first artist's works right and back, then shows the tip.
  Future<void> _tutorial() async {
    await Future.delayed(_peekDelay);
    if (!mounted) return;
    final works = _firstWorks.currentState;
    if (await _peek(_artists) && works != null && works.mounted) await _peek(works._controller);
    _showTip();
  }

  void _showTip() {
    if (!mounted) return;
    setState(() => _tipVisible = true);
    Future.delayed(_tipTime, () {
      if (mounted) setState(() => _tipVisible = false);
    });
  }

  void _prefetchAround(int artist) {
    if (!mounted || artist >= widget.artists.length) return;
    prefetchAround(context, ref, widget.artists, artist, (feed) => _positions[feed.artist.id] ?? 0);
  }

  bool _onScroll(ScrollNotification n) {
    // The user is swiping: the tip has done its job.
    if (_tipVisible && n is ScrollStartNotification && n.dragDetails != null) setState(() => _tipVisible = false);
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
        child: Stack(fit: StackFit.expand, children: [
          _Gapped(axis: Axis.vertical, child: _artistPager(count)),
          FeedTip(visible: _tipVisible && !_chromeHidden && !_zoomed),
        ]),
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
          key: feed.artist.id == _firstId ? _firstWorks : ValueKey(feed.artist.id),
          feed: feed,
          initialPage: _positions[feed.artist.id] ?? 0,
          onPageChanged: (page) => _positions[feed.artist.id] = page,
          locked: _zoomed,
          pageBuilder: (work, index, workCount) => ArtworkPage(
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
          ),
        ));
      },
    );
}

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
  final Widget Function(ArtworkOut work, int index, int count) pageBuilder;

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
        itemBuilder: (context, i) => _gapAfter(Axis.horizontal, widget.pageBuilder(works[i], i, works.length)),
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

/// In: a pager. Out: it slides [_peekShare] of a page forward and back. Completes false if a touch
/// cut it short (the touch then wins), true when done or when there is no next page.
Future<bool> _peek(PageController c) async {
  if (!c.hasClients) return false;
  final p = c.position;
  if (p.maxScrollExtent - p.pixels < 1) return true;
  final start = p.pixels;
  final out = start + p.viewportDimension * _peekShare;
  await c.animateTo(out, duration: _peekLeg, curve: Curves.easeOut);
  // A drag stops the animation mid-way; going on would yank the page from under the finger.
  if (!c.hasClients || (c.position.pixels - out).abs() > 1) return false;
  await c.animateTo(start, duration: _peekLeg, curve: Curves.easeInOut);
  return c.hasClients && (c.position.pixels - start).abs() <= 1;
}
