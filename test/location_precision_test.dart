import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mutual_aid_swap_app/core/geo.dart';
import 'package:mutual_aid_swap_app/core/place_search.dart';
import 'package:mutual_aid_swap_app/core/places.dart';

void main() {
  group('neighbourhood-level approximate location', () {
    test('coordinates snap to the 0.005 degree (~500 m) grid', () {
      expect(approximateCoordinate(51.4416), 51.44);
      expect(approximateCoordinate(51.4431), 51.445);
      expect(approximateCoordinate(5.4697), 5.47);
      expect(approximateCoordinate(-0.1278), -0.13);
      // Legacy 2-decimal city coordinates stay valid on the grid.
      expect(approximateCoordinate(51.44), 51.44);
    });

    test('Nominatim suburb becomes the neighbourhood label', () {
      final body = jsonEncode([
        {
          'lat': '51.4431',
          'lon': '5.4620',
          'address': {
            'suburb': 'Strijp',
            'city': 'Eindhoven',
            'country_code': 'nl',
            'road': 'Strijpsestraat',
            'house_number': '42',
          },
        },
        {
          'lat': '51.4416',
          'lon': '5.4697',
          'address': {'city': 'Eindhoven', 'country_code': 'nl'},
        },
      ]);
      final places = parseNominatimResults(body);
      expect(places.length, 2);
      expect(places.first.neighborhood, 'Strijp');
      expect(places.first.areaLabel, 'Strijp, Eindhoven');
      expect(places.first.label, 'Strijp, Eindhoven, NL');
      expect(places.first.latitude, 51.445);
      expect(places.first.longitude, 5.46);
      // House number never surfaces anywhere.
      expect(places.first.label.contains('42'), isFalse);
      // City-only result keeps working (existing listings too).
      expect(places.last.neighborhood, '');
      expect(places.last.areaLabel, 'Eindhoven');
    });

    test('street name is only an area label when picked, no number', () {
      final body = jsonEncode([
        {
          'lat': '52.3676',
          'lon': '4.9041',
          'address': {
            'road': 'Herengracht',
            'house_number': '123',
            'city': 'Amsterdam',
            'country_code': 'nl',
          },
        },
      ]);
      final place = parseNominatimResults(body).single;
      expect(place.areaLabel, 'Herengracht, Amsterdam');
      expect(place.label.contains('123'), isFalse);
    });

    test('street result labels Street, City even with suburb parents', () {
      final body = jsonEncode([
        {
          'name': 'Lindelaan',
          'addresstype': 'road',
          'class': 'highway',
          'type': 'residential',
          'lat': '51.4431',
          'lon': '5.4020',
          'address': {
            'road': 'Lindelaan',
            'neighbourhood': 'Voorbeeldbuurt',
            'suburb': 'Strijp',
            'city': 'Eindhoven',
            'country_code': 'nl',
          },
        },
        {
          'name': 'Eindhoven',
          'addresstype': 'city',
          'lat': '51.4416',
          'lon': '5.4697',
          'address': {'city': 'Eindhoven', 'country_code': 'nl'},
        },
      ]);
      final places = parseNominatimResults(body, query: 'Lindelaan');
      expect(places.first.areaLabel, 'Lindelaan, Eindhoven');
      expect(places.first.isStreet, isTrue);
      expect(places.first.latitude, 51.445);
    });

    test('neighbourhood and district name results are selectable', () {
      final body = jsonEncode([
        {
          'name': 'Voorbeeldbuurt',
          'addresstype': 'neighbourhood',
          'type': 'neighbourhood',
          'lat': '51.4431',
          'lon': '5.4020',
          'address': {
            'suburb': 'Strijp',
            'city': 'Eindhoven',
            'country_code': 'nl',
          },
        },
        {
          'name': 'Woensel',
          'addresstype': 'city_district',
          'type': 'administrative',
          'lat': '51.4700',
          'lon': '5.4700',
          'address': {'city': 'Eindhoven', 'country_code': 'nl'},
        },
      ]);
      final buurt = parseNominatimResults(body, query: 'Voorbeeldbuurt');
      expect(buurt.first.areaLabel, 'Voorbeeldbuurt, Eindhoven');
      expect(buurt.first.areaKind, 'neighbourhood');
      final district = parseNominatimResults(body, query: 'Woensel');
      expect(district.first.areaLabel, 'Woensel, Eindhoven');
      expect(district.first.areaKind, 'district');
    });

    test('city search still ranks the city itself first', () {
      final body = jsonEncode([
        {
          'name': 'Strijp',
          'addresstype': 'suburb',
          'lat': '51.4431',
          'lon': '5.4620',
          'address': {'city': 'Eindhoven', 'country_code': 'nl'},
        },
        {
          'name': 'Eindhoven',
          'addresstype': 'city',
          'lat': '51.4416',
          'lon': '5.4697',
          'address': {'city': 'Eindhoven', 'country_code': 'nl'},
        },
      ]);
      final places = parseNominatimResults(body, query: 'Eindhoven');
      expect(places.first.areaLabel, 'Eindhoven');
    });

    test('apostrophe variants are generated for fuzzy street search', () {
      final variants =
          placeSearchQueryVariants("D'Hoeckstraat", cityHint: 'Eindhoven');
      expect(variants.first, "D'Hoeckstraat");
      expect(variants, contains("D'Hoeckstraat, Eindhoven"));
      expect(variants, contains('DHoeckstraat'));
      expect(variants, contains('Hoeckstraat'));
      expect(normalizePlaceName("D'Hoeckstraat"), 'dhoeckstraat');
      expect(
          hasStrongPlaceMatch(
              parseNominatimResults(
                  jsonEncode([
                    {
                      'name': 'Hoeckstraat',
                      'addresstype': 'road',
                      'lat': '51.4431',
                      'lon': '5.4020',
                      'address': {
                        'road': 'Hoeckstraat',
                        'city': 'Eindhoven',
                        'country_code': 'nl',
                      },
                    },
                  ]),
                  query: "D'Hoeckstraat"),
              "D'Hoeckstraat"),
          isTrue);
    });

    test('reverse geocode proposes neighbourhood, snapped, no number', () {
      final body = jsonEncode({
        'name': 'Lindelaan',
        'addresstype': 'road',
        'lat': '51.44319',
        'lon': '5.40201',
        'address': {
          'house_number': '42',
          'road': 'Lindelaan',
          'neighbourhood': 'Voorbeeldbuurt',
          'suburb': 'Strijp',
          'city': 'Eindhoven',
          'country_code': 'nl',
        },
      });
      final place = parseNominatimReverse(body,
          snappedLatitude: 51.445, snappedLongitude: 5.4)!;
      expect(place.areaLabel, 'Voorbeeldbuurt, Eindhoven');
      expect(place.areaKind, 'neighbourhood');
      expect(place.label.contains('42'), isFalse);
      expect(place.latitude, 51.445);
      expect(place.longitude, 5.4);
    });

    test('reverse geocode: buurt beats wijk and stadsdeel', () {
      // Real Nominatim hierarchy for western Eindhoven:
      // neighbourhood Grasrijk < quarter Meerhoven < suburb
      // Strijp. The label must be the buurt, not the stadsdeel.
      final body = jsonEncode({
        'name': 'Voorbeeldstraat',
        'addresstype': 'road',
        'lat': '51.4366',
        'lon': '5.4162',
        'address': {
          'road': 'Voorbeeldstraat',
          'neighbourhood': 'Grasrijk',
          'quarter': 'Meerhoven',
          'suburb': 'Strijp',
          'city': 'Eindhoven',
          'country_code': 'nl',
        },
      });
      final place = parseNominatimReverse(body,
          snappedLatitude: 51.44, snappedLongitude: 5.42)!;
      expect(place.areaLabel, 'Grasrijk, Eindhoven');
      expect(place.areaKind, 'neighbourhood');
    });

    test('stored neighbourhood label round-trips through placeFromStored', () {
      final place = placeFromStored(
        city: 'Eindhoven',
        countryCode: 'NL',
        latitude: 51.445,
        longitude: 5.46,
        label: 'Strijp, Eindhoven',
      );
      expect(place.neighborhood, 'Strijp');
      expect(place.areaLabel, 'Strijp, Eindhoven');
      final legacy = placeFromStored(
        city: 'Eindhoven',
        countryCode: 'NL',
        latitude: 51.44,
        longitude: 5.47,
        label: 'Eindhoven',
      );
      expect(legacy.neighborhood, '');
      expect(legacy.areaLabel, 'Eindhoven');
    });
  });
}
