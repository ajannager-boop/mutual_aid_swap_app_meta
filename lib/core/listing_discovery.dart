import 'models/request_model.dart';

/// Pure discovery helpers for the home feed and listing detail:
/// recent searches, sort ordering, similar listings and share text.
/// Kept free of Flutter/storage so they are unit-testable; the UI
/// layer persists recent searches and renders the results.

const int kMaxRecentSearches = 8;

/// Adds [raw] to the front of [current], trimming whitespace,
/// de-duplicating case-insensitively (the newest spelling wins) and
/// capping the list at [max]. Blank input leaves the list unchanged.
List<String> addRecentSearch(
  List<String> current,
  String raw, {
  int max = kMaxRecentSearches,
}) {
  final query = raw.trim();
  if (query.isEmpty) return List<String>.of(current);
  final lower = query.toLowerCase();
  final next = <String>[
    query,
    ...current.where((e) => e.trim().toLowerCase() != lower),
  ];
  return next.length <= max ? next : next.sublist(0, max);
}

/// Cleans a persisted recent-search list on load: trims entries,
/// drops blanks, de-duplicates case-insensitively keeping the first
/// (most recent) occurrence, and caps at [max].
List<String> normalizeRecentSearches(
  List<String> stored, {
  int max = kMaxRecentSearches,
}) {
  final seen = <String>{};
  final out = <String>[];
  for (final entry in stored) {
    final query = entry.trim();
    if (query.isEmpty) continue;
    if (!seen.add(query.toLowerCase())) continue;
    out.add(query);
    if (out.length >= max) break;
  }
  return out;
}

/// Comparator for the home sort modes ('new' | 'soon' | 'distance').
///
/// - distance: nearest first, unknown distance last, ties newest.
/// - soon: earliest expiry first; skill/request matches still float
///   to the top (existing behaviour), ties newest.
/// - new (and anything unknown): newest first, matches first.
int compareListings(
  RequestModel a,
  RequestModel b,
  String sort, {
  double? Function(RequestModel)? distanceKm,
  int Function(RequestModel)? matchScore,
}) {
  if (sort == 'distance') {
    final da = distanceKm?.call(a) ?? double.infinity;
    final db = distanceKm?.call(b) ?? double.infinity;
    final byDist = da.compareTo(db);
    if (byDist != 0) return byDist;
    return b.createdAt.compareTo(a.createdAt);
  }
  final byMatch =
      (matchScore?.call(b) ?? 0).compareTo(matchScore?.call(a) ?? 0);
  if (byMatch != 0) return byMatch;
  if (sort == 'soon') {
    final byExpiry = a.expiresAt.compareTo(b.expiresAt);
    if (byExpiry != 0) return byExpiry;
  }
  return b.createdAt.compareTo(a.createdAt);
}

/// Listings similar to [current]: same category, open and not
/// expired, excluding [current] itself and owners rejected by
/// [isBlockedOwner]. Same subcategory ranks first, then same kind
/// (request/offer), then newest; id breaks remaining ties so the
/// order is deterministic.
List<RequestModel> similarListings(
  RequestModel current,
  Iterable<RequestModel> all, {
  int limit = 4,
  bool Function(String ownerId)? isBlockedOwner,
}) {
  final candidates = all.where((r) {
    if (r.id == current.id) return false;
    if (r.offerCategory != current.offerCategory) return false;
    if (!r.isOpen || r.isExpired) return false;
    if (isBlockedOwner != null && isBlockedOwner(r.ownerId)) return false;
    return true;
  }).toList();
  int rank(RequestModel r) {
    var score = 0;
    if (current.subcategory.isNotEmpty &&
        r.subcategory == current.subcategory) {
      score += 2;
    }
    if (r.kind == current.kind) score += 1;
    return score;
  }

  candidates.sort((a, b) {
    final byRank = rank(b).compareTo(rank(a));
    if (byRank != 0) return byRank;
    final byNewest = b.createdAt.compareTo(a.createdAt);
    if (byNewest != 0) return byNewest;
    return a.id.compareTo(b.id);
  });
  return candidates.length <= limit ? candidates : candidates.sublist(0, limit);
}

/// Public web link for a listing (the PWA reads the `listing`
/// query parameter). The id is percent-encoded so ids containing
/// reserved characters cannot break the URL.
String listingShareUrl(String listingId) =>
    'https://paylas-yardimlasma.web.app/?listing='
    '${Uri.encodeQueryComponent(listingId)}';

/// Plain-text share payload copied to the clipboard: title,
/// location when known, and the public link.
String listingShareText(RequestModel request) {
  final lines = <String>[request.title.trim()];
  final location = request.countryCode.isEmpty
      ? request.locationLabel.trim()
      : '${request.locationLabel.trim()}, ${request.countryCode}';
  if (location.isNotEmpty && location != ', ${request.countryCode}') {
    lines.add(location);
  }
  lines.add(listingShareUrl(request.id));
  return lines.join('\n');
}
