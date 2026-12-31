import 'dart:convert';

/// Autosaved draft of the new-listing form, so closing the
/// dialog (or the app) mid-typing does not lose the text.
/// Stored as one JSON string in SharedPreferences; editing an
/// existing listing never reads or writes it.
const String kListingDraftPrefsKey = 'listing_draft_v1';

/// Inline-validation minimums for the listing form. Kept here
/// so the form and its tests share one definition.
const int kMinListingTitleLength = 3;
const int kMinListingDescriptionLength = 10;

bool isListingTitleValid(String title) =>
    title.trim().length >= kMinListingTitleLength;

bool isListingDescriptionValid(String description) =>
    description.trim().length >= kMinListingDescriptionLength;

class ListingDraft {
  final String title;
  final String description;
  final String rewardNote;
  final String category;
  final String subcategory;
  final String kind; // request | offer
  final int capacity;
  final bool groupActivity;
  final DateTime? eventStartsAt;
  final int validDays;
  final bool repeatWeekly;
  final String city;
  final String countryCode;
  final double? latitude;
  final double? longitude;

  const ListingDraft({
    this.title = '',
    this.description = '',
    this.rewardNote = '',
    this.category = '',
    this.subcategory = '',
    this.kind = 'request',
    this.capacity = 1,
    this.groupActivity = false,
    this.eventStartsAt,
    this.validDays = 14,
    this.repeatWeekly = false,
    this.city = '',
    this.countryCode = '',
    this.latitude,
    this.longitude,
  });

  /// Nothing worth restoring: no typed text at all. Chip-only
  /// state (category/kind) without text is not a draft.
  bool get isEmpty =>
      title.trim().isEmpty &&
      description.trim().isEmpty &&
      rewardNote.trim().isEmpty;

  String encode() => jsonEncode({
        'title': title,
        'description': description,
        'rewardNote': rewardNote,
        'category': category,
        'subcategory': subcategory,
        'kind': kind,
        'capacity': capacity,
        'groupActivity': groupActivity,
        'eventStartsAt': eventStartsAt?.toIso8601String(),
        'validDays': validDays,
        'repeatWeekly': repeatWeekly,
        'city': city,
        'countryCode': countryCode,
        'latitude': latitude,
        'longitude': longitude,
      });

  /// Tolerant decode: corrupt or partial data yields null
  /// (no draft) instead of crashing the form.
  static ListingDraft? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) return null;
      String str(String key) => (map[key] ?? '').toString();
      double? dbl(String key) =>
          map[key] is num ? (map[key] as num).toDouble() : null;
      final draft = ListingDraft(
        title: str('title'),
        description: str('description'),
        rewardNote: str('rewardNote'),
        category: str('category'),
        subcategory: str('subcategory'),
        kind: str('kind') == 'offer' ? 'offer' : 'request',
        // 0 = unlimited offer sentinel, kept as-is.
        capacity: (map['capacity'] is num)
            ? ((map['capacity'] as num).toInt() == 0
                ? 0
                : (map['capacity'] as num).toInt().clamp(1, 20))
            : 1,
        groupActivity: map['groupActivity'] == true,
        eventStartsAt: map['eventStartsAt'] == null
            ? null
            : DateTime.tryParse(map['eventStartsAt'].toString()),
        validDays:
            (map['validDays'] is num) ? (map['validDays'] as num).toInt() : 14,
        repeatWeekly: map['repeatWeekly'] == true,
        city: str('city'),
        countryCode: str('countryCode'),
        latitude: dbl('latitude'),
        longitude: dbl('longitude'),
      );
      return draft.isEmpty ? null : draft;
    } catch (_) {
      return null;
    }
  }
}
