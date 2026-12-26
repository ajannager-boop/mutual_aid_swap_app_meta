import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';

/// Deep links to a single listing.
///
/// Share links look like
/// `https://paylas-yardimlasma.web.app/?listing=<id>` (see
/// listingShareUrl). On web the id arrives in [Uri.base]; on Android
/// the VIEW intent for that host is handed over by MainActivity via
/// the `paylas/deep_link` channel. The id is parked here until the
/// home feed has loaded, then the listing detail opens once.
/// Unknown ids are ignored gracefully by the consumer.
abstract final class DeepLink {
  static const _channel = MethodChannel('paylas/deep_link');

  /// Listing id waiting to be opened by the home screen, if any.
  static String? pendingListingId;

  /// Extracts the listing id from [uri], or null when there is none.
  ///
  /// Accepts the canonical `?listing=<id>` query parameter and, for
  /// hash-routed copies of the link, `#/?listing=<id>`. Blank or
  /// absurdly long values are rejected.
  static String? parseListingId(Uri uri) {
    var raw = uri.queryParameters['listing'];
    if ((raw == null || raw.trim().isEmpty) && uri.fragment.contains('?')) {
      raw = Uri.tryParse(uri.fragment)?.queryParameters['listing'];
    }
    final id = raw?.trim() ?? '';
    if (id.isEmpty || id.length > 200) return null;
    return id;
  }

  /// Captures the initial link at startup. Never throws: a missing
  /// channel (iOS, tests) or malformed URL just means no deep link.
  static Future<void> captureInitial() async {
    try {
      // Web: the PWA URL itself. Non-web Uri.base is a file path
      // with no query, so this is a harmless no-op there.
      pendingListingId = parseListingId(Uri.base);
      if (pendingListingId == null && !kIsWeb) {
        final initial = await _channel
            .invokeMethod<String>('getInitialLink')
            .timeout(const Duration(seconds: 2));
        if (initial != null) {
          pendingListingId = parseListingId(Uri.parse(initial));
        }
      }
    } catch (_) {
      // Deep linking is best-effort; the app must always open.
    }
  }
}
