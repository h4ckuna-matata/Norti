import '../core/api/generated/api.dart';
import '../ui/l10n.dart';

/// First line of the description; the API has no title field yet.
String titleOf(AppLocalizations t, ArtworkOut work) {
  final first = work.description.split('\n').first.trim();
  return first.isEmpty ? t.feedUntitled : first;
}

String sizeLine(ArtworkOut work) => '${_cm(work.widthCm)} × ${_cm(work.heightCm)} cm';

String _cm(num value) => value == value.roundToDouble() ? '${value.round()}' : '$value';

String priceLine(AppLocalizations t, ArtworkOut work) {
  final status = switch (work.status) {
    ArtworkStatus.available => t.feedStatusAvailable,
    ArtworkStatus.reserved => t.feedStatusReserved,
    ArtworkStatus.sold => t.feedStatusSold,
    ArtworkStatus.notForSale => t.feedStatusNotForSale,
  };
  return work.price == null ? status : t.feedPriceLine('${work.price}', status);
}

/// Description without its first line, which serves as the title. May be empty.
String descriptionOf(ArtworkOut work) => work.description.split('\n').skip(1).join('\n').trim();

String tagsLine(Iterable<String> tags) => tags.map((t) => '#$t').join(' ');

/// Chat route with the artist, this work pinned to the first message.
String chatAboutWork(ArtworkOut work) => '/chats/${work.artist.id}?artwork=${work.id}';
