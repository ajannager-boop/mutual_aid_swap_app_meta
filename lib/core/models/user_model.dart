import '../categories.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String photoUrl;
  final List<String> skills; // sub-skill codes (legacy: category codes)
  final String bio;
  final List<String> languages; // spoken language codes en/tr/nl/de
  final String locationLabel; // display city name
  final String countryCode;
  final String city;
  final double? latitude;
  final double? longitude;
  final double rating;
  final int helpGiven;
  final int helpReceived;
  final bool emailVerified;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.name,
    this.email = '',
    this.photoUrl = '',
    List<String>? skills,
    this.bio = '',
    List<String>? languages,
    this.locationLabel = '',
    this.countryCode = '',
    this.city = '',
    this.latitude,
    this.longitude,
    this.rating = 0,
    this.helpGiven = 0,
    this.helpReceived = 0,
    this.emailVerified = false,
    DateTime? createdAt,
  })  : skills = (skills ?? const []).map(skillCode).toSet().toList(),
        languages = (languages ?? const [])
            .map((e) => e.trim().toLowerCase())
            .where((e) => e.isNotEmpty)
            .toSet()
            .toList(),
        createdAt = createdAt ?? DateTime.now();

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? photoUrl,
    List<String>? skills,
    String? bio,
    List<String>? languages,
    String? locationLabel,
    String? countryCode,
    String? city,
    double? latitude,
    double? longitude,
    double? rating,
    int? helpGiven,
    int? helpReceived,
    bool? emailVerified,
    DateTime? createdAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      skills: skills ?? this.skills,
      bio: bio ?? this.bio,
      languages: languages ?? this.languages,
      locationLabel: locationLabel ?? this.locationLabel,
      countryCode: countryCode ?? this.countryCode,
      city: city ?? this.city,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      rating: rating ?? this.rating,
      helpGiven: helpGiven ?? this.helpGiven,
      helpReceived: helpReceived ?? this.helpReceived,
      emailVerified: emailVerified ?? this.emailVerified,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'name': name,
        'email': email,
        'photoUrl': photoUrl,
        'skills': skills,
        'bio': bio,
        'languages': languages,
        'locationLabel': locationLabel,
        'countryCode': countryCode,
        'city': city,
        'latitude': latitude,
        'longitude': longitude,
        'rating': rating,
        'helpGiven': helpGiven,
        'helpReceived': helpReceived,
        'emailVerified': emailVerified,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserModel.fromJson(Map<String, dynamic> json, {String? uid}) {
    return UserModel(
      uid: uid ?? (json['uid'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      photoUrl: (json['photoUrl'] ?? '').toString(),
      skills: (json['skills'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      bio: (json['bio'] ?? '').toString(),
      languages: (json['languages'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      locationLabel: (json['locationLabel'] ?? '').toString(),
      countryCode: (json['countryCode'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      latitude: (json['latitude'] is num) ? (json['latitude'] as num).toDouble() : null,
      longitude: (json['longitude'] is num) ? (json['longitude'] as num).toDouble() : null,
      rating: (json['rating'] is num) ? (json['rating'] as num).toDouble() : 0,
      helpGiven: (json['helpGiven'] is num) ? (json['helpGiven'] as num).toInt() : 0,
      helpReceived: (json['helpReceived'] is num) ? (json['helpReceived'] as num).toInt() : 0,
      emailVerified: json['emailVerified'] == true,
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ?? DateTime.now(),
    );
  }
}