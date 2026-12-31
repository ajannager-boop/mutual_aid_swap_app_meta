import '../categories.dart';
import '../model_parse.dart';

class RequestModel {
  final String id;
  final String ownerId;
  final String ownerName;
  final bool ownerVerified;
  final String title;
  final String description;
  final String offerCategory;
  final String subcategory; // sub-skill code, '' if unspecified
  final String kind; // request | offer
  final String status; // open | accepted | completed | expired
  final String locationLabel; // display city name
  final String countryCode; // ISO alpha-2, '' if unknown
  final String city;
  final double? latitude;
  final double? longitude;
  final String rewardNote;
  final DateTime createdAt;
  final DateTime expiresAt;

  /// How many people can be selected: 1, more, or 0 = unlimited
  /// (offers only, e.g. lending a ladder: everyone interested
  /// can be selected and chats one-to-one; never full, never
  /// a waitlist). Capacity is independent of [groupActivity]:
  /// soup distribution for 10 helpers is individual work with
  /// 1:1 chats, a walk for 8 is a group activity.
  final int capacity;

  /// Group activity: selected participants share a group chat
  /// and attendance-based completion. Off by default for new
  /// listings; legacy documents without the field migrate from
  /// the old rule (capacity > 1 meant group).
  final bool groupActivity;
  final List<String> participants; // owner + accepted applicants
  final bool hasPhoto;

  /// 0-4 listing photos; the first is the card cover. Legacy docs
  /// only carry [hasPhoto], which reads as photoCount 1.
  final int photoCount;
  final bool repeatWeekly; // auto-republish on expiry (offers/groups)
  final int repeatDays; // lifetime to reuse when republishing

  /// Community this listing was posted to ('' = general feed only).
  /// [communityName] is denormalized for card/detail display; the
  /// rules verify it matches the community doc when the id is set
  /// or changed, and that the poster is a member.
  final String communityId;
  final String communityName;

  /// 'public' (general feed) or 'community' (only members of
  /// [communityId], the owner and moderators can read it; rules
  /// enforce, the feed queries are split so list rules hold).
  /// Fail-closed: a legacy document tagged with a community but
  /// without the field (posted before visibility existed) reads
  /// as community-only; only an explicit 'public' is public.
  /// Untagged legacy documents are public.
  final String visibility;

  /// Event start for group activities/events (2026-12-31 events
  /// decision supersedes the old no-date rule). Null for plain
  /// listings and legacy documents. Approximate place only —
  /// the exact meeting point is shared in chat by choice.
  final DateTime? eventStartsAt;

  RequestModel({
    required this.id,
    required this.ownerId,
    this.ownerName = 'Demo Kullanıcı',
    this.ownerVerified = false,
    required this.title,
    required this.description,
    required String offerCategory,
    String subcategory = '',
    this.kind = 'request',
    this.status = 'open',
    this.locationLabel = '',
    this.countryCode = '',
    this.city = '',
    this.latitude,
    this.longitude,
    this.rewardNote = '',
    DateTime? createdAt,
    required this.expiresAt,
    this.capacity = 1,
    bool? groupActivity,
    List<String>? participants,
    bool hasPhoto = false,
    int? photoCount,
    this.repeatWeekly = false,
    this.repeatDays = 0,
    this.communityId = '',
    this.communityName = '',
    String visibility = 'public',
    this.eventStartsAt,
  })  : visibility = resolveListingVisibility(
            visibility: visibility, communityId: communityId),
        offerCategory = categoryCode(offerCategory),
        subcategory = kSkillCategory[subcategory] == categoryCode(offerCategory)
            ? subcategory
            : '',
        groupActivity = groupActivity ?? capacity > 1,
        participants = participants ?? const [],
        photoCount = _photoCount(photoCount, hasPhoto),
        hasPhoto = _photoCount(photoCount, hasPhoto) > 0,
        createdAt = createdAt ?? DateTime.now();

  static int _parseCapacity(Object? raw) {
    final v = parseInt(raw, 1);
    if (v == 0) return 0;
    return v.clamp(1, 50);
  }

  static int _photoCount(int? count, bool hasPhoto) =>
      (count ?? (hasPhoto ? 1 : 0)).clamp(0, 4);

  bool get isOpen => status == 'open';
  bool get isCommunityOnly => visibility == 'community';
  bool get isOffer => kind == 'offer';
  bool get isGroup => groupActivity;
  bool get isEvent => groupActivity && eventStartsAt != null;
  bool get isUnlimited => capacity == 0;

  /// "3/10" or "3/∞" — capacity 0 is the unlimited sentinel and
  /// must never render as a literal 0 anywhere.
  String get capacityCountLabel =>
      '$acceptedCount/${isUnlimited ? '∞' : capacity}';
  int get acceptedCount => participants.where((p) => p != ownerId).length;
  bool get isFull => capacity > 0 && acceptedCount >= capacity;
  bool get isExpired => expiresAt.isBefore(DateTime.now());
  int get daysLeft => expiresAt.difference(DateTime.now()).inDays;

  RequestModel copyWith({
    String? id,
    String? ownerId,
    String? ownerName,
    bool? ownerVerified,
    String? title,
    String? description,
    String? offerCategory,
    String? subcategory,
    String? kind,
    String? status,
    String? locationLabel,
    String? countryCode,
    String? city,
    double? latitude,
    double? longitude,
    String? rewardNote,
    DateTime? createdAt,
    DateTime? expiresAt,
    int? capacity,
    bool? groupActivity,
    List<String>? participants,
    bool? hasPhoto,
    int? photoCount,
    bool? repeatWeekly,
    int? repeatDays,
    String? communityId,
    String? communityName,
    String? visibility,
    DateTime? eventStartsAt,
    bool clearEventStartsAt = false,
  }) {
    return RequestModel(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      ownerName: ownerName ?? this.ownerName,
      ownerVerified: ownerVerified ?? this.ownerVerified,
      title: title ?? this.title,
      description: description ?? this.description,
      offerCategory: offerCategory ?? this.offerCategory,
      subcategory: subcategory ?? this.subcategory,
      kind: kind ?? this.kind,
      status: status ?? this.status,
      locationLabel: locationLabel ?? this.locationLabel,
      countryCode: countryCode ?? this.countryCode,
      city: city ?? this.city,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      rewardNote: rewardNote ?? this.rewardNote,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      capacity: capacity ?? this.capacity,
      groupActivity: groupActivity ?? this.groupActivity,
      participants: participants ?? this.participants,
      hasPhoto: hasPhoto ?? this.hasPhoto,
      photoCount: photoCount ??
          (hasPhoto == null
              ? this.photoCount
              : (hasPhoto ? (this.photoCount == 0 ? 1 : this.photoCount) : 0)),
      repeatWeekly: repeatWeekly ?? this.repeatWeekly,
      repeatDays: repeatDays ?? this.repeatDays,
      communityId: communityId ?? this.communityId,
      communityName: communityName ?? this.communityName,
      visibility: visibility ?? this.visibility,
      eventStartsAt:
          clearEventStartsAt ? null : (eventStartsAt ?? this.eventStartsAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'ownerId': ownerId,
        'ownerName': ownerName,
        'ownerVerified': ownerVerified,
        'title': title,
        'description': description,
        'offerCategory': offerCategory,
        'subcategory': subcategory,
        'kind': kind,
        'status': status,
        'locationLabel': locationLabel,
        'countryCode': countryCode,
        'city': city,
        'latitude': latitude,
        'longitude': longitude,
        'rewardNote': rewardNote,
        'createdAt': createdAt.toIso8601String(),
        'expiresAt': expiresAt.toIso8601String(),
        'capacity': capacity,
        'groupActivity': groupActivity,
        'participants': participants,
        'hasPhoto': hasPhoto,
        'photoCount': photoCount,
        'repeatWeekly': repeatWeekly,
        'repeatDays': repeatDays,
        'communityId': communityId,
        'communityName': communityName,
        'visibility': visibility,
        'eventStartsAt': eventStartsAt?.toIso8601String(),
      };

  factory RequestModel.fromJson(Map<String, dynamic> json, {String? id}) {
    // Tolerant of every older shape: missing fields, numbers as
    // strings, participants as a single uid, Timestamp dates,
    // pre-capacity / pre-photo / pre-taxonomy documents.
    return RequestModel(
      id: id ?? parseString(json['id']),
      ownerId: parseString(json['ownerId']),
      ownerName: parseString(json['ownerName'], 'Demo Kullanıcı'),
      ownerVerified: parseBool(json['ownerVerified']),
      title: parseString(json['title']),
      description: parseString(json['description']),
      offerCategory: parseString(json['offerCategory'], 'other'),
      subcategory: parseString(json['subcategory']),
      kind:
          parseString(json['kind'], 'request') == 'offer' ? 'offer' : 'request',
      // Missing status is a pre-status legacy listing (open, as
      // before); an unknown status value fails closed as closed
      // instead of lingering in a state no screen bucket shows.
      status: switch (parseString(json['status'], 'open')) {
        'open' ||
        'closed' ||
        'completed' ||
        'expired' =>
          parseString(json['status'], 'open'),
        '' => 'open',
        _ => 'closed',
      },
      locationLabel: parseString(json['locationLabel']),
      countryCode: parseString(json['countryCode']),
      city: parseString(json['city']),
      // Legacy docs may hold precise coordinates; round on read so
      // nothing precise ever reaches the UI or map.
      latitude: approxCoord(json['latitude']),
      longitude: approxCoord(json['longitude']),
      rewardNote: parseString(json['rewardNote']),
      createdAt: parseDate(json['createdAt']),
      expiresAt: parseDate(json['expiresAt']),
      // 0 is the unlimited sentinel; negatives are corrupt and
      // fall back to one-to-one rather than unlimited.
      capacity: _parseCapacity(json['capacity']),
      // Legacy migration: no field -> old capacity>1 rule.
      groupActivity: json.containsKey('groupActivity')
          ? parseBool(json['groupActivity'])
          : null,
      participants: parseStringList(json['participants']),
      hasPhoto: parseBool(json['hasPhoto']),
      photoCount:
          json.containsKey('photoCount') ? parseInt(json['photoCount']) : null,
      repeatWeekly: parseBool(json['repeatWeekly']),
      repeatDays: parseInt(json['repeatDays']).clamp(0, 90),
      communityId: parseString(json['communityId']),
      communityName: parseString(json['communityName']),
      visibility: parseString(json['visibility'],
          parseString(json['communityId']).isEmpty ? 'public' : 'community'),
      eventStartsAt: json['eventStartsAt'] == null
          ? null
          : DateTime.tryParse(parseString(json['eventStartsAt'])),
    );
  }

  static double? approxCoord(dynamic value) {
    final v = parseDoubleOrNull(value);
    if (v == null) return null;
    return (v * 100).round() / 100;
  }
}

/// Listing visibility values stored in Firestore.
abstract final class ListingVisibility {
  static const public = 'public';
  static const community = 'community';
}

/// Normalizes a visibility choice: community-only needs a
/// community. Fail-closed inside a community: only an explicit
/// 'public' choice is public; null (caller did not choose) and
/// any unknown value are community-only. The general feed
/// (no community) is always public.
String resolveListingVisibility({String? visibility, String communityId = ''}) {
  if (communityId.isEmpty) return ListingVisibility.public;
  return visibility == ListingVisibility.public
      ? ListingVisibility.public
      : ListingVisibility.community;
}

/// Client-side mirror of the listing read rule, used to filter
/// merged feed results (and demo data) so community-only listings
/// never render for non-members even if a query returns them.
bool listingVisibleTo(
  RequestModel listing, {
  required String uid,
  required Set<String> memberCommunityIds,
  bool isAdmin = false,
}) {
  if (!listing.isCommunityOnly) return true;
  if (isAdmin) return true;
  if (uid.isNotEmpty && listing.ownerId == uid) return true;
  return memberCommunityIds.contains(listing.communityId);
}

/// What happens to a listing when its owner leaves (or is
/// removed from) the community it was posted into: the community
/// tag always comes off so it leaves the community feed. A
/// public listing stays live in the general feed; a
/// community-only listing is closed (hidden everywhere) rather
/// than silently becoming public — the owner can republish it
/// from My Listings if they want it public. The listing itself
/// is never deleted.
RequestModel detachListingFromCommunity(RequestModel listing) {
  return listing.copyWith(
    communityId: '',
    communityName: '',
    visibility: ListingVisibility.public,
    status: listing.isCommunityOnly ? 'closed' : listing.status,
  );
}
