// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get commonSkip => 'Überspringen';

  @override
  String get commonNext => 'Weiter';

  @override
  String get commonGetStarted => 'Los geht’s';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get commonSend => 'Senden';

  @override
  String get commonOk => 'OK';

  @override
  String get onboarding1Title => 'Hilfe zu bitten ist einfach';

  @override
  String get onboarding1Body =>
      'Beschreibe, was du brauchst, wähle eine Kategorie und teile es. Menschen in deiner Nachbarschaft sehen dich.';

  @override
  String get onboarding2Title => 'Anbieten, matchen, einander helfen';

  @override
  String get onboarding2Body =>
      'Teile, was du anbieten kannst, vernetze dich rund um Anfragen und chatte sofort los.';

  @override
  String get onboarding3Title =>
      'Lass den Kreislauf der Freundlichkeit beginnen';

  @override
  String get onboarding3Body =>
      'Gewinne Vertrauen, indem du hilfst, und werde ein geschätzter Teil deiner Gemeinschaft.';

  @override
  String get loginWelcome => 'Willkommen zurück';

  @override
  String get loginSubtitle =>
      'Melde dich an, um Hilfegesuche in deiner Nähe zu entdecken.';

  @override
  String get email => 'E-Mail';

  @override
  String get password => 'Passwort';

  @override
  String get forgotPassword => 'Passwort vergessen';

  @override
  String get signIn => 'Anmelden';

  @override
  String get orDivider => 'oder';

  @override
  String get continueDemo => 'Als Demo fortfahren';

  @override
  String get noAccountSignUp => 'Noch kein Konto? Registrieren';

  @override
  String get demoLoginHint => 'Demo-Login: admin / admin';

  @override
  String get validEmailError => 'Gib eine gültige E-Mail ein';

  @override
  String get enterPasswordError => 'Gib dein Passwort ein';

  @override
  String get signInFailed =>
      'Anmeldung fehlgeschlagen. Prüfe deine Daten oder nutze den Demo-Modus.';

  @override
  String get passwordReset => 'Passwort zurücksetzen';

  @override
  String get passwordResetSent =>
      'Ein Link zum Zurücksetzen des Passworts wurde an deine E-Mail gesendet.';

  @override
  String get passwordResetFailed =>
      'Senden fehlgeschlagen. Wenn Firebase nicht verbunden ist, nutze den Demo-Modus.';

  @override
  String get navHome => 'Start';

  @override
  String get navMap => 'Karte';

  @override
  String get navConnections => 'Verbindungen';

  @override
  String get navProfile => 'Profil';

  @override
  String get addRequest => 'Anfrage hinzufügen';

  @override
  String get greeting => 'Hallo';

  @override
  String get greetingQuestion => 'Wem helfen wir heute?';

  @override
  String get searchRequestsHint => 'Anfragen suchen...';

  @override
  String get categoryAll => 'Alle';

  @override
  String get activeRequests => 'Aktive Anfragen';

  @override
  String get sortTooltip => 'Sortieren';

  @override
  String get demoMode => 'Demo-Modus';

  @override
  String nearMe(String location) {
    return 'In meiner Nähe · $location';
  }

  @override
  String get noRequestsFound => 'Keine passenden Anfragen';

  @override
  String get noRequestsHint =>
      'Versuche eine andere Kategorie oder füge eine neue Anfrage hinzu.';

  @override
  String get iCanHelp => 'Ich kann helfen';

  @override
  String get expired => 'Abgelaufen';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get darkTheme => 'Dunkles Design';

  @override
  String get language => 'Sprache';

  @override
  String get languageSystem => 'Systemsprache';

  @override
  String get selectLanguage => 'Sprache wählen';

  @override
  String get categoryFood => 'Essen';

  @override
  String get categoryCleaning => 'Reinigung';

  @override
  String get categoryHandcraft => 'Handarbeit';

  @override
  String get categoryRepair => 'Reparatur';

  @override
  String get categoryLessons => 'Nachhilfe';

  @override
  String get categoryShopping => 'Einkaufen';

  @override
  String get categoryCare => 'Betreuung';

  @override
  String get categoryOther => 'Sonstiges';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Tage',
      one: 'Noch 1 Tag',
    );
    return '$_temp0';
  }
}
