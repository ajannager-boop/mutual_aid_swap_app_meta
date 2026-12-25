/// Web OAuth client ID for Google sign-in on Android.
///
/// This is a public identifier (it ships in the app), not a secret.
/// It appears after enabling the Google provider in Firebase Console
/// (Authentication > Sign-in method > Google) — then either paste the
/// "Web client ID" here or re-download google-services.json, which
/// carries it as an oauth_client entry. Until then Android Google
/// sign-in reports that it is not enabled yet; the PWA uses Firebase's
/// popup flow and needs no client ID in code.
const String googleWebClientId = '';
