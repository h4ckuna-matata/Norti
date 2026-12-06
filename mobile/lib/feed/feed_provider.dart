import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/api/generated/api.dart';

typedef ArtistFeed = ({ArtistSummary artist, List<ArtworkOut> works});

final feedProvider = FutureProvider<List<ArtistFeed>>((ref) async {
  final works = await ref.watch(apiProvider).artworks.listArtworks(limit: 100);
  return groupByArtist(works);
});

/// Full image of an artwork, or null when it has none yet. The API stores paths under /media.
final artworkImageProvider = Provider.family<ImageProvider?, ArtworkOut>((ref, work) {
  final url = work.imageUrl;
  if (url == null) return null;
  return NetworkImage(mediaUrl(ref.read(dioProvider).options.baseUrl, url));
});

/// Full URL of a file the API serves under /media.
String mediaUrl(String baseUrl, String path) => '$baseUrl/media/$path';

/// Keeps the API order: artists by their first work, works in order.
List<ArtistFeed> groupByArtist(List<ArtworkOut> works) {
  final byId = <String, ArtistFeed>{};
  for (final work in works) {
    byId.putIfAbsent(work.artist.id, () => (artist: work.artist, works: []));
    byId[work.artist.id]!.works.add(work);
  }
  return byId.values.toList();
}
