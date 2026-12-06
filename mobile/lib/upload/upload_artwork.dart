import 'dart:io';

import 'package:dio/dio.dart';

import '../core/api/generated/api.dart';

/// Creates the artwork, then sends its image. If the image fails, the empty artwork is deleted
/// so a retry starts clean, and the error is rethrown.
Future<ArtworkOut> uploadArtwork(Api api, ArtworkCreate body, File image) async {
  final artwork = await api.artworks.createArtwork(body: body);
  try {
    final file = await MultipartFile.fromFile(image.path, filename: 'scan.jpg');
    return await api.artworks.uploadArtworkImage(artworkId: artwork.id, file: file);
  } catch (_) {
    await api.artworks.deleteArtwork(artworkId: artwork.id).catchError((_) {});
    rethrow;
  }
}
