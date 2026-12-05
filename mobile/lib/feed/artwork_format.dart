import 'package:material_ui/material_ui.dart';

import '../core/api/generated/api.dart';

/// First line of the description; the API has no title field yet.
String titleOf(ArtworkOut work) {
  final first = work.description.split('\n').first.trim();
  return first.isEmpty ? 'Bez tytułu' : first;
}

String sizeLine(ArtworkOut work) => '${_cm(work.widthCm)} × ${_cm(work.heightCm)} cm';

String _cm(num value) => value == value.roundToDouble() ? '${value.round()}' : '$value';

String priceLine(ArtworkOut work) {
  final status = switch (work.status) {
    ArtworkStatus.available => 'dostępna',
    ArtworkStatus.reserved => 'zarezerwowana',
    ArtworkStatus.sold => 'sprzedana',
    ArtworkStatus.notForSale => 'nie na sprzedaż',
  };
  return work.price == null ? status : '${work.price} zł · $status';
}

/// Sample data uses bundled assets; API paths are relative to /media.
ImageProvider imageOf(ArtworkOut work, String Function() baseUrl) {
  final url = work.imageUrl;
  if (url.startsWith('assets/')) return AssetImage(url);
  if (url.startsWith('http')) return NetworkImage(url);
  return NetworkImage('${baseUrl()}/media/${url.replaceFirst(RegExp(r'^/?(media/)?'), '')}');
}
