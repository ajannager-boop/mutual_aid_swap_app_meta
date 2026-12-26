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

  @override
  String get commonSave => 'Speichern';

  @override
  String get commonDelete => 'Löschen';

  @override
  String get commonEdit => 'Bearbeiten';

  @override
  String get commonClose => 'Schließen';

  @override
  String get commonAccept => 'Annehmen';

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
  String get editRequestTitle => 'Anfrage bearbeiten';

  @override
  String get requestTitleLabel => 'Titel';

  @override
  String get requestDescriptionLabel => 'Beschreibung';

  @override
  String get rewardNoteLabel => 'Gegenleistung / Dankesnotiz (optional)';

  @override
  String get durationLabel => 'Dauer';

  @override
  String get create => 'Erstellen';

  @override
  String get enterTitleDescription => 'Bitte Titel und Beschreibung eingeben';

  @override
  String saveError(String error) {
    return 'Speicherfehler: $error';
  }

  @override
  String get requestPublishedTitle => 'Anfrage veröffentlicht';

  @override
  String requestPublishedBody(String title) {
    return '\"$title\" wurde geteilt.';
  }

  @override
  String get requestUpdatedTitle => 'Anfrage aktualisiert';

  @override
  String requestUpdatedBody(String title) {
    return '\"$title\" wurde aktualisiert.';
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
  String get communityNetwork => 'Netzwerk für gegenseitige Hilfe';

  @override
  String get completeHelpTitle => 'Hilfe abschließen';

  @override
  String get howWasExperience => 'Wie war deine Erfahrung? Gib eine Bewertung:';

  @override
  String get completeAndRateTooltip => 'Abschließen und bewerten';

  @override
  String get completed => 'Abgeschlossen';

  @override
  String get online => 'Online';

  @override
  String get noMessagesYet => 'Noch keine Nachrichten — schreib die erste';

  @override
  String get writeMessageHint => 'Nachricht schreiben...';

  @override
  String get connectionCompletedThanks => 'Verbindung abgeschlossen. Danke!';

  @override
  String chatMessageSentBody(String title) {
    return 'Du hast eine Nachricht im Chat „$title\" gesendet.';
  }

  @override
  String completedWithStarsBody(String title, int stars) {
    return '„$title\" wurde abgeschlossen und mit $stars Sternen bewertet.';
  }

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
  String get requestDeletedTitle => 'Anfrage gelöscht';

  @override
  String requestDeletedBody(String title) {
    return '„$title\" wurde gelöscht.';
  }

  @override
  String get requestClosedTitle => 'Anfrage geschlossen';

  @override
  String requestClosedBody(String title) {
    return '„$title\" wurde geschlossen.';
  }

  @override
  String get connectionAcceptedTitle => 'Verbindung angenommen';

  @override
  String get connectionRejectedTitle => 'Verbindung abgelehnt';

  @override
  String get interestAcceptedBody =>
      'Das Interesse wurde angenommen, ihr könnt chatten.';

  @override
  String get interestRejectedBody => 'Das Interesse wurde abgelehnt.';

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
  String get locationDistrict => 'Standort (Viertel / Bezirk)';

  @override
  String get skillsLabel => 'Fähigkeiten / was du anbieten kannst';

  @override
  String get couldNotSaveRetry =>
      'Speichern fehlgeschlagen, bitte erneut versuchen.';

  @override
  String get interestSentTitle => 'Interesse gesendet';

  @override
  String interestSentBody(String title) {
    return 'Dein Interesse an „$title\" wurde gespeichert. Du kannst im Tab Verbindungen chatten.';
  }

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
    return '$count offene Anzeigen';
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
      'Dein Konto, Profil, deine Inserate, Bewerbungen und gesendeten Nachrichten werden dauerhaft gelöscht. Bewertungen, die andere dir gegeben haben, können ohne dein Profil bestehen bleiben. Dies kann nicht rückgängig gemacht werden.';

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
      'Im Demo-Modus werden alle Daten nur auf deinem Gerät gespeichert und nie an einen Server gesendet.\n\nIm Firebase-Modus werden Daten in Google Firebase (Auth + Firestore) gespeichert. Dein Standort wird nur auf Viertel-/Bezirksebene geteilt; dein genauer Standort wird nie geteilt.';

  @override
  String get helpFaq => 'Hilfe & FAQ';

  @override
  String get helpFaqSubtitle => 'Häufige Fragen';

  @override
  String get helpFaqBody =>
      '• Wie erstelle ich eine Anfrage? Nutze die Schaltfläche „Anfrage hinzufügen\" auf dem Startbildschirm.\n• Was macht „Ich kann helfen\"? Es sendet eine Verbindungsanfrage; du kannst im Tab Verbindungen chatten.\n• Wie schließe ich eine Hilfe ab? Nutze die ✓-Schaltfläche im Chat, um abzuschließen und zu bewerten.\n• Was ist der Demo-Modus? Ein serverloser Modus mit Beispieldaten; deine Daten bleiben auf deinem Gerät.';

  @override
  String get aboutApp => 'Über die App';

  @override
  String get aboutBody =>
      'Elver — Hilf mit, gleich in der Nähe\nVersion 1.0.0\n\nEine Plattform für gegenseitige Hilfe in der Nachbarschaft. Freundlichkeit wächst, wenn man sie teilt.';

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
  String get newMessageTitle => 'Neue Nachricht';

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
  String get listingPublishedTitle => 'Anzeige veröffentlicht';

  @override
  String get listingUpdatedTitle => 'Anzeige aktualisiert';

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
  String get placeSearchHint => 'Stadt suchen (weltweit)';

  @override
  String get placeSearchEmpty =>
      'Keine Stadt gefunden. Andere Schreibweise versuchen.';

  @override
  String get placeSearchFailed =>
      'Stadtsuche nicht verfügbar. Verbindung prüfen.';

  @override
  String get locationPrivacyNote =>
      'Öffentlich wird nur deine ungefähre Gegend (Stadt) gezeigt. Deine genaue Adresse teilst du nur im Chat, wenn du es möchtest.';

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
    return '$count Anzeigen innerhalb von $km km';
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
  String get viewListingHint => 'Tippen, um Anzeige zu sehen';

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
      'Mehrere Personen annehmen und gemeinsam als Gruppe chatten.';

  @override
  String get capacityLabel => 'Teilnehmer';

  @override
  String get eventDateLabel => 'Datum & Uhrzeit';

  @override
  String get pickDateTime => 'Datum & Uhrzeit wählen';

  @override
  String get groupChat => 'Gruppenchat';

  @override
  String spotsUpTo(int count) {
    return 'Gruppe · bis zu $count Personen';
  }

  @override
  String participantsOf(int count, int capacity) {
    return '$count/$capacity Teilnehmer';
  }

  @override
  String get groupFull => 'Gruppe ist voll';

  @override
  String get joinGroup => 'Gruppe beitreten';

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
      'Gruppe ist voll — du bist auf der Warteliste. Wir melden uns, wenn ein Platz frei wird.';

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
  String get rsvpComing => 'Ich komme';

  @override
  String get rsvpNotComing => 'Ich kann nicht';

  @override
  String comingCount(int count) {
    return '$count kommen';
  }

  @override
  String get notifGroupMessageTitle => 'Neue Gruppennachricht';

  @override
  String notifGroupMessageBody(String actor, String title) {
    return '$actor schrieb in $title.';
  }

  @override
  String get notifEventReminderTitle => 'Veranstaltung steht bevor';

  @override
  String notifEventReminderBody(String title) {
    return '$title beginnt innerhalb von 24 Stunden.';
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
  String get completeEventBody =>
      'Diese Veranstaltung als abgeschlossen markieren? Teilnehmende können sich danach bewerten.';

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
      'Wenn die Plätze voll sind, kommt neues Interesse auf die Warteliste. Du kannst erst mit mehreren chatten und dann auswählen.';

  @override
  String get fullBadge => 'Voll';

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
  String get clearDate => 'Datum löschen';

  @override
  String get appSlogan => 'Hilf mit, gleich in der Nähe';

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
  String get repeatWeekly => 'Wöchentlich wiederholen';

  @override
  String get repeatWeeklyHint =>
      'Nach Ablauf wird das Angebot automatisch mit derselben Laufzeit erneut veröffentlicht.';

  @override
  String get notifListingRepublishedTitle => 'Angebot erneut veröffentlicht';

  @override
  String get previewYou => 'Du';

  @override
  String notifListingRepublishedBody(String title) {
    return '\"$title\" wurde automatisch erneut veröffentlicht, weil die wöchentliche Wiederholung aktiv ist.';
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
      'Erhalte eine freundliche Erinnerung, bevor dein Inserat abläuft und vor Gruppenveranstaltungen, an denen du teilnimmst — kein Spam, nur deine eigene Aktivität.';

  @override
  String get onboardingNotifEnable => 'Benachrichtigungen aktivieren';

  @override
  String get onboardingNotifLater => 'Nicht jetzt';

  @override
  String get exportData => 'Meine Daten exportieren';

  @override
  String get exportDataSubtitle =>
      'Profil, Inserate, Bewerbungen und Favoriten als JSON';

  @override
  String exportDataCopied(String size) {
    return 'Deine Daten wurden als JSON kopiert ($size). Füge sie an einem sicheren Ort ein.';
  }

  @override
  String exportDataDownloaded(String size) {
    return 'Deine Daten wurden als JSON heruntergeladen ($size).';
  }

  @override
  String get exportDataFailed =>
      'Export fehlgeschlagen. Bitte versuch es erneut.';

  @override
  String feedShowMore(int count) {
    return '$count weitere anzeigen';
  }
}
