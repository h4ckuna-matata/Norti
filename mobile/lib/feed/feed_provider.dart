import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/api/generated/api.dart';

// >------------------------------------------------------------------- Constants
const _feedArtists = 100;
const _blurSize = 32;
// Sharp up to 2× zoom; full resolution would stall swipes on the GPU upload.
const _decodeScale = 2.0;

typedef ArtistFeed = ({ArtistSummary artist, List<ArtworkOut> works});

/// City the feed is centered on; null means the signed-in profile's home city.
class FeedCityNotifier extends Notifier<CityOut?> {
  @override
  CityOut? build() => null;

  void set(CityOut? city) => state = city;
}

final feedCityProvider = NotifierProvider<FeedCityNotifier, CityOut?>(FeedCityNotifier.new);

/// Local artists first, followed artists mixed in; the order comes from the API.
final feedProvider = FutureProvider<List<ArtistFeed>>((ref) async {
  final city = ref.watch(feedCityProvider);
  final works = await ref.watch(apiProvider).feed.getFeed(city: city?.slug, limit: _feedArtists);
  return groupByArtist(works);
});

/// Full image of an artwork, or null when it has none yet. The API stores paths under /media.
final artworkImageProvider = Provider.family<ImageProvider?, ArtworkOut>((ref, work) {
  final url = work.imageUrl;
  if (url == null) return null;
  final base = ref.read(dioProvider).options.baseUrl;
  return CachedNetworkImageProvider(artworkImageUrl(base, url));
});

/// In: a full image and the screen. Out: the same image decoded to fit [_decodeScale]× the screen's pixels.
/// Display and precache must both go through here so they share one cache entry.
ImageProvider feedImageOf(BuildContext context, ImageProvider image) {
  final px = MediaQuery.sizeOf(context) * MediaQuery.devicePixelRatioOf(context) * _decodeScale;
  return ResizeImage(
    image,
    width: px.width.round(),
    height: px.height.round(),
    policy: ResizeImagePolicy.fit,
  );
}

/// In: an artwork. Out: its BlurHash decoded at the artwork's proportions, or null without hash or size.
ImageProvider? artworkBlurOf(ArtworkOut work) {
  final (hash, w, h) = (work.blurhash, work.imageWidthPx, work.imageHeightPx);
  if (hash == null || w == null || h == null || w <= 0 || h <= 0) return null;
  final long = w > h ? w : h;
  return BlurHashImage(
    hash,
    decodingWidth: (_blurSize * w / long).ceil(),
    decodingHeight: (_blurSize * h / long).ceil(),
  );
}

String artworkImageUrl(String baseUrl, String imagePath) {
  final path = imagePath.startsWith('/media/')
      ? imagePath
      : imagePath.startsWith('media/')
      ? '/$imagePath'
      : '/media/${imagePath.replaceFirst(RegExp(r'^/'), '')}';
  return Uri.parse(baseUrl).resolve(path).toString();
}

/// Keeps the API order: artists by their first work, works in order.
List<ArtistFeed> groupByArtist(List<ArtworkOut> works) {
  final byId = <String, ArtistFeed>{};
  for (final work in works) {
    byId.putIfAbsent(work.artist.id, () => (artist: work.artist, works: []));
    byId[work.artist.id]!.works.add(work);
  }
  return byId.values.toList();
}

/// One artwork by id, e.g. one pinned in a chat.
final artworkProvider = FutureProvider.family<ArtworkOut, String>(
  (ref, id) => ref.watch(apiProvider).artworks.getArtwork(artworkId: id),
);
