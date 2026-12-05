import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api/api.dart';
import '../core/api/generated/api.dart';
import '../core/dio.dart';

typedef ArtistFeed = ({ArtistSummary artist, List<ArtworkOut> works});

final feedProvider = FutureProvider<List<ArtistFeed>>((ref) async {
  final works = await ref.watch(apiProvider).artworks.listArtworks(limit: 100);
  return groupByArtist(works);
});

/// Full image of an artwork, or null when it has none yet. API paths are relative to /media.
final artworkImageProvider = Provider.family<ImageProvider?, ArtworkOut>((ref, work) {
  final url = work.imageUrl;
  if (url == null) return null;
  if (url.startsWith('http')) return NetworkImage(url);
  final base = ref.read(dioProvider).options.baseUrl;
  return NetworkImage('$base/media/${url.replaceFirst(RegExp(r'^/?(media/)?'), '')}');
});

/// Keeps the API order: artists by their first work, works in order.
List<ArtistFeed> groupByArtist(List<ArtworkOut> works) {
  final byId = <String, ArtistFeed>{};
  for (final work in works) {
    byId.putIfAbsent(work.artist.id, () => (artist: work.artist, works: []));
    byId[work.artist.id]!.works.add(work);
  }
  return byId.values.toList();
}
