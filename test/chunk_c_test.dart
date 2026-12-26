import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mutual_aid_swap_app/core/data_export.dart';
import 'package:mutual_aid_swap_app/core/deep_link.dart';
import 'package:mutual_aid_swap_app/core/listing_discovery.dart';
import 'package:mutual_aid_swap_app/core/lru_cache.dart';
import 'package:mutual_aid_swap_app/core/models/application_model.dart';
import 'package:mutual_aid_swap_app/core/models/request_model.dart';
import 'package:mutual_aid_swap_app/core/models/user_model.dart';

RequestModel _listing(String id, String owner, {DateTime? createdAt}) =>
    RequestModel(
      id: id,
      ownerId: owner,
      title: 'Listing $id',
      description: 'Desc $id',
      offerCategory: 'other',
      createdAt: createdAt ?? DateTime.utc(2026, 12, 20),
      expiresAt: DateTime.utc(2027, 1, 20),
    );

void main() {
  group('deep link parsing', () {
    test('parses the canonical share link', () {
      expect(
        DeepLink.parseListingId(
            Uri.parse('https://paylas-yardimlasma.web.app/?listing=abc123')),
        'abc123',
      );
    });

    test('round-trips listingShareUrl, including encoded ids', () {
      expect(DeepLink.parseListingId(Uri.parse(listingShareUrl('a b&c'))),
          'a b&c');
    });

    test('parses hash-routed copies', () {
      expect(
        DeepLink.parseListingId(
            Uri.parse('https://paylas-yardimlasma.web.app/#/?listing=xyz')),
        'xyz',
      );
    });

    test('ignores missing, blank and absurd ids', () {
      expect(DeepLink.parseListingId(Uri.parse('https://x.app/')), isNull);
      expect(DeepLink.parseListingId(Uri.parse('https://x.app/?listing=')),
          isNull);
      expect(
          DeepLink.parseListingId(Uri.parse('https://x.app/?listing=%20%20')),
          isNull);
      expect(
          DeepLink.parseListingId(
              Uri.parse('https://x.app/?listing=${'a' * 201}')),
          isNull);
      expect(DeepLink.parseListingId(Uri.parse('file:///data/app')), isNull);
    });
  });

  group('data export builder', () {
    test('includes only own data, sorted, with counts', () {
      final export = buildDataExport(
        uid: 'me',
        profile: UserModel(uid: 'me', name: 'Me', email: 'me@x.app'),
        listings: [
          _listing('old', 'me', createdAt: DateTime.utc(2026, 12, 1)),
          _listing('theirs', 'someone-else'),
          _listing('new', 'me', createdAt: DateTime.utc(2026, 12, 24)),
        ],
        applications: [
          ApplicationModel(
              id: 'a1', requestId: 'r1', ownerId: 'o1', applicantId: 'me'),
          ApplicationModel(
              id: 'a2', requestId: 'r2', ownerId: 'me', applicantId: 'other'),
        ],
        favoriteIds: {'fav-b', 'fav-a'},
        exportedAt: DateTime.utc(2026, 12, 26, 2, 30),
        demoMode: true,
      );
      expect(export['app'], 'Elver');
      expect(export['schemaVersion'], kDataExportSchemaVersion);
      expect(export['exportedAt'], '2026-12-26T02:30:00.000Z');
      expect(export['demoMode'], isTrue);
      expect((export['profile'] as Map)['email'], 'me@x.app');
      final listings = export['myListings'] as List;
      expect(listings.map((e) => (e as Map)['id']), ['new', 'old']);
      final apps = export['myApplications'] as List;
      expect(apps.map((e) => (e as Map)['id']), ['a1']);
      expect(export['favoriteListingIds'], ['fav-a', 'fav-b']);
      expect(export['counts'],
          {'myListings': 2, 'myApplications': 1, 'favoriteListingIds': 2});
    });

    test('encodes to valid pretty JSON with null profile', () {
      final json = encodeDataExport(buildDataExport(
        uid: 'me',
        profile: null,
        listings: const [],
        applications: const [],
        favoriteIds: const {},
        exportedAt: DateTime.utc(2026, 12, 26),
      ));
      final decoded = jsonDecode(json) as Map<String, dynamic>;
      expect(decoded['profile'], isNull);
      expect(decoded['myListings'], isEmpty);
      expect(json, contains('\n  "app": "Elver"'));
    });

    test('formats sizes', () {
      expect(formatExportSize(512), '512 B');
      expect(formatExportSize(2048), '2.0 KB');
      expect(formatExportSize(12697), '12.4 KB');
    });
  });

  group('LRU cache', () {
    test('evicts least recently used beyond entry cap', () {
      final cache = LruCache<String, int>(maxEntries: 2);
      cache.put('a', 1);
      cache.put('b', 2);
      expect(cache.get('a'), 1); // a now most recent
      cache.put('c', 3); // evicts b
      expect(cache.containsKey('b'), isFalse);
      expect(cache.get('a'), 1);
      expect(cache.get('c'), 3);
      expect(cache.length, 2);
    });

    test('evicts by total bytes and rejects oversized values', () {
      final cache = LruCache<String, List<int>>(
        maxEntries: 10,
        maxBytes: 10,
        sizeOf: (v) => v.length,
      );
      cache.put('a', List.filled(6, 0));
      cache.put('b', List.filled(6, 0)); // 12 > 10, evicts a
      expect(cache.containsKey('a'), isFalse);
      expect(cache.totalBytes, 6);
      cache.put('huge', List.filled(11, 0)); // never stored
      expect(cache.containsKey('huge'), isFalse);
      expect(cache.totalBytes, 6);
    });

    test('caches null values and updates existing keys', () {
      final cache =
          LruCache<String, int?>(maxEntries: 3, sizeOf: (v) => v ?? 0);
      cache.put('none', null);
      expect(cache.containsKey('none'), isTrue);
      expect(cache.get('none'), isNull);
      cache.put('x', 5);
      cache.put('x', 7);
      expect(cache.get('x'), 7);
      expect(cache.totalBytes, 7);
      cache.remove('x');
      expect(cache.totalBytes, 0);
    });
  });
}
