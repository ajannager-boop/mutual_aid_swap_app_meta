import 'models/message_model.dart';
import 'models/request_model.dart';

/// Pure helpers for unread badges, last-message previews, favorites
/// and recurring listings. Kept side-effect free so they are unit
/// testable without Firebase or the demo store.

/// Bounded message windows. Chat screens load the newest
/// [kChatHistoryLimit] messages; connections preview/unread use
/// the newest [kPreviewMessageLimit], so an unread badge caps at
/// that many per thread (displayed as-is; exact counts beyond the
/// window are not worth unbounded reads on the free plan).
const int kChatHistoryLimit = 200;
const int kPreviewMessageLimit = 50;

/// Thread key for a 1:1 application chat.
String appThreadKey(String applicationId) => applicationId;

/// Thread key for a listing's group chat.
String groupThreadKey(String requestId) => 'group_$requestId';

/// Messages from other people newer than [lastRead] (all of them
/// when the thread was never opened).
int unreadCount(
  List<MessageModel> messages,
  String uid,
  DateTime? lastRead,
) =>
    messages
        .where((m) =>
            m.senderId != uid &&
            (lastRead == null || m.createdAt.isAfter(lastRead)))
        .length;

MessageModel? lastMessageOf(List<MessageModel> messages) {
  if (messages.isEmpty) return null;
  return messages.reduce(
      (a, b) => b.createdAt.isAfter(a.createdAt) ? b : a);
}

/// Sort key for the connections list: newest activity first,
/// falling back to when the connection itself was created.
DateTime connectionActivity(
  List<MessageModel> messages,
  DateTime fallback,
) =>
    lastMessageOf(messages)?.createdAt ?? fallback;

/// Relative-time bucket for a preview timestamp:
/// ('now'|'minutes'|'hours'|'days', value).
(String, int) relativeBucket(DateTime at, DateTime now) {
  final diff = now.difference(at);
  if (diff.inMinutes < 1) return ('now', 0);
  if (diff.inMinutes < 60) return ('minutes', diff.inMinutes);
  if (diff.inHours < 24) return ('hours', diff.inHours);
  return ('days', diff.inDays);
}

/// Toggle [listingId] in a favorites set, returning the new set.
/// Own listings can never be favorited.
Set<String> toggleFavorite(
  Set<String> favorites,
  String listingId, {
  required bool isOwn,
}) {
  if (isOwn) return favorites;
  final next = {...favorites};
  if (!next.remove(listingId)) next.add(listingId);
  return next;
}

/// Whether an expired own listing should auto-republish instead of
/// expiring: only weekly-recurring offers/groups the owner opted in.
bool shouldAutoRepublish(RequestModel r, String uid, DateTime now) =>
    r.ownerId == uid &&
    r.repeatWeekly &&
    r.isOpen &&
    r.expiresAt.isBefore(now);

/// Fresh expiry for a republished recurring listing: same lifetime
/// the owner picked, counted from now.
DateTime republishedExpiry(RequestModel r, DateTime now) =>
    now.add(Duration(days: r.repeatDays > 0 ? r.repeatDays : 30));

/// Next weekly occurrence of a group event strictly after [now],
/// or null when the listing has no event date.
DateTime? nextWeeklyEvent(DateTime? eventAt, DateTime now) {
  if (eventAt == null) return null;
  var next = eventAt;
  while (!next.isAfter(now)) {
    next = next.add(const Duration(days: 7));
  }
  return next;
}
