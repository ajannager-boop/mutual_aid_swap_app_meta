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
      'Log in om verzoeken en aanbiedingen om je heen te ontdekken.';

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
  String get addRequest => 'Nieuwe advertentie';

  @override
  String get greeting => 'Hallo';

  @override
  String get greetingQuestion => 'Wie helpen we vandaag?';

  @override
  String get searchRequestsHint => 'Zoek advertenties...';

  @override
  String get categoryAll => 'Alles';

  @override
  String get activeRequests => 'Actieve advertenties';

  @override
  String get sortTooltip => 'Sorteren';

  @override
  String get demoMode => 'Demomodus';

  @override
  String nearMe(String location) {
    return 'Bij mij in de buurt · $location';
  }

  @override
  String get noRequestsFound => 'Geen passende advertenties';

  @override
  String get noRequestsHint =>
      'Probeer een andere categorie of maak een nieuwe advertentie.';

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

  @override
  String get commonSave => 'Opslaan';

  @override
  String get commonDelete => 'Verwijderen';

  @override
  String get commonEdit => 'Bewerken';

  @override
  String get commonClose => 'Sluiten';

  @override
  String get commonAccept => 'Accepteren';

  @override
  String get commonReject => 'Afwijzen';

  @override
  String get commonComplete => 'Voltooien';

  @override
  String get commonGiveUp => 'Laat maar';

  @override
  String get fullName => 'Volledige naam';

  @override
  String get enterYourName => 'Voer je naam in';

  @override
  String get location => 'Locatie';

  @override
  String get category => 'Categorie';

  @override
  String get userFallback => 'Gebruiker';

  @override
  String get requestFallback => 'Verzoek';

  @override
  String get signUp => 'Registreren';

  @override
  String get signUpTitle => 'Doe mee';

  @override
  String get signUpSubtitle => 'Vraag hulp, help anderen, verdien vertrouwen.';

  @override
  String get createAccount => 'Account aanmaken';

  @override
  String get signUpFailed =>
      'Registratie mislukt. Als Firebase niet is verbonden, gebruik dan de demomodus.';

  @override
  String get signUpNote =>
      'Je e-mailadres blijft privé. Het wordt nooit op je openbare profiel getoond.';

  @override
  String get newRequestTitle => 'Nieuw verzoek maken';

  @override
  String get editRequestTitle => 'Verzoek bewerken';

  @override
  String get requestTitleLabel => 'Titel';

  @override
  String get requestDescriptionLabel => 'Beschrijving';

  @override
  String get rewardNoteLabel => 'Tegenprestatie / bedankje (optioneel)';

  @override
  String get durationLabel => 'Duur';

  @override
  String get create => 'Maken';

  @override
  String get enterTitleDescription => 'Voer een titel en beschrijving in';

  @override
  String saveError(String error) {
    return 'Opslagfout: $error';
  }

  @override
  String get requestPublishedTitle => 'Verzoek gepubliceerd';

  @override
  String requestPublishedBody(String title) {
    return '\"$title\" is gedeeld.';
  }

  @override
  String get requestUpdatedTitle => 'Verzoek bijgewerkt';

  @override
  String requestUpdatedBody(String title) {
    return '\"$title\" is bijgewerkt.';
  }

  @override
  String get requestedBy => 'Aangevraagd door';

  @override
  String get inReturn => 'Tegenprestatie';

  @override
  String get deadline => 'Deadline';

  @override
  String get appTagline => 'Vriendelijkheid groeit als je deelt';

  @override
  String get communityNetwork => 'Netwerk voor wederzijdse hulp';

  @override
  String get completeHelpTitle => 'Hulp voltooien';

  @override
  String get howWasExperience => 'Hoe was je ervaring? Geef een beoordeling:';

  @override
  String get completeAndRateTooltip => 'Voltooien en beoordelen';

  @override
  String get completed => 'Voltooid';

  @override
  String get online => 'Online';

  @override
  String get noMessagesYet => 'Nog geen berichten — schrijf het eerste';

  @override
  String get writeMessageHint => 'Schrijf een bericht...';

  @override
  String get connectionCompletedThanks => 'Verbinding voltooid. Bedankt!';

  @override
  String chatMessageSentBody(String title) {
    return 'Je stuurde een bericht in de chat \"$title\".';
  }

  @override
  String completedWithStarsBody(String title, int stars) {
    return '\"$title\" is voltooid en kreeg $stars sterren.';
  }

  @override
  String get myRequests => 'Mijn advertenties';

  @override
  String get noRequestsYet => 'Nog geen advertenties';

  @override
  String get noRequestsYetHint =>
      'Begin met \"Nieuwe advertentie\" op het homescherm.';

  @override
  String get deleteRequestTitle => 'Dit verzoek verwijderen?';

  @override
  String deleteRequestBody(String title) {
    return '\"$title\" wordt permanent verwijderd.';
  }

  @override
  String get requestDeletedTitle => 'Verzoek verwijderd';

  @override
  String requestDeletedBody(String title) {
    return '\"$title\" is verwijderd.';
  }

  @override
  String get requestClosedTitle => 'Verzoek gesloten';

  @override
  String requestClosedBody(String title) {
    return '\"$title\" is gesloten.';
  }

  @override
  String get connectionAcceptedTitle => 'Verbinding geaccepteerd';

  @override
  String get connectionRejectedTitle => 'Verbinding afgewezen';

  @override
  String get interestAcceptedBody =>
      'De interesse is geaccepteerd, je kunt beginnen te chatten.';

  @override
  String get interestRejectedBody => 'De interesse is afgewezen.';

  @override
  String get statusOpen => 'Open';

  @override
  String get statusClosed => 'Gesloten';

  @override
  String get statusPending => 'In afwachting';

  @override
  String get statusActive => 'Actief';

  @override
  String get statusRejected => 'Afgewezen';

  @override
  String get notifications => 'Meldingen';

  @override
  String get noNotifications => 'Nog geen meldingen';

  @override
  String get noNotificationsHint =>
      'Activiteit rond verzoeken en verbindingen verschijnt hier.';

  @override
  String get timeNow => 'nu';

  @override
  String minutesAgo(int count) {
    return '$count min geleden';
  }

  @override
  String hoursAgo(int count) {
    return '$count u geleden';
  }

  @override
  String daysAgo(int count) {
    return '$count d geleden';
  }

  @override
  String get editProfile => 'Profiel bewerken';

  @override
  String get locationDistrict => 'Locatie (wijk / district)';

  @override
  String get skillsLabel => 'Vaardigheden / wat je kunt aanbieden';

  @override
  String get couldNotSaveRetry => 'Opslaan mislukt, probeer het opnieuw.';

  @override
  String get interestSentTitle => 'Interesse verzonden';

  @override
  String interestSentBody(String title) {
    return 'Je interesse in \"$title\" is opgeslagen. Je kunt chatten via het tabblad Verbindingen.';
  }

  @override
  String get interestSavedSnack =>
      'Interesse opgeslagen — toegevoegd aan het tabblad Verbindingen.';

  @override
  String get interestFailedSnack =>
      'Interesse opslaan mislukt, probeer het opnieuw.';

  @override
  String get requestNoLongerAvailable =>
      'Dit verzoek is niet meer beschikbaar.';

  @override
  String openRequestsCount(int count) {
    return '$count open advertenties';
  }

  @override
  String get sortNewest => 'Nieuwste';

  @override
  String get sortEndingSoon => 'Loopt binnenkort af';

  @override
  String get nearbyRequests => 'Verzoeken in de buurt';

  @override
  String get nearbyRequestsHint =>
      'Aanvragen en aanbiedingen bij jou in de buurt. Pins tonen het globale gebied, geen exact adres.';

  @override
  String get connectionsSubtitle =>
      'Verzoeken waarin je geïnteresseerd bent en hun status';

  @override
  String get noConnectionsYet => 'Nog geen verbindingen';

  @override
  String get noConnectionsHint =>
      'Als je bij een verzoek op \"Ik kan helpen\" tikt, verschijnt het hier.';

  @override
  String get chat => 'Chat';

  @override
  String get statInterests => 'Interesses';

  @override
  String get statHelps => 'Hulp';

  @override
  String get statRating => 'Score';

  @override
  String get logOut => 'Uitloggen';

  @override
  String get deleteAccountTitle => 'Account verwijderen?';

  @override
  String get deleteAccountBody =>
      'Je account, profiel, advertenties, aanmeldingen en je verzonden berichten worden permanent verwijderd. Beoordelingen die anderen je gaven kunnen zonder je profiel blijven bestaan. Dit kan niet ongedaan worden gemaakt.';

  @override
  String get deleteMyAccount => 'Mijn account verwijderen';

  @override
  String get cannotBeUndone => 'Dit kan niet ongedaan worden gemaakt';

  @override
  String get privacyPolicy => 'Privacybeleid';

  @override
  String get privacySubtitle => 'Hoe worden je gegevens gebruikt?';

  @override
  String get privacyBody =>
      'In de demomodus worden alle gegevens alleen op je apparaat opgeslagen en nooit naar een server gestuurd.\n\nIn Firebase-modus worden gegevens opgeslagen in Google Firebase (Auth + Firestore). Je locatie wordt alleen op wijk-/districtniveau gedeeld; je exacte locatie wordt nooit gedeeld.';

  @override
  String get helpFaq => 'Hulp & FAQ';

  @override
  String get helpFaqSubtitle => 'Veelgestelde vragen';

  @override
  String get helpFaqBody =>
      '• Hoe maak ik een verzoek? Gebruik de knop \"Verzoek toevoegen\" op het homescherm.\n• Wat doet \"Ik kan helpen\"? Het stuurt een verbindingsverzoek; je kunt chatten via het tabblad Verbindingen.\n• Hoe voltooi ik hulp? Gebruik de ✓-knop in het chatscherm om af te ronden en een beoordeling te geven.\n• Wat is de demomodus? Een serverloze modus met voorbeeldgegevens; je gegevens blijven op je apparaat.';

  @override
  String get aboutApp => 'Over de app';

  @override
  String get aboutBody =>
      'Elver — Steek een handje toe, in de buurt\nVersie 1.0.0\n\nEen platform voor wederzijdse hulp in de buurt. Vriendelijkheid groeit als je deelt.';

  @override
  String durationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen',
      one: '1 dag',
    );
    return '$_temp0';
  }

  @override
  String get newMessageTitle => 'Nieuw bericht';

  @override
  String get kindRequest => 'Ik heb hulp nodig';

  @override
  String get kindOffer => 'Ik kan aanbieden';

  @override
  String get badgeRequest => 'Verzoek';

  @override
  String get badgeOffer => 'Aanbod';

  @override
  String get filterRequests => 'Verzoeken';

  @override
  String get filterOffers => 'Aanbiedingen';

  @override
  String get newOfferTitle => 'Aanbod maken';

  @override
  String get editListingTitle => 'Advertentie bewerken';

  @override
  String get iAmInterested => 'Ik heb interesse';

  @override
  String get offeredBy => 'Aangeboden door';

  @override
  String get matchesYourSkills => 'Past bij je vaardigheden';

  @override
  String get matchesYourRequest => 'Past bij je verzoek';

  @override
  String get listingPublishedTitle => 'Advertentie gepubliceerd';

  @override
  String get listingUpdatedTitle => 'Advertentie bijgewerkt';

  @override
  String get report => 'Melden';

  @override
  String get blockUser => 'Gebruiker blokkeren';

  @override
  String get unblock => 'Deblokkeren';

  @override
  String get blockedUsers => 'Geblokkeerde gebruikers';

  @override
  String get noBlockedUsers => 'Je hebt niemand geblokkeerd.';

  @override
  String get reportListingTitle => 'Deze advertentie melden';

  @override
  String get reportReasonSpam => 'Spam of oplichting';

  @override
  String get reportReasonInappropriate => 'Ongepaste inhoud';

  @override
  String get reportReasonSafety => 'Veiligheidszorg';

  @override
  String get reportReasonOther => 'Anders';

  @override
  String get reportSent => 'Bedankt, je melding is verzonden. We bekijken het.';

  @override
  String blockConfirmTitle(String name) {
    return '$name blokkeren?';
  }

  @override
  String get blockConfirmBody =>
      'Je ziet hun advertenties niet meer. Je kunt dit later opheffen in Instellingen.';

  @override
  String get userBlocked =>
      'Gebruiker geblokkeerd. Hun advertenties zijn verborgen.';

  @override
  String get safetyTipsTitle => 'Blijf veilig';

  @override
  String get safetyTipsBody =>
      'Advertenties tonen alleen een globale omgeving. Spreek zo mogelijk eerst af op een openbare plek, vertel iemand waar je heen gaat en deel je exacte adres alleen in de chat nadat jullie het eens zijn en het goed voelt. Deel nooit betaalgegevens.';

  @override
  String get waitingForAcceptance => 'Wachten';

  @override
  String get passwordTooShort => 'Minimaal 6 tekens';

  @override
  String get signInRequired => 'Log opnieuw in om verder te gaan.';

  @override
  String get notifApplicationReceivedTitle => 'Nieuwe interesse';

  @override
  String notifApplicationReceivedBody(String actor, String listing) {
    return '$actor heeft interesse in “$listing”.';
  }

  @override
  String get notifApplicationAcceptedTitle => 'Interesse geaccepteerd';

  @override
  String notifApplicationAcceptedBody(String listing) {
    return 'Je interesse in “$listing” is geaccepteerd. Je kunt beginnen met chatten.';
  }

  @override
  String get notifApplicationRejectedTitle => 'Interesse afgewezen';

  @override
  String notifApplicationRejectedBody(String listing) {
    return 'Je interesse in “$listing” is deze keer afgewezen.';
  }

  @override
  String get notifMessageReceivedTitle => 'Nieuw bericht';

  @override
  String notifMessageReceivedBody(String actor, String listing) {
    return '$actor stuurde je een bericht over “$listing”.';
  }

  @override
  String get notifHelpCompletedTitle => 'Hulp voltooid';

  @override
  String notifHelpCompletedBody(String actor, String listing, int stars) {
    return '$actor markeerde “$listing” als voltooid en gaf $stars sterren.';
  }

  @override
  String get mapApproximateArea => 'Globaal gebied';

  @override
  String get mapNoListings => 'Nog geen advertenties op de kaart';

  @override
  String mapListingsCount(int count) {
    return '$count advertenties';
  }

  @override
  String mapDistanceKm(String km) {
    return '$km km verderop';
  }

  @override
  String get mapYourArea => 'Jouw gebied';

  @override
  String get sortDistance => 'Dichtstbij eerst';

  @override
  String get recentSearches => 'Recente zoekopdrachten';

  @override
  String get clearRecentSearches => 'Recente wissen';

  @override
  String get clearAllFilters => 'Alle filters wissen';

  @override
  String get similarListings => 'Vergelijkbare advertenties';

  @override
  String get shareListing => 'Advertentie delen';

  @override
  String get listingLinkCopied => 'Advertentielink gekopieerd';

  @override
  String get radiusAll => 'Elke afstand';

  @override
  String radiusKm(int km) {
    return '$km km';
  }

  @override
  String get verifyEmailTitle => 'Bevestig je e-mail';

  @override
  String get verifyEmailBody =>
      'Bevestig je e-mail om vertrouwen op te bouwen en een verificatiebadge op je advertenties te krijgen.';

  @override
  String get verifyEmailResend => 'E-mail opnieuw sturen';

  @override
  String get verifyEmailCheck => 'Ik heb bevestigd';

  @override
  String get verifyEmailSent =>
      'Bevestigingsmail verstuurd. Controleer je inbox.';

  @override
  String get verifyEmailDone => 'E-mail bevestigd. Bedankt!';

  @override
  String get verifyEmailPending =>
      'Nog niet bevestigd. Open de link in je e-mail en probeer het opnieuw.';

  @override
  String get verifiedBadge => 'Bevestigd e-mailadres';

  @override
  String get profileCompleteTitle => 'Maak je profiel compleet';

  @override
  String get profileCompleteBody =>
      'Voeg je stad en vaardigheden toe zodat buren je kunnen vinden en vertrouwen.';

  @override
  String get profileCompleteAction => 'Profiel bewerken';

  @override
  String get placeSearchHint => 'Zoek je stad (wereldwijd)';

  @override
  String get placeSearchEmpty =>
      'Geen stad gevonden. Probeer een andere spelling.';

  @override
  String get placeSearchFailed =>
      'Stad zoeken niet beschikbaar. Controleer je verbinding.';

  @override
  String get locationPrivacyNote =>
      'Alleen je globale omgeving (stad) is openbaar zichtbaar. Deel je exacte adres alleen in de chat als je dat zelf wilt.';

  @override
  String get showOriginal => 'Origineel';

  @override
  String get showTranslation => 'Vertaling';

  @override
  String get translating => 'Vertalen…';

  @override
  String get settingsTranslateMessages => 'Inkomende berichten vertalen';

  @override
  String get settingsTranslateSubtitle =>
      'Wordt op je apparaat vertaald naar de app-taal. Tik op “Origineel” bij een bericht om de oorspronkelijke tekst te zien.';

  @override
  String get continueWithGoogle => 'Doorgaan met Google';

  @override
  String get googleNotEnabled =>
      'Inloggen met Google is nog niet ingeschakeld. Gebruik voorlopig e-mail.';

  @override
  String get accountExistsDifferent =>
      'Er bestaat al een account met dit e-mailadres via een andere inlogmethode. Log eerst in met je wachtwoord.';

  @override
  String get deleteAccountFailed =>
      'Account kon niet worden verwijderd. Probeer het opnieuw.';

  @override
  String get deleteNeedsRelogin =>
      'Log voor de veiligheid uit en opnieuw in, en verwijder daarna meteen je account.';

  @override
  String listingsWithinKm(int count, int km) {
    return '$count advertenties binnen $km km';
  }

  @override
  String get republish => 'Opnieuw plaatsen';

  @override
  String incomingInterests(int count) {
    return 'Ontvangen interesses ($count)';
  }

  @override
  String get myOffersTab => 'Mijn aanbod';

  @override
  String get myRequestsTab => 'Mijn aanvragen';

  @override
  String get activeTab => 'Actief';

  @override
  String get viewListingHint => 'Tik om advertentie te bekijken';

  @override
  String get notifListingExpiredTitle => 'Advertentie verlopen';

  @override
  String notifListingExpiredBody(String listing) {
    return '“$listing” is verlopen en staat nu inactief. Tik om opnieuw te plaatsen.';
  }

  @override
  String get cat_home_repair => 'Huis & reparaties';

  @override
  String get cat_cleaning => 'Schoonmaak & huishouden';

  @override
  String get cat_food => 'Eten';

  @override
  String get cat_care => 'Zorg & gezelschap';

  @override
  String get cat_education => 'Onderwijs & taal';

  @override
  String get cat_tech => 'Technologie';

  @override
  String get cat_transport => 'Vervoer & verhuizen';

  @override
  String get cat_vehicle => 'Auto & fiets';

  @override
  String get cat_official => 'Officiële zaken & tolken';

  @override
  String get cat_crafts => 'Handwerk & maken';

  @override
  String get cat_social => 'Sport & gezelligheid';

  @override
  String get cat_other => 'Overig';

  @override
  String get skill_electrical => 'Elektriciteit';

  @override
  String get skill_plumbing => 'Loodgieterswerk';

  @override
  String get skill_painting => 'Schilderen';

  @override
  String get skill_furniture_assembly => 'Meubels monteren';

  @override
  String get skill_carpentry => 'Timmerwerk';

  @override
  String get skill_locks => 'Sloten & sleutels';

  @override
  String get skill_garden => 'Tuinwerk';

  @override
  String get skill_small_repairs => 'Kleine reparaties';

  @override
  String get skill_home_cleaning => 'Huisschoonmaak';

  @override
  String get skill_ironing => 'Strijken';

  @override
  String get skill_windows => 'Ramen wassen';

  @override
  String get skill_moving_help => 'Verhuishulp';

  @override
  String get skill_organizing => 'Huis organiseren';

  @override
  String get skill_laundry => 'Was';

  @override
  String get skill_home_cooking => 'Thuiskoken';

  @override
  String get skill_baking => 'Bakken & gebak';

  @override
  String get skill_grocery_shopping => 'Boodschappen doen';

  @override
  String get skill_meal_delivery => 'Maaltijd bezorgen';

  @override
  String get skill_special_diet => 'Dieetmaaltijden';

  @override
  String get skill_childcare => 'Kinderopvang';

  @override
  String get skill_elderly_companion => 'Gezelschap voor ouderen';

  @override
  String get skill_patient_visit => 'Ziekenbezoek';

  @override
  String get skill_pet_care => 'Huisdierverzorging';

  @override
  String get skill_plant_watering => 'Planten water geven';

  @override
  String get skill_house_sitting => 'Huisoppas';

  @override
  String get skill_math => 'Wiskunde';

  @override
  String get skill_science => 'Natuurwetenschappen';

  @override
  String get skill_homework => 'Huiswerkbegeleiding';

  @override
  String get skill_exam_prep => 'Examenvoorbereiding';

  @override
  String get skill_english => 'Engels';

  @override
  String get skill_turkish => 'Turks';

  @override
  String get skill_dutch => 'Nederlands';

  @override
  String get skill_german => 'Duits';

  @override
  String get skill_conversation_practice => 'Gespreksoefening';

  @override
  String get skill_music => 'Muziekinstrument';

  @override
  String get skill_phone_computer_help => 'Telefoon- / computerhulp';

  @override
  String get skill_internet_setup => 'Internet installeren';

  @override
  String get skill_software => 'Software';

  @override
  String get skill_website => 'Website';

  @override
  String get skill_photo_video => 'Foto / video';

  @override
  String get skill_cv_documents => 'CV & documenten';

  @override
  String get skill_car_transport => 'Vervoer met auto';

  @override
  String get skill_airport_ride => 'Luchthavenrit';

  @override
  String get skill_heavy_lifting => 'Tilwerk hulp';

  @override
  String get skill_moving_transport => 'Verhuisvervoer';

  @override
  String get skill_bike_delivery => 'Fietsbezorging';

  @override
  String get skill_bike_repair => 'Fietsreparatie';

  @override
  String get skill_tire_change => 'Band wisselen';

  @override
  String get skill_jump_start => 'Startkabels';

  @override
  String get skill_car_maintenance => 'Klein auto-onderhoud';

  @override
  String get skill_form_filling => 'Formulieren invullen';

  @override
  String get skill_letter_reading => 'Brieven lezen/uitleggen';

  @override
  String get skill_interpreting => 'Tolken';

  @override
  String get skill_appointment_companion => 'Begeleiding naar afspraak';

  @override
  String get skill_application_help => 'Aanvraag hulp';

  @override
  String get skill_sewing => 'Naaien';

  @override
  String get skill_clothing_repair => 'Kleding repareren';

  @override
  String get skill_knitting => 'Breien';

  @override
  String get skill_woodwork => 'Houtwerk';

  @override
  String get skill_handmade_gifts => 'Handgemaakte cadeaus';

  @override
  String get skill_walking_buddy => 'Wandelmaatje';

  @override
  String get skill_running => 'Hardlopen';

  @override
  String get skill_cycling_tour => 'Fietstocht';

  @override
  String get skill_yoga => 'Yoga';

  @override
  String get skill_board_games => 'Bord- / kaartspellen';

  @override
  String get skill_chat_companion => 'Praatmaatje';

  @override
  String get bioLabel => 'Over mij';

  @override
  String get bioHint => 'Een zin of twee over jezelf (optioneel)';

  @override
  String get languagesLabel => 'Talen die ik spreek';

  @override
  String memberSince(String date) {
    return 'Lid sinds $date';
  }

  @override
  String get reviewsLabel => 'Beoordelingen';

  @override
  String get noReviewsYet => 'Nog geen beoordelingen';

  @override
  String get activeListingsLabel => 'Actieve advertenties';

  @override
  String get completedHelpsLabel => 'Voltooide hulp';

  @override
  String get subCategoryLabel => 'Specifieker (optioneel)';

  @override
  String get skillsHint =>
      'Kies er maximaal 12. Zichtbaar op je openbare profiel.';

  @override
  String get ratingCommentHint => 'Voeg een korte opmerking toe (optioneel)';

  @override
  String get viewProfile => 'Profiel bekijken';

  @override
  String get noActiveListings => 'Geen actieve advertenties';

  @override
  String get groupActivity => 'Groepsactiviteit';

  @override
  String get groupActivityHint =>
      'Accepteer meerdere mensen en chat samen als groep.';

  @override
  String get capacityLabel => 'Deelnemers';

  @override
  String get eventDateLabel => 'Datum & tijd activiteit';

  @override
  String get pickDateTime => 'Kies datum & tijd';

  @override
  String get groupChat => 'Groepschat';

  @override
  String spotsUpTo(int count) {
    return 'Groep · max. $count personen';
  }

  @override
  String participantsOf(int count, int capacity) {
    return '$count/$capacity deelnemers';
  }

  @override
  String get groupFull => 'Groep is vol';

  @override
  String get joinGroup => 'Deelnemen aan groep';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsPreferences => 'Voorkeuren';

  @override
  String get settingsPrivacySafety => 'Privacy & veiligheid';

  @override
  String get settingsHelp => 'Hulp & over';

  @override
  String get joinWaitlist => 'Op wachtlijst';

  @override
  String get waitlisted => 'Op wachtlijst';

  @override
  String get waitlistSnack =>
      'Groep is vol — je staat op de wachtlijst. We laten het weten als er plek vrijkomt.';

  @override
  String get members => 'Leden';

  @override
  String get organizer => 'Organisator';

  @override
  String get removeParticipant => 'Uit groep verwijderen';

  @override
  String removeParticipantBody(String name) {
    return '$name uit deze groep verwijderen? Diegene verliest toegang tot de groepschat.';
  }

  @override
  String get participantRemovedSnack => 'Deelnemer verwijderd.';

  @override
  String get cancelEvent => 'Evenement annuleren';

  @override
  String get cancelEventBody =>
      'Dit evenement annuleren? Alle deelnemers krijgen bericht.';

  @override
  String get eventCancelledSnack =>
      'Evenement geannuleerd, deelnemers ingelicht.';

  @override
  String get rsvpComing => 'Ik kom';

  @override
  String get rsvpNotComing => 'Ik kan niet';

  @override
  String comingCount(int count) {
    return '$count komen';
  }

  @override
  String get notifGroupMessageTitle => 'Nieuw groepsbericht';

  @override
  String notifGroupMessageBody(String actor, String title) {
    return '$actor schreef in $title.';
  }

  @override
  String get notifEventReminderTitle => 'Evenement binnenkort';

  @override
  String notifEventReminderBody(String title) {
    return '$title begint binnen 24 uur.';
  }

  @override
  String get notifEventCancelledTitle => 'Evenement geannuleerd';

  @override
  String notifEventCancelledBody(String title) {
    return '$title is geannuleerd door de organisator.';
  }

  @override
  String get notifParticipantRemovedTitle => 'Uit groep verwijderd';

  @override
  String notifParticipantRemovedBody(String title) {
    return 'Je bent verwijderd uit $title.';
  }

  @override
  String get addPhoto => 'Foto toevoegen';

  @override
  String get changePhoto => 'Foto wijzigen';

  @override
  String get removePhoto => 'Verwijderen';

  @override
  String get photoTooLarge =>
      'Foto is zelfs na compressie te groot. Probeer een andere.';

  @override
  String get signInWrongCredentials => 'E-mail of wachtwoord is onjuist.';

  @override
  String get signInTooManyAttempts =>
      'Te veel pogingen. Wacht een paar minuten en probeer opnieuw.';

  @override
  String get signInNetworkError =>
      'Netwerkfout. Controleer je verbinding en probeer opnieuw.';

  @override
  String get moderation => 'Moderatie';

  @override
  String get moderationSubtitle =>
      'Beoordeel meldingen, verwijder advertenties, ban gebruikers';

  @override
  String get noReports => 'Geen meldingen hier.';

  @override
  String get reportsOpen => 'Open';

  @override
  String get reportsAll => 'Alles';

  @override
  String get markReviewed => 'Markeer als beoordeeld';

  @override
  String get dismissReport => 'Afwijzen';

  @override
  String get deleteListing => 'Advertentie verwijderen';

  @override
  String get deleteListingBody =>
      'Deze advertentie en de foto worden permanent verwijderd.';

  @override
  String get banUser => 'Gebruiker bannen';

  @override
  String banUserBody(String name) {
    return '$name kan geen advertenties meer maken, reageren of berichten sturen.';
  }

  @override
  String get unbanUser => 'Ban opheffen';

  @override
  String get userBanned => 'Gebruiker geband.';

  @override
  String get userUnbanned => 'Ban opgeheven.';

  @override
  String get listingDeleted => 'Advertentie verwijderd.';

  @override
  String reportedBy(String name) {
    return 'Gemeld door $name';
  }

  @override
  String reportOwner(String name) {
    return 'Eigenaar: $name';
  }

  @override
  String get statusReviewed => 'Beoordeeld';

  @override
  String get statusDismissed => 'Afgewezen';

  @override
  String get completeEvent => 'Evenement afronden';

  @override
  String get completeEventBody =>
      'Dit evenement als afgerond markeren? Deelnemers kunnen elkaar daarna beoordelen.';

  @override
  String get rateParticipants => 'Deelnemers beoordelen';

  @override
  String get rateOrganizer => 'Organisator beoordelen';

  @override
  String get submitRatings => 'Beoordelingen versturen';

  @override
  String get ratingsSent => 'Bedankt, je beoordelingen zijn opgeslagen.';

  @override
  String get eventCompletedSnack =>
      'Evenement afgerond. Je kunt deelnemers nu beoordelen.';

  @override
  String get notifEventCompletedTitle => 'Evenement afgerond';

  @override
  String notifEventCompletedBody(String title) {
    return '\"$title\" is afgerond. Je kunt de organisator beoordelen in de groepschat.';
  }

  @override
  String get tapStarsHint => 'Tik op de sterren per persoon en verstuur.';

  @override
  String get viewListing => 'Advertentie bekijken';

  @override
  String get introTitle => 'Stel jezelf voor';

  @override
  String get introHint => 'Optioneel: wanneer kun je, wat kun je meebrengen?';

  @override
  String get sendInterest => 'Interesse sturen';

  @override
  String get startChat => 'Chat starten';

  @override
  String get selectPerson => 'Selecteren';

  @override
  String get selectedSnack => 'Geselecteerd. Anderen staan op de wachtlijst.';

  @override
  String get statusChatting => 'In gesprek';

  @override
  String get statusNotSelected => 'Niet geselecteerd';

  @override
  String get capacityNeedLabel => 'Hoeveel mensen heb je nodig?';

  @override
  String get capacityOfferLabel =>
      'Hoeveel mensen kunnen meedoen / kun je helpen?';

  @override
  String get capacityHint =>
      'Als de plekken vol zijn, gaat nieuwe interesse naar de wachtlijst. Je kunt eerst met meerdere mensen chatten en dan selecteren.';

  @override
  String get fullBadge => 'Vol';

  @override
  String get chatLimitReached =>
      'Je hebt al 5 open chats voor deze advertentie. Selecteer of sluit er eerst een.';

  @override
  String get chatClosedNote => 'Dit gesprek is gesloten.';

  @override
  String get whoCameTitle => 'Wie kwamen er echt?';

  @override
  String get whoCameHint =>
      'Alleen wie kwam kan beoordelen en beoordeeld worden.';

  @override
  String get notifChatStartedTitle => 'De eigenaar startte een chat';

  @override
  String notifChatStartedBody(String title) {
    return 'Voor \"$title\" — zeg hallo en spreek de details af.';
  }

  @override
  String get notifNotSelectedTitle => 'Iemand anders is geselecteerd';

  @override
  String notifNotSelectedBody(String title) {
    return 'Voor \"$title\" heeft de eigenaar met iemand anders afgesproken. Je staat op de wachtlijst; we laten het weten als er plek vrijkomt. Bedankt voor je interesse!';
  }

  @override
  String get notifSpotOpenedTitle => 'Er is een plek vrijgekomen';

  @override
  String notifSpotOpenedBody(String title) {
    return 'Voor \"$title\" is een plek vrijgekomen. De eigenaar kan je vanaf de wachtlijst benaderen.';
  }

  @override
  String get removeSelected => 'Selectie verwijderen';

  @override
  String get reportReviewedSnack =>
      'Gemarkeerd als beoordeeld. Alle meldingen worden getoond.';

  @override
  String get reportDismissedSnack =>
      'Melding gesloten. Alle meldingen worden getoond.';

  @override
  String get withdrawInterest => 'Intrekken';

  @override
  String get giveUpSpot => 'Mijn plek opgeven';

  @override
  String get withdrawConfirmTitle => 'Je terugtrekken van deze advertentie?';

  @override
  String get withdrawConfirmBody =>
      'De eigenaar krijgt bericht. Als je een plek had, komt die vrij voor de wachtlijst.';

  @override
  String get statusWithdrawn => 'Ingetrokken';

  @override
  String get withdrawnSnack =>
      'Je hebt je teruggetrokken. De eigenaar is ingelicht.';

  @override
  String get notifApplicantWithdrawnTitle => 'Iemand heeft zich teruggetrokken';

  @override
  String notifApplicantWithdrawnBody(String title) {
    return 'Voor \"$title\" heeft een geïnteresseerde zich teruggetrokken.';
  }

  @override
  String get notifListingClosedTitle => 'Advertentie gesloten';

  @override
  String notifListingClosedBody(String title) {
    return '\"$title\" is gesloten of verlopen, dus je interesse is beëindigd. Bedankt voor je aanbod!';
  }

  @override
  String get reportReasonPhoto => 'Ongepaste foto';

  @override
  String get photoReportChip => 'Fotomelding';

  @override
  String get rateLimitReached =>
      'Je doet dit te vaak. Wacht even en probeer opnieuw.';

  @override
  String get blockedChatNote =>
      'Je hebt deze persoon geblokkeerd, dus deze chat is gesloten. Deblokkeer in Instellingen om weer te schrijven.';

  @override
  String get clearDate => 'Datum wissen';

  @override
  String get appSlogan => 'Steek een handje toe, in de buurt';

  @override
  String get favorites => 'Favorieten';

  @override
  String get favoriteAdd => 'Bewaar als favoriet';

  @override
  String get favoriteRemove => 'Verwijder uit favorieten';

  @override
  String get noFavoritesYet => 'Nog geen favorieten';

  @override
  String get noFavoritesHint =>
      'Tik op het hart bij een advertentie om die hier te bewaren.';

  @override
  String get repeatWeekly => 'Wekelijks herhalen';

  @override
  String get repeatWeeklyHint =>
      'Als de advertentie verloopt, wordt die automatisch opnieuw geplaatst met dezelfde looptijd.';

  @override
  String get notifListingRepublishedTitle => 'Advertentie opnieuw geplaatst';

  @override
  String get previewYou => 'Jij';

  @override
  String notifListingRepublishedBody(String title) {
    return '\"$title\" is automatisch opnieuw geplaatst omdat wekelijks herhalen aanstaat.';
  }

  @override
  String timeMinutesAgo(int m) {
    return '$m min';
  }

  @override
  String timeHoursAgo(int h) {
    return '$h u';
  }

  @override
  String timeDaysAgo(int d) {
    return '$d d';
  }

  @override
  String get sendMessage => 'Bericht versturen';

  @override
  String get clearSearch => 'Zoekopdracht wissen';

  @override
  String get decreaseCapacity => 'Capaciteit verlagen';

  @override
  String get increaseCapacity => 'Capaciteit verhogen';

  @override
  String get chatToday => 'Vandaag';

  @override
  String get chatYesterday => 'Gisteren';

  @override
  String get messageCopied => 'Bericht gekopieerd';

  @override
  String get linkCopied => 'Link gekopieerd';

  @override
  String get errorStateTitle => 'Er ging iets mis';

  @override
  String get errorStateHint =>
      'Controleer je verbinding en probeer het opnieuw.';

  @override
  String get commonRetry => 'Opnieuw proberen';

  @override
  String get listingDraftRestored => 'Concept hersteld';

  @override
  String get discardDraft => 'Concept verwijderen';

  @override
  String titleTooShort(int min) {
    return 'Titel heeft minstens $min tekens nodig';
  }

  @override
  String descriptionTooShort(int min) {
    return 'Beschrijving heeft minstens $min tekens nodig';
  }

  @override
  String get onboardingExploreDemo => 'Ontdek eerst de demo';

  @override
  String get onboardingNotifTitle => 'Blijf op de hoogte';

  @override
  String get onboardingNotifBody =>
      'Krijg een vriendelijke herinnering voordat je advertentie verloopt en voor groepsevenementen waaraan je meedoet — geen spam, alleen je eigen activiteit.';

  @override
  String get onboardingNotifEnable => 'Meldingen inschakelen';

  @override
  String get onboardingNotifLater => 'Niet nu';

  @override
  String get exportData => 'Mijn gegevens exporteren';

  @override
  String get exportDataSubtitle =>
      'Profiel, advertenties, aanmeldingen en favorieten als JSON';

  @override
  String exportDataCopied(String size) {
    return 'Je gegevens zijn als JSON gekopieerd ($size). Plak ze op een veilige plek.';
  }

  @override
  String exportDataDownloaded(String size) {
    return 'Je gegevens zijn als JSON gedownload ($size).';
  }

  @override
  String get exportDataFailed => 'Exporteren mislukt. Probeer het opnieuw.';

  @override
  String feedShowMore(int count) {
    return 'Nog $count tonen';
  }
}
