import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import 'artwork_page.dart';
import 'feed_provider.dart';

// >------------------------------------------------------------------- Constants
// AlwaysScrollable so an artist with one work still bounces sideways.
const _pagePhysics = PageScrollPhysics(parent: BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()));
const _locked = NeverScrollableScrollPhysics();
const _turn = Duration(milliseconds: 300);

class FeedScreen extends ConsumerWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(feedProvider);
    return Scaffold(
      body: feed.when(
        data: (artists) => artists.isEmpty
            ? Center(child: Text('Jeszcze nic tu nie ma.', style: mono(13)))
            : FeedView(artists: artists),
        loading: () => const Center(child: CircularProgressIndicator(color: ink)),
        error: (e, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(feedProvider),
            child: Text('Nie udało się pobrać prac. Spróbuj ponownie.', style: mono(13)),
          ),
        ),
      ),
    );
  }
}

/// Vertical swipe changes the artist, horizontal swipe their works. Zoom locks both.
class FeedView extends StatefulWidget {
  const FeedView({super.key, required this.artists});

  final List<ArtistFeed> artists;

  @override
  State<FeedView> createState() => _FeedViewState();
}

class _FeedViewState extends State<FeedView> {
  final _artists = PageController();
  final _positions = <String, int>{};
  var _chromeHidden = false;
  var _zoomed = false;

  @override
  void dispose() {
    _artists.dispose();
    super.dispose();
  }

  void _turnArtist(int by) => _artists.animateToPage(_artists.page!.round() + by, duration: _turn, curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) {
    final count = widget.artists.length;
    return PageView.builder(
      controller: _artists,
      scrollDirection: Axis.vertical,
      physics: _zoomed ? _locked : _pagePhysics,
      itemCount: count,
      itemBuilder: (context, i) {
        final feed = widget.artists[i];
        return _ArtistWorks(
          key: ValueKey(feed.artist.id),
          feed: feed,
          initialPage: _positions[feed.artist.id] ?? 0,
          onPageChanged: (page) => _positions[feed.artist.id] = page,
          chromeHidden: _chromeHidden,
          zoomed: _zoomed,
          onToggleChrome: () => setState(() => _chromeHidden = !_chromeHidden),
          onZoomChanged: (zoomed) => setState(() => _zoomed = zoomed),
          prevArtist: i > 0 ? () => _turnArtist(-1) : null,
          nextArtist: i < count - 1 ? () => _turnArtist(1) : null,
        );
      },
    );
  }
}

class _ArtistWorks extends StatefulWidget {
  const _ArtistWorks({
    super.key,
    required this.feed,
    required this.initialPage,
    required this.onPageChanged,
    required this.chromeHidden,
    required this.zoomed,
    required this.onToggleChrome,
    required this.onZoomChanged,
    required this.prevArtist,
    required this.nextArtist,
  });

  final ArtistFeed feed;
  final int initialPage;
  final ValueChanged<int> onPageChanged;
  final bool chromeHidden;
  final bool zoomed;
  final VoidCallback onToggleChrome;
  final ValueChanged<bool> onZoomChanged;
  final VoidCallback? prevArtist;
  final VoidCallback? nextArtist;

  @override
  State<_ArtistWorks> createState() => _ArtistWorksState();
}

class _ArtistWorksState extends State<_ArtistWorks> {
  late final _controller = PageController(initialPage: widget.initialPage);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _turnWork(int to) => _controller.animateToPage(to, duration: _turn, curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) {
    final works = widget.feed.works;
    return PageView.builder(
      controller: _controller,
      physics: widget.zoomed ? _locked : _pagePhysics,
      onPageChanged: widget.onPageChanged,
      itemCount: works.length,
      itemBuilder: (context, i) => ArtworkPage(
        work: works[i],
        index: i,
        count: works.length,
        chromeHidden: widget.chromeHidden,
        zoomed: widget.zoomed,
        onToggleChrome: widget.onToggleChrome,
        onZoomChanged: widget.onZoomChanged,
        nav: (
          prevWork: i > 0 ? () => _turnWork(i - 1) : null,
          nextWork: i < works.length - 1 ? () => _turnWork(i + 1) : null,
          prevArtist: widget.prevArtist,
          nextArtist: widget.nextArtist,
        ),
      ),
    );
  }
}
