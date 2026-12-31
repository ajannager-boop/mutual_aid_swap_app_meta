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
  String get commonLoading => 'Laden…';

  @override
  String get onboarding1Title => 'Hulp vragen is makkelijk';

  @override
  String get onboarding1Body =>
      'Beschrijf wat je nodig hebt, kies een categorie en deel het. Mensen in je buurt zien je.';

  @override
  String get onboarding2Title => 'Bied aan, match, help elkaar';

  @override
  String get onboarding2Body =>
      'Plaats wat je kunt aanbieden en toon interesse in verzoeken. De eigenaar kiest met wie te chatten, daarna spreken jullie de details samen af.';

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
  String get requestTitleLabel => 'Titel';

  @override
  String get requestDescriptionLabel => 'Beschrijving';

  @override
  String get eventDateInTextHint =>
      'Afspraak of activiteit? Schrijf datum en tijd hier in de tekst.';

  @override
  String get rewardNoteLabel => 'Bedankje (optioneel)';

  @override
  String get durationLabel => 'Duur';

  @override
  String get create => 'Maken';

  @override
  String saveError(String error) {
    return 'Opslagfout: $error';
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
  String get completeHelpTitle => 'Hulp voltooien';

  @override
  String get howWasExperience => 'Hoe was je ervaring? Geef een beoordeling:';

  @override
  String get completeAndRateTooltip => 'Voltooien en beoordelen';

  @override
  String get completed => 'Voltooid';

  @override
  String get noMessagesYet => 'Nog geen berichten — schrijf het eerste';

  @override
  String get writeMessageHint => 'Schrijf een bericht...';

  @override
  String get connectionCompletedThanks => 'Verbinding voltooid. Bedankt!';

  @override
  String get ownListingHint => 'Dit is je eigen advertentie';

  @override
  String get ownListingManage => 'Beheer in Mijn advertenties';

  @override
  String get reviewInterest => 'Interesse bekijken';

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
  String get connectionAcceptedTitle => 'Verbinding geaccepteerd';

  @override
  String get connectionRejectedTitle => 'Verbinding afgewezen';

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
  String get skillsLabel => 'Vaardigheden / wat je kunt aanbieden';

  @override
  String get couldNotSaveRetry => 'Opslaan mislukt, probeer het opnieuw.';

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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open advertenties',
      one: '1 open advertentie',
    );
    return '$_temp0';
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
      'Je account, profiel, advertenties, aanvragen en je verzonden berichten worden permanent verwijderd. Gemeenschappen waarvan je eigenaar bent gaan over naar de langstzittende moderator of het langstzittende lid (of worden verwijderd als je het enige lid bent). Beoordelingen die anderen je gaven kunnen zonder je profiel blijven bestaan. Dit kan niet ongedaan worden gemaakt.';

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
      'In de demomodus blijft alles op je apparaat en wordt niets naar een server gestuurd.\n\nMet een account worden je gegevens opgeslagen in Google Firebase (Auth + Firestore). Je e-mail is privé en nooit zichtbaar op je openbare profiel; alleen een globaal wijkgebied wordt getoond, nooit een exact adres of huisnummer — deel dat alleen in de chat als je dat wilt.\n\nVermeldingen en berichten van anderen worden waar ondersteund op je apparaat vertaald. Je gegevens staan in je account. Je kunt je account verwijderen in Instellingen; verwijdering verwijdert je profiel, vermeldingen, aanvragen en verzonden berichten.';

  @override
  String get helpFaq => 'Hulp & FAQ';

  @override
  String get helpFaqSubtitle => 'Veelgestelde vragen';

  @override
  String get helpFaqBody =>
      '• Hoe maak ik een vermelding? Gebruik “Nieuwe vermelding” op het homescherm.\n• Wat doet “Ik kan helpen”? Het stuurt je interesse (met optionele intro). De eigenaar kan met een paar mensen chatten en kiest dan wie de plek krijgt — volg de status in Verbindingen.\n• Groep vol? Je komt op de wachtlijst; de eigenaar kan je contacteren als er plek vrijkomt.\n• Hoe rond ik hulp af? Tik in de chat op de afrondknop; beoordelen is optioneel.\n• Waarom is mijn locatie globaal? Alleen je wijkgebied is openbaar. Deel een exact adres alleen in de chat als je dat wilt.\n• Wat is de demomodus? Voorbeeldgegevens alleen op je apparaat; maak een account om echt te verbinden.';

  @override
  String get aboutApp => 'Over de app';

  @override
  String get aboutBody =>
      'Elver — Steek een handje toe, in de buurt\n\nEen platform voor wederzijdse hulp in de buurt. Vraag hulp, bied aan wat je kunt, en laat vriendelijkheid groeien als je deelt.';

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
  String get placeSearchHint => 'Zoek straat, buurt of stad';

  @override
  String get placeSearchEmpty =>
      'Geen plaats gevonden. Probeer een andere spelling.';

  @override
  String get placeSearchFailed =>
      'Plaats zoeken niet beschikbaar. Controleer je verbinding.';

  @override
  String get locationPrivacyNote =>
      'Alleen je straatgebied, buurt en stad zijn openbaar — nooit je huisnummer of exacte adres. Deel je exacte adres alleen in de chat als je dat zelf wilt.';

  @override
  String get useMyLocation => 'Gebruik mijn locatie';

  @override
  String get locatingArea => 'Je gebied wordt gezocht…';

  @override
  String get detectedAreaTitle => 'Gevonden gebied';

  @override
  String get useDetectedArea => 'Gebruik dit gebied';

  @override
  String get locationDenied =>
      'Locatietoestemming geweigerd. Zoek in plaats daarvan je straat of buurt.';

  @override
  String get locationUnavailable =>
      'Locatie nu niet beschikbaar. Zoek in plaats daarvan je straat of buurt.';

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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count advertenties binnen $km km',
      one: '1 advertentie binnen $km km',
    );
    return '$_temp0';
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
      'Geselecteerde deelnemers delen een groepschat en ronden samen af. Capaciteit staat los: veel helpers kunnen ook één-op-één werken.';

  @override
  String get groupChat => 'Groepschat';

  @override
  String spotsUpTo(int count) {
    return 'Tot $count personen';
  }

  @override
  String participantsOf(int count, int capacity) {
    return '$count/$capacity deelnemers';
  }

  @override
  String get groupFull => 'Groep is vol';

  @override
  String get joinGroup => 'Verzoek om deel te nemen';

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
      'Je staat op de wachtlijst. Als er plek vrijkomt, kan de eigenaar je van daaruit contacteren.';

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
  String get notifGroupMessageTitle => 'Nieuw groepsbericht';

  @override
  String notifGroupMessageBody(String actor, String title) {
    return '$actor schreef in $title.';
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
  String get deleteReportedContent => 'Gemelde inhoud verwijderen';

  @override
  String get deleteReportedContentBody =>
      'De gemelde inhoud wordt permanent verwijderd.';

  @override
  String get reportedContentDeleted => 'Gemelde inhoud verwijderd.';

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
      'Je kunt eerst met maximaal 5 geïnteresseerden chatten en daarna kiezen. De advertentie blijft open tot de plekken vol zijn; pas dan gaan anderen op de wachtlijst.';

  @override
  String get fullBadge => 'Vol';

  @override
  String get capacityUnlimited => 'Onbeperkt';

  @override
  String get unlimitedBadge => '∞ Onbeperkt';

  @override
  String get capacityUnlimitedHint =>
      'Iedereen die interesse heeft kan worden gekozen en één-op-één met je chatten, zonder limiet van 5 chats. De advertentie raakt nooit vol en niemand komt op een wachtlijst.';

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
  String get appSlogan => 'Steek een handje toe, in de buurt';

  @override
  String get heroHeadline => 'Steek een hand toe.\nHelp je buren.';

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
  String get repeatWeekly => 'Automatisch opnieuw plaatsen bij afloop';

  @override
  String get repeatWeeklyHint =>
      'Als de advertentie verloopt, wordt die automatisch opnieuw geplaatst met dezelfde looptijd.';

  @override
  String get notifListingRepublishedTitle => 'Advertentie opnieuw geplaatst';

  @override
  String get previewYou => 'Jij';

  @override
  String notifListingRepublishedBody(String title) {
    return '\"$title\" is automatisch opnieuw geplaatst omdat automatisch opnieuw plaatsen aanstaat.';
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
  String get copyMessage => 'Bericht kopiëren';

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
      'Krijg een vriendelijke herinnering voordat je advertentie verloopt — geen spam, alleen je eigen activiteit.';

  @override
  String get onboardingNotifEnable => 'Meldingen inschakelen';

  @override
  String get onboardingNotifLater => 'Niet nu';

  @override
  String feedShowMore(int count) {
    return 'Nog $count tonen';
  }

  @override
  String get sendPhoto => 'Foto versturen';

  @override
  String get photoPreview => '📷 Foto';

  @override
  String get connFilterActive => 'Actief';

  @override
  String get connFilterWaiting => 'Wachtend';

  @override
  String get connFilterFinished => 'Afgerond';

  @override
  String get showPassword => 'Wachtwoord tonen';

  @override
  String get hidePassword => 'Wachtwoord verbergen';

  @override
  String get signUpEmailInUse =>
      'Er bestaat al een account met dit e-mailadres. Probeer in te loggen.';

  @override
  String get signUpWeakPassword =>
      'Dat wachtwoord is te zwak. Gebruik minstens 6 tekens, liefst langer.';

  @override
  String get signUpInvalidEmail => 'Dat e-mailadres lijkt niet geldig.';

  @override
  String get signUpPrivacyPrefix =>
      'Door een account te maken ga je akkoord met ons ';

  @override
  String get sessionExpired => 'Je sessie is beëindigd. Log opnieuw in.';

  @override
  String get radiusNeedsLocation =>
      'Stel eerst je stad in zodat afstandsfiltering werkt.';

  @override
  String get setMyCity => 'Mijn stad instellen';

  @override
  String get ownStatusPending =>
      'Interesse verstuurd — wachten op reactie van de eigenaar.';

  @override
  String get ownStatusChatting =>
      'Je chat met de eigenaar over deze vermelding.';

  @override
  String get ownStatusActive => 'Je bent geselecteerd voor deze vermelding.';

  @override
  String get ownStatusWaitlisted =>
      'Je staat op de wachtlijst voor deze vermelding.';

  @override
  String get ownStatusCompleted => 'Deze verbinding is afgerond.';

  @override
  String get ownStatusEnded => 'Je interesse in deze vermelding is beëindigd.';

  @override
  String get placeRequired =>
      'Kies je wijk of stad zodat buren de globale omgeving kennen.';

  @override
  String get kindCapacityLocked =>
      'Type en capaciteit zijn vergrendeld terwijl er mensen geselecteerd zijn. Verwijder eerst de selectie om ze te wijzigen.';

  @override
  String get photoUploadFailedRetry =>
      'Je vermelding is opgeslagen, maar de foto is niet geüpload. Tik opnieuw op opslaan om de foto te herproberen — er wordt geen duplicaat gemaakt.';

  @override
  String get actionFailedRetry =>
      'Dat lukte niet. Controleer je verbinding en probeer opnieuw.';

  @override
  String get listingClosedSnack => 'Vermelding gesloten.';

  @override
  String get listingDeletedSnack => 'Vermelding verwijderd.';

  @override
  String get listingRepublishedSnack => 'Vermelding opnieuw gepubliceerd.';

  @override
  String chatWithPartner(String name) {
    return 'Chat met $name';
  }

  @override
  String get partnerIntroLabel => 'Hun introductie';

  @override
  String get skipRating => 'Afronden zonder beoordeling';

  @override
  String get ratingPickStars =>
      'Tik op een ster om te beoordelen, of rond af zonder beoordeling.';

  @override
  String notifHelpCompletedNoStarsBody(String actor, String listing) {
    return '$actor heeft “$listing” als afgerond gemarkeerd.';
  }

  @override
  String get groupComposerClosed =>
      'Alleen geselecteerde deelnemers kunnen in deze groepschat schrijven.';

  @override
  String get notifEventNoShowTitle => 'Gemarkeerd als niet aanwezig';

  @override
  String notifEventNoShowBody(String title) {
    return 'De organisator heeft je gemarkeerd als niet aanwezig bij “$title”, dus die plek is beëindigd. Neem bij een vergissing contact op met de organisator.';
  }

  @override
  String get markAllRead => 'Alles als gelezen markeren';

  @override
  String get deleteNotification => 'Melding verwijderen';

  @override
  String get clearReadNotifications => 'Gelezen wissen';

  @override
  String get themeLabel => 'Thema';

  @override
  String get themeSystem => 'Systeem';

  @override
  String get themeLight => 'Licht';

  @override
  String get themeDark => 'Donker';

  @override
  String get notifReminders => 'Herinneringen voor vervaldatum';

  @override
  String get notifRemindersSubtitle =>
      'Herinneringen op je apparaat vóór je vermelding verloopt. In-app meldingen blijven altijd in je inbox.';

  @override
  String get changePassword => 'Wachtwoord wijzigen';

  @override
  String get currentPassword => 'Huidig wachtwoord';

  @override
  String get newPassword => 'Nieuw wachtwoord';

  @override
  String get passwordChanged => 'Je wachtwoord is gewijzigd.';

  @override
  String get passwordChangeFailed =>
      'Wachtwoord kon niet worden gewijzigd. Controleer je huidige wachtwoord en probeer opnieuw.';

  @override
  String get passwordChangeGoogleOnly =>
      'Je logt in met Google, dus er is geen Elver-wachtwoord om te wijzigen.';

  @override
  String appVersion(String version) {
    return 'Elver v$version';
  }

  @override
  String get demoSignUpCta => 'Maak een gratis account';

  @override
  String get demoBannerBody =>
      'Je verkent voorbeeldgegevens. Maak een account om echt te plaatsen en te verbinden.';

  @override
  String get demoOwnerReplied =>
      'Demo: de eigenaar heeft gereageerd en een chat met je gestart.';

  @override
  String get browseListings => 'Bekijk vermeldingen';

  @override
  String get yourListing => 'Jouw vermelding';

  @override
  String get mapTilesFailed =>
      'Kaarttegels konden niet laden. Controleer je verbinding; pinnen en vermeldingen werken nog.';

  @override
  String get listingLinkUnavailable =>
      'Die link naar die vermelding is niet meer beschikbaar.';

  @override
  String get listingLinkBlocked =>
      'Die vermelding is van iemand die je hebt geblokkeerd, dus blijft verborgen.';

  @override
  String get sendFile => 'Bestand versturen';

  @override
  String get filePreview => '📎 Bestand';

  @override
  String get fileTooLarge =>
      'Bestand is te groot. Chatbestanden mogen maximaal 700 KB zijn.';

  @override
  String get fileTypeNotAllowed =>
      'Dit bestandstype kan niet worden verstuurd. Documenten, afbeeldingen, audio en zip tot 700 KB zijn toegestaan.';

  @override
  String get fileOpenFailed => 'Kon dat bestand niet openen.';

  @override
  String get fileDownloadHint => 'Tik om te openen of te downloaden';

  @override
  String get mapZoomIn => 'Inzoomen';

  @override
  String get mapResetNorth => 'Noord resetten';

  @override
  String get mapZoomOut => 'Uitzoomen';

  @override
  String mapClusterCount(int count) {
    return '$count advertenties hier. Tik om in te zoomen.';
  }

  @override
  String mapPinLabel(String title, String location) {
    return '$title, $location';
  }

  @override
  String get chatPhotoLabel => 'Fotobericht. Tik voor volledig scherm.';

  @override
  String get messageActionsHint => 'Houd ingedrukt voor berichtacties';

  @override
  String resultsCappedNote(int count) {
    return 'De nieuwste $count worden getoond. Oudere items worden niet geladen.';
  }

  @override
  String get mapListView => 'Lijstweergave';

  @override
  String get photosLabel => 'Foto\'s (maximaal 4)';

  @override
  String get photosTotalTooLarge =>
      'Deze foto\'s zijn samen te groot. Verwijder er een of kies kleinere.';

  @override
  String get photoGalleryLabel => 'Foto\'s van de advertentie';

  @override
  String typingIndicator(String name) {
    return '$name is aan het typen…';
  }

  @override
  String get typingGeneric => 'Aan het typen…';

  @override
  String get seenLabel => 'Gezien';

  @override
  String seenByCount(int count) {
    return 'Gezien door $count';
  }

  @override
  String get sentLabel => 'Verzonden';

  @override
  String get settingsPresence => 'Typ- en leesbevestigingen';

  @override
  String get settingsPresenceSubtitle =>
      'Toon wanneer je typt en berichten hebt gelezen. Uitzetten verbergt die van anderen ook.';

  @override
  String get savedSearches => 'Opgeslagen zoekopdrachten';

  @override
  String get saveSearch => 'Bewaar deze zoekopdracht';

  @override
  String get savedSearchSaved =>
      'Zoekopdracht bewaard. Nieuwe matches verschijnen in je meldingen.';

  @override
  String get savedSearchDeleted => 'Opgeslagen zoekopdracht verwijderd.';

  @override
  String get savedSearchEmpty => 'Nog geen opgeslagen zoekopdrachten';

  @override
  String get savedSearchEmptyHint =>
      'Filter de feed en tik op het bladwijzer-icoon om meldingen te krijgen over nieuwe matches.';

  @override
  String get savedSearchAlertsHint =>
      'Wordt gecontroleerd als je de app opent; nieuwe matches komen in Meldingen.';

  @override
  String get notifSavedSearchTitle =>
      'Nieuwe advertentie voor je opgeslagen zoekopdracht';

  @override
  String notifSavedSearchBody(String title) {
    return '\"$title\" past bij je opgeslagen zoekopdracht.';
  }

  @override
  String get notifCommunityJoinRequestTitle => 'Nieuw lidmaatschapsverzoek';

  @override
  String notifCommunityJoinRequestBody(String actor, String title) {
    return '$actor wil lid worden van \"$title\".';
  }

  @override
  String get notifCommunityJoinApprovedTitle => 'Verzoek goedgekeurd';

  @override
  String notifCommunityJoinApprovedBody(String title) {
    return 'Je bent nu lid van \"$title\".';
  }

  @override
  String get notifCommunityJoinRejectedTitle => 'Verzoek afgewezen';

  @override
  String notifCommunityJoinRejectedBody(String title) {
    return 'Je verzoek om lid te worden van \"$title\" is afgewezen.';
  }

  @override
  String get inviteFriends => 'Vrienden uitnodigen';

  @override
  String get inviteSubtitle => 'Elver werkt het best met buren die je kent';

  @override
  String get inviteMessage =>
      'Doe mee met Elver — steek een handje toe, in de buurt. Vraag hulp, bied aan wat je kunt, leer je buren kennen.';

  @override
  String get inviteCopyLink => 'Uitnodigingslink kopiëren';

  @override
  String get inviteLinkCopied => 'Uitnodigingslink gekopieerd.';

  @override
  String get inviteQrHint =>
      'Laat een buur deze code scannen om Elver te openen.';

  @override
  String get referralQuestion => 'Hoe heb je Elver leren kennen? (optioneel)';

  @override
  String get referralNone => 'Liever niet zeggen';

  @override
  String get referralFriend => 'Een vriend of buur';

  @override
  String get referralQr => 'QR-code';

  @override
  String get referralPoster => 'Poster / flyer';

  @override
  String get referralSocial => 'Social media';

  @override
  String get referralInvite => 'Uitnodigingslink';

  @override
  String get referralOther => 'Anders';

  @override
  String get metricsTitle => 'Pilotcijfers';

  @override
  String get adminAuditTitle => 'Admin-toegangslog';

  @override
  String get metricsUsers => 'Gebruikers';

  @override
  String get metricsListings => 'Advertenties';

  @override
  String get metricsOpenListings => 'Nu open';

  @override
  String get metricsOffers => 'Aanbiedingen';

  @override
  String get metricsRequests => 'Verzoeken';

  @override
  String get metricsApplications => 'Interesses';

  @override
  String get metricsMatches => 'Matches';

  @override
  String get metricsCompleted => 'Afgeronde hulp';

  @override
  String get metricsResponseRate => 'Reactiepercentage';

  @override
  String get metricsCompletionRate => 'Afrondingspercentage';

  @override
  String get metricsReferrals => 'Aanmeldbronnen';

  @override
  String get languageSelectTitle => 'Kies je taal';

  @override
  String get languageSelectSubtitle =>
      'Je kunt dit altijd wijzigen in Instellingen.';

  @override
  String get languageContinue => 'Doorgaan';

  @override
  String get installApp => 'Elver installeren';

  @override
  String get installAppSubtitle => 'Voeg Elver toe aan je startscherm';

  @override
  String get installIosTitle => 'Voeg Elver toe aan je beginscherm';

  @override
  String get installIosSteps =>
      '1. Tik op de Deel-knop in Safari (vierkant met pijl).\n2. Scroll omlaag en tik op \"Zet op beginscherm\".\n3. Tik op \"Voeg toe\" — Elver opent nu als app.';

  @override
  String get installManualTitle => 'Installeer Elver als app';

  @override
  String get installManualSteps =>
      '1. Klik op het installatiepictogram rechts in de adresbalk van Chrome, of open het ⋮-menu (Android: hetzelfde menu).\n2. Kies \"Elver installeren…\" / \"App installeren\" — niet \"Snelkoppeling maken\".\n3. Elver opent in een eigen appvenster met een eigen pictogram. Er wordt geen APK of installatiebestand gedownload; dat is de normale webapp-installatie.';

  @override
  String get installHintBody =>
      'Voeg Elver toe aan je startscherm voor snelle toegang.';

  @override
  String get installNow => 'Installeren';

  @override
  String get installDismiss => 'Niet nu';

  @override
  String get inviteQrShare => 'Toon QR-code & deel';

  @override
  String get platformCardSubtitle =>
      'Deel de QR-code, of open Elver op Android, iPhone en het web.';

  @override
  String get platformPlaySoon => 'Google Play — binnenkort';

  @override
  String get platformPlayGet => 'Download in Google Play';

  @override
  String get platformIosWeb => 'iPhone / Web — open Elver';

  @override
  String get mapLockRotation => 'Kaartrotatie vergrendelen (noord boven)';

  @override
  String get mapUnlockRotation => 'Kaartrotatie ontgrendelen';

  @override
  String get selectAllReports => 'Alles selecteren';

  @override
  String selectedReportsCount(int count) {
    return '$count geselecteerd';
  }

  @override
  String get bulkMarkReviewed => 'Markeer als beoordeeld';

  @override
  String get bulkDismiss => 'Afwijzen';

  @override
  String get bulkClearSelection => 'Wissen';

  @override
  String bulkDoneSnack(int count) {
    return '$count meldingen bijgewerkt.';
  }

  @override
  String get reportHistoryTitle => 'Meldingsgeschiedenis';

  @override
  String historyAboutUser(String name) {
    return 'Meldingen over $name';
  }

  @override
  String historyByUser(String name) {
    return 'Meldingen van $name';
  }

  @override
  String get historyForListing => 'Meldingen voor deze advertentie';

  @override
  String get historyEmpty => 'Geen meldingen in deze geschiedenis.';

  @override
  String get warnUser => 'Gebruiker waarschuwen';

  @override
  String warnUserTitle(String name) {
    return '$name waarschuwen';
  }

  @override
  String get warnReasonLabel => 'Reden';

  @override
  String get warnNoteLabel => 'Notitie (optioneel)';

  @override
  String get warnNoteHint =>
      'Wordt met de waarschuwing aan de gebruiker getoond';

  @override
  String get warnSend => 'Waarschuwing versturen';

  @override
  String get warnSentSnack => 'Waarschuwing verstuurd.';

  @override
  String warningsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waarschuwingen',
      one: '1 waarschuwing',
      zero: 'Geen waarschuwingen',
    );
    return '$_temp0';
  }

  @override
  String get warningsHistoryTitle => 'Waarschuwingen';

  @override
  String get warnReasonSpam => 'Spam of herhaald plaatsen';

  @override
  String get warnReasonInappropriate => 'Ongepast gedrag';

  @override
  String get warnReasonSafety => 'Veiligheidsprobleem';

  @override
  String get warnReasonMisleading => 'Misleidende advertentie';

  @override
  String get warnReasonNoShow => 'Niet komen opdagen';

  @override
  String get warnReasonOther => 'Anders';

  @override
  String get notifAdminWarningTitle => 'Een waarschuwing van het Elver-team';

  @override
  String notifAdminWarningBody(String reason) {
    return 'Reden: $reason. Volg de communityregels zodat iedereen zich hier veilig voelt.';
  }

  @override
  String get templatePickerTitle => 'Begin met een sjabloon';

  @override
  String get templatePickerHint =>
      'Kies er een en pas het aan voor je publiceert — er wordt niets automatisch geplaatst.';

  @override
  String get templateAppliedSnack =>
      'Sjabloon ingevuld — pas het naar wens aan.';

  @override
  String get templateReplaceTitle => 'Wat je schreef vervangen?';

  @override
  String get templateReplaceBody =>
      'Het sjabloon vervangt de huidige titel en beschrijving.';

  @override
  String get tplGroceriesRequestTitle => 'Hulp bij boodschappen deze week';

  @override
  String get tplGroceriesRequestDesc =>
      'Ik kan deze week niet naar de winkel. Kan iemand in de buurt een kleine tas boodschappen voor me halen? Ik deel de lijst en betaal je meteen terug.';

  @override
  String get tplLadderBorrowTitle => 'Een ladder lenen voor een dag';

  @override
  String get tplLadderBorrowDesc =>
      'Ik heb dit weekend een ladder nodig voor een klusje thuis. Mag ik die van jou een dag lenen? Ik haal hem op en breng hem schoon terug.';

  @override
  String get tplMovingHelpTitle => 'Extra handen voor verhuisdozen';

  @override
  String get tplMovingHelpDesc =>
      'Ik verhuis in de buurt en heb ongeveer twee uur hulp nodig met dozen en een paar meubels. Drankjes en snacks zijn van mij.';

  @override
  String get tplLanguagePracticeTitle => 'Samen spreken oefenen';

  @override
  String get tplLanguagePracticeDesc =>
      'Ik leer de taal en wil graag één keer per week spreken oefenen bij een koffie. Ik help je graag in ruil met mijn taal.';

  @override
  String get tplSoupSharingTitle => 'Extra soep om te delen';

  @override
  String get tplSoupSharingDesc =>
      'Ik kook elke week een grote pan soep en heb altijd extra porties. Kom langs met een bakje en neem wat mee naar huis — je hoeft niets mee te brengen.';

  @override
  String get tplWalkingGroupTitle => 'Zondagse wandelgroep';

  @override
  String get tplWalkingGroupDesc =>
      'We wandelen elke zondagochtend in een rustig tempo, ongeveer een uur, en eindigen met koffie. Iedereen is welkom, ook honden.';

  @override
  String get tplBikeRepairTitle => 'Ik kan helpen je fiets te repareren';

  @override
  String get tplBikeRepairDesc =>
      'Lekke band, losse remmen of een piepende ketting? Breng je fiets langs en we repareren samen de basis. Ik heb gereedschap; jij neemt eventuele onderdelen mee.';

  @override
  String get tplToolsOfferTitle => 'Leen mijn gereedschap';

  @override
  String get tplToolsOfferDesc =>
      'Ik heb een boormachine, ladder en basis handgereedschap dat je een paar dagen kunt lenen. Stuur me gewoon wat je nodig hebt en wanneer.';

  @override
  String get tplLanguageHelpTitle => 'Taalhulp en gesprek';

  @override
  String get tplLanguageHelpDesc =>
      'Ik help je graag met spreken oefenen, samen brieven lezen of een afspraak voorbereiden. We kunnen afspreken in een café in de buurt.';

  @override
  String get tplChildcareSwapTitle => 'Kinderopvang ruilen met een ander gezin';

  @override
  String get tplChildcareSwapDesc =>
      'We ruilen graag af en toe kinderopvang met een gezin in de buurt: wij passen een avond op jullie kinderen, jullie een andere avond op de onze. Laten we eerst kennismaken.';

  @override
  String get communitiesTitle => 'Gemeenschappen';

  @override
  String get communitiesSubtitle => 'Buurtgroepen bij jou in de buurt';

  @override
  String get myCommunities => 'Mijn gemeenschappen';

  @override
  String get discoverCommunities => 'Ontdekken';

  @override
  String get createCommunity => 'Gemeenschap maken';

  @override
  String get editCommunity => 'Gemeenschap bewerken';

  @override
  String get communityName => 'Naam van de gemeenschap';

  @override
  String get communityNameHint => 'bijv. Strijp Buren';

  @override
  String get communityArea => 'Globale buurt';

  @override
  String get communityAreaHint =>
      'bijv. Strijp, Eindhoven — alleen de buurt, geen exact adres';

  @override
  String get communityDescription => 'Beschrijving';

  @override
  String get communityDescriptionHint =>
      'Waarmee helpt deze gemeenschap elkaar?';

  @override
  String get communityNameRequired => 'Geef de gemeenschap een naam.';

  @override
  String get communityAreaRequired =>
      'Voeg een globale buurt toe (wijk of stad).';

  @override
  String communityMembersCount(int count) {
    return '$count leden';
  }

  @override
  String get communityJoined => 'Lid';

  @override
  String get joinCommunity => 'Word lid';

  @override
  String get leaveCommunity => 'Verlaten';

  @override
  String get communityOwner => 'Eigenaar';

  @override
  String get communityModerator => 'Moderator';

  @override
  String get makeModerator => 'Maak moderator';

  @override
  String get removeModerator => 'Moderator verwijderen';

  @override
  String get removeMember => 'Lid verwijderen';

  @override
  String get communityMembersTitle => 'Leden';

  @override
  String get communityAnnouncements => 'Aankondigingen';

  @override
  String get postAnnouncement => 'Aankondiging plaatsen';

  @override
  String get announcementTitle => 'Titel van aankondiging';

  @override
  String get announcementBody => 'Aankondiging';

  @override
  String get noAnnouncements => 'Nog geen aankondigingen.';

  @override
  String get announcementsMembersOnly =>
      'Word lid van deze gemeenschap om de aankondigingen te lezen.';

  @override
  String get communityListingsMembersOnly =>
      'Word lid van deze gemeenschap om haar aanbiedingen te zien.';

  @override
  String get communityListings => 'Vermeldingen in deze gemeenschap';

  @override
  String get noCommunityListings => 'Nog geen vermeldingen. Plaats de eerste!';

  @override
  String get communitySearchHint => 'Zoek gemeenschappen of buurten…';

  @override
  String get noCommunitiesFound => 'Geen gemeenschappen gevonden';

  @override
  String get noCommunitiesHint =>
      'Probeer een andere zoekopdracht, of maak de eerste gemeenschap voor je buurt.';

  @override
  String get deleteCommunity => 'Gemeenschap verwijderen';

  @override
  String get deleteCommunityBody =>
      'Dit verwijdert de gemeenschap en haar aankondigingen voor iedereen. Vermeldingen blijven, maar verliezen hun gemeenschapstag. Dit kan niet ongedaan worden gemaakt.';

  @override
  String get deleteCommunityFailed =>
      'Gemeenschap kon niet worden verwijderd. Probeer het opnieuw.';

  @override
  String get communitySaveFailed =>
      'De gemeenschap kon niet worden opgeslagen. Probeer het opnieuw.';

  @override
  String get communityJoinFailed =>
      'Je lidmaatschap kon niet worden bijgewerkt. Probeer het opnieuw.';

  @override
  String get listingCommunity => 'Gemeenschap (optioneel)';

  @override
  String get listingCommunityNone => 'Geen gemeenschap — alleen algemene feed';

  @override
  String get listingCommunityHint =>
      'Alleen gemeenschappen waar je lid van bent. Kies hieronder wie de advertentie ziet.';

  @override
  String get myCommunitiesFilter => 'Mijn gemeenschappen';

  @override
  String get translationStatusTitle => 'Vertaalstatus';

  @override
  String get translationReady => 'Klaar — vertalingen draaien op dit apparaat.';

  @override
  String get translationPreparing => 'Vertaling voorbereiden…';

  @override
  String translationDownloadingModel(String language) {
    return 'Het vertaalmodel voor $language wordt gedownload…';
  }

  @override
  String translationDownloadingProgress(int percent) {
    return 'Vertaalmodel downloaden… $percent%';
  }

  @override
  String get translationModelDownloaded => 'Gedownload';

  @override
  String get translationModelNotDownloaded => 'Nog niet gedownload';

  @override
  String get translationModelDownloading => 'Downloaden…';

  @override
  String get translationModelAvailable => 'Beschikbaar in deze browser';

  @override
  String get translationModelDownloadable => 'Wordt gedownload wanneer nodig';

  @override
  String get translationUnavailableBrowser =>
      'Vertalen is niet beschikbaar in deze browser. Originele teksten worden getoond.';

  @override
  String get translationUnavailable =>
      'Vertaling niet beschikbaar — het origineel wordt getoond.';

  @override
  String get translationOffline =>
      'Je lijkt offline te zijn. Vertaalmodellen kunnen nu niet downloaden; originele teksten worden getoond.';

  @override
  String get translationFailed =>
      'De vertaling kon niet worden voorbereid. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get translationRetry => 'Vertaling opnieuw proberen';

  @override
  String get translationDownloadModel => 'Model downloaden';

  @override
  String get translationCheckAgain => 'Opnieuw controleren';

  @override
  String get translationModelsHint =>
      'Modellen downloaden één keer per taal (ongeveer 30 MB elk) en werken daarna offline. Niets wat je leest verlaat dit apparaat.';

  @override
  String get translationWebHint =>
      'Deze browser vertaalt op het apparaat. Modellen downloaden één keer per taalpaar en werken daarna offline.';

  @override
  String get alreadyInterestedSnack =>
      'Je interesse voor deze oproep staat al open.';

  @override
  String selectConfirmBody(String name, int capacity, int active) {
    return '$name selecteren? Diegene neemt een van de $capacity plek(ken) ($active al bezet). Andere geïnteresseerden blijven meedoen zolang er plekken over zijn.';
  }

  @override
  String selectConfirmLastSpot(String name, int capacity) {
    return '$name selecteren? Daarmee is de laatste van de $capacity plek(ken) bezet. Alle andere geinteresseerden gaan op de wachtlijst en krijgen bericht; als er weer een plek vrijkomt, kunnen ze daaruit gekozen worden.';
  }

  @override
  String selectConfirmUnlimited(String name) {
    return '$name kiezen? Dit aanbod heeft onbeperkt plekken, dus niemand komt op een wachtlijst.';
  }

  @override
  String get listingVisibility => 'Wie kan deze advertentie zien?';

  @override
  String get visibilityCommunityOnly => 'Alleen de gemeenschap';

  @override
  String get visibilityPublic => 'Iedereen';

  @override
  String get visibilityCommunityHint =>
      'Alleen leden van deze gemeenschap zien dit. Het blijft buiten de algemene feed, kaart en zoekresultaten.';

  @override
  String get visibilityPublicHint =>
      'Iedereen ziet dit in de algemene feed, met deze gemeenschap als label.';

  @override
  String get communityOnlyBadge => 'Alleen gemeenschap';

  @override
  String get joinModeLabel => 'Wie kan lid worden?';

  @override
  String get joinModeOpen => 'Open — iedereen kan lid worden';

  @override
  String get joinModeApproval => 'Goedkeuring — jij keurt aanvragen goed';

  @override
  String get joinModeHint =>
      'Met goedkeuring vragen buren om lid te worden en keur jij (of een moderator) ze goed. Een uitnodigingscode of QR-link maakt direct lid.';

  @override
  String get approvalBadge => 'Goedkeuring nodig';

  @override
  String get requestToJoin => 'Lidmaatschap aanvragen';

  @override
  String get joinPending => 'Aanvraag in behandeling';

  @override
  String get joinPendingHint =>
      'De eigenaar of een moderator beoordeelt je aanvraag. Je krijgt een melding.';

  @override
  String get cancelJoinRequest => 'Aanvraag intrekken';

  @override
  String get joinRejected => 'Aanvraag afgewezen';

  @override
  String get joinRejectedHint =>
      'Je aanvraag is afgewezen. Je kunt het opnieuw proberen of lid worden met een uitnodigingscode.';

  @override
  String get haveInviteCode => 'Ik heb een uitnodigingscode';

  @override
  String get inviteCodeLabel => 'Uitnodigingscode';

  @override
  String get joinWithCode => 'Lid worden met code';

  @override
  String get inviteCodeInvalid =>
      'Deze uitnodigingscode is niet geldig voor deze gemeenschap.';

  @override
  String get joinRequestSent =>
      'Aanvraag verzonden. Je krijgt een melding zodra deze is beoordeeld.';

  @override
  String get joinRequestsTitle => 'Lidmaatschapsaanvragen';

  @override
  String get approveJoin => 'Goedkeuren';

  @override
  String get noJoinRequests => 'Geen openstaande aanvragen.';

  @override
  String get communityInviteTitle => 'Buren uitnodigen';

  @override
  String get communityInviteHint =>
      'Iedereen met deze link of code wordt direct lid, ook als goedkeuring aanstaat. Vernieuw de code om oude links ongeldig te maken.';

  @override
  String get regenerateCode => 'Code vernieuwen';

  @override
  String get regenerateCodeConfirm =>
      'De oude code en links werken dan niet meer. Doorgaan?';

  @override
  String get disableCode => 'Code uitschakelen';

  @override
  String get codeDisabled =>
      'De uitnodigingscode staat uit. Vernieuw om deze weer aan te zetten.';

  @override
  String get copyInviteText => 'Uitnodigingstekst kopiëren';

  @override
  String communityInviteMessage(String name, String url, String code) {
    return 'Word lid van onze Elver-gemeenschap \"$name\" — buren helpen buren in de buurt. $url (uitnodigingscode: $code)';
  }

  @override
  String get communityChat => 'Gemeenschapchat';

  @override
  String get communityChatHint =>
      'Alleen voor leden. Exacte adressen deel je hier alleen als je dat zelf wilt.';

  @override
  String get pinnedAnnouncement => 'Vastgezet bericht';

  @override
  String get pinMessage => 'Vastzetten als aankondiging';

  @override
  String get unpinMessage => 'Losmaken';

  @override
  String get deleteMessage => 'Bericht verwijderen';

  @override
  String get deleteMessageBody =>
      'Dit bericht wordt voor iedereen in deze chat verwijderd.';

  @override
  String get chatMembersOnly =>
      'Word lid van deze gemeenschap om de chat te lezen en te schrijven.';

  @override
  String unreadCount(int count) {
    return '$count ongelezen';
  }

  @override
  String get pilotTemplateTitle => 'Start een Eindhovense buurtpilot';

  @override
  String get pilotTemplateHint =>
      'Een kant-en-klare gemeenschap met goedkeuring voor je straat of buurt. Pas naam en gebied aan en nodig buren uit met de QR-poster.';

  @override
  String get pilotTemplateName => 'Onze straat in Eindhoven';

  @override
  String get pilotTemplateArea => 'Eindhoven';

  @override
  String get pilotTemplateDescription =>
      'Buren in ons deel van Eindhoven helpen elkaar: gereedschap lenen, vaardigheden delen, hulp vragen in de buurt. Alleen ons globale gebied is zichtbaar — exacte adressen blijven in de chat, alleen als je dat wilt.';

  @override
  String get posterTitle => 'QR-poster';

  @override
  String get posterHeadline => 'Buren helpen buren';

  @override
  String posterSubtitle(String name) {
    return 'Scan om lid te worden van \"$name\" op Elver — help een handje in de buurt.';
  }

  @override
  String get posterScanHint =>
      'Richt je camera op de code. Je exacte adres wordt nooit openbaar getoond.';

  @override
  String get communityMetricsTitle => 'Gemeenschappen (pilot)';

  @override
  String get metricsMembers => 'Leden';

  @override
  String get metricsPendingJoins => 'Openstaande aanvragen';

  @override
  String get communityLinkUnavailable =>
      'Die gemeenschapslink is niet meer beschikbaar.';

  @override
  String get openPoster => 'QR-poster';

  @override
  String get notifCommunityListingRemovedTitle =>
      'Je advertenties zijn uit de gemeenschap verwijderd';

  @override
  String notifCommunityListingRemovedBody(String title) {
    return 'Je bent verwijderd uit \"$title\". Je openbare advertenties blijven zonder gemeenschapslabel in de algemene feed; advertenties alleen voor de gemeenschap zijn gesloten. Er is niets verwijderd.';
  }

  @override
  String get leaveCommunityConfirm =>
      'Deze gemeenschap verlaten? Je advertenties hier verlaten de gemeenschap ook: openbare blijven zonder label in de algemene feed, advertenties alleen voor de gemeenschap worden gesloten.';

  @override
  String get removeMemberConfirm =>
      'Dit lid verwijderen? Hun advertenties verlaten de gemeenschap ook: openbare blijven zonder label in de algemene feed, advertenties alleen voor de gemeenschap worden gesloten en de eigenaar krijgt een melding.';

  @override
  String get notifCommunityOwnershipTransferredTitle =>
      'Je bent nu eigenaar van een gemeenschap';

  @override
  String notifCommunityOwnershipTransferredBody(String title) {
    return 'De eigenaar van \"$title\" heeft hun account verwijderd, dus het eigenaarschap is naar jou overgegaan als langstzittende moderator of lid. De gemeenschap, de chat en de uitnodigingslink blijven werken.';
  }

  @override
  String get notifCommunityOwnerChangedTitle =>
      'Eigenaar van gemeenschap gewijzigd';

  @override
  String notifCommunityOwnerChangedBody(String title) {
    return 'De eigenaar van \"$title\" heeft hun account verwijderd. Het eigenaarschap is overgegaan naar de langstzittende moderator of het langstzittende lid; de gemeenschap blijft werken zoals voorheen.';
  }

  @override
  String get feedbackTitle => 'Feedback sturen';

  @override
  String get feedbackSubtitle =>
      'Vertel wat werkt, wat niet, en wat je graag zou zien. Elk bericht wordt gelezen.';

  @override
  String get feedbackPrivacyNote =>
      'Alleen wat je hier schrijft wordt verstuurd, plus appversie, platform en taal. Je account en advertenties worden niet meegestuurd.';

  @override
  String get feedbackCategorySuggestion => 'Suggestie';

  @override
  String get feedbackCategoryBug => 'Fout';

  @override
  String get feedbackCategoryOther => 'Anders';

  @override
  String get feedbackNameHint => 'Je naam (optioneel)';

  @override
  String get feedbackEmailHint => 'E-mail voor antwoord (optioneel)';

  @override
  String get feedbackMessageHint => 'Je feedback';

  @override
  String get feedbackMessageRequired => 'Schrijf eerst een paar woorden.';

  @override
  String get feedbackSend => 'Versturen';

  @override
  String get feedbackSending => 'Versturen…';

  @override
  String get feedbackSentTitle => 'Bedankt!';

  @override
  String get feedbackSentSub =>
      'Je feedback is verstuurd. Het helpt Elver beter te maken voor de buurt.';

  @override
  String get feedbackError =>
      'Versturen lukte niet. Controleer je verbinding en probeer opnieuw, of kopieer voor e-mail.';

  @override
  String get feedbackRetry => 'Opnieuw proberen';

  @override
  String get feedbackSendViaEmail => 'Kopiëren voor e-mail';

  @override
  String get feedbackCopied =>
      'Feedback gekopieerd — plak het in je e-mailapp.';

  @override
  String get feedbackSettingsSubtitle =>
      'Fout, suggestie of idee — schrijf ons';

  @override
  String get chatArchiveTitle => 'Chatarchief';

  @override
  String get chatArchiveNote =>
      'Deze hulp is afgerond, dus de chat is alleen-lezen. De geschiedenis blijft hier voor je bewaard.';

  @override
  String get chatArchiveOpen => 'Archief';

  @override
  String get chatMessageAgain => 'Opnieuw berichten';

  @override
  String chatReopenIncoming(String name) {
    return '$name wil opnieuw berichten over deze afgeronde hulp.';
  }

  @override
  String get chatReopenRequestSent =>
      'Verzoek verstuurd. Als die accepteert, opent deze chat opnieuw.';

  @override
  String get chatReopenDeclinedNote =>
      'Het verzoek is afgewezen. Je kunt het na een week opnieuw vragen.';

  @override
  String get chatReopenAccept => 'Accepteren';

  @override
  String get chatReopenDecline => 'Afwijzen';

  @override
  String get chatArchiveDelete => 'Archief verwijderen';

  @override
  String get chatArchiveDeleteTitle => 'Dit archief verwijderen?';

  @override
  String get chatArchiveDeleteBody =>
      'Het verdwijnt alleen uit jouw weergave. De ander houdt hun kopie.';

  @override
  String get chatArchiveDeletedSnack => 'Archief uit je weergave verwijderd.';

  @override
  String get chatReopenSentSnack => 'Verzoek verstuurd.';

  @override
  String get chatReopenedSnack => 'Chat heropend. Je kunt opnieuw berichten.';

  @override
  String get chatReopenDeclinedSnack => 'Verzoek afgewezen.';

  @override
  String get groupChatArchiveNote =>
      'Deze groepsactiviteit is afgelopen, dus de groepschat is alleen-lezen. Wil je iets vragen, bericht de organisator dan opnieuw via de afgeronde verbinding.';

  @override
  String get notifChatReopenRequestTitle => 'Verzoek om opnieuw te berichten';

  @override
  String notifChatReopenRequestBody(String actor, String title) {
    return '$actor wil opnieuw berichten over \"$title\".';
  }

  @override
  String get notifChatReopenAcceptedTitle => 'Chat heropend';

  @override
  String notifChatReopenAcceptedBody(String actor, String title) {
    return '$actor heeft geaccepteerd. Je kunt opnieuw berichten over \"$title\".';
  }

  @override
  String get notifChatReopenDeclinedTitle => 'Verzoek afgewezen';

  @override
  String notifChatReopenDeclinedBody(String actor, String title) {
    return '$actor heeft opnieuw berichten over \"$title\" afgewezen.';
  }

  @override
  String get connHintPendingApplicant =>
      'Je interesse is verstuurd. De eigenaar heeft nog niet gereageerd.';

  @override
  String get connHintPendingOwner =>
      'Deze persoon is geïnteresseerd. Bekijk, start een chat of selecteer.';

  @override
  String get connHintChatting =>
      'Jullie chatten. Er is nog niemand geselecteerd.';

  @override
  String get connHintActive =>
      'Geselecteerd. De hulp is afgesproken en de chat is open.';

  @override
  String get connHintWaitlisted =>
      'Alle plekken zijn vol. Je staat op de wachtlijst als er een plek vrijkomt.';

  @override
  String get connHintWaitlistedOwner =>
      'Alle plekken zijn vol. Deze persoon wacht voor het geval er een plek vrijkomt.';

  @override
  String get connHintRejected => 'De eigenaar heeft deze interesse afgewezen.';

  @override
  String get connHintRejectedOwner => 'Je hebt deze interesse afgewezen.';

  @override
  String get connHintNotSelected =>
      'Er is iemand anders geselecteerd voor deze advertentie.';

  @override
  String get connHintWithdrawn => 'Deze interesse is ingetrokken.';

  @override
  String get connHintRemoved =>
      'Deze persoon is verwijderd uit de geselecteerde deelnemers.';

  @override
  String get connHintCompleted =>
      'Afgerond. De chatgeschiedenis staat in het archief.';

  @override
  String get connHintReopenRequested =>
      'Een verzoek om opnieuw te berichten wacht op antwoord.';

  @override
  String get connHintListingExpired => 'De advertentie zelf is verlopen.';

  @override
  String get connHintListingClosed => 'De advertentie zelf is gesloten.';

  @override
  String get connStatusRemoved => 'Verwijderd';

  @override
  String get navEvents => 'Evenementen';

  @override
  String get eventsTitle => 'Buurtactiviteiten';

  @override
  String get eventsSubtitle =>
      'Groepsactiviteiten met datum — doe mee en ontmoet je buren.';

  @override
  String get eventsEmpty =>
      'Nog geen komende activiteiten. Start er een met een groepsoproep met datum.';

  @override
  String get addToCalendar => 'Aan agenda toevoegen';

  @override
  String get eventDateLabel => 'Datum en tijd (groepsactiviteiten)';

  @override
  String get eventDatePick => 'Kies datum en tijd';

  @override
  String get eventDateClear => 'Datum wissen';

  @override
  String placesLeft(int count) {
    return '$count plekken vrij';
  }

  @override
  String get digestTitle => 'Buurtpuls';

  @override
  String digestBody(int listings, int events, int communities) {
    String _temp0 = intl.Intl.pluralLogic(
      listings,
      locale: localeName,
      other: '$listings open oproepen',
      one: '1 open oproep',
    );
    String _temp1 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: '$events komende activiteiten',
      one: '1 komende activiteit',
    );
    String _temp2 = intl.Intl.pluralLogic(
      communities,
      locale: localeName,
      other: '$communities communities bij jou',
      one: '1 community bij jou',
    );
    return '$_temp0 · $_temp1 · $_temp2';
  }
}
