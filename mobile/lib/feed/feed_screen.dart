import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api/generated/api.dart';
import '../core/api.dart';
import '../ui/ui.dart';
import 'artwork_page.dart';
import 'feed_provider.dart';

// >------------------------------------------------------------------- Constants
// AlwaysScrollable so an artist with one work still bounces sideways.
const _pagePhysics = PageScrollPhysics(parent: BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()));
const _locked = NeverScrollableScrollPhysics();

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  var _isSigningOut = false;

  Future<void> _signOut() async {
    setState(() => _isSigningOut = true);
    final auth = ref.read(apiProvider).auth;
    var serverSignOutFailed = false;

    try {
      await auth.signOut();
    } on DioException {
      serverSignOutFailed = true;
    }

    try {
      await ref.read(tokenProvider.notifier).set(null);
    } on PlatformException {
      if (!mounted) return;
      setState(() => _isSigningOut = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not clear the saved sign-in.')),
      );
      return;
    }

    if (!mounted) return;
    if (serverSignOutFailed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Signed out on this device, but server sign-out could not be confirmed.',
          ),
        ),
      );
    }
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(feedProvider);
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: AsyncView(
              value: feed,
              isEmpty: (artists) => artists.isEmpty,
              data: (artists) => FeedView(artists: artists),
              onRetry: () => ref.invalidate(feedProvider),
              errorText: 'Nie udało się pobrać prac. Spróbuj ponownie.',
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            child: SafeArea(
              child: Column(
                children: [
                  Material(
                    color: paper,
                    shape: const CircleBorder(),
                    child: AppIconButton(
                      icon: _isSigningOut ? Icons.hourglass_top : Icons.logout,
                      tooltip: _isSigningOut ? 'Signing out' : 'Sign out',
                      onPressed: _isSigningOut ? null : _signOut,
                    ),
                  ),
                  Material(
                    color: paper,
                    shape: const CircleBorder(),
                    child: AppIconButton(
                      icon: Icons.settings_outlined,
                      tooltip: 'Settings',
                      onPressed: () => context.push('/settings'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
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

  void _turnArtist(int by) => _artists.animateToPage(_artists.page!.round() + by, duration: Motion.grow, curve: Curves.easeOut);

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
          locked: _zoomed,
          pageBuilder: (work, index, workCount, works) => ArtworkPage(
            work: work,
            index: index,
            count: workCount,
            chromeHidden: _chromeHidden,
            zoomed: _zoomed,
            onToggleChrome: () => setState(() => _chromeHidden = !_chromeHidden),
            onZoomChanged: (zoomed) => setState(() => _zoomed = zoomed),
            nav: (
              prevWork: works.prev,
              nextWork: works.next,
              prevArtist: i > 0 ? () => _turnArtist(-1) : null,
              nextArtist: i < count - 1 ? () => _turnArtist(1) : null,
            ),
          ),
        );
      },
    );
  }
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

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _turnWork(int to) => _controller.animateToPage(to, duration: Motion.grow, curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) {
    final works = widget.feed.works;
    return PageView.builder(
      controller: _controller,
      physics: widget.locked ? _locked : _pagePhysics,
      onPageChanged: widget.onPageChanged,
      itemCount: works.length,
      itemBuilder: (context, i) => widget.pageBuilder(works[i], i, works.length, (
        prev: i > 0 ? () => _turnWork(i - 1) : null,
        next: i < works.length - 1 ? () => _turnWork(i + 1) : null,
      )),
    );
  }
}
