import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api/generated/api.dart';
import 'dominant_color.dart';
import 'feed_provider.dart';

// >------------------------------------------------------------------- Constants
// A decoded full image is up to ~28 MB, so only the next swipe either way is decoded; the wider
// window is only downloaded to disk (~1 MB each), which costs no memory.
const _diskWorksAhead = 5;
const _diskArtistsAhead = 5;
const _diskWorksPerArtist = 2;

/// In: the feed, the artist on screen and where each artist's pager stands. Out: nothing; starts loads,
/// nearest first: neighbors are decoded with their background color, works further ahead only downloaded.
void prefetchAround(
  BuildContext context,
  WidgetRef ref,
  List<ArtistFeed> artists,
  int artist,
  int Function(ArtistFeed) at,
) {
  final feed = artists[artist];
  final pos = at(feed);
  final near = [
    ?feed.works.elementAtOrNull(pos + 1),
    if (pos > 0) feed.works[pos - 1],
    if (artist + 1 < artists.length) _shown(artists[artist + 1], at),
    if (artist > 0) _shown(artists[artist - 1], at),
  ];
  for (final work in near) {
    final image = ref.read(artworkImageProvider(work));
    if (image == null) continue;
    precacheImage(feedImageOf(context, image), context);
    ref.read(dominantColorProvider(image));
  }
  final ahead = [
    ...feed.works.skip(pos + 2).take(_diskWorksAhead - 1),
    for (final next in artists.skip(artist + 1).take(_diskArtistsAhead))
      ...next.works.skip(at(next)).take(_diskWorksPerArtist),
  ];
  for (final work in ahead) {
    final image = near.contains(work) ? null : ref.read(artworkImageProvider(work));
    // Best effort: a failed download (e.g. offline) just means no head start.
    if (image is CachedNetworkImageProvider) DefaultCacheManager().getSingleFile(image.url).ignore();
  }
}

ArtworkOut _shown(ArtistFeed feed, int Function(ArtistFeed) at) => feed.works[at(feed)];
