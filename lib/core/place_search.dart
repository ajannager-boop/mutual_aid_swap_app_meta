import 'dart:convert';

import 'package:http/http.dart' as http;

import 'geo.dart';
import 'places.dart';

/// Worldwide place search via OpenStreetMap Nominatim: street,
/// neighbourhood, district and city names are all selectable
/// ("Kerkstraat, Eindhoven", "Strijp, Eindhoven", "Eindhoven").
///
/// Only the query the user types is sent; no account or device
/// identifiers. Results are reduced to area-level [Place]s: the
/// street/neighbourhood/district name the user picked, city,
/// country code and grid-snapped (~500 m) coordinates. House
/// numbers are never read or stored, so a street label shows the
/// street area only — the exact address stays in chat, shared by
/// choice. Nominatim usage policy: low volume, debounced by the
/// picker UI, fallback query variants spaced out below.
Future<List<Place>> searchPlaces(String query,
    {String languageCode = 'en', String cityHint = ''}) async {
  final q = query.trim();
  if (q.length < 3) return const [];
  var places = const <Place>[];
  final variants = placeSearchQueryVariants(q, cityHint: cityHint);
  for (var i = 0; i < variants.length; i++) {
    if (i > 0) {
      // Fallback variants only run when the plain query found no
      // strong match; keep Nominatim's 1 request/second policy.
      await Future<void>.delayed(const Duration(seconds: 1));
    }
    final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
      'q': variants[i],
      'format': 'jsonv2',
      'addressdetails': '1',
      'limit': '10',
      'accept-language': languageCode,
    });
    try {
      final response = await http.get(uri, headers: const {
        'User-Agent': 'com.nagerlabs.elver (Elver mutual aid app)',
      }).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        throw StateError('Place search failed: ${response.statusCode}');
      }
      places =
          parseNominatimResults(response.body, query: q, cityHint: cityHint);
    } catch (_) {
      // One slow/failed spelling must not sink the search: the
      // next variant may well answer. Only a total failure with
      // no results at all surfaces as an error below.
      if (i == variants.length - 1 && places.isEmpty) rethrow;
      continue;
    }
    if (hasStrongPlaceMatch(places, q)) break;
  }
  return places;
}

/// Query spellings to try, best first. Dutch street names often
/// carry an apostrophe people type differently: try as typed, then with the known city
/// appended, then apostrophe-free and apostrophe-d-dropped forms.
/// Pure and unit-tested.
List<String> placeSearchQueryVariants(String query, {String cityHint = ''}) {
  final q = query.trim();
  final bases = <String>[q];
  final noApostrophe = q.replaceAll(RegExp(r"['’`]"), '');
  if (noApostrophe != q) bases.add(noApostrophe);
  // Drop the d that follows an apostrophe (a common typing variant).
  final dDropped = q.replaceAll(RegExp(r"d['’`]", caseSensitive: false), '');
  if (dDropped != q && dDropped != noApostrophe) bases.add(dDropped);
  final variants = <String>[];
  void add(String v) {
    if (v.isNotEmpty && !variants.contains(v)) variants.add(v);
  }

  for (final base in bases) {
    add(base);
    final hint = cityHint.trim();
    if (hint.isNotEmpty &&
        !base.toLowerCase().contains(hint.toLowerCase()) &&
        !base.contains(',')) {
      add('$base, $hint');
    }
  }
  return variants.take(6).toList();
}

/// Apostrophe/diacritic/punctuation-insensitive name comparison
/// key, so apostrophe variants compare equal.
String normalizePlaceName(String value) {
  const diacritics = {
    'à': 'a',
    'á': 'a',
    'â': 'a',
    'ã': 'a',
    'ä': 'a',
    'å': 'a',
    'è': 'e',
    'é': 'e',
    'ê': 'e',
    'ë': 'e',
    'ì': 'i',
    'í': 'i',
    'î': 'i',
    'ï': 'i',
    'ı': 'i',
    'ò': 'o',
    'ó': 'o',
    'ô': 'o',
    'õ': 'o',
    'ö': 'o',
    'ù': 'u',
    'ú': 'u',
    'û': 'u',
    'ü': 'u',
    'ý': 'y',
    'ÿ': 'y',
    'ñ': 'n',
    'ç': 'c',
    'ş': 's',
    'ğ': 'g',
    'ß': 'ss',
    'æ': 'ae',
    'œ': 'oe',
    'ø': 'o',
    'đ': 'd',
    'ł': 'l',
  };
  final buffer = StringBuffer();
  for (final ch in value.toLowerCase().split('')) {
    final mapped = diacritics[ch] ?? ch;
    if (RegExp(r'[a-z0-9]').hasMatch(mapped)) buffer.write(mapped);
  }
  return buffer.toString();
}

/// True when a result's area or city name matches what the user
/// typed (apostrophe-insensitive, including the dropped-d form),
/// so fallback query variants can stop.
bool hasStrongPlaceMatch(List<Place> places, String query) {
  final wanted = {
    normalizePlaceName(query),
    normalizePlaceName(
        query.replaceAll(RegExp(r"d['’`]", caseSensitive: false), '')),
    // "Street, City" typed in full.
    normalizePlaceName(query.split(',').first),
  }..remove('');
  return places.any((p) =>
      wanted.contains(normalizePlaceName(p.neighborhood)) ||
      wanted.contains(normalizePlaceName(p.city)));
}

String _text(dynamic v) => (v ?? '').toString().trim();

/// Area hierarchy for one Nominatim result: the street when the
/// result is a street (or the user searched that street name),
/// else neighbourhood, else district/suburb. The result's own
/// name wins for area results — Nominatim's address block holds
/// the parents, so a suburb search ("Strijp") or neighbourhood
/// search has the area in `name`, not in `address`.
({String area, String kind}) _areaOf(
    Map item, Map address, String city, String query) {
  final name = _text(item['name']);
  final addressType = _text(item['addresstype']);
  final type = _text(item['type']);
  final cls = _text(item['class']);
  final road = _text(address['road']);
  String firstOf(List<String> keys) {
    for (final k in keys) {
      final v = _text(address[k]);
      if (v.isNotEmpty) return v;
    }
    return '';
  }

  final neighbourhood = firstOf(['neighbourhood', 'quarter', 'residential']);
  final district = firstOf(['suburb', 'city_district', 'district', 'borough']);

  final wanted = normalizePlaceName(query.split(',').first);
  bool matches(String v) =>
      v.isNotEmpty && wanted.isNotEmpty && normalizePlaceName(v) == wanted;

  final isStreet = addressType == 'road' || cls == 'highway';
  if (isStreet || matches(road)) {
    final street = road.isNotEmpty ? road : name;
    if (street.isNotEmpty && street != city) {
      return (area: street, kind: 'street');
    }
  }
  const neighbourhoodTypes = {'neighbourhood', 'quarter', 'residential'};
  const districtTypes = {
    'suburb',
    'city_district',
    'district',
    'borough',
    'hamlet',
  };
  if (neighbourhoodTypes.contains(addressType) ||
      neighbourhoodTypes.contains(type)) {
    if (name.isNotEmpty && name != city) {
      return (area: name, kind: 'neighbourhood');
    }
  }
  if (districtTypes.contains(addressType) || districtTypes.contains(type)) {
    // A smaller neighbourhood inside the district is the better
    // label when Nominatim knows one; otherwise the district
    // itself (Strijp, Woensel) is the selectable area.
    if (neighbourhood.isNotEmpty && neighbourhood != name) {
      return (area: neighbourhood, kind: 'neighbourhood');
    }
    if (name.isNotEmpty && name != city) {
      return (area: name, kind: 'district');
    }
  }
  if (matches(neighbourhood)) {
    return (area: neighbourhood, kind: 'neighbourhood');
  }
  if (matches(district)) return (area: district, kind: 'district');
  if (neighbourhood.isNotEmpty && neighbourhood != city) {
    return (area: neighbourhood, kind: 'neighbourhood');
  }
  if (district.isNotEmpty && district != city) {
    return (area: district, kind: 'district');
  }
  if (road.isNotEmpty && road != city) return (area: road, kind: 'street');
  return (area: '', kind: 'city');
}

Place? _placeFromItem(Map item, String query,
    {double? snappedLat, double? snappedLng}) {
  final address = item['address'];
  if (address is! Map) return null;
  var city = '';
  for (final k in ['city', 'town', 'village', 'municipality']) {
    city = _text(address[k]);
    if (city.isNotEmpty) break;
  }
  final countryCode = _text(address['country_code']).toUpperCase();
  final lat = snappedLat ?? double.tryParse(_text(item['lat']));
  final lng = snappedLng ?? double.tryParse(_text(item['lon']));
  if (city.isEmpty || countryCode.length != 2 || lat == null || lng == null) {
    return null;
  }
  final (:area, :kind) = _areaOf(item, address, city, query);
  final id = '${countryCode.toLowerCase()}-${normalizePlaceName(city)}'
      '${area.isEmpty ? '' : '-${normalizePlaceName(area)}'}';
  return Place(id, city, countryCode, approximateCoordinate(lat),
      approximateCoordinate(lng),
      neighborhood: area, areaKind: kind);
}

/// Pure parser, unit-tested with fixture JSON. Exact name matches
/// for the typed query rank first (street search surfaces the
/// street, neighbourhood search the neighbourhood, city search
/// the city); Nominatim's own order breaks ties.
List<Place> parseNominatimResults(String body,
    {String query = '', String cityHint = ''}) {
  final decoded = jsonDecode(body);
  if (decoded is! List) return const [];
  final seen = <String>{};
  final scored = <(int, int, Place)>[];
  final wanted = normalizePlaceName(query.split(',').first);
  var index = 0;
  for (final item in decoded) {
    index++;
    if (item is! Map) continue;
    final place = _placeFromItem(item, query);
    if (place == null || !seen.add(place.id)) continue;
    var score = 4;
    if (wanted.isNotEmpty) {
      if (normalizePlaceName(place.neighborhood) == wanted) {
        score = 0;
      } else if (normalizePlaceName(place.city) == wanted &&
          place.neighborhood.isEmpty) {
        score = 1;
      } else if (normalizePlaceName(place.city) == wanted) {
        score = 2;
      } else if (normalizePlaceName(place.neighborhood).contains(wanted) ||
          normalizePlaceName(place.city).contains(wanted)) {
        score = 3;
      }
    }
    // Same-named areas in the known city rank first.
    if (cityHint.isNotEmpty &&
        normalizePlaceName(place.city) == normalizePlaceName(cityHint)) {
      score -= 1;
    }
    scored.add((score, index, place));
  }
  scored.sort((a, b) {
    final byScore = a.$1.compareTo(b.$1);
    return byScore != 0 ? byScore : a.$2.compareTo(b.$2);
  });
  return scored.take(8).map((e) => e.$3).toList();
}

/// Reverse geocode for "Use my location": proposes the street
/// area + city for the user to confirm. Coordinates are snapped
/// to the ~500 m grid BEFORE the request, so neither Nominatim
/// nor storage ever sees the exact position; the stored place
/// keeps the snapped coordinates.
Future<Place?> reverseGeocodePlace(double latitude, double longitude,
    {String languageCode = 'en'}) async {
  final lat = approximateCoordinate(latitude);
  final lng = approximateCoordinate(longitude);
  final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
    'lat': '$lat',
    'lon': '$lng',
    'format': 'jsonv2',
    'addressdetails': '1',
    // Street level: address carries road + neighbourhood + city.
    'zoom': '17',
    'accept-language': languageCode,
  });
  final response = await http.get(uri, headers: const {
    'User-Agent': 'com.nagerlabs.elver (Elver mutual aid app)',
  }).timeout(const Duration(seconds: 10));
  if (response.statusCode != 200) {
    throw StateError('Reverse geocode failed: ${response.statusCode}');
  }
  return parseNominatimReverse(response.body,
      snappedLatitude: lat, snappedLongitude: lng);
}

/// Pure reverse parser: neighbourhood first ("Grasrijk, Eindhoven"),
/// then quarter, street area, district, then city alone. Never a
/// house number; coordinates are the snapped input, not the
/// result's exact point.
Place? parseNominatimReverse(String body,
    {required double snappedLatitude, required double snappedLongitude}) {
  final decoded = jsonDecode(body);
  if (decoded is! Map) return null;
  final address = decoded['address'];
  if (address is! Map) return null;
  final road = _text(address['road']);
  // Area hierarchy: neighbourhood (buurt, e.g. Grasrijk) beats
  // quarter (wijk, Meerhoven) beats the stadsdeel suburb
  // (Strijp) — the district alone mislabels where people live.
  // The street is only the fallback when Nominatim knows no
  // neighbourhood/quarter for the snapped point.
  final item = Map<String, dynamic>.from(decoded);
  final hasArea = ['neighbourhood', 'quarter', 'residential']
      .any((k) => _text(address[k]).isNotEmpty);
  item['addresstype'] = hasArea ? 'neighbourhood' : 'road';
  if (hasArea) item['name'] = '';
  return _placeFromItem(item, hasArea ? '' : road,
      snappedLat: snappedLatitude, snappedLng: snappedLongitude);
}
