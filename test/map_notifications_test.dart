import 'package:flutter_test/flutter_test.dart';
import 'package:mutual_aid_swap_app/core/geo.dart';
import 'package:mutual_aid_swap_app/core/models/notification_model.dart';
import 'package:mutual_aid_swap_app/core/models/request_model.dart';
import 'package:mutual_aid_swap_app/core/models/user_model.dart';
import 'package:mutual_aid_swap_app/core/place_search.dart';

void main() {
  verifiedTests();
  placeSearchTests();
  test('haversine Eindhoven to Amsterdam is about 110 km', () {
    final km = haversineKm(51.4416, 5.4697, 52.3676, 4.9041);
    expect(km, greaterThan(100));
    expect(km, lessThan(120));
  });

  test('approximate pin is deterministic, offset, and near the city', () {
    final a = approximatePoint('listing-1', 51.4416, 5.4697);
    final b = approximatePoint('listing-1', 51.4416, 5.4697);
    final c = approximatePoint('listing-2', 51.4416, 5.4697);
    expect(a.lat, b.lat);
    expect(a.lng, b.lng);
    expect(a.lat == c.lat && a.lng == c.lng, isFalse);
    final km = haversineKm(51.4416, 5.4697, a.lat, a.lng);
    expect(km, greaterThan(0.3));
    expect(km, lessThan(2.1));
  });

  test('typed notification roundtrips and legacy text still loads', () {
    final n = AppNotification(
      id: 'n1',
      type: NotificationType.messageReceived,
      actorId: 'u1',
      actorName: 'Sanne',
      listingId: 'r1',
      listingTitle: 'Sofa',
      applicationId: 'r1_u2',
    );
    final back = AppNotification.fromJson(n.toJson());
    expect(back.type, NotificationType.messageReceived);
    expect(back.actorName, 'Sanne');
    expect(back.listingTitle, 'Sofa');

    final legacy = AppNotification.fromJson({
      'id': 'old',
      'title': 'Interest sent',
      'body': 'Body',
      'createdAt': '2026-12-25T10:00:00.000',
      'read': true,
    });
    expect(legacy.type, '');
    expect(legacy.title, 'Interest sent');
    expect(legacy.read, isTrue);
  });
}

void verifiedTests() {
  test('emailVerified and ownerVerified roundtrip, legacy defaults false', () {
    final user = UserModel(uid: 'u', name: 'A', emailVerified: true);
    expect(UserModel.fromJson(user.toJson()).emailVerified, isTrue);
    expect(UserModel.fromJson({'uid': 'u', 'name': 'A'}).emailVerified,
        isFalse);
    final listing = RequestModel(
      id: 'r',
      ownerId: 'u',
      ownerVerified: true,
      title: 'T',
      description: 'D',
      offerCategory: 'food',
      expiresAt: DateTime(2027),
    );
    expect(RequestModel.fromJson(listing.toJson()).ownerVerified, isTrue);
  });
}

void placeSearchTests() {
  test('Nominatim parser keeps city-level places and dedupes', () {
    const body = '''
    [
      {"lat":"51.6978","lon":"5.3037","address":{"city":"s-Hertogenbosch","country_code":"nl"}},
      {"lat":"51.70","lon":"5.30","address":{"city":"s-Hertogenbosch","country_code":"nl"}},
      {"lat":"41.0","lon":"28.9","address":{"town":"Üsküdar","country_code":"tr"}},
      {"lat":"x","lon":"y","address":{"city":"Nowhere","country_code":"zz"}},
      {"lat":"52.0","lon":"5.0","address":{"country_code":"nl"}}
    ]''';
    final places = parseNominatimResults(body);
    expect(places.length, 2);
    expect(places.first.label, 's-Hertogenbosch, NL');
    // Coordinates are snapped to a ~1 km grid, never exact.
    expect(places.first.latitude, 51.7);
    expect(places.first.longitude, 5.3);
    expect(places.last.city, 'Üsküdar');
    expect(parseNominatimResults('{}'), isEmpty);
  });
}
