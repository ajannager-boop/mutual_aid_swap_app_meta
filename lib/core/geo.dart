import 'dart:math' as math;

/// Great-circle distance in kilometres.
double haversineKm(double lat1, double lng1, double lat2, double lng2) {
  const earthKm = 6371.0;
  double rad(double deg) => deg * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  return earthKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

/// Deterministic approximate point around a city centre for map pins.
///
/// Listing coordinates are city-level, never a home address. Offsetting
/// each pin by a stable hash of the listing id keeps same-city pins
/// separable without implying an exact location.
({double lat, double lng}) approximatePoint(
  String seed,
  double lat,
  double lng,
) {
  var hash = 2166136261;
  for (final unit in seed.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0xffffffff;
  }
  final angle = (hash % 360) * math.pi / 180;
  final radiusKm = 0.4 + ((hash >> 9) % 100) / 100 * 1.6; // 0.4–2.0 km
  final dLat = radiusKm * math.cos(angle) / 111.32;
  final cosLat = math.cos(lat * math.pi / 180).abs().clamp(0.2, 1.0);
  final dLng = radiusKm * math.sin(angle) / (111.32 * cosLat);
  return (lat: lat + dLat, lng: lng + dLng);
}

/// Snaps a coordinate to a ~1 km grid (2 decimal places).
///
/// Privacy rule (Ercan, 2026-12-25): the app never stores or shows a
/// user's real location. Listings and profiles keep city-level,
/// grid-snapped coordinates only; the exact address is shared by the
/// user in chat if they choose. Applied at every write boundary
/// (place search results, listing create/update, profile save) so a
/// precise geocode can never leak into storage.
double approximateCoordinate(double value) =>
    (value * 100).roundToDouble() / 100;

double? approximateCoordinateOrNull(double? value) =>
    value == null ? null : approximateCoordinate(value);
