import 'package:artapp/core/api/generated/api.dart';

// Images in test/fixtures/ are small copies of Met Open Access paintings.

const _alex = ArtistSummary(id: 'a1', username: 'alex', displayName: 'Alex Morgan', avatarUrl: null);
const _taylor = ArtistSummary(id: 'a2', username: 'taylor', displayName: 'Taylor Kim', avatarUrl: null);
const _jordan = ArtistSummary(id: 'a3', username: 'jordan', displayName: 'Jordan Lee', avatarUrl: null);

ArtworkOut _work(String id, ArtistSummary artist, String file, String description, num widthCm, num heightCm,
        int? price, ArtworkStatus status, List<String> tags) =>
    ArtworkOut(
      id: id,
      artist: artist,
      cityId: 1,
      imageUrl: 'test/fixtures/$file.jpg',
      thumbnailUrl: null,
      imageWidthPx: 400,
      imageHeightPx: 400,
      blurhash: null,
      description: description,
      widthCm: widthCm,
      heightCm: heightCm,
      price: price,
      status: status,
      pinOrder: null,
      createdAt: DateTime.utc(2026, 12, 1),
      tags: tags,
    );

/// Alex has 3 works, Taylor 2 (the first on a dark background), Jordan 1.
final fixtureArtworks = [
  _work('w1', _alex, 'estuary', 'Xiantang Estuary\nAlbum leaf; ink and color silk #landscape',
      21, 30, 180, ArtworkStatus.available, ['landscape']),
  _work('w2', _alex, 'banquet', 'Returning from a Banquet\nHanging scroll #study',
      15, 21, 70, ArtworkStatus.available, ['study']),
  _work('w3', _alex, 'aigues_mortes', 'Porte de la Reine\nOil on canvas, 1867 #landscape',
      30, 20, 150, ArtworkStatus.reserved, ['landscape']),
  _work('w4', _taylor, 'visit', 'The Visit\nOil on wood, ca. 1657 #portrait',
      30, 30, 420, ArtworkStatus.available, ['portrait']),
  _work('w5', _taylor, 'weeders', 'The Weeders\nOil on canvas, 1868 #light',
      50, 35, 600, ArtworkStatus.sold, ['light']),
  _work('w6', _jordan, 'twilight', 'Twilight\nOil on canvas #color',
      40, 25, 260, ArtworkStatus.available, ['color']),
];
