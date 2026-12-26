import 'package:flutter_test/flutter_test.dart';
import 'package:mutual_aid_swap_app/core/listing_discovery.dart';
import 'package:mutual_aid_swap_app/core/models/request_model.dart';

RequestModel listing({
  String id = 'a',
  String ownerId = 'owner-a',
  String category = 'food',
  String subcategory = '',
  String kind = 'request',
  String status = 'open',
  DateTime? createdAt,
  DateTime? expiresAt,
  String title = 'Title',
  String locationLabel = '',
  String countryCode = '',
}) {
  final now = DateTime.now();
  return RequestModel(
    id: id,
    ownerId: ownerId,
    title: title,
    description: 'Description',
    offerCategory: category,
    subcategory: subcategory,
    kind: kind,
    status: status,
    locationLabel: locationLabel,
    countryCode: countryCode,
    createdAt: createdAt ?? now,
    expiresAt: expiresAt ?? now.add(const Duration(days: 7)),
  );
}

void main() {
  group('recent searches', () {
    test('adds newest first and trims', () {
      expect(addRecentSearch(['bike'], '  sofa '), ['sofa', 'bike']);
    });

    test('blank input leaves the list unchanged', () {
      expect(addRecentSearch(['bike'], '   '), ['bike']);
      expect(addRecentSearch([], ''), isEmpty);
    });

    test('de-duplicates case-insensitively, newest spelling wins', () {
      expect(addRecentSearch(['Bike', 'sofa'], 'bike'), ['bike', 'sofa']);
    });

    test('caps at the maximum, dropping the oldest', () {
      final current = [for (var i = 0; i < 8; i++) 'q$i'];
      final next = addRecentSearch(current, 'new');
      expect(next.length, kMaxRecentSearches);
      expect(next.first, 'new');
      expect(next, isNot(contains('q7')));
    });

    test('normalize cleans a persisted list', () {
      expect(
        normalizeRecentSearches([' Bike ', '', 'bike', 'sofa', '  ']),
        ['Bike', 'sofa'],
      );
      final many = [for (var i = 0; i < 12; i++) 'q$i'];
      expect(normalizeRecentSearches(many).length, kMaxRecentSearches);
    });
  });

  group('sort comparator', () {
    final base = DateTime(2026, 12, 20, 12);
    final older = listing(
      id: 'older',
      createdAt: base,
      expiresAt: base.add(const Duration(days: 2)),
    );
    final newer = listing(
      id: 'newer',
      createdAt: base.add(const Duration(hours: 5)),
      expiresAt: base.add(const Duration(days: 9)),
    );

    test('newest first by default and for unknown modes', () {
      final list = [older, newer]..sort((a, b) => compareListings(a, b, 'new'));
      expect(list.map((r) => r.id), ['newer', 'older']);
      final fallback = [older, newer]
        ..sort((a, b) => compareListings(a, b, 'bogus'));
      expect(fallback.map((r) => r.id), ['newer', 'older']);
    });

    test('ending soon puts earliest expiry first', () {
      final list = [newer, older]
        ..sort((a, b) => compareListings(a, b, 'soon'));
      expect(list.map((r) => r.id), ['older', 'newer']);
    });

    test('matches float above non-matches except in distance mode', () {
      int score(RequestModel r) => r.id == 'older' ? 1 : 0;
      final list = [newer, older]
        ..sort((a, b) => compareListings(a, b, 'new', matchScore: score));
      expect(list.map((r) => r.id), ['older', 'newer']);
    });

    test('distance: nearest first, unknown last, ties newest', () {
      final near = listing(id: 'near', createdAt: base);
      final far =
          listing(id: 'far', createdAt: base.add(const Duration(hours: 9)));
      final unknown = listing(
          id: 'unknown', createdAt: base.add(const Duration(hours: 20)));
      final distances = {'near': 1.5, 'far': 12.0};
      final list = [unknown, far, near]..sort((a, b) => compareListings(
          a, b, 'distance',
          distanceKm: (r) => distances[r.id]));
      expect(list.map((r) => r.id), ['near', 'far', 'unknown']);
    });
  });

  group('similar listings', () {
    final base = DateTime.now();
    final current = listing(
      id: 'current',
      subcategory: 'home_cooking',
      kind: 'offer',
      createdAt: base,
    );

    test('same category only, excludes self, closed and expired', () {
      final result = similarListings(current, [
        current,
        listing(id: 'other-cat', category: 'transport'),
        listing(id: 'closed', status: 'completed'),
        listing(
            id: 'expired', expiresAt: base.subtract(const Duration(days: 1))),
        listing(id: 'ok'),
      ]);
      expect(result.map((r) => r.id), ['ok']);
    });

    test('same subcategory and kind rank first, then newest', () {
      final result = similarListings(current, [
        listing(
            id: 'plain-new',
            kind: 'request',
            createdAt: base.add(const Duration(hours: 3))),
        listing(
            id: 'sub-and-kind',
            subcategory: 'home_cooking',
            kind: 'offer',
            createdAt: base),
        listing(
            id: 'kind-only',
            kind: 'offer',
            createdAt: base.add(const Duration(hours: 2))),
      ]);
      expect(
          result.map((r) => r.id), ['sub-and-kind', 'kind-only', 'plain-new']);
    });

    test('blocked owners are excluded and the limit applies', () {
      final many = [
        for (var i = 0; i < 6; i++) listing(id: 'r$i', ownerId: 'owner-$i'),
      ];
      expect(similarListings(current, many).length, 4);
      final filtered = similarListings(
        current,
        many,
        isBlockedOwner: (owner) => owner == 'owner-0',
      );
      expect(filtered.map((r) => r.id), isNot(contains('r0')));
    });
  });

  group('share text', () {
    test('url carries the encoded listing id', () {
      expect(listingShareUrl('demo-4'),
          'https://paylas-yardimlasma.web.app/?listing=demo-4');
      expect(listingShareUrl('a b&c'),
          'https://paylas-yardimlasma.web.app/?listing=a+b%26c');
    });

    test('text includes title, location and link', () {
      final text = listingShareText(listing(
        id: 'demo-4',
        title: 'Home-cooked meals',
        locationLabel: 'Eindhoven',
        countryCode: 'NL',
      ));
      expect(
        text,
        'Home-cooked meals\nEindhoven, NL\n'
        'https://paylas-yardimlasma.web.app/?listing=demo-4',
      );
    });

    test('text omits a missing location', () {
      final text = listingShareText(listing(id: 'x', title: 'Help'));
      expect(text.split('\n').length, 2);
    });
  });
}
