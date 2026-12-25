import '../categories.dart';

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
  final int capacity; // 1 = one-to-one, >1 = group activity
  final DateTime? eventAt;
  final List<String> participants; // owner + accepted applicants
  final bool hasPhoto;
  final bool repeatWeekly; // auto-republish on expiry (offers/groups)
  final int repeatDays; // lifetime to reuse when republishing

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
    this.eventAt,
    List<String>? participants,
    this.hasPhoto = false,
    this.repeatWeekly = false,
    this.repeatDays = 0,
  })  : offerCategory = categoryCode(offerCategory),
        subcategory = kSkillCategory[subcategory] == categoryCode(offerCategory)
            ? subcategory
            : '',
        participants = participants ?? const [],
        createdAt = createdAt ?? DateTime.now();

  bool get isOpen => status == 'open';
  bool get isOffer => kind == 'offer';
  bool get isGroup => capacity > 1;
  int get acceptedCount => participants.where((p) => p != ownerId).length;
  bool get isFull => acceptedCount >= capacity;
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
    DateTime? eventAt,
    bool clearEventAt = false,
    List<String>? participants,
    bool? hasPhoto,
    bool? repeatWeekly,
    int? repeatDays,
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
      eventAt: clearEventAt ? null : (eventAt ?? this.eventAt),
      participants: participants ?? this.participants,
      hasPhoto: hasPhoto ?? this.hasPhoto,
      repeatWeekly: repeatWeekly ?? this.repeatWeekly,
      repeatDays: repeatDays ?? this.repeatDays,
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
        'eventAt': eventAt?.toIso8601String(),
        'participants': participants,
        'hasPhoto': hasPhoto,
        'repeatWeekly': repeatWeekly,
        'repeatDays': repeatDays,
      };

  factory RequestModel.fromJson(Map<String, dynamic> json, {String? id}) {
    return RequestModel(
      id: id ?? (json['id'] ?? '').toString(),
      ownerId: (json['ownerId'] ?? '').toString(),
      ownerName: (json['ownerName'] ?? 'Demo Kullanıcı').toString(),
      ownerVerified: json['ownerVerified'] == true,
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      offerCategory: (json['offerCategory'] ?? 'other').toString(),
      subcategory: (json['subcategory'] ?? '').toString(),
      kind: (json['kind'] ?? 'request').toString() == 'offer'
          ? 'offer'
          : 'request',
      status: (json['status'] ?? 'open').toString(),
      locationLabel: (json['locationLabel'] ?? '').toString(),
      countryCode: (json['countryCode'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      // Legacy docs may hold precise coordinates; round on read so
      // nothing precise ever reaches the UI or map.
      latitude: approxCoord(json['latitude']),
      longitude: approxCoord(json['longitude']),
      rewardNote: (json['rewardNote'] ?? '').toString(),
      createdAt: _parseDate(json['createdAt']),
      expiresAt: _parseDate(json['expiresAt']),
      capacity: (json['capacity'] is num)
          ? (json['capacity'] as num).toInt().clamp(1, 50)
          : 1,
      eventAt: DateTime.tryParse((json['eventAt'] ?? '').toString()),
      participants: (json['participants'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      hasPhoto: json['hasPhoto'] == true,
      repeatWeekly: json['repeatWeekly'] == true,
      repeatDays: (json['repeatDays'] is num) ? (json['repeatDays'] as num).toInt() : 0,
    );
  }

  static double? approxCoord(dynamic value) {
    if (value is! num) return null;
    return (value.toDouble() * 100).round() / 100;
  }

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString()) ?? DateTime.now();
  }
}