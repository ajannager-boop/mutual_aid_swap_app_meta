// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get commonSkip => 'Overslaan';

  @override
  String get commonNext => 'Volgende';

  @override
  String get commonGetStarted => 'Aan de slag';

  @override
  String get commonCancel => 'Annuleren';

  @override
  String get commonSend => 'Verzenden';

  @override
  String get commonOk => 'OK';

  @override
  String get onboarding1Title => 'Hulp vragen is makkelijk';

  @override
  String get onboarding1Body =>
      'Beschrijf wat je nodig hebt, kies een categorie en deel het. Mensen in je buurt zien je.';

  @override
  String get onboarding2Title => 'Bied aan, match, help elkaar';

  @override
  String get onboarding2Body =>
      'Plaats wat je kunt aanbieden, verbind je rond verzoeken en begin direct te chatten.';

  @override
  String get onboarding3Title => 'Laat de kring van vriendelijkheid beginnen';

  @override
  String get onboarding3Body =>
      'Verdien vertrouwen door te helpen en word een gewaardeerd deel van je gemeenschap.';

  @override
  String get loginWelcome => 'Welkom terug';

  @override
  String get loginSubtitle =>
      'Log in om hulpverzoeken in je buurt te ontdekken.';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Wachtwoord';

  @override
  String get forgotPassword => 'Wachtwoord vergeten';

  @override
  String get signIn => 'Inloggen';

  @override
  String get orDivider => 'of';

  @override
  String get continueDemo => 'Doorgaan als demo';

  @override
  String get noAccountSignUp => 'Nog geen account? Registreer';

  @override
  String get demoLoginHint => 'Demo-login: admin / admin';

  @override
  String get validEmailError => 'Voer een geldig e-mailadres in';

  @override
  String get enterPasswordError => 'Voer je wachtwoord in';

  @override
  String get signInFailed =>
      'Inloggen mislukt. Controleer je gegevens of gebruik de demomodus.';

  @override
  String get passwordReset => 'Wachtwoord resetten';

  @override
  String get passwordResetSent =>
      'Er is een link om je wachtwoord te resetten naar je e-mail gestuurd.';

  @override
  String get passwordResetFailed =>
      'Verzenden mislukt. Als Firebase niet is verbonden, gebruik dan de demomodus.';

  @override
  String get navHome => 'Home';

  @override
  String get navMap => 'Kaart';

  @override
  String get navConnections => 'Verbindingen';

  @override
  String get navProfile => 'Profiel';

  @override
  String get addRequest => 'Verzoek toevoegen';

  @override
  String get greeting => 'Hallo';

  @override
  String get greetingQuestion => 'Wie helpen we vandaag?';

  @override
  String get searchRequestsHint => 'Zoek verzoeken...';

  @override
  String get categoryAll => 'Alles';

  @override
  String get activeRequests => 'Actieve verzoeken';

  @override
  String get sortTooltip => 'Sorteren';

  @override
  String get demoMode => 'Demomodus';

  @override
  String nearMe(String location) {
    return 'Bij mij in de buurt · $location';
  }

  @override
  String get noRequestsFound => 'Geen passende verzoeken';

  @override
  String get noRequestsHint =>
      'Probeer een andere categorie of voeg een nieuw verzoek toe.';

  @override
  String get iCanHelp => 'Ik kan helpen';

  @override
  String get expired => 'Verlopen';

  @override
  String get settingsTitle => 'Instellingen';

  @override
  String get darkTheme => 'Donker thema';

  @override
  String get language => 'Taal';

  @override
  String get languageSystem => 'Systeemtaal';

  @override
  String get selectLanguage => 'Kies taal';

  @override
  String get categoryFood => 'Eten';

  @override
  String get categoryCleaning => 'Schoonmaak';

  @override
  String get categoryHandcraft => 'Handwerk';

  @override
  String get categoryRepair => 'Reparatie';

  @override
  String get categoryLessons => 'Lessen';

  @override
  String get categoryShopping => 'Boodschappen';

  @override
  String get categoryCare => 'Zorg';

  @override
  String get categoryOther => 'Overig';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nog $count dagen',
      one: 'Nog 1 dag',
    );
    return '$_temp0';
  }
}
