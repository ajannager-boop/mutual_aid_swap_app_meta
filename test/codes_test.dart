import 'package:flutter_test/flutter_test.dart';
import 'package:mutual_aid_swap_app/core/categories.dart';
import 'package:mutual_aid_swap_app/core/taxonomy.dart';
import 'package:mutual_aid_swap_app/core/models/request_model.dart';
import 'package:mutual_aid_swap_app/core/models/user_model.dart';
import 'package:mutual_aid_swap_app/core/places.dart';

void main() {
  test('legacy Turkish category names normalize to codes', () {
    expect(categoryCode('Yemek'), 'food');
    expect(categoryCode('El İşi'), 'crafts');
    expect(categoryCode('handcraft'), 'crafts');
    expect(categoryCode('repair'), 'home_repair');
    expect(categoryCode('lessons'), 'education');
    expect(categoryCode('shopping'), 'food');
    expect(categoryCode('Diğer'), 'other');
    expect(categoryCode('Tümü'), 'all');
    expect(categoryCode('bilinmeyen'), 'other');
    expect(categoryCode(null), 'other');
  });

  test('request model stores code + structured location, roundtrips', () {
    final r = RequestModel(
      id: 'x',
      ownerId: 'u',
      title: 't',
      description: 'd',
      offerCategory: 'Temizlik',
      locationLabel: 'Eindhoven',
      countryCode: 'NL',
      city: 'Eindhoven',
      latitude: 51.4416,
      longitude: 5.4697,
      expiresAt: DateTime(2027),
    );
    expect(r.offerCategory, 'cleaning');
    final back = RequestModel.fromJson(r.toJson());
    expect(back.offerCategory, 'cleaning');
    expect(back.countryCode, 'NL');
    expect(back.city, 'Eindhoven');
    // Coordinates round to ~1 km grid on read (privacy).
    expect(back.latitude, 51.44);
  });

  test('legacy request json without location fields still loads', () {
    final r = RequestModel.fromJson({
      'id': 'old',
      'ownerId': 'u',
      'title': 't',
      'description': 'd',
      'offerCategory': 'Yemek',
      'locationLabel': 'Kadıköy',
      'expiresAt': '2027-01-01T00:00:00.000',
    });
    expect(r.offerCategory, 'food');
    expect(r.countryCode, '');
    expect(placeByLabel(r.locationLabel)?.city, 'Istanbul');
  });

  test('user skills normalize to unique codes', () {
    final u = UserModel(uid: 'u', name: 'n', skills: ['Yemek', 'food', 'Ders']);
    expect(u.skills, ['food', 'education']);
  });

  test('listing kind defaults to request and roundtrips offer', () {
    final offer = RequestModel(
      id: 'o',
      ownerId: 'u',
      title: 't',
      description: 'd',
      offerCategory: 'repair',
      kind: 'offer',
      expiresAt: DateTime(2027),
    );
    expect(offer.isOffer, isTrue);
    expect(RequestModel.fromJson(offer.toJson()).kind, 'offer');
    final legacy = RequestModel.fromJson({
      'id': 'l',
      'ownerId': 'u',
      'title': 't',
      'description': 'd',
      'offerCategory': 'food',
      'expiresAt': '2027-01-01T00:00:00.000',
    });
    expect(legacy.kind, 'request');
    expect(legacy.isOffer, isFalse);
  });

  test('places resolve by id, label and legacy district', () {
    expect(placeById('nl-eindhoven')?.countryCode, 'NL');
    expect(placeByLabel('Berlin, DE')?.id, 'de-berlin');
    expect(placeByLabel('Beşiktaş')?.city, 'Istanbul');
    expect(placeByLabel('Nowhere'), isNull);
    expect(placeOrDefault(null).city, 'Eindhoven');
  });

  test('taxonomy has 12 categories and sub-skills cover categories', () {
    expect(kCategoryCodes.length, 12);
    expect(kSubSkills.values.fold<int>(0, (s, l) => s + l.length), 66);
    expect(skillsCoverCategory(['bike_repair'], 'vehicle'), isTrue);
    expect(skillsCoverCategory(['vehicle'], 'vehicle'), isTrue);
    expect(skillsCoverCategory(['bike_repair'], 'food'), isFalse);
    expect(skillCode('bike_repair'), 'bike_repair');
    expect(skillCode('repair'), 'home_repair');
  });

  test('subcategory only kept when it belongs to the category', () {
    final ok = RequestModel(
      id: 'a', ownerId: 'u', title: 't', description: 'd',
      offerCategory: 'vehicle', subcategory: 'bike_repair',
      expiresAt: DateTime(2027),
    );
    expect(ok.subcategory, 'bike_repair');
    final bad = RequestModel(
      id: 'b', ownerId: 'u', title: 't', description: 'd',
      offerCategory: 'food', subcategory: 'bike_repair',
      expiresAt: DateTime(2027),
    );
    expect(bad.subcategory, '');
  });
}
