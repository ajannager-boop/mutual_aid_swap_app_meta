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
  String get commonLoading => 'Wird geladen…';

  @override
  String get onboarding1Title => 'Hilfe zu bitten ist einfach';

  @override
  String get onboarding1Body =>
      'Beschreibe, was du brauchst, wähle eine Kategorie und teile es. Menschen in deiner Nachbarschaft sehen dich.';

  @override
  String get onboarding2Title => 'Anbieten, matchen, einander helfen';

  @override
  String get onboarding2Body =>
      'Teile, was du anbieten kannst, und zeige Interesse an Anfragen. Die Eigentümerin/der Eigentümer wählt, mit wem sie/er chattet, dann klärt ihr die Details gemeinsam.';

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
      'Melde dich an, um Anfragen und Angebote in deiner Nähe zu entdecken.';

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
  String get addRequest => 'Neue Anzeige';

  @override
  String get greeting => 'Hallo';

  @override
  String get greetingQuestion => 'Wem helfen wir heute?';

  @override
  String get searchRequestsHint => 'Anzeigen suchen...';

  @override
  String get categoryAll => 'Alle';

  @override
  String get activeRequests => 'Aktive Anzeigen';

  @override
  String get sortTooltip => 'Sortieren';

  @override
  String get demoMode => 'Demo-Modus';

  @override
  String nearMe(String location) {
    return 'In meiner Nähe · $location';
  }

  @override
  String get noRequestsFound => 'Keine passenden Anzeigen';

  @override
  String get noRequestsHint =>
      'Versuche eine andere Kategorie oder erstelle eine neue Anzeige.';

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
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Tage',
      one: 'Noch 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get commonSave => 'Speichern';

  @override
  String get commonDelete => 'Löschen';

  @override
  String get commonEdit => 'Bearbeiten';

  @override
  String get commonClose => 'Schließen';

  @override
  String get commonReject => 'Ablehnen';

  @override
  String get commonComplete => 'Abschließen';

  @override
  String get commonGiveUp => 'Abbrechen';

  @override
  String get fullName => 'Vollständiger Name';

  @override
  String get enterYourName => 'Gib deinen Namen ein';

  @override
  String get location => 'Standort';

  @override
  String get category => 'Kategorie';

  @override
  String get userFallback => 'Nutzer';

  @override
  String get requestFallback => 'Anfrage';

  @override
  String get signUp => 'Registrieren';

  @override
  String get signUpTitle => 'Mach mit';

  @override
  String get signUpSubtitle =>
      'Bitte um Hilfe, hilf anderen, gewinne Vertrauen.';

  @override
  String get createAccount => 'Konto erstellen';

  @override
  String get signUpFailed =>
      'Registrierung fehlgeschlagen. Wenn Firebase nicht verbunden ist, nutze den Demo-Modus.';

  @override
  String get signUpNote =>
      'Deine E-Mail bleibt privat. Sie wird nie in deinem öffentlichen Profil angezeigt.';

  @override
  String get newRequestTitle => 'Neue Anfrage erstellen';

  @override
  String get requestTitleLabel => 'Titel';

  @override
  String get requestDescriptionLabel => 'Beschreibung';

  @override
  String get eventDateInTextHint =>
      'Treffen oder Veranstaltung? Schreib Datum und Uhrzeit hier in den Text.';

  @override
  String get rewardNoteLabel => 'Gegenleistung (optional)';

  @override
  String get durationLabel => 'Dauer';

  @override
  String get create => 'Erstellen';

  @override
  String saveError(String error) {
    return 'Speicherfehler: $error';
  }

  @override
  String get requestedBy => 'Angefragt von';

  @override
  String get inReturn => 'Gegenleistung';

  @override
  String get deadline => 'Frist';

  @override
  String get appTagline => 'Freundlichkeit wächst, wenn man sie teilt';

  @override
  String get completeHelpTitle => 'Hilfe abschließen';

  @override
  String get howWasExperience => 'Wie war deine Erfahrung? Gib eine Bewertung:';

  @override
  String get completeAndRateTooltip => 'Abschließen und bewerten';

  @override
  String get completed => 'Abgeschlossen';

  @override
  String get noMessagesYet => 'Noch keine Nachrichten — schreib die erste';

  @override
  String get writeMessageHint => 'Nachricht schreiben...';

  @override
  String get connectionCompletedThanks => 'Verbindung abgeschlossen. Danke!';

  @override
  String get ownListingHint => 'Das ist deine eigene Anzeige';

  @override
  String get ownListingManage => 'In Meine Anzeigen verwalten';

  @override
  String get reviewInterest => 'Interesse ansehen';

  @override
  String get myRequests => 'Meine Anzeigen';

  @override
  String get noRequestsYet => 'Noch keine Anzeigen';

  @override
  String get noRequestsYetHint =>
      'Starte mit „Neue Anzeige\" auf dem Startbildschirm.';

  @override
  String get deleteRequestTitle => 'Diese Anfrage löschen?';

  @override
  String deleteRequestBody(String title) {
    return '„$title\" wird dauerhaft gelöscht.';
  }

  @override
  String get connectionAcceptedTitle => 'Verbindung angenommen';

  @override
  String get connectionRejectedTitle => 'Verbindung abgelehnt';

  @override
  String get statusOpen => 'Offen';

  @override
  String get statusClosed => 'Geschlossen';

  @override
  String get statusPending => 'Ausstehend';

  @override
  String get statusActive => 'Aktiv';

  @override
  String get statusRejected => 'Abgelehnt';

  @override
  String get notifications => 'Benachrichtigungen';

  @override
  String get noNotifications => 'Noch keine Benachrichtigungen';

  @override
  String get noNotificationsHint =>
      'Aktivitäten zu Anfragen und Verbindungen erscheinen hier.';

  @override
  String get timeNow => 'jetzt';

  @override
  String minutesAgo(int count) {
    return 'vor $count Min.';
  }

  @override
  String hoursAgo(int count) {
    return 'vor $count Std.';
  }

  @override
  String daysAgo(int count) {
    return 'vor $count T.';
  }

  @override
  String get editProfile => 'Profil bearbeiten';

  @override
  String get skillsLabel => 'Fähigkeiten / was du anbieten kannst';

  @override
  String get couldNotSaveRetry =>
      'Speichern fehlgeschlagen, bitte erneut versuchen.';

  @override
  String get interestSavedSnack =>
      'Interesse gespeichert — zum Tab Verbindungen hinzugefügt.';

  @override
  String get interestFailedSnack =>
      'Interesse konnte nicht gespeichert werden, bitte erneut versuchen.';

  @override
  String get requestNoLongerAvailable =>
      'Diese Anfrage ist nicht mehr verfügbar.';

  @override
  String openRequestsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count offene Anzeigen',
      one: '1 offene Anzeige',
    );
    return '$_temp0';
  }

  @override
  String get sortNewest => 'Neueste';

  @override
  String get sortEndingSoon => 'Endet bald';

  @override
  String get nearbyRequests => 'Anfragen in der Nähe';

  @override
  String get nearbyRequestsHint =>
      'Gesuche und Angebote in deiner Nähe. Pins zeigen das ungefähre Gebiet, keine genaue Adresse.';

  @override
  String get connectionsSubtitle =>
      'Anfragen, für die du dich interessierst, und ihr Status';

  @override
  String get noConnectionsYet => 'Noch keine Verbindungen';

  @override
  String get noConnectionsHint =>
      'Wenn du bei einer Anfrage auf „Ich kann helfen\" tippst, erscheint sie hier.';

  @override
  String get chat => 'Chat';

  @override
  String get statInterests => 'Interessen';

  @override
  String get statHelps => 'Hilfen';

  @override
  String get statRating => 'Bewertung';

  @override
  String get logOut => 'Abmelden';

  @override
  String get deleteAccountTitle => 'Konto löschen?';

  @override
  String get deleteAccountBody =>
      'Dein Konto, Profil, deine Inserate, Bewerbungen und gesendeten Nachrichten werden dauerhaft gelöscht. Gemeinschaften, die dir gehören, gehen an den am längsten dienenden Moderator oder das am längsten dienende Mitglied über (oder werden gelöscht, wenn du ihr einziges Mitglied bist). Bewertungen, die andere dir gegeben haben, können ohne dein Profil bestehen bleiben. Dies kann nicht rückgängig gemacht werden.';

  @override
  String get deleteMyAccount => 'Mein Konto löschen';

  @override
  String get cannotBeUndone => 'Das kann nicht rückgängig gemacht werden';

  @override
  String get privacyPolicy => 'Datenschutz';

  @override
  String get privacySubtitle => 'Wie werden deine Daten verwendet?';

  @override
  String get privacyBody =>
      'Im Demo-Modus bleibt alles auf deinem Gerät und nichts wird an einen Server gesendet.\n\nMit einem Konto werden deine Daten in Google Firebase (Auth + Firestore) gespeichert. Deine E-Mail ist privat und nie auf deinem öffentlichen Profil sichtbar; gezeigt wird nur ein ungefähres Stadtteilgebiet, nie eine genaue Adresse oder Hausnummer — teile sie nur im Chat, wenn du möchtest.\n\nAngebote und Nachrichten anderer werden, wo unterstützt, auf deinem Gerät übersetzt. Deine Daten liegen in deinem Konto. Du kannst dein Konto in den Einstellungen löschen; die Löschung entfernt dein Profil, deine Angebote, Bewerbungen und gesendeten Nachrichten.';

  @override
  String get helpFaq => 'Hilfe & FAQ';

  @override
  String get helpFaqSubtitle => 'Häufige Fragen';

  @override
  String get helpFaqBody =>
      '• Wie erstelle ich ein Angebot? Nutze „Neues Angebot“ auf dem Startbildschirm.\n• Was macht „Ich kann helfen“? Es sendet dein Interesse (mit optionaler Vorstellung). Die Eigentümerin/der Eigentümer kann mit einigen Personen chatten und wählt dann, wer den Platz bekommt — verfolge den Status unter Verbindungen.\n• Gruppe voll? Du kommst auf die Warteliste; die Organisation kann dich kontaktieren, wenn ein Platz frei wird.\n• Wie schließe ich eine Hilfe ab? Tippe im Chat auf Abschließen; Bewerten ist optional.\n• Warum ist mein Standort ungefähr? Öffentlich ist nur dein Stadtteilgebiet. Teile eine genaue Adresse nur im Chat, wenn du möchtest.\n• Was ist der Demo-Modus? Beispieldaten nur auf deinem Gerät; erstelle ein Konto, um dich wirklich zu verbinden.';

  @override
  String get aboutApp => 'Über die App';

  @override
  String get aboutBody =>
      'Elver — Hilf mit, gleich in der Nähe\n\nEine Plattform für gegenseitige Hilfe in der Nachbarschaft. Bitte um Hilfe, biete an, was du kannst, und lass Freundlichkeit wachsen, wenn man sie teilt.';

  @override
  String durationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get kindRequest => 'Ich brauche Hilfe';

  @override
  String get kindOffer => 'Ich kann anbieten';

  @override
  String get badgeRequest => 'Anfrage';

  @override
  String get badgeOffer => 'Angebot';

  @override
  String get filterRequests => 'Anfragen';

  @override
  String get filterOffers => 'Angebote';

  @override
  String get newOfferTitle => 'Angebot erstellen';

  @override
  String get editListingTitle => 'Anzeige bearbeiten';

  @override
  String get iAmInterested => 'Ich habe Interesse';

  @override
  String get offeredBy => 'Angeboten von';

  @override
  String get matchesYourSkills => 'Passt zu deinen Fähigkeiten';

  @override
  String get matchesYourRequest => 'Passt zu deiner Anfrage';

  @override
  String get report => 'Melden';

  @override
  String get blockUser => 'Nutzer blockieren';

  @override
  String get unblock => 'Entsperren';

  @override
  String get blockedUsers => 'Blockierte Nutzer';

  @override
  String get noBlockedUsers => 'Du hast niemanden blockiert.';

  @override
  String get reportListingTitle => 'Diese Anzeige melden';

  @override
  String get reportReasonSpam => 'Spam oder Betrug';

  @override
  String get reportReasonInappropriate => 'Unangemessener Inhalt';

  @override
  String get reportReasonSafety => 'Sicherheitsbedenken';

  @override
  String get reportReasonOther => 'Sonstiges';

  @override
  String get reportSent =>
      'Danke, deine Meldung wurde gesendet. Wir prüfen sie.';

  @override
  String blockConfirmTitle(String name) {
    return '$name blockieren?';
  }

  @override
  String get blockConfirmBody =>
      'Du siehst ihre Anzeigen nicht mehr. Du kannst die Blockierung später in den Einstellungen aufheben.';

  @override
  String get userBlocked =>
      'Nutzer blockiert. Seine Anzeigen sind ausgeblendet.';

  @override
  String get safetyTipsTitle => 'Bleib sicher';

  @override
  String get safetyTipsBody =>
      'Einträge zeigen nur eine ungefähre Gegend. Triff dich wenn möglich zuerst an einem öffentlichen Ort, sag jemandem, wohin du gehst, und teile deine genaue Adresse nur im Chat, nachdem ihr euch geeinigt habt und es sich gut anfühlt. Teile niemals Zahlungsdaten.';

  @override
  String get waitingForAcceptance => 'Warten';

  @override
  String get passwordTooShort => 'Mindestens 6 Zeichen';

  @override
  String get signInRequired => 'Bitte melde dich erneut an, um fortzufahren.';

  @override
  String get notifApplicationReceivedTitle => 'Neues Interesse';

  @override
  String notifApplicationReceivedBody(String actor, String listing) {
    return '$actor interessiert sich für „$listing“.';
  }

  @override
  String get notifApplicationAcceptedTitle => 'Interesse angenommen';

  @override
  String notifApplicationAcceptedBody(String listing) {
    return 'Dein Interesse an „$listing“ wurde angenommen. Du kannst jetzt chatten.';
  }

  @override
  String get notifApplicationRejectedTitle => 'Interesse abgelehnt';

  @override
  String notifApplicationRejectedBody(String listing) {
    return 'Dein Interesse an „$listing“ wurde diesmal abgelehnt.';
  }

  @override
  String get notifMessageReceivedTitle => 'Neue Nachricht';

  @override
  String notifMessageReceivedBody(String actor, String listing) {
    return '$actor hat dir eine Nachricht zu „$listing“ geschickt.';
  }

  @override
  String get notifHelpCompletedTitle => 'Hilfe abgeschlossen';

  @override
  String notifHelpCompletedBody(String actor, String listing, int stars) {
    return '$actor hat „$listing“ als abgeschlossen markiert und $stars Sterne vergeben.';
  }

  @override
  String get mapApproximateArea => 'Ungefähres Gebiet';

  @override
  String get mapNoListings => 'Noch keine Einträge auf der Karte';

  @override
  String mapListingsCount(int count) {
    return '$count Einträge';
  }

  @override
  String mapDistanceKm(String km) {
    return '$km km entfernt';
  }

  @override
  String get mapYourArea => 'Dein Gebiet';

  @override
  String get sortDistance => 'Nächste zuerst';

  @override
  String get recentSearches => 'Letzte Suchen';

  @override
  String get clearRecentSearches => 'Letzte löschen';

  @override
  String get clearAllFilters => 'Alle Filter löschen';

  @override
  String get similarListings => 'Ähnliche Anzeigen';

  @override
  String get shareListing => 'Anzeige teilen';

  @override
  String get listingLinkCopied => 'Anzeigenlink kopiert';

  @override
  String get radiusAll => 'Beliebige Entfernung';

  @override
  String radiusKm(int km) {
    return '$km km';
  }

  @override
  String get verifyEmailTitle => 'E-Mail bestätigen';

  @override
  String get verifyEmailBody =>
      'Bestätige deine E-Mail, um Vertrauen aufzubauen und ein Verifizierungsabzeichen für deine Einträge zu erhalten.';

  @override
  String get verifyEmailResend => 'E-Mail erneut senden';

  @override
  String get verifyEmailCheck => 'Ich habe bestätigt';

  @override
  String get verifyEmailSent =>
      'Bestätigungs-E-Mail gesendet. Prüfe dein Postfach.';

  @override
  String get verifyEmailDone => 'E-Mail bestätigt. Danke!';

  @override
  String get verifyEmailPending =>
      'Noch nicht bestätigt. Öffne den Link in deiner E-Mail und versuche es erneut.';

  @override
  String get verifiedBadge => 'Bestätigte E-Mail';

  @override
  String get profileCompleteTitle => 'Profil vervollständigen';

  @override
  String get profileCompleteBody =>
      'Füge deine Stadt und Fähigkeiten hinzu, damit Nachbarn dich finden und dir vertrauen können.';

  @override
  String get profileCompleteAction => 'Profil bearbeiten';

  @override
  String get placeSearchHint => 'Straße, Viertel oder Stadt suchen';

  @override
  String get placeSearchEmpty =>
      'Kein Ort gefunden. Versuche eine andere Schreibweise.';

  @override
  String get placeSearchFailed =>
      'Ortssuche nicht verfügbar. Prüfe deine Verbindung.';

  @override
  String get locationPrivacyNote =>
      'Öffentlich sichtbar sind nur dein Straßenbereich, Viertel und deine Stadt — niemals Hausnummer oder genaue Adresse. Teile deine genaue Adresse nur im Chat, wenn du möchtest.';

  @override
  String get useMyLocation => 'Meinen Standort verwenden';

  @override
  String get locatingArea => 'Dein Bereich wird gesucht…';

  @override
  String get detectedAreaTitle => 'Erkannter Bereich';

  @override
  String get useDetectedArea => 'Diesen Bereich verwenden';

  @override
  String get locationDenied =>
      'Standortberechtigung abgelehnt. Suche stattdessen deine Straße oder dein Viertel.';

  @override
  String get locationUnavailable =>
      'Standort gerade nicht verfügbar. Suche stattdessen deine Straße oder dein Viertel.';

  @override
  String get showOriginal => 'Original';

  @override
  String get showTranslation => 'Übersetzung';

  @override
  String get translating => 'Übersetzen…';

  @override
  String get settingsTranslateMessages => 'Eingehende Nachrichten übersetzen';

  @override
  String get settingsTranslateSubtitle =>
      'Wird auf deinem Gerät in die App-Sprache übersetzt. Tippe bei einer Nachricht auf „Original“, um den geschriebenen Text zu sehen.';

  @override
  String get continueWithGoogle => 'Mit Google fortfahren';

  @override
  String get googleNotEnabled =>
      'Google-Anmeldung ist noch nicht aktiviert. Bitte nutze vorerst E-Mail.';

  @override
  String get accountExistsDifferent =>
      'Es gibt bereits ein Konto mit dieser E-Mail über eine andere Anmeldemethode. Melde dich zuerst mit deinem Passwort an.';

  @override
  String get deleteAccountFailed =>
      'Konto konnte nicht gelöscht werden. Bitte versuche es erneut.';

  @override
  String get deleteNeedsRelogin =>
      'Melde dich aus Sicherheitsgründen ab und wieder an und lösche dein Konto dann sofort.';

  @override
  String listingsWithinKm(int count, int km) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Anzeigen innerhalb von $km km',
      one: '1 Anzeige innerhalb von $km km',
    );
    return '$_temp0';
  }

  @override
  String get republish => 'Erneut veröffentlichen';

  @override
  String incomingInterests(int count) {
    return 'Eingegangene Interessen ($count)';
  }

  @override
  String get myOffersTab => 'Meine Angebote';

  @override
  String get myRequestsTab => 'Meine Gesuche';

  @override
  String get activeTab => 'Aktiv';

  @override
  String get notifListingExpiredTitle => 'Anzeige abgelaufen';

  @override
  String notifListingExpiredBody(String listing) {
    return '„$listing“ ist abgelaufen und jetzt inaktiv. Tippen, um erneut zu veröffentlichen.';
  }

  @override
  String get cat_home_repair => 'Haus & Reparaturen';

  @override
  String get cat_cleaning => 'Reinigung & Haushalt';

  @override
  String get cat_food => 'Essen';

  @override
  String get cat_care => 'Betreuung & Begleitung';

  @override
  String get cat_education => 'Bildung & Sprache';

  @override
  String get cat_tech => 'Technik';

  @override
  String get cat_transport => 'Transport & Umzug';

  @override
  String get cat_vehicle => 'Auto & Fahrrad';

  @override
  String get cat_official => 'Behörden & Dolmetschen';

  @override
  String get cat_crafts => 'Handarbeit & Herstellung';

  @override
  String get cat_social => 'Sport & Geselligkeit';

  @override
  String get cat_other => 'Sonstiges';

  @override
  String get skill_electrical => 'Elektrik';

  @override
  String get skill_plumbing => 'Sanitär';

  @override
  String get skill_painting => 'Streichen';

  @override
  String get skill_furniture_assembly => 'Möbelmontage';

  @override
  String get skill_carpentry => 'Schreinerei';

  @override
  String get skill_locks => 'Schlösser & Schlüssel';

  @override
  String get skill_garden => 'Gartenarbeit';

  @override
  String get skill_small_repairs => 'Kleine Reparaturen';

  @override
  String get skill_home_cleaning => 'Wohnungsreinigung';

  @override
  String get skill_ironing => 'Bügeln';

  @override
  String get skill_windows => 'Fenster putzen';

  @override
  String get skill_moving_help => 'Umzugshilfe';

  @override
  String get skill_organizing => 'Zuhause ordnen';

  @override
  String get skill_laundry => 'Wäsche';

  @override
  String get skill_home_cooking => 'Hausmannskost';

  @override
  String get skill_baking => 'Backen & Gebäck';

  @override
  String get skill_grocery_shopping => 'Einkaufen';

  @override
  String get skill_meal_delivery => 'Essenslieferung';

  @override
  String get skill_special_diet => 'Diätgerichte';

  @override
  String get skill_childcare => 'Kinderbetreuung';

  @override
  String get skill_elderly_companion => 'Seniorenbegleitung';

  @override
  String get skill_patient_visit => 'Krankenbesuch';

  @override
  String get skill_pet_care => 'Tierbetreuung';

  @override
  String get skill_plant_watering => 'Pflanzen gießen';

  @override
  String get skill_house_sitting => 'Haussitting';

  @override
  String get skill_math => 'Mathematik';

  @override
  String get skill_science => 'Naturwissenschaften';

  @override
  String get skill_homework => 'Hausaufgabenhilfe';

  @override
  String get skill_exam_prep => 'Prüfungsvorbereitung';

  @override
  String get skill_english => 'Englisch';

  @override
  String get skill_turkish => 'Türkisch';

  @override
  String get skill_dutch => 'Niederländisch';

  @override
  String get skill_german => 'Deutsch';

  @override
  String get skill_conversation_practice => 'Konversationsübung';

  @override
  String get skill_music => 'Musikinstrument';

  @override
  String get skill_phone_computer_help => 'Handy- / Computerhilfe';

  @override
  String get skill_internet_setup => 'Internet einrichten';

  @override
  String get skill_software => 'Software';

  @override
  String get skill_website => 'Webseite';

  @override
  String get skill_photo_video => 'Foto / Video';

  @override
  String get skill_cv_documents => 'Lebenslauf & Dokumente';

  @override
  String get skill_car_transport => 'Transport mit Auto';

  @override
  String get skill_airport_ride => 'Flughafenfahrt';

  @override
  String get skill_heavy_lifting => 'Tragehilfe';

  @override
  String get skill_moving_transport => 'Umzugstransport';

  @override
  String get skill_bike_delivery => 'Fahrradlieferung';

  @override
  String get skill_bike_repair => 'Fahrradreparatur';

  @override
  String get skill_tire_change => 'Reifenwechsel';

  @override
  String get skill_jump_start => 'Starthilfe';

  @override
  String get skill_car_maintenance => 'Kleine Autowartung';

  @override
  String get skill_form_filling => 'Formulare ausfüllen';

  @override
  String get skill_letter_reading => 'Briefe lesen/erklären';

  @override
  String get skill_interpreting => 'Dolmetschen';

  @override
  String get skill_appointment_companion => 'Begleitung zu Terminen';

  @override
  String get skill_application_help => 'Antragshilfe';

  @override
  String get skill_sewing => 'Nähen';

  @override
  String get skill_clothing_repair => 'Kleidung reparieren';

  @override
  String get skill_knitting => 'Stricken';

  @override
  String get skill_woodwork => 'Holzarbeiten';

  @override
  String get skill_handmade_gifts => 'Handgemachte Geschenke';

  @override
  String get skill_walking_buddy => 'Spazierpartner';

  @override
  String get skill_running => 'Laufen';

  @override
  String get skill_cycling_tour => 'Radtour';

  @override
  String get skill_yoga => 'Yoga';

  @override
  String get skill_board_games => 'Brett- / Kartenspiele';

  @override
  String get skill_chat_companion => 'Gesprächspartner';

  @override
  String get bioLabel => 'Über mich';

  @override
  String get bioHint => 'Ein bis zwei Sätze über dich (optional)';

  @override
  String get languagesLabel => 'Sprachen, die ich spreche';

  @override
  String memberSince(String date) {
    return 'Mitglied seit $date';
  }

  @override
  String get reviewsLabel => 'Bewertungen';

  @override
  String get noReviewsYet => 'Noch keine Bewertungen';

  @override
  String get activeListingsLabel => 'Aktive Anzeigen';

  @override
  String get completedHelpsLabel => 'Abgeschlossene Hilfen';

  @override
  String get subCategoryLabel => 'Genauer (optional)';

  @override
  String get skillsHint =>
      'Bis zu 12 auswählen. Sichtbar auf deinem öffentlichen Profil.';

  @override
  String get ratingCommentHint => 'Kurzen Kommentar hinzufügen (optional)';

  @override
  String get viewProfile => 'Profil ansehen';

  @override
  String get noActiveListings => 'Keine aktiven Anzeigen';

  @override
  String get groupActivity => 'Gruppenaktivität';

  @override
  String get groupActivityHint =>
      'Ausgewählte Teilnehmende teilen einen Gruppenchat und schließen gemeinsam ab. Die Kapazität ist getrennt: Viele Helfende können auch einzeln arbeiten.';

  @override
  String get groupChat => 'Gruppenchat';

  @override
  String spotsUpTo(int count) {
    return 'Bis zu $count Personen';
  }

  @override
  String participantsOf(int count, int capacity) {
    return '$count/$capacity Teilnehmer';
  }

  @override
  String get groupFull => 'Gruppe ist voll';

  @override
  String get joinGroup => 'Teilnahme anfragen';

  @override
  String get settingsAccount => 'Konto';

  @override
  String get settingsPreferences => 'Einstellungen';

  @override
  String get settingsPrivacySafety => 'Datenschutz & Sicherheit';

  @override
  String get settingsHelp => 'Hilfe & Über';

  @override
  String get joinWaitlist => 'Auf Warteliste';

  @override
  String get waitlisted => 'Auf Warteliste';

  @override
  String get waitlistSnack =>
      'Du bist auf der Warteliste. Wenn ein Platz frei wird, kann die Organisation dich von dort kontaktieren.';

  @override
  String get members => 'Mitglieder';

  @override
  String get organizer => 'Organisator';

  @override
  String get removeParticipant => 'Aus Gruppe entfernen';

  @override
  String removeParticipantBody(String name) {
    return '$name aus dieser Gruppe entfernen? Der Zugang zum Gruppenchat geht verloren.';
  }

  @override
  String get participantRemovedSnack => 'Teilnehmer entfernt.';

  @override
  String get cancelEvent => 'Veranstaltung absagen';

  @override
  String get cancelEventBody =>
      'Diese Veranstaltung absagen? Alle Teilnehmer werden benachrichtigt.';

  @override
  String get eventCancelledSnack =>
      'Veranstaltung abgesagt, Teilnehmer benachrichtigt.';

  @override
  String get notifGroupMessageTitle => 'Neue Gruppennachricht';

  @override
  String notifGroupMessageBody(String actor, String title) {
    return '$actor schrieb in $title.';
  }

  @override
  String get notifEventCancelledTitle => 'Veranstaltung abgesagt';

  @override
  String notifEventCancelledBody(String title) {
    return '$title wurde vom Organisator abgesagt.';
  }

  @override
  String get notifParticipantRemovedTitle => 'Aus Gruppe entfernt';

  @override
  String notifParticipantRemovedBody(String title) {
    return 'Du wurdest aus $title entfernt.';
  }

  @override
  String get addPhoto => 'Foto hinzufügen';

  @override
  String get changePhoto => 'Foto ändern';

  @override
  String get removePhoto => 'Entfernen';

  @override
  String get photoTooLarge =>
      'Foto ist selbst nach Komprimierung zu groß. Versuche ein anderes.';

  @override
  String get signInWrongCredentials => 'E-Mail oder Passwort ist falsch.';

  @override
  String get signInTooManyAttempts =>
      'Zu viele Versuche. Warte ein paar Minuten und versuche es erneut.';

  @override
  String get signInNetworkError =>
      'Netzwerkfehler. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get moderation => 'Moderation';

  @override
  String get moderationSubtitle =>
      'Meldungen prüfen, Anzeigen löschen, Nutzer sperren';

  @override
  String get noReports => 'Keine Meldungen hier.';

  @override
  String get reportsOpen => 'Offen';

  @override
  String get reportsAll => 'Alle';

  @override
  String get markReviewed => 'Als geprüft markieren';

  @override
  String get dismissReport => 'Verwerfen';

  @override
  String get deleteListing => 'Anzeige löschen';

  @override
  String get deleteReportedContent => 'Gemeldeten Inhalt löschen';

  @override
  String get deleteReportedContentBody =>
      'Der gemeldete Inhalt wird endgültig gelöscht.';

  @override
  String get reportedContentDeleted => 'Gemeldeter Inhalt gelöscht.';

  @override
  String get deleteListingBody =>
      'Diese Anzeige und ihr Foto werden dauerhaft gelöscht.';

  @override
  String get banUser => 'Nutzer sperren';

  @override
  String banUserBody(String name) {
    return '$name kann keine Anzeigen mehr erstellen, sich bewerben oder Nachrichten senden.';
  }

  @override
  String get unbanUser => 'Sperre aufheben';

  @override
  String get userBanned => 'Nutzer gesperrt.';

  @override
  String get userUnbanned => 'Sperre aufgehoben.';

  @override
  String get listingDeleted => 'Anzeige gelöscht.';

  @override
  String reportedBy(String name) {
    return 'Gemeldet von $name';
  }

  @override
  String reportOwner(String name) {
    return 'Anzeigenbesitzer: $name';
  }

  @override
  String get statusReviewed => 'Geprüft';

  @override
  String get statusDismissed => 'Verworfen';

  @override
  String get completeEvent => 'Veranstaltung abschließen';

  @override
  String get rateParticipants => 'Teilnehmende bewerten';

  @override
  String get rateOrganizer => 'Organisator bewerten';

  @override
  String get submitRatings => 'Bewertungen senden';

  @override
  String get ratingsSent => 'Danke, deine Bewertungen wurden gespeichert.';

  @override
  String get eventCompletedSnack =>
      'Veranstaltung abgeschlossen. Du kannst Teilnehmende jetzt bewerten.';

  @override
  String get notifEventCompletedTitle => 'Veranstaltung abgeschlossen';

  @override
  String notifEventCompletedBody(String title) {
    return '\"$title\" ist abgeschlossen. Du kannst den Organisator im Gruppenchat bewerten.';
  }

  @override
  String get tapStarsHint =>
      'Tippe für jede Person auf die Sterne und sende dann.';

  @override
  String get viewListing => 'Anzeige ansehen';

  @override
  String get introTitle => 'Stell dich vor';

  @override
  String get introHint =>
      'Optional: Wann hast du Zeit, was kannst du mitbringen?';

  @override
  String get sendInterest => 'Interesse senden';

  @override
  String get startChat => 'Chat starten';

  @override
  String get selectPerson => 'Auswählen';

  @override
  String get selectedSnack => 'Ausgewählt. Andere stehen auf der Warteliste.';

  @override
  String get statusChatting => 'Im Gespräch';

  @override
  String get statusNotSelected => 'Nicht ausgewählt';

  @override
  String get capacityNeedLabel => 'Wie viele Personen brauchst du?';

  @override
  String get capacityOfferLabel =>
      'Wie viele können teilnehmen / kannst du helfen?';

  @override
  String get capacityHint =>
      'Du kannst zuerst mit bis zu 5 Interessierten chatten und dann auswählen. Das Angebot bleibt offen, bis die Plätze voll sind; erst dann kommen andere auf die Warteliste.';

  @override
  String get fullBadge => 'Voll';

  @override
  String get capacityUnlimited => 'Unbegrenzt';

  @override
  String get unlimitedBadge => '∞ Unbegrenzt';

  @override
  String get capacityUnlimitedHint =>
      'Alle Interessierten können ausgewählt werden und einzeln mit dir chatten, ohne Limit von 5 Chats. Das Angebot wird nie voll und niemand kommt auf eine Warteliste.';

  @override
  String get chatLimitReached =>
      'Du hast bereits 5 offene Chats für diese Anzeige. Wähle oder schließe zuerst einen.';

  @override
  String get chatClosedNote => 'Dieses Gespräch ist geschlossen.';

  @override
  String get whoCameTitle => 'Wer war wirklich da?';

  @override
  String get whoCameHint =>
      'Nur wer da war, kann bewerten und bewertet werden.';

  @override
  String get notifChatStartedTitle => 'Der Besitzer hat einen Chat gestartet';

  @override
  String notifChatStartedBody(String title) {
    return 'Für \"$title\" — sag Hallo und besprecht die Details.';
  }

  @override
  String get notifNotSelectedTitle => 'Eine andere Person wurde ausgewählt';

  @override
  String notifNotSelectedBody(String title) {
    return 'Für \"$title\" hat sich der Besitzer mit jemand anderem geeinigt. Du stehst auf der Warteliste; wir melden uns, wenn ein Platz frei wird. Danke für dein Interesse!';
  }

  @override
  String get notifSpotOpenedTitle => 'Ein Platz ist frei geworden';

  @override
  String notifSpotOpenedBody(String title) {
    return 'Für \"$title\" ist ein Platz frei geworden. Der Besitzer kann dich von der Warteliste kontaktieren.';
  }

  @override
  String get removeSelected => 'Auswahl entfernen';

  @override
  String get reportReviewedSnack =>
      'Als geprüft markiert. Alle Meldungen werden angezeigt.';

  @override
  String get reportDismissedSnack =>
      'Meldung geschlossen. Alle Meldungen werden angezeigt.';

  @override
  String get withdrawInterest => 'Zurückziehen';

  @override
  String get giveUpSpot => 'Meinen Platz aufgeben';

  @override
  String get withdrawConfirmTitle => 'Von dieser Anzeige zurückziehen?';

  @override
  String get withdrawConfirmBody =>
      'Der Besitzer wird benachrichtigt. Hattest du einen Platz, wird er für die Warteliste frei.';

  @override
  String get statusWithdrawn => 'Zurückgezogen';

  @override
  String get withdrawnSnack =>
      'Du hast dich zurückgezogen. Der Besitzer wurde benachrichtigt.';

  @override
  String get notifApplicantWithdrawnTitle => 'Jemand hat sich zurückgezogen';

  @override
  String notifApplicantWithdrawnBody(String title) {
    return 'Für \"$title\" hat sich eine interessierte Person zurückgezogen.';
  }

  @override
  String get notifListingClosedTitle => 'Anzeige geschlossen';

  @override
  String notifListingClosedBody(String title) {
    return '\"$title\" wurde geschlossen oder ist abgelaufen, dein Interesse endete. Danke für dein Angebot!';
  }

  @override
  String get reportReasonPhoto => 'Unangemessenes Foto';

  @override
  String get photoReportChip => 'Fotomeldung';

  @override
  String get rateLimitReached =>
      'Du machst das zu oft. Bitte warte kurz und versuch es erneut.';

  @override
  String get blockedChatNote =>
      'Du hast diese Person blockiert, dieser Chat ist geschlossen. Entsperre sie in den Einstellungen, um wieder zu schreiben.';

  @override
  String get appSlogan => 'Hilf mit, gleich in der Nähe';

  @override
  String get heroHeadline => 'Reich eine Hand.\nHilf deinen Nachbarn.';

  @override
  String get favorites => 'Favoriten';

  @override
  String get favoriteAdd => 'Zu Favoriten hinzufügen';

  @override
  String get favoriteRemove => 'Aus Favoriten entfernen';

  @override
  String get noFavoritesYet => 'Noch keine Favoriten';

  @override
  String get noFavoritesHint =>
      'Tippe auf das Herz bei einem Angebot, um es hier zu speichern.';

  @override
  String get repeatWeekly => 'Bei Ablauf automatisch erneut veröffentlichen';

  @override
  String get repeatWeeklyHint =>
      'Nach Ablauf wird das Angebot automatisch mit derselben Laufzeit erneut veröffentlicht.';

  @override
  String get notifListingRepublishedTitle => 'Angebot erneut veröffentlicht';

  @override
  String get previewYou => 'Du';

  @override
  String notifListingRepublishedBody(String title) {
    return '\"$title\" wurde automatisch erneut veröffentlicht, weil die automatische Wiederveröffentlichung aktiv ist.';
  }

  @override
  String timeMinutesAgo(int m) {
    return '$m Min.';
  }

  @override
  String timeHoursAgo(int h) {
    return '$h Std.';
  }

  @override
  String timeDaysAgo(int d) {
    return '$d T.';
  }

  @override
  String get sendMessage => 'Nachricht senden';

  @override
  String get clearSearch => 'Suche löschen';

  @override
  String get decreaseCapacity => 'Kapazität verringern';

  @override
  String get increaseCapacity => 'Kapazität erhöhen';

  @override
  String get chatToday => 'Heute';

  @override
  String get chatYesterday => 'Gestern';

  @override
  String get messageCopied => 'Nachricht kopiert';

  @override
  String get copyMessage => 'Nachricht kopieren';

  @override
  String get linkCopied => 'Link kopiert';

  @override
  String get errorStateTitle => 'Etwas ist schiefgelaufen';

  @override
  String get errorStateHint => 'Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get commonRetry => 'Erneut versuchen';

  @override
  String get listingDraftRestored => 'Entwurf wiederhergestellt';

  @override
  String get discardDraft => 'Entwurf verwerfen';

  @override
  String titleTooShort(int min) {
    return 'Der Titel braucht mindestens $min Zeichen';
  }

  @override
  String descriptionTooShort(int min) {
    return 'Die Beschreibung braucht mindestens $min Zeichen';
  }

  @override
  String get onboardingExploreDemo => 'Zuerst die Demo entdecken';

  @override
  String get onboardingNotifTitle => 'Bleib auf dem Laufenden';

  @override
  String get onboardingNotifBody =>
      'Erhalte eine freundliche Erinnerung, bevor dein Inserat abläuft — kein Spam, nur deine eigene Aktivität.';

  @override
  String get onboardingNotifEnable => 'Benachrichtigungen aktivieren';

  @override
  String get onboardingNotifLater => 'Nicht jetzt';

  @override
  String feedShowMore(int count) {
    return '$count weitere anzeigen';
  }

  @override
  String get sendPhoto => 'Foto senden';

  @override
  String get photoPreview => '📷 Foto';

  @override
  String get connFilterActive => 'Aktiv';

  @override
  String get connFilterWaiting => 'Wartend';

  @override
  String get connFilterFinished => 'Beendet';

  @override
  String get showPassword => 'Passwort anzeigen';

  @override
  String get hidePassword => 'Passwort verbergen';

  @override
  String get signUpEmailInUse =>
      'Es gibt bereits ein Konto mit dieser E-Mail. Melde dich stattdessen an.';

  @override
  String get signUpWeakPassword =>
      'Dieses Passwort ist zu schwach. Nutze mindestens 6 Zeichen, am besten mehr.';

  @override
  String get signUpInvalidEmail =>
      'Diese E-Mail-Adresse scheint ungültig zu sein.';

  @override
  String get signUpPrivacyPrefix =>
      'Mit der Kontoerstellung stimmst du unserer ';

  @override
  String get sessionExpired =>
      'Deine Sitzung ist beendet. Bitte melde dich erneut an.';

  @override
  String get radiusNeedsLocation =>
      'Lege zuerst deine Stadt fest, damit der Entfernungsfilter funktioniert.';

  @override
  String get setMyCity => 'Meine Stadt festlegen';

  @override
  String get ownStatusPending =>
      'Interesse gesendet — warte auf Antwort der Eigentümerin/des Eigentümers.';

  @override
  String get ownStatusChatting =>
      'Du chattest mit der Eigentümerin/dem Eigentümer über dieses Angebot.';

  @override
  String get ownStatusActive => 'Du wurdest für dieses Angebot ausgewählt.';

  @override
  String get ownStatusWaitlisted =>
      'Du bist auf der Warteliste für dieses Angebot.';

  @override
  String get ownStatusCompleted => 'Diese Verbindung ist abgeschlossen.';

  @override
  String get ownStatusEnded => 'Dein Interesse an diesem Angebot ist beendet.';

  @override
  String get placeRequired =>
      'Wähle deinen Stadtteil oder deine Stadt, damit Nachbarn die ungefähre Gegend kennen.';

  @override
  String get kindCapacityLocked =>
      'Art und Kapazität sind gesperrt, solange Personen ausgewählt sind. Entferne zuerst die Auswahl, um sie zu ändern.';

  @override
  String get photoUploadFailedRetry =>
      'Dein Angebot wurde gespeichert, aber das Foto wurde nicht hochgeladen. Tippe erneut auf Speichern, um das Foto zu wiederholen — es entsteht kein Duplikat.';

  @override
  String get actionFailedRetry =>
      'Das hat nicht funktioniert. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get listingClosedSnack => 'Angebot geschlossen.';

  @override
  String get listingDeletedSnack => 'Angebot gelöscht.';

  @override
  String get listingRepublishedSnack => 'Angebot erneut veröffentlicht.';

  @override
  String chatWithPartner(String name) {
    return 'Chat mit $name';
  }

  @override
  String get partnerIntroLabel => 'Ihre Vorstellung';

  @override
  String get skipRating => 'Ohne Bewertung abschließen';

  @override
  String get ratingPickStars =>
      'Tippe auf einen Stern, um zu bewerten, oder schließe ohne Bewertung ab.';

  @override
  String notifHelpCompletedNoStarsBody(String actor, String listing) {
    return '$actor hat „$listing“ als abgeschlossen markiert.';
  }

  @override
  String get groupComposerClosed =>
      'Nur ausgewählte Teilnehmende können in diesem Gruppenchat schreiben.';

  @override
  String get notifEventNoShowTitle => 'Als nicht teilgenommen markiert';

  @override
  String notifEventNoShowBody(String title) {
    return 'Die Organisatorin/der Organisator hat dich als nicht teilgenommen bei „$title“ markiert, daher endete dieser Platz. Melde dich bei einem Fehler bei der Organisation.';
  }

  @override
  String get markAllRead => 'Alle als gelesen markieren';

  @override
  String get deleteNotification => 'Benachrichtigung löschen';

  @override
  String get clearReadNotifications => 'Gelesene löschen';

  @override
  String get themeLabel => 'Design';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get notifReminders => 'Ablauf-Erinnerungen';

  @override
  String get notifRemindersSubtitle =>
      'Erinnerungen auf dem Gerät, bevor dein Angebot abläuft. In-App-Benachrichtigungen bleiben immer in deinem Postfach.';

  @override
  String get changePassword => 'Passwort ändern';

  @override
  String get currentPassword => 'Aktuelles Passwort';

  @override
  String get newPassword => 'Neues Passwort';

  @override
  String get passwordChanged => 'Dein Passwort wurde geändert.';

  @override
  String get passwordChangeFailed =>
      'Passwort konnte nicht geändert werden. Prüfe dein aktuelles Passwort und versuche es erneut.';

  @override
  String get passwordChangeGoogleOnly =>
      'Du meldest dich mit Google an, daher gibt es kein Elver-Passwort zu ändern.';

  @override
  String appVersion(String version) {
    return 'Elver v$version';
  }

  @override
  String get demoSignUpCta => 'Kostenloses Konto erstellen';

  @override
  String get demoBannerBody =>
      'Du erkundest Beispieldaten. Erstelle ein Konto, um wirklich zu posten und dich zu verbinden.';

  @override
  String get demoOwnerReplied =>
      'Demo: Die Eigentümerin/der Eigentümer hat geantwortet und einen Chat mit dir gestartet.';

  @override
  String get browseListings => 'Angebote ansehen';

  @override
  String get yourListing => 'Dein Angebot';

  @override
  String get mapTilesFailed =>
      'Kartenkacheln konnten nicht laden. Prüfe deine Verbindung; Pins und Angebote funktionieren weiterhin.';

  @override
  String get listingLinkUnavailable =>
      'Dieser Angebotslink ist nicht mehr verfügbar.';

  @override
  String get listingLinkBlocked =>
      'Dieses Angebot gehört zu jemandem, den du blockiert hast, und bleibt daher verborgen.';

  @override
  String get sendFile => 'Datei senden';

  @override
  String get filePreview => '📎 Datei';

  @override
  String get fileTooLarge =>
      'Datei ist zu groß. Chat-Dateien dürfen höchstens 700 KB groß sein.';

  @override
  String get fileTypeNotAllowed =>
      'Dieser Dateityp kann nicht gesendet werden. Dokumente, Bilder, Audio und Zip bis 700 KB sind erlaubt.';

  @override
  String get fileOpenFailed => 'Datei konnte nicht geöffnet werden.';

  @override
  String get fileDownloadHint => 'Tippen zum Öffnen oder Herunterladen';

  @override
  String get mapZoomIn => 'Vergrößern';

  @override
  String get mapResetNorth => 'Norden zurücksetzen';

  @override
  String get mapZoomOut => 'Verkleinern';

  @override
  String mapClusterCount(int count) {
    return '$count Anzeigen hier. Tippen zum Vergrößern.';
  }

  @override
  String mapPinLabel(String title, String location) {
    return '$title, $location';
  }

  @override
  String get chatPhotoLabel => 'Fotonachricht. Tippen für Vollbild.';

  @override
  String get messageActionsHint => 'Lang drücken für Nachrichtenaktionen';

  @override
  String resultsCappedNote(int count) {
    return 'Die neuesten $count werden angezeigt. Ältere Einträge werden nicht geladen.';
  }

  @override
  String get mapListView => 'Listenansicht';

  @override
  String get photosLabel => 'Fotos (maximal 4)';

  @override
  String get photosTotalTooLarge =>
      'Diese Fotos sind zusammen zu groß. Entferne eines oder wähle kleinere.';

  @override
  String get photoGalleryLabel => 'Fotos des Eintrags';

  @override
  String typingIndicator(String name) {
    return '$name schreibt…';
  }

  @override
  String get typingGeneric => 'Schreibt…';

  @override
  String get seenLabel => 'Gesehen';

  @override
  String seenByCount(int count) {
    return 'Gesehen von $count';
  }

  @override
  String get sentLabel => 'Gesendet';

  @override
  String get settingsPresence => 'Schreib- & Lesebestätigungen';

  @override
  String get settingsPresenceSubtitle =>
      'Zeigt, wenn du schreibst und Nachrichten gelesen hast. Ausblenden gilt auch für andere.';

  @override
  String get savedSearches => 'Gespeicherte Suchen';

  @override
  String get saveSearch => 'Diese Suche speichern';

  @override
  String get savedSearchSaved =>
      'Suche gespeichert. Neue Treffer erscheinen in deinen Mitteilungen.';

  @override
  String get savedSearchDeleted => 'Gespeicherte Suche gelöscht.';

  @override
  String get savedSearchEmpty => 'Noch keine gespeicherten Suchen';

  @override
  String get savedSearchEmptyHint =>
      'Filtere den Feed und tippe auf das Lesezeichen, um über neue Treffer informiert zu werden.';

  @override
  String get savedSearchAlertsHint =>
      'Wird beim Öffnen der App geprüft; neue Treffer landen in den Mitteilungen.';

  @override
  String get notifSavedSearchTitle =>
      'Neuer Eintrag für deine gespeicherte Suche';

  @override
  String notifSavedSearchBody(String title) {
    return '\"$title\" passt zu deiner gespeicherten Suche.';
  }

  @override
  String get notifCommunityJoinRequestTitle => 'Neue Beitrittsanfrage';

  @override
  String notifCommunityJoinRequestBody(String actor, String title) {
    return '$actor möchte „$title“ beitreten.';
  }

  @override
  String get notifCommunityJoinApprovedTitle => 'Beitritt genehmigt';

  @override
  String notifCommunityJoinApprovedBody(String title) {
    return 'Du bist jetzt Mitglied von „$title“.';
  }

  @override
  String get notifCommunityJoinRejectedTitle => 'Beitritt abgelehnt';

  @override
  String notifCommunityJoinRejectedBody(String title) {
    return 'Deine Anfrage, „$title“ beizutreten, wurde abgelehnt.';
  }

  @override
  String get inviteFriends => 'Freunde einladen';

  @override
  String get inviteSubtitle =>
      'Elver funktioniert am besten mit Nachbarn, die du kennst';

  @override
  String get inviteMessage =>
      'Mach mit bei Elver — hilf gleich in der Nähe. Bitte um Hilfe, biete an, was du kannst, lerne deine Nachbarn kennen.';

  @override
  String get inviteCopyLink => 'Einladungslink kopieren';

  @override
  String get inviteLinkCopied => 'Einladungslink kopiert.';

  @override
  String get inviteQrHint =>
      'Lass einen Nachbarn diesen Code scannen, um Elver zu öffnen.';

  @override
  String get referralQuestion => 'Wie hast du von Elver erfahren? (optional)';

  @override
  String get referralNone => 'Keine Angabe';

  @override
  String get referralFriend => 'Ein Freund oder Nachbar';

  @override
  String get referralQr => 'QR-Code';

  @override
  String get referralPoster => 'Plakat / Flyer';

  @override
  String get referralSocial => 'Soziale Medien';

  @override
  String get referralInvite => 'Einladungslink';

  @override
  String get referralOther => 'Sonstiges';

  @override
  String get metricsTitle => 'Pilot-Kennzahlen';

  @override
  String get adminAuditTitle => 'Admin-Zugriffsprotokoll';

  @override
  String get metricsUsers => 'Nutzer';

  @override
  String get metricsListings => 'Einträge';

  @override
  String get metricsOpenListings => 'Jetzt offen';

  @override
  String get metricsOffers => 'Angebote';

  @override
  String get metricsRequests => 'Gesuche';

  @override
  String get metricsApplications => 'Interessen';

  @override
  String get metricsMatches => 'Matches';

  @override
  String get metricsCompleted => 'Abgeschlossene Hilfen';

  @override
  String get metricsResponseRate => 'Antwortquote';

  @override
  String get metricsCompletionRate => 'Abschlussquote';

  @override
  String get metricsReferrals => 'Anmeldequellen';

  @override
  String get languageSelectTitle => 'Wähle deine Sprache';

  @override
  String get languageSelectSubtitle =>
      'Du kannst das jederzeit in den Einstellungen ändern.';

  @override
  String get languageContinue => 'Weiter';

  @override
  String get installApp => 'Elver installieren';

  @override
  String get installAppSubtitle => 'Füge Elver zum Startbildschirm hinzu';

  @override
  String get installIosTitle => 'Elver zum Home-Bildschirm hinzufügen';

  @override
  String get installIosSteps =>
      '1. Tippe in Safari auf Teilen (Quadrat mit Pfeil).\n2. Scrolle nach unten und tippe auf \"Zum Home-Bildschirm\".\n3. Tippe auf \"Hinzufügen\" — Elver öffnet sich jetzt wie eine App.';

  @override
  String get installManualTitle => 'Elver als App installieren';

  @override
  String get installManualSteps =>
      '1. Klicke auf das Installationssymbol rechts in der Chrome-Adressleiste oder öffne das ⋮-Menü (Android: dasselbe Menü).\n2. Wähle „Elver installieren…“ / „App installieren“ — nicht „Verknüpfung erstellen“.\n3. Elver öffnet sich in einem eigenen App-Fenster mit eigenem Symbol. Es wird keine APK- oder Installationsdatei heruntergeladen; das ist die normale Web-App-Installation.';

  @override
  String get installHintBody =>
      'Füge Elver für schnellen Zugriff zum Startbildschirm hinzu.';

  @override
  String get installNow => 'Installieren';

  @override
  String get installDismiss => 'Nicht jetzt';

  @override
  String get inviteQrShare => 'QR-Code zeigen & teilen';

  @override
  String get platformCardSubtitle =>
      'Teile den QR-Code oder öffne Elver auf Android, iPhone und im Web.';

  @override
  String get platformPlaySoon => 'Google Play — bald verfügbar';

  @override
  String get platformPlayGet => 'Bei Google Play laden';

  @override
  String get platformIosWeb => 'iPhone / Web — Elver öffnen';

  @override
  String get mapLockRotation => 'Kartenrotation sperren (Norden oben)';

  @override
  String get mapUnlockRotation => 'Kartenrotation entsperren';

  @override
  String get selectAllReports => 'Alle auswählen';

  @override
  String selectedReportsCount(int count) {
    return '$count ausgewählt';
  }

  @override
  String get bulkMarkReviewed => 'Als geprüft markieren';

  @override
  String get bulkDismiss => 'Ablehnen';

  @override
  String get bulkClearSelection => 'Leeren';

  @override
  String bulkDoneSnack(int count) {
    return '$count Meldungen aktualisiert.';
  }

  @override
  String get reportHistoryTitle => 'Meldungsverlauf';

  @override
  String historyAboutUser(String name) {
    return 'Meldungen über $name';
  }

  @override
  String historyByUser(String name) {
    return 'Meldungen von $name';
  }

  @override
  String get historyForListing => 'Meldungen zu dieser Anzeige';

  @override
  String get historyEmpty => 'Keine Meldungen in diesem Verlauf.';

  @override
  String get warnUser => 'Nutzer verwarnen';

  @override
  String warnUserTitle(String name) {
    return '$name verwarnen';
  }

  @override
  String get warnReasonLabel => 'Grund';

  @override
  String get warnNoteLabel => 'Notiz (optional)';

  @override
  String get warnNoteHint => 'Wird dem Nutzer mit der Verwarnung gezeigt';

  @override
  String get warnSend => 'Verwarnung senden';

  @override
  String get warnSentSnack => 'Verwarnung gesendet.';

  @override
  String warningsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Verwarnungen',
      one: '1 Verwarnung',
      zero: 'Keine Verwarnungen',
    );
    return '$_temp0';
  }

  @override
  String get warningsHistoryTitle => 'Verwarnungen';

  @override
  String get warnReasonSpam => 'Spam oder wiederholte Beiträge';

  @override
  String get warnReasonInappropriate => 'Unangemessenes Verhalten';

  @override
  String get warnReasonSafety => 'Sicherheitsbedenken';

  @override
  String get warnReasonMisleading => 'Irreführende Anzeige';

  @override
  String get warnReasonNoShow => 'Nicht erschienen';

  @override
  String get warnReasonOther => 'Sonstiges';

  @override
  String get notifAdminWarningTitle => 'Eine Verwarnung vom Elver-Team';

  @override
  String notifAdminWarningBody(String reason) {
    return 'Grund: $reason. Bitte halte dich an die Community-Regeln, damit sich alle hier sicher fühlen.';
  }

  @override
  String get templatePickerTitle => 'Mit einer Vorlage beginnen';

  @override
  String get templatePickerHint =>
      'Wähle eine Vorlage und bearbeite sie vor dem Veröffentlichen — nichts wird automatisch gepostet.';

  @override
  String get templateAppliedSnack =>
      'Vorlage ausgefüllt — passe sie an dich an.';

  @override
  String get templateReplaceTitle => 'Deinen Text ersetzen?';

  @override
  String get templateReplaceBody =>
      'Die Vorlage ersetzt den aktuellen Titel und die Beschreibung.';

  @override
  String get tplGroceriesRequestTitle => 'Hilfe beim Einkaufen diese Woche';

  @override
  String get tplGroceriesRequestDesc =>
      'Ich schaffe es diese Woche nicht in den Supermarkt. Könnte jemand in der Nähe eine kleine Tüte Lebensmittel für mich mitbringen? Ich teile die Liste und bezahle sofort zurück.';

  @override
  String get tplLadderBorrowTitle => 'Eine Leiter für einen Tag ausleihen';

  @override
  String get tplLadderBorrowDesc =>
      'Ich brauche dieses Wochenende eine Leiter für eine kleine Arbeit zu Hause. Darf ich deine für einen Tag ausleihen? Ich hole sie ab und bringe sie sauber zurück.';

  @override
  String get tplMovingHelpTitle => 'Helfende Hände für Umzugskartons';

  @override
  String get tplMovingHelpDesc =>
      'Ich ziehe in der Nähe um und brauche etwa zwei Stunden Hilfe beim Tragen von Kartons und ein paar Möbeln. Getränke und Snacks gehen auf mich.';

  @override
  String get tplLanguagePracticeTitle => 'Gemeinsam Sprechen üben';

  @override
  String get tplLanguagePracticeDesc =>
      'Ich lerne die Sprache und würde gerne einmal pro Woche bei einem Kaffee Sprechen üben. Im Gegenzug helfe ich dir gerne mit meiner Sprache.';

  @override
  String get tplSoupSharingTitle => 'Übrige Suppe zum Teilen';

  @override
  String get tplSoupSharingDesc =>
      'Ich koche jede Woche einen großen Topf Suppe und habe immer Portionen übrig. Komm mit einem Behälter vorbei und nimm etwas mit nach Hause — du musst nichts mitbringen.';

  @override
  String get tplWalkingGroupTitle => 'Sonntags-Wandergruppe';

  @override
  String get tplWalkingGroupDesc =>
      'Wir gehen jeden Sonntagmorgen in gemütlichem Tempo etwa eine Stunde spazieren und enden mit Kaffee. Alle sind willkommen, auch Hunde.';

  @override
  String get tplBikeRepairTitle => 'Ich helfe bei der Fahrradreparatur';

  @override
  String get tplBikeRepairDesc =>
      'Platter Reifen, lose Bremsen oder eine quietschende Kette? Bring dein Fahrrad vorbei und wir reparieren gemeinsam das Wichtigste. Werkzeug habe ich; Ersatzteile bringst du mit.';

  @override
  String get tplToolsOfferTitle => 'Leih dir mein Werkzeug';

  @override
  String get tplToolsOfferDesc =>
      'Ich habe eine Bohrmaschine, eine Leiter und einfaches Handwerkzeug, das du dir für ein paar Tage ausleihen kannst. Schreib mir einfach, was du wann brauchst.';

  @override
  String get tplLanguageHelpTitle => 'Sprachhilfe und Konversation';

  @override
  String get tplLanguageHelpDesc =>
      'Ich helfe dir gerne beim Sprechen üben, beim gemeinsamen Lesen von Briefen oder bei der Vorbereitung auf einen Termin. Wir können uns in einem Café in der Nähe treffen.';

  @override
  String get tplChildcareSwapTitle =>
      'Kinderbetreuung mit einer anderen Familie tauschen';

  @override
  String get tplChildcareSwapDesc =>
      'Wir würden gerne gelegentlich Kinderbetreuung mit einer Familie in der Nähe tauschen: Wir passen einen Abend auf eure Kinder auf, ihr einen anderen auf unsere. Lasst uns uns erst kennenlernen.';

  @override
  String get communitiesTitle => 'Gemeinschaften';

  @override
  String get communitiesSubtitle => 'Nachbarschaftsgruppen in deiner Nähe';

  @override
  String get myCommunities => 'Meine Gemeinschaften';

  @override
  String get discoverCommunities => 'Entdecken';

  @override
  String get createCommunity => 'Gemeinschaft erstellen';

  @override
  String get editCommunity => 'Gemeinschaft bearbeiten';

  @override
  String get communityName => 'Name der Gemeinschaft';

  @override
  String get communityNameHint => 'z. B. Strijp Nachbarn';

  @override
  String get communityArea => 'Ungefähres Gebiet';

  @override
  String get communityAreaHint =>
      'z. B. Strijp, Eindhoven — nur das Viertel, keine genaue Adresse';

  @override
  String get communityDescription => 'Beschreibung';

  @override
  String get communityDescriptionHint =>
      'Wobei hilft sich diese Gemeinschaft gegenseitig?';

  @override
  String get communityNameRequired => 'Gib der Gemeinschaft einen Namen.';

  @override
  String get communityAreaRequired =>
      'Füge ein ungefähres Gebiet hinzu (Viertel oder Stadt).';

  @override
  String communityMembersCount(int count) {
    return '$count Mitglieder';
  }

  @override
  String get communityJoined => 'Mitglied';

  @override
  String get joinCommunity => 'Beitreten';

  @override
  String get leaveCommunity => 'Verlassen';

  @override
  String get communityOwner => 'Inhaber';

  @override
  String get communityModerator => 'Moderator';

  @override
  String get makeModerator => 'Zum Moderator machen';

  @override
  String get removeModerator => 'Moderator entfernen';

  @override
  String get removeMember => 'Mitglied entfernen';

  @override
  String get communityMembersTitle => 'Mitglieder';

  @override
  String get communityAnnouncements => 'Ankündigungen';

  @override
  String get postAnnouncement => 'Ankündigung posten';

  @override
  String get announcementTitle => 'Titel der Ankündigung';

  @override
  String get announcementBody => 'Ankündigung';

  @override
  String get noAnnouncements => 'Noch keine Ankündigungen.';

  @override
  String get announcementsMembersOnly =>
      'Tritt dieser Gemeinschaft bei, um ihre Ankündigungen zu lesen.';

  @override
  String get communityListingsMembersOnly =>
      'Tritt dieser Gemeinschaft bei, um ihre Angebote zu sehen.';

  @override
  String get communityListings => 'Angebote in dieser Gemeinschaft';

  @override
  String get noCommunityListings => 'Noch keine Angebote. Poste das erste!';

  @override
  String get communitySearchHint => 'Gemeinschaften oder Gebiete suchen…';

  @override
  String get noCommunitiesFound => 'Keine Gemeinschaften gefunden';

  @override
  String get noCommunitiesHint =>
      'Versuche eine andere Suche oder erstelle die erste Gemeinschaft für dein Viertel.';

  @override
  String get deleteCommunity => 'Gemeinschaft löschen';

  @override
  String get deleteCommunityBody =>
      'Dies löscht die Gemeinschaft und ihre Ankündigungen für alle. Angebote bleiben, verlieren aber ihre Gemeinschaftsmarkierung. Das kann nicht rückgängig gemacht werden.';

  @override
  String get deleteCommunityFailed =>
      'Gemeinschaft konnte nicht gelöscht werden. Bitte erneut versuchen.';

  @override
  String get communitySaveFailed =>
      'Die Gemeinschaft konnte nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String get communityJoinFailed =>
      'Deine Mitgliedschaft konnte nicht aktualisiert werden. Bitte versuche es erneut.';

  @override
  String get listingCommunity => 'Gemeinschaft (optional)';

  @override
  String get listingCommunityNone =>
      'Keine Gemeinschaft — nur allgemeiner Feed';

  @override
  String get listingCommunityHint =>
      'Nur Gemeinschaften, denen du angehörst. Wähle unten, wer die Anzeige sehen kann.';

  @override
  String get myCommunitiesFilter => 'Meine Gemeinschaften';

  @override
  String get translationStatusTitle => 'Übersetzungsstatus';

  @override
  String get translationReady =>
      'Bereit — Übersetzungen laufen auf diesem Gerät.';

  @override
  String get translationPreparing => 'Übersetzung wird vorbereitet…';

  @override
  String translationDownloadingModel(String language) {
    return 'Das Übersetzungsmodell für $language wird heruntergeladen…';
  }

  @override
  String translationDownloadingProgress(int percent) {
    return 'Übersetzungsmodell wird heruntergeladen… $percent %';
  }

  @override
  String get translationModelDownloaded => 'Heruntergeladen';

  @override
  String get translationModelNotDownloaded => 'Noch nicht heruntergeladen';

  @override
  String get translationModelDownloading => 'Wird heruntergeladen…';

  @override
  String get translationModelAvailable => 'In diesem Browser verfügbar';

  @override
  String get translationModelDownloadable => 'Wird bei Bedarf heruntergeladen';

  @override
  String get translationUnavailableBrowser =>
      'Übersetzung ist in diesem Browser nicht verfügbar. Originaltexte werden angezeigt.';

  @override
  String get translationUnavailable =>
      'Übersetzung nicht verfügbar — das Original wird angezeigt.';

  @override
  String get translationOffline =>
      'Du scheinst offline zu sein. Übersetzungsmodelle können gerade nicht heruntergeladen werden; Originaltexte werden angezeigt.';

  @override
  String get translationFailed =>
      'Die Übersetzung konnte nicht vorbereitet werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get translationRetry => 'Übersetzung erneut versuchen';

  @override
  String get translationDownloadModel => 'Modell herunterladen';

  @override
  String get translationCheckAgain => 'Erneut prüfen';

  @override
  String get translationModelsHint =>
      'Modelle werden einmal pro Sprache heruntergeladen (je etwa 30 MB) und funktionieren danach offline. Nichts, was du liest, verlässt dieses Gerät.';

  @override
  String get translationWebHint =>
      'Dieser Browser übersetzt auf dem Gerät. Modelle werden einmal pro Sprachpaar heruntergeladen und funktionieren danach offline.';

  @override
  String get alreadyInterestedSnack =>
      'Dein Interesse an diesem Eintrag ist bereits offen.';

  @override
  String selectConfirmBody(String name, int capacity, int active) {
    return '$name auswählen? Die Person nimmt einen der $capacity Plätze ($active bisher belegt). Andere Interessierte bleiben im Rennen, solange Plätze frei sind.';
  }

  @override
  String selectConfirmLastSpot(String name, int capacity) {
    return '$name auswaehlen? Damit ist der letzte der $capacity Plaetze belegt. Alle anderen Interessierten kommen auf die Warteliste und werden benachrichtigt; wird ein Platz frei, koennen sie von dort ausgewaehlt werden.';
  }

  @override
  String selectConfirmUnlimited(String name) {
    return '$name auswählen? Dieses Angebot hat unbegrenzt Plätze, niemand kommt auf eine Warteliste.';
  }

  @override
  String get listingVisibility => 'Wer kann diese Anzeige sehen?';

  @override
  String get visibilityCommunityOnly => 'Nur die Gemeinschaft';

  @override
  String get visibilityPublic => 'Alle';

  @override
  String get visibilityCommunityHint =>
      'Nur Mitglieder dieser Gemeinschaft sehen sie. Sie erscheint nicht im allgemeinen Feed, auf der Karte oder in der Suche.';

  @override
  String get visibilityPublicHint =>
      'Alle sehen sie im allgemeinen Feed, mit dieser Gemeinschaft als Kennzeichnung.';

  @override
  String get communityOnlyBadge => 'Nur Gemeinschaft';

  @override
  String get joinModeLabel => 'Wer kann beitreten?';

  @override
  String get joinModeOpen => 'Offen — alle können beitreten';

  @override
  String get joinModeApproval => 'Freigabe — du gibst Anfragen frei';

  @override
  String get joinModeHint =>
      'Mit Freigabe stellen Nachbarn eine Anfrage und du (oder ein Moderator) gibst sie frei. Ein Einladungscode oder QR-Link tritt sofort bei.';

  @override
  String get approvalBadge => 'Beitritt mit Freigabe';

  @override
  String get requestToJoin => 'Beitritt anfragen';

  @override
  String get joinPending => 'Anfrage ausstehend';

  @override
  String get joinPendingHint =>
      'Der Eigentümer oder ein Moderator prüft deine Anfrage. Du erhältst eine Benachrichtigung.';

  @override
  String get cancelJoinRequest => 'Anfrage zurückziehen';

  @override
  String get joinRejected => 'Anfrage abgelehnt';

  @override
  String get joinRejectedHint =>
      'Deine Anfrage wurde abgelehnt. Du kannst es erneut versuchen oder mit einem Einladungscode beitreten.';

  @override
  String get haveInviteCode => 'Ich habe einen Einladungscode';

  @override
  String get inviteCodeLabel => 'Einladungscode';

  @override
  String get joinWithCode => 'Mit Code beitreten';

  @override
  String get inviteCodeInvalid =>
      'Dieser Einladungscode ist für diese Gemeinschaft nicht gültig.';

  @override
  String get joinRequestSent =>
      'Anfrage gesendet. Du wirst benachrichtigt, sobald sie geprüft wurde.';

  @override
  String get joinRequestsTitle => 'Beitrittsanfragen';

  @override
  String get approveJoin => 'Freigeben';

  @override
  String get noJoinRequests => 'Keine offenen Beitrittsanfragen.';

  @override
  String get communityInviteTitle => 'Nachbarn einladen';

  @override
  String get communityInviteHint =>
      'Alle mit diesem Link oder Code treten sofort bei, auch bei aktiver Freigabe. Erneuere den Code, um alte Links ungültig zu machen.';

  @override
  String get regenerateCode => 'Code erneuern';

  @override
  String get regenerateCodeConfirm =>
      'Der alte Code und alte Links funktionieren dann nicht mehr. Fortfahren?';

  @override
  String get disableCode => 'Code deaktivieren';

  @override
  String get codeDisabled =>
      'Der Einladungscode ist aus. Erneuere ihn, um ihn wieder zu aktivieren.';

  @override
  String get copyInviteText => 'Einladungstext kopieren';

  @override
  String communityInviteMessage(String name, String url, String code) {
    return 'Tritt unserer Elver-Gemeinschaft \"$name\" bei — Nachbarn helfen Nachbarn in der Nähe. $url (Einladungscode: $code)';
  }

  @override
  String get communityChat => 'Gemeinschafts-Chat';

  @override
  String get communityChatHint =>
      'Nur für Mitglieder. Genaue Adressen teilst du hier nur, wenn du möchtest.';

  @override
  String get pinnedAnnouncement => 'Angeheftete Ankündigung';

  @override
  String get pinMessage => 'Als Ankündigung anheften';

  @override
  String get unpinMessage => 'Anheftung lösen';

  @override
  String get deleteMessage => 'Nachricht löschen';

  @override
  String get deleteMessageBody =>
      'Diese Nachricht wird für alle in diesem Chat gelöscht.';

  @override
  String get chatMembersOnly =>
      'Tritt dieser Gemeinschaft bei, um im Chat zu lesen und zu schreiben.';

  @override
  String unreadCount(int count) {
    return '$count ungelesen';
  }

  @override
  String get pilotTemplateTitle => 'Eindhovener Nachbarschafts-Pilot starten';

  @override
  String get pilotTemplateHint =>
      'Eine fertige Gemeinschaft mit Freigabe für deine Straße oder Nachbarschaft. Name und Gebiet anpassen, dann Nachbarn mit dem QR-Plakat einladen.';

  @override
  String get pilotTemplateName => 'Unsere Straße in Eindhoven';

  @override
  String get pilotTemplateArea => 'Eindhoven';

  @override
  String get pilotTemplateDescription =>
      'Nachbarn in unserem Teil von Eindhoven helfen einander: Werkzeug leihen, Fähigkeiten teilen, Hilfe in der Nähe anfragen. Nur unser ungefähres Gebiet ist sichtbar — genaue Adressen bleiben im Chat, nur wenn du möchtest.';

  @override
  String get posterTitle => 'QR-Plakat';

  @override
  String get posterHeadline => 'Nachbarn helfen Nachbarn';

  @override
  String posterSubtitle(String name) {
    return 'Scanne, um \"$name\" auf Elver beizutreten — hilf in der Nähe mit.';
  }

  @override
  String get posterScanHint =>
      'Richte deine Kamera auf den Code. Deine genaue Adresse wird nie öffentlich gezeigt.';

  @override
  String get communityMetricsTitle => 'Gemeinschaften (Pilot)';

  @override
  String get metricsMembers => 'Mitglieder';

  @override
  String get metricsPendingJoins => 'Offene Beitritte';

  @override
  String get communityLinkUnavailable =>
      'Dieser Gemeinschafts-Link ist nicht mehr verfügbar.';

  @override
  String get openPoster => 'QR-Plakat';

  @override
  String get notifCommunityListingRemovedTitle =>
      'Deine Anzeigen wurden aus der Gemeinschaft entfernt';

  @override
  String notifCommunityListingRemovedBody(String title) {
    return 'Du wurdest aus \"$title\" entfernt. Deine öffentlichen Anzeigen bleiben ohne Gemeinschafts-Kennzeichnung im allgemeinen Feed; Anzeigen nur für die Gemeinschaft wurden geschlossen. Nichts wurde gelöscht.';
  }

  @override
  String get leaveCommunityConfirm =>
      'Diese Gemeinschaft verlassen? Deine Anzeigen hier verlassen die Gemeinschaft ebenfalls: öffentliche bleiben ohne Kennzeichnung im allgemeinen Feed, Anzeigen nur für die Gemeinschaft werden geschlossen.';

  @override
  String get removeMemberConfirm =>
      'Dieses Mitglied entfernen? Seine Anzeigen verlassen die Gemeinschaft ebenfalls: öffentliche bleiben ohne Kennzeichnung im allgemeinen Feed, Anzeigen nur für die Gemeinschaft werden geschlossen und der Eigentümer wird benachrichtigt.';

  @override
  String get notifCommunityOwnershipTransferredTitle =>
      'Du besitzt jetzt eine Gemeinschaft';

  @override
  String notifCommunityOwnershipTransferredBody(String title) {
    return 'Der Eigentümer von \"$title\" hat sein Konto gelöscht, daher ist das Eigentum an dich als am längsten dienenden Moderator oder Mitglied übergegangen. Die Gemeinschaft, ihr Chat und ihr Einladungslink funktionieren weiter.';
  }

  @override
  String get notifCommunityOwnerChangedTitle =>
      'Gemeinschaftseigentümer gewechselt';

  @override
  String notifCommunityOwnerChangedBody(String title) {
    return 'Der Eigentümer von \"$title\" hat sein Konto gelöscht. Das Eigentum ist an den am längsten dienenden Moderator oder das am längsten dienende Mitglied übergegangen; die Gemeinschaft funktioniert wie bisher weiter.';
  }

  @override
  String get feedbackTitle => 'Feedback senden';

  @override
  String get feedbackSubtitle =>
      'Sag uns, was funktioniert, was nicht, und was du dir wünschst. Jede Nachricht wird gelesen.';

  @override
  String get feedbackPrivacyNote =>
      'Gesendet wird nur, was du hier schreibst, plus App-Version, Plattform und Sprache. Dein Konto und deine Anzeigen werden nicht angehängt.';

  @override
  String get feedbackCategorySuggestion => 'Vorschlag';

  @override
  String get feedbackCategoryBug => 'Fehler';

  @override
  String get feedbackCategoryOther => 'Sonstiges';

  @override
  String get feedbackNameHint => 'Dein Name (optional)';

  @override
  String get feedbackEmailHint => 'E-Mail für Antwort (optional)';

  @override
  String get feedbackMessageHint => 'Dein Feedback';

  @override
  String get feedbackMessageRequired => 'Bitte schreib zuerst ein paar Worte.';

  @override
  String get feedbackSend => 'Senden';

  @override
  String get feedbackSending => 'Senden…';

  @override
  String get feedbackSentTitle => 'Danke!';

  @override
  String get feedbackSentSub =>
      'Dein Feedback wurde gesendet. Es hilft, Elver für die Nachbarschaft besser zu machen.';

  @override
  String get feedbackError =>
      'Senden fehlgeschlagen. Verbindung prüfen und erneut versuchen oder für E-Mail kopieren.';

  @override
  String get feedbackRetry => 'Erneut versuchen';

  @override
  String get feedbackSendViaEmail => 'Für E-Mail kopieren';

  @override
  String get feedbackCopied =>
      'Feedback kopiert — füge es in deine E-Mail-App ein.';

  @override
  String get feedbackSettingsSubtitle =>
      'Fehler, Vorschlag oder Idee — schreib uns';

  @override
  String get chatArchiveTitle => 'Chat-Archiv';

  @override
  String get chatArchiveNote =>
      'Diese Hilfe ist abgeschlossen, der Chat ist daher schreibgeschützt. Der Verlauf bleibt hier für dich erhalten.';

  @override
  String get chatArchiveOpen => 'Archiv';

  @override
  String get chatMessageAgain => 'Erneut schreiben';

  @override
  String chatReopenIncoming(String name) {
    return '$name möchte zu dieser abgeschlossenen Hilfe erneut schreiben.';
  }

  @override
  String get chatReopenRequestSent =>
      'Anfrage gesendet. Bei Annahme öffnet sich dieser Chat wieder.';

  @override
  String get chatReopenDeclinedNote =>
      'Die Anfrage wurde abgelehnt. Du kannst nach einer Woche erneut fragen.';

  @override
  String get chatReopenAccept => 'Annehmen';

  @override
  String get chatReopenDecline => 'Ablehnen';

  @override
  String get chatArchiveDelete => 'Archiv löschen';

  @override
  String get chatArchiveDeleteTitle => 'Dieses Archiv löschen?';

  @override
  String get chatArchiveDeleteBody =>
      'Es verschwindet nur aus deiner Ansicht. Die andere Person behält ihre Kopie.';

  @override
  String get chatArchiveDeletedSnack => 'Archiv aus deiner Ansicht gelöscht.';

  @override
  String get chatReopenSentSnack => 'Anfrage gesendet.';

  @override
  String get chatReopenedSnack =>
      'Chat wieder geöffnet. Du kannst erneut schreiben.';

  @override
  String get chatReopenDeclinedSnack => 'Anfrage abgelehnt.';

  @override
  String get groupChatArchiveNote =>
      'Diese Gruppenaktivität ist beendet, der Gruppenchat ist daher schreibgeschützt. Um etwas zu fragen, schreibe der organisierenden Person über die abgeschlossene Verbindung erneut.';

  @override
  String get notifChatReopenRequestTitle => 'Anfrage, erneut zu schreiben';

  @override
  String notifChatReopenRequestBody(String actor, String title) {
    return '$actor möchte zu \"$title\" erneut schreiben.';
  }

  @override
  String get notifChatReopenAcceptedTitle => 'Chat wieder geöffnet';

  @override
  String notifChatReopenAcceptedBody(String actor, String title) {
    return '$actor hat angenommen. Du kannst zu \"$title\" erneut schreiben.';
  }

  @override
  String get notifChatReopenDeclinedTitle => 'Anfrage abgelehnt';

  @override
  String notifChatReopenDeclinedBody(String actor, String title) {
    return '$actor hat erneutes Schreiben zu \"$title\" abgelehnt.';
  }

  @override
  String get connHintPendingApplicant =>
      'Dein Interesse wurde gesendet. Die inserierende Person hat noch nicht geantwortet.';

  @override
  String get connHintPendingOwner =>
      'Diese Person ist interessiert. Prüfe, starte einen Chat oder wähle aus.';

  @override
  String get connHintChatting =>
      'Ihr schreibt miteinander. Noch ist niemand ausgewählt.';

  @override
  String get connHintActive =>
      'Ausgewählt. Die Hilfe ist vereinbart und der Chat ist offen.';

  @override
  String get connHintWaitlisted =>
      'Alle Plätze sind voll. Du bist auf der Warteliste, falls ein Platz frei wird.';

  @override
  String get connHintWaitlistedOwner =>
      'Alle Plätze sind voll. Diese Person wartet, falls ein Platz frei wird.';

  @override
  String get connHintRejected =>
      'Die inserierende Person hat dieses Interesse abgelehnt.';

  @override
  String get connHintRejectedOwner => 'Du hast dieses Interesse abgelehnt.';

  @override
  String get connHintNotSelected =>
      'Für dieses Inserat wurde eine andere Person ausgewählt.';

  @override
  String get connHintWithdrawn => 'Dieses Interesse wurde zurückgezogen.';

  @override
  String get connHintRemoved =>
      'Diese Person wurde aus den ausgewählten Teilnehmenden entfernt.';

  @override
  String get connHintCompleted =>
      'Abgeschlossen. Der Chatverlauf ist im Archiv.';

  @override
  String get connHintReopenRequested =>
      'Eine Anfrage, erneut zu schreiben, wartet auf Antwort.';

  @override
  String get connHintListingExpired => 'Das Inserat selbst ist abgelaufen.';

  @override
  String get connHintListingClosed => 'Das Inserat selbst ist geschlossen.';

  @override
  String get connStatusRemoved => 'Entfernt';

  @override
  String get navEvents => 'Veranstaltungen';

  @override
  String get eventsTitle => 'Veranstaltungen in der Nachbarschaft';

  @override
  String get eventsSubtitle =>
      'Gruppenaktivitäten mit Termin — mitmachen und Nachbarn treffen.';

  @override
  String get eventsEmpty =>
      'Noch keine kommenden Veranstaltungen. Starte eine mit einem Gruppeninserat mit Termin.';

  @override
  String get addToCalendar => 'Zum Kalender hinzufügen';

  @override
  String get eventDateLabel => 'Termin (Gruppenaktivitäten)';

  @override
  String get eventDatePick => 'Termin wählen';

  @override
  String get eventDateClear => 'Termin löschen';

  @override
  String placesLeft(int count) {
    return '$count Plätze frei';
  }

  @override
  String get digestTitle => 'Nachbarschaftspuls';

  @override
  String digestBody(int listings, int events, int communities) {
    String _temp0 = intl.Intl.pluralLogic(
      listings,
      locale: localeName,
      other: '$listings offene Inserate',
      one: '1 offenes Inserat',
    );
    String _temp1 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: '$events kommende Veranstaltungen',
      one: '1 kommende Veranstaltung',
    );
    String _temp2 = intl.Intl.pluralLogic(
      communities,
      locale: localeName,
      other: '$communities Gemeinschaften in deiner Nähe',
      one: '1 Gemeinschaft in deiner Nähe',
    );
    return '$_temp0 · $_temp1 · $_temp2';
  }
}
