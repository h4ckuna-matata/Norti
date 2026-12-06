import 'package:intl/intl.dart';

import '../core/api/generated/api.dart';
import '../l10n/app_localizations.dart';
import 'chat_provider.dart';

// >------------------------------------------------------------------- Constants
const _groupGap = Duration(minutes: 5);

/// One bubble as the chat screen shows it; [pending] is set until the server confirms it.
typedef ChatLine = ({
  bool mine,
  String body,
  MessageKind kind,
  ArtworkSummary? artwork,
  DateTime at,
  Outgoing? pending,
});

/// Pending lines first, then sent ones: newest first, like the reversed list on screen.
List<ChatLine> chatLines(Chat chat, String meId, DateTime now) => [
  for (final o in chat.outgoing.reversed)
    (mine: true, body: o.body, kind: MessageKind.text, artwork: o.artwork, at: now, pending: o),
  for (final m in chat.sent)
    (mine: m.senderId == meId, body: m.body, kind: m.kind, artwork: m.artwork, at: m.createdAt, pending: null),
];

/// Same sender within a few minutes: drawn as one group, the time only under the last.
bool sameGroup(ChatLine a, ChatLine b) => a.mine == b.mine && a.at.difference(b.at).abs() < _groupGap;

bool sameDay(DateTime a, DateTime b) {
  final x = a.toLocal(), y = b.toLocal();
  return x.year == y.year && x.month == y.month && x.day == y.day;
}

String _two(int n) => n.toString().padLeft(2, '0');

/// "14:05", local time.
String clock(DateTime at) {
  final t = at.toLocal();
  return '${_two(t.hour)}:${_two(t.minute)}';
}

/// Day separator: "Dziś", "Wczoraj", "3 grudnia", or "3 grudnia 2025" in another year (in [l]'s language).
String dayLabel(DateTime at, DateTime now, AppLocalizations l) {
  final t = at.toLocal(), n = now.toLocal();
  if (sameDay(t, n)) return l.chatToday;
  if (sameDay(t, DateTime(n.year, n.month, n.day - 1))) return l.chatYesterday;
  return (t.year == n.year ? DateFormat.MMMMd(l.localeName) : DateFormat.yMMMMd(l.localeName)).format(t);
}

/// Inbox time: clock today, "wczoraj", "3.12" this year, "3.12.2025" before (in [l]'s language).
String shortTime(DateTime at, DateTime now, AppLocalizations l) {
  final t = at.toLocal(), n = now.toLocal();
  if (sameDay(t, n)) return clock(t);
  if (sameDay(t, DateTime(n.year, n.month, n.day - 1))) return l.chatYesterdayShort;
  return (t.year == n.year ? DateFormat.Md(l.localeName) : DateFormat.yMd(l.localeName)).format(t);
}

/// In: a message's kind, stored body and artwork. Out: the text to show; a purchase offer or a like
/// is rebuilt in the reader's language, since the stored body is in the sender's.
String messageText(MessageKind kind, String body, ArtworkSummary? artwork, AppLocalizations l) {
  if (kind == MessageKind.like) return l.chatLikeMessage;
  if (kind != MessageKind.buyRequest) return body;
  final price = artwork?.price;
  return price == null ? l.feedOfferMessage : l.feedOfferMessageWithPrice('$price');
}

/// Last message line in the inbox: "Ty: …" for own messages.
String previewOf(MessageOut message, String meId, AppLocalizations l) {
  final text = messageText(message.kind, message.body, message.artwork, l);
  return message.senderId == meId ? l.chatPreviewMine(text) : text;
}
