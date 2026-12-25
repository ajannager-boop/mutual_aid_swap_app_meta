import 'package:shared_preferences/shared_preferences.dart';

/// Generous client-side burst limits. Without server functions a
/// hard server cap would need counter documents in every write
/// batch; these throttles plus Firestore field/size caps stop
/// casual spam while never bothering normal use.
class RateLimitWindow {
  final int maxEvents;
  final Duration window;
  const RateLimitWindow(this.maxEvents, this.window);

  bool allows(List<DateTime> events, DateTime now) =>
      events.where((e) => now.difference(e) < window).length < maxEvents;

  List<DateTime> pruned(List<DateTime> events, DateTime now) =>
      events.where((e) => now.difference(e) < window).toList();
}

const kListingLimit = RateLimitWindow(10, Duration(days: 1));
const kApplicationLimit = RateLimitWindow(30, Duration(days: 1));
const kMessageLimit = RateLimitWindow(120, Duration(hours: 1));

class RateLimiter {
  static Future<bool> tryAcquire(String key, RateLimitWindow limit) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      final raw = prefs.getStringList('rate_$key') ?? const [];
      final events = raw
          .map(DateTime.tryParse)
          .whereType<DateTime>()
          .toList();
      if (!limit.allows(events, now)) return false;
      final kept = limit.pruned(events, now)..add(now);
      await prefs.setStringList(
          'rate_$key', kept.map((e) => e.toIso8601String()).toList());
      return true;
    } catch (_) {
      return true; // never block the user on a storage hiccup
    }
  }
}
