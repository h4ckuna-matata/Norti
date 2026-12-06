import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/api/generated/api.dart';
import '../feed/feed_provider.dart';

// >------------------------------------------------------------------- Constants
const _worksLimit = 100;

final profileProvider = FutureProvider.family<ProfileOut, String>(
  (ref, id) => ref.watch(apiProvider).profiles.getProfile(profileId: id),
);

/// All works of one artist, newest first.
final profileWorksProvider = FutureProvider.family<List<ArtworkOut>, String>(
  (ref, id) => ref.watch(apiProvider).artworks.listArtworks(artistId: id, limit: _worksLimit),
);

typedef ProfilePage = ({ProfileOut profile, List<ArtworkOut> works});

/// A profile with its works, loaded together.
final profilePageProvider = FutureProvider.family<ProfilePage, String>((ref, id) async {
  final (profile, works) = await (
    ref.watch(profileProvider(id).future),
    ref.watch(profileWorksProvider(id).future),
  ).wait;
  return (profile: profile, works: works);
});

/// Image of a path the API stores under /media; null path gives null.
final mediaImageProvider = Provider.family<ImageProvider?, String?>((ref, path) {
  if (path == null) return null;
  return CachedNetworkImageProvider(artworkImageUrl(ref.read(dioProvider).options.baseUrl, path));
});

List<ArtworkOut> pinnedOf(List<ArtworkOut> works) =>
    works.where((w) => w.pinOrder != null).toList()..sort((a, b) => a.pinOrder!.compareTo(b.pinOrder!));

List<ArtworkOut> forSaleOf(List<ArtworkOut> works) => works
    .where((w) => w.price != null && (w.status == ArtworkStatus.available || w.status == ArtworkStatus.reserved))
    .toList();

/// Shown text of an optional field: null when missing or blank.
String? filled(String? text) => text == null || text.trim().isEmpty ? null : text.trim();
