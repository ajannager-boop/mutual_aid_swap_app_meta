/// Firebase App Check configuration.
///
/// Android uses Play Integrity in release builds and the debug
/// provider in debug builds (its debug secret must be allowlisted in
/// Firebase Console → App Check → Android app → Manage debug tokens).
///
/// Web uses reCAPTCHA Enterprise (Google Cloud Fraud Defense). The site key is public (it ships in the web
/// bundle) and comes from Firebase Console → App Check → Web app.
/// Until it is filled in, web App Check stays inactive and the PWA
/// keeps working; enforcement must only be turned on after tokens are
/// verified in the App Check metrics for both apps.
abstract final class AppCheckConfig {
  static const String recaptchaEnterpriseSiteKey =
      '6LfBvlAuAAAAACng_tVaJtgkhQ3DzyNV3VrJnXkr';
}
