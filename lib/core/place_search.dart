import 'dart:convert';

import 'package:http/http.dart' as http;

import 'geo.dart';
import 'places.dart';

/// Worldwide city search via OpenStreetMap Nominatim.
///
/// Only the city query the user types is sent; no account or device
/// identifiers. Results are reduced to city-level [Place]s (city,
/// country code, centre coordinates) — exact addresses are never
/// stored, matching the map's approximate-pin privacy model.
/// Nominatim usage policy: low volume, debounced by the picker UI,
/// results cached by the caller only for the current query.
Future<List<Place>> searchPlaces(String query,
    {String languageCode = 'en'}) async {
  final q = query.trim();
  if (q.length < 3) return const [];
  final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
    'q': q,
    'format': 'jsonv2',
    'addressdetails': '1',
    'limit': '8',
    'accept-language': languageCode,
  });
  final response = await http.get(uri, headers: const {
    'User-Agent': 'com.nagerlabs.mutualaid (Paylas mutual aid app)',
  }).timeout(const Duration(seconds: 10));
  if (response.statusCode != 200) {
    throw StateError('Place search failed: ${response.statusCode}');
  }
  return parseNominatimResults(response.body);
}

/// Pure parser, unit-tested with fixture JSON.
List<Place> parseNominatimResults(String body) {
  final decoded = jsonDecode(body);
  if (decoded is! List) return const [];
  final seen = <String>{};
  final places = <Place>[];
  for (final item in decoded) {
    if (item is! Map) continue;
    final address = item['address'];
    if (address is! Map) continue;
    final city = (address['city'] ??
            address['town'] ??
            address['village'] ??
            address['municipality'] ??
            '')
        .toString()
        .trim();
    final countryCode =
        (address['country_code'] ?? '').toString().trim().toUpperCase();
    final lat = double.tryParse((item['lat'] ?? '').toString());
    final lng = double.tryParse((item['lon'] ?? '').toString());
    if (city.isEmpty || countryCode.length != 2 || lat == null || lng == null) {
      continue;
    }
    final id = '${countryCode.toLowerCase()}-${city.toLowerCase()}';
    if (!seen.add(id)) continue;
    places.add(Place(id, city, countryCode, approximateCoordinate(lat),
        approximateCoordinate(lng)));
    if (places.length >= 6) break;
  }
  return places;
}
