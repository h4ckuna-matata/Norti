import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api.dart';
import '../core/api/generated/api.dart';

/// People whose handle or name contains the query; an empty query sends no request.
final userSearchProvider = FutureProvider.autoDispose.family<List<ArtistSummary>, String>((ref, query) async {
  if (query.isEmpty) return const [];
  return ref.watch(apiProvider).profiles.searchProfiles(q: query);
});
