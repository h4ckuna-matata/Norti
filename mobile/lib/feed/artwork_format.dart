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

/// Description without its first line, which serves as the title. May be empty.
String descriptionOf(ArtworkOut work) => work.description.split('\n').skip(1).join('\n').trim();

String tagsLine(Iterable<String> tags) => tags.map((t) => '#$t').join(' ');

/// Chat route with the artist, this work pinned to the first message.
String chatAboutWork(ArtworkOut work) => '/chats/${work.artist.id}?artwork=${work.id}';
