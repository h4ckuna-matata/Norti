import '../core/api/generated/api.dart';

// Images and blurhashes come from tool/make_sample_images.py.

const _ola = ArtistSummary(id: 'a1', username: 'ola.wrona', displayName: 'Ola Wrona', avatarUrl: null);
const _kuba = ArtistSummary(id: 'a2', username: 'kubalis', displayName: 'Kuba Lis', avatarUrl: null);
const _tymek = ArtistSummary(id: 'a3', username: 'tymek_kruk', displayName: 'Tymek Kruk', avatarUrl: null);
const _nina = ArtistSummary(id: 'a4', username: 'nina.sowa', displayName: 'Nina Sowa', avatarUrl: null);

ArtworkOut _work(String id, ArtistSummary artist, String file, int w, int h, String hash,
        String description, num widthCm, num heightCm, int? price, ArtworkStatus status, List<String> tags) =>
    ArtworkOut(
      id: id,
      artist: artist,
      cityId: 1,
      imageUrl: 'assets/sample/$file.png',
      thumbnailUrl: null,
      imageWidthPx: w,
      imageHeightPx: h,
      blurhash: hash,
      description: description,
      widthCm: widthCm,
      heightCm: heightCm,
      price: price,
      status: status,
      createdAt: DateTime.utc(2026, 12, 1),
      tags: tags,
    );

final sampleArtworks = [
  _work('w1', _ola, 'okno', 840, 1200, '00RypU', 'Okno na Kazimierzu\nSzkic z tramwaju, tusz na papierze. #szkic #tusz',
      21, 30, 180, ArtworkStatus.available, ['szkic', 'tusz']),
  _work('w2', _ola, 'dlonie', 857, 1200, '00P?jj', 'Dłonie\nĆwiczenie na zajęciach z rysunku. #szkic #ołówek',
      15, 21, 70, ArtworkStatus.available, ['ołówek', 'szkic']),
  _work('w3', _ola, 'tramwaj', 1200, 800, '00IOFM', 'Tramwaj 8\nStudium koloru. #studium #akwarela',
      30, 20, 150, ArtworkStatus.reserved, ['akwarela', 'studium']),
  _work('w4', _kuba, 'pomarancz', 1200, 1200, '00Cr[[', 'Pomarańcz #4\nCzwarta próba tego samego koła. #studium #gwasz',
      30, 30, 420, ArtworkStatus.available, ['gwasz', 'studium']),
  _work('w5', _kuba, 'wieza', 514, 1200, '006%]L', 'Wieża ciśnień\n#olej #łódź',
      30, 70, 650, ArtworkStatus.available, ['łódź', 'olej']),
  _work('w6', _kuba, 'noc', 1200, 840, '003u~L', 'Noc na Bałutach\n#olej',
      50, 35, 600, ArtworkStatus.sold, ['olej']),
  _work('w7', _kuba, 'woda', 900, 1200, '00B4k2', 'Studium wody\nJeszcze nie skończone. #wtoku #akwarela',
      24, 32, null, ArtworkStatus.notForSale, ['akwarela', 'wtoku']),
  _work('w8', _tymek, 'horyzont', 1200, 750, '006Hr?', 'Horyzont\nLinoryt, nakład 12. #linoryt',
      40, 25, 260, ArtworkStatus.available, ['linoryt']),
  _work('w9', _nina, 'martwa', 1200, 900, '00Kn*T', 'Martwa natura z dzbanem\nZadanie z pracowni, I rok. #asp #olej',
      40, 30, null, ArtworkStatus.notForSale, ['asp', 'olej']),
  _work('w10', _nina, 'chleb', 900, 1200, '00D[,%', 'Chleb\n#studium #olej',
      30, 40, 120, ArtworkStatus.available, ['olej', 'studium']),
];
