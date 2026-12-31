// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonNext => 'Next';

  @override
  String get commonGetStarted => 'Get started';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSend => 'Send';

  @override
  String get commonOk => 'OK';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get onboarding1Title => 'Asking for help is easy';

  @override
  String get onboarding1Body =>
      'Describe what you need, pick a category and share it. People in your neighbourhood will see you.';

  @override
  String get onboarding2Title => 'Offer, match, help each other';

  @override
  String get onboarding2Body =>
      'Post what you can offer and show interest in requests. The owner chooses who to chat with, then you agree the details together.';

  @override
  String get onboarding3Title => 'Let the kindness cycle begin';

  @override
  String get onboarding3Body =>
      'Earn trust as you help and become a valued part of your community.';

  @override
  String get loginWelcome => 'Welcome back';

  @override
  String get loginSubtitle =>
      'Sign in to discover requests and offers around you.';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot password';

  @override
  String get signIn => 'Sign in';

  @override
  String get orDivider => 'or';

  @override
  String get continueDemo => 'Continue as demo';

  @override
  String get noAccountSignUp => 'No account yet? Sign up';

  @override
  String get validEmailError => 'Enter a valid email';

  @override
  String get enterPasswordError => 'Enter your password';

  @override
  String get signInFailed =>
      'Sign-in failed. Check your details or use demo mode.';

  @override
  String get passwordReset => 'Password reset';

  @override
  String get passwordResetSent =>
      'A password reset link was sent to your email.';

  @override
  String get passwordResetFailed =>
      'Could not send. If Firebase is not connected, use demo mode.';

  @override
  String get navHome => 'Home';

  @override
  String get navMap => 'Map';

  @override
  String get navConnections => 'Connections';

  @override
  String get navProfile => 'Profile';

  @override
  String get addRequest => 'New listing';

  @override
  String get greeting => 'Hello';

  @override
  String get greetingQuestion => 'Who are we helping today?';

  @override
  String get searchRequestsHint => 'Search listings...';

  @override
  String get categoryAll => 'All';

  @override
  String get activeRequests => 'Active listings';

  @override
  String get sortTooltip => 'Sort';

  @override
  String get demoMode => 'Demo mode';

  @override
  String nearMe(String location) {
    return 'Near me · $location';
  }

  @override
  String get noRequestsFound => 'No matching listings';

  @override
  String get noRequestsHint => 'Try another category or create a new listing.';

  @override
  String get iCanHelp => 'I can help';

  @override
  String get expired => 'Expired';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get darkTheme => 'Dark theme';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get selectLanguage => 'Select language';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonClose => 'Close';

  @override
  String get commonReject => 'Reject';

  @override
  String get commonComplete => 'Complete';

  @override
  String get commonGiveUp => 'Never mind';

  @override
  String get fullName => 'Full name';

  @override
  String get enterYourName => 'Enter your name';

  @override
  String get location => 'Location';

  @override
  String get category => 'Category';

  @override
  String get userFallback => 'User';

  @override
  String get requestFallback => 'Request';

  @override
  String get signUp => 'Sign up';

  @override
  String get signUpTitle => 'Join us';

  @override
  String get signUpSubtitle => 'Ask for help, help others, earn trust.';

  @override
  String get createAccount => 'Create account';

  @override
  String get signUpFailed =>
      'Sign-up failed. If Firebase is not connected, use demo mode.';

  @override
  String get signUpNote =>
      'Your email stays private. It is never shown on your public profile.';

  @override
  String get newRequestTitle => 'Create a new request';

  @override
  String get requestTitleLabel => 'Title';

  @override
  String get requestDescriptionLabel => 'Description';

  @override
  String get eventDateInTextHint =>
      'Meeting or event? Write the date and time here in the text.';

  @override
  String get rewardNoteLabel => 'In return (optional)';

  @override
  String get durationLabel => 'Duration';

  @override
  String get create => 'Create';

  @override
  String saveError(String error) {
    return 'Save error: $error';
  }

  @override
  String get requestedBy => 'Requested by';

  @override
  String get inReturn => 'In return';

  @override
  String get deadline => 'Deadline';

  @override
  String get appTagline => 'Kindness grows when shared';

  @override
  String get completeHelpTitle => 'Complete the help';

  @override
  String get howWasExperience => 'How was your experience? Give a rating:';

  @override
  String get completeAndRateTooltip => 'Complete and rate';

  @override
  String get completed => 'Completed';

  @override
  String get noMessagesYet => 'No messages yet — write the first one';

  @override
  String get writeMessageHint => 'Write a message...';

  @override
  String get connectionCompletedThanks => 'Connection completed. Thank you!';

  @override
  String get ownListingHint => 'This is your own listing';

  @override
  String get ownListingManage => 'Manage in My listings';

  @override
  String get reviewInterest => 'Review interest';

  @override
  String get myRequests => 'My listings';

  @override
  String get noRequestsYet => 'No listings yet';

  @override
  String get noRequestsYetHint =>
      'Start with \"New listing\" on the home screen.';

  @override
  String get deleteRequestTitle => 'Delete this request?';

  @override
  String deleteRequestBody(String title) {
    return '\"$title\" will be permanently deleted.';
  }

  @override
  String get connectionAcceptedTitle => 'Connection accepted';

  @override
  String get connectionRejectedTitle => 'Connection rejected';

  @override
  String get statusOpen => 'Open';

  @override
  String get statusClosed => 'Closed';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusActive => 'Active';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get notifications => 'Notifications';

  @override
  String get noNotifications => 'No notifications yet';

  @override
  String get noNotificationsHint =>
      'Request and connection activity will appear here.';

  @override
  String get timeNow => 'now';

  @override
  String minutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String hoursAgo(int count) {
    return '$count h ago';
  }

  @override
  String daysAgo(int count) {
    return '$count d ago';
  }

  @override
  String get editProfile => 'Edit profile';

  @override
  String get skillsLabel => 'Skills / what you can offer';

  @override
  String get couldNotSaveRetry => 'Could not save, please try again.';

  @override
  String get interestSavedSnack =>
      'Interest saved — added to the Connections tab.';

  @override
  String get interestFailedSnack =>
      'Could not save your interest, please try again.';

  @override
  String get requestNoLongerAvailable => 'This request is no longer available.';

  @override
  String openRequestsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open listings',
      one: '1 open listing',
    );
    return '$_temp0';
  }

  @override
  String get sortNewest => 'Newest';

  @override
  String get sortEndingSoon => 'Ending soon';

  @override
  String get nearbyRequests => 'Nearby requests';

  @override
  String get nearbyRequestsHint =>
      'Requests and offers around you. Pins show the approximate area, not an exact address.';

  @override
  String get connectionsSubtitle =>
      'Requests you are interested in and their status';

  @override
  String get noConnectionsYet => 'No connections yet';

  @override
  String get noConnectionsHint =>
      'When you tap \"I can help\" on a request, it appears here.';

  @override
  String get chat => 'Chat';

  @override
  String get statInterests => 'Interests';

  @override
  String get statHelps => 'Helps';

  @override
  String get statRating => 'Rating';

  @override
  String get logOut => 'Log out';

  @override
  String get deleteAccountTitle => 'Delete account?';

  @override
  String get deleteAccountBody =>
      'Your account, profile, listings, applications and your sent messages will be permanently deleted. Communities you own pass to the longest-standing moderator or member (or are deleted if you are their only member). Ratings other people gave you may remain without your profile. This cannot be undone.';

  @override
  String get deleteMyAccount => 'Delete my account';

  @override
  String get cannotBeUndone => 'This cannot be undone';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacySubtitle => 'How is your data used?';

  @override
  String get privacyBody =>
      'In demo mode, everything stays on your device and nothing is sent to a server.\n\nWith an account, your data is stored in Google Firebase (Auth + Firestore). Your email is private and never shown on your public profile; only an approximate neighbourhood area is shown, never an exact address or street number — share that in chat only if you choose.\n\nOther people\'s listings and messages are translated on your device where supported. Your data lives in your account. You can delete your account in Settings; deletion removes your profile, listings, applications and your sent messages.';

  @override
  String get helpFaq => 'Help & FAQ';

  @override
  String get helpFaqSubtitle => 'Frequently asked questions';

  @override
  String get helpFaqBody =>
      '• How do I create a listing? Use “New listing” on the home screen.\n• What does “I can help” do? It sends your interest (with an optional intro). The owner can chat with a few people, then selects who gets the spot — follow the status in Connections.\n• Group full? Join the waitlist and we will let you know if a spot opens.\n• How do I complete a help? In the chat, tap the complete button; rating is optional.\n• Why is my location approximate? Only your neighbourhood area is public. Share an exact address in chat only if you choose.\n• What is demo mode? Sample data on your device only; create an account to connect for real.';

  @override
  String get aboutApp => 'About the app';

  @override
  String get aboutBody =>
      'Elver — Lend a hand, nearby\n\nA neighbourhood mutual-aid platform. Ask for help, offer what you can, and let kindness grow when shared.';

  @override
  String durationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get kindRequest => 'I need help';

  @override
  String get kindOffer => 'I can offer';

  @override
  String get badgeRequest => 'Request';

  @override
  String get badgeOffer => 'Offer';

  @override
  String get filterRequests => 'Requests';

  @override
  String get filterOffers => 'Offers';

  @override
  String get newOfferTitle => 'Create an offer';

  @override
  String get editListingTitle => 'Edit listing';

  @override
  String get iAmInterested => 'I\'m interested';

  @override
  String get offeredBy => 'Offered by';

  @override
  String get matchesYourSkills => 'Matches your skills';

  @override
  String get matchesYourRequest => 'Matches your request';

  @override
  String get report => 'Report';

  @override
  String get blockUser => 'Block user';

  @override
  String get unblock => 'Unblock';

  @override
  String get blockedUsers => 'Blocked users';

  @override
  String get noBlockedUsers => 'You have not blocked anyone.';

  @override
  String get reportListingTitle => 'Report this listing';

  @override
  String get reportReasonSpam => 'Spam or scam';

  @override
  String get reportReasonInappropriate => 'Inappropriate content';

  @override
  String get reportReasonSafety => 'Safety concern';

  @override
  String get reportReasonOther => 'Other';

  @override
  String get reportSent => 'Thanks, your report was sent. We will review it.';

  @override
  String blockConfirmTitle(String name) {
    return 'Block $name?';
  }

  @override
  String get blockConfirmBody =>
      'You will no longer see their listings. You can unblock them later in Settings.';

  @override
  String get userBlocked => 'User blocked. Their listings are hidden.';

  @override
  String get safetyTipsTitle => 'Stay safe';

  @override
  String get safetyTipsBody =>
      'Listings only show an approximate area. Meet in a public place first when you can, tell someone where you are going, and share your exact address in chat only after you have agreed and feel comfortable. Never share payment details.';

  @override
  String get waitingForAcceptance => 'Waiting';

  @override
  String get passwordTooShort => 'At least 6 characters';

  @override
  String get signInRequired => 'Please sign in again to continue.';

  @override
  String get notifApplicationReceivedTitle => 'New interest';

  @override
  String notifApplicationReceivedBody(String actor, String listing) {
    return '$actor is interested in “$listing”.';
  }

  @override
  String get notifApplicationAcceptedTitle => 'Interest accepted';

  @override
  String notifApplicationAcceptedBody(String listing) {
    return 'Your interest in “$listing” was accepted. You can start chatting.';
  }

  @override
  String get notifApplicationRejectedTitle => 'Interest declined';

  @override
  String notifApplicationRejectedBody(String listing) {
    return 'Your interest in “$listing” was declined this time.';
  }

  @override
  String get notifMessageReceivedTitle => 'New message';

  @override
  String notifMessageReceivedBody(String actor, String listing) {
    return '$actor sent you a message about “$listing”.';
  }

  @override
  String get notifHelpCompletedTitle => 'Help completed';

  @override
  String notifHelpCompletedBody(String actor, String listing, int stars) {
    return '$actor marked “$listing” completed and rated $stars stars.';
  }

  @override
  String get mapApproximateArea => 'Approximate area';

  @override
  String get mapNoListings => 'No listings on the map yet';

  @override
  String mapListingsCount(int count) {
    return '$count listings';
  }

  @override
  String mapDistanceKm(String km) {
    return '$km km away';
  }

  @override
  String get mapYourArea => 'Your area';

  @override
  String get sortDistance => 'Nearest first';

  @override
  String get recentSearches => 'Recent searches';

  @override
  String get clearRecentSearches => 'Clear recents';

  @override
  String get clearAllFilters => 'Clear all filters';

  @override
  String get similarListings => 'Similar listings';

  @override
  String get shareListing => 'Share listing';

  @override
  String get listingLinkCopied => 'Listing link copied';

  @override
  String get radiusAll => 'Any distance';

  @override
  String radiusKm(int km) {
    return '$km km';
  }

  @override
  String get verifyEmailTitle => 'Verify your email';

  @override
  String get verifyEmailBody =>
      'Confirm your email to build trust and get a verified badge on your listings.';

  @override
  String get verifyEmailResend => 'Resend email';

  @override
  String get verifyEmailCheck => 'I verified';

  @override
  String get verifyEmailSent => 'Verification email sent. Check your inbox.';

  @override
  String get verifyEmailDone => 'Email verified. Thank you!';

  @override
  String get verifyEmailPending =>
      'Not verified yet. Open the link in your email, then try again.';

  @override
  String get verifiedBadge => 'Verified email';

  @override
  String get profileCompleteTitle => 'Complete your profile';

  @override
  String get profileCompleteBody =>
      'Add your city and skills so neighbours can find and trust you.';

  @override
  String get profileCompleteAction => 'Edit profile';

  @override
  String get placeSearchHint => 'Search street, neighbourhood or city';

  @override
  String get placeSearchEmpty => 'No place found. Try another spelling.';

  @override
  String get placeSearchFailed =>
      'Place search unavailable. Check your connection.';

  @override
  String get locationPrivacyNote =>
      'Only your street area, neighbourhood and city are shown publicly — never your house number or exact address. Share your exact address in chat only if you choose to.';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get locatingArea => 'Finding your area…';

  @override
  String get detectedAreaTitle => 'Detected area';

  @override
  String get useDetectedArea => 'Use this area';

  @override
  String get locationDenied =>
      'Location permission denied. Search for your street or neighbourhood instead.';

  @override
  String get locationUnavailable =>
      'Location unavailable right now. Search for your street or neighbourhood instead.';

  @override
  String get showOriginal => 'Original';

  @override
  String get showTranslation => 'Translation';

  @override
  String get translating => 'Translating…';

  @override
  String get settingsTranslateMessages => 'Translate incoming messages';

  @override
  String get settingsTranslateSubtitle =>
      'Translated on your device into the app language. Tap “Original” on any message to see what was written.';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get googleNotEnabled =>
      'Google sign-in is not enabled yet. Please use email for now.';

  @override
  String get accountExistsDifferent =>
      'An account with this email already exists with a different sign-in method. Sign in with your password first.';

  @override
  String get deleteAccountFailed =>
      'Account could not be deleted. Please try again.';

  @override
  String get deleteNeedsRelogin =>
      'For security, sign out and sign in again, then delete your account right away.';

  @override
  String listingsWithinKm(int count, int km) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count listings within $km km',
      one: '1 listing within $km km',
    );
    return '$_temp0';
  }

  @override
  String get republish => 'Republish';

  @override
  String incomingInterests(int count) {
    return 'Incoming interests ($count)';
  }

  @override
  String get myOffersTab => 'My offers';

  @override
  String get myRequestsTab => 'My requests';

  @override
  String get activeTab => 'Active';

  @override
  String get notifListingExpiredTitle => 'Listing expired';

  @override
  String notifListingExpiredBody(String listing) {
    return '“$listing” has expired and is now inactive. Tap to republish it.';
  }

  @override
  String get cat_home_repair => 'Home & repairs';

  @override
  String get cat_cleaning => 'Cleaning & housework';

  @override
  String get cat_food => 'Food';

  @override
  String get cat_care => 'Care & companionship';

  @override
  String get cat_education => 'Education & language';

  @override
  String get cat_tech => 'Technology';

  @override
  String get cat_transport => 'Transport & moving';

  @override
  String get cat_vehicle => 'Car & bicycle';

  @override
  String get cat_official => 'Official matters & interpreting';

  @override
  String get cat_crafts => 'Crafts & making';

  @override
  String get cat_social => 'Sport & socialising';

  @override
  String get cat_other => 'Other';

  @override
  String get skill_electrical => 'Electrical';

  @override
  String get skill_plumbing => 'Plumbing';

  @override
  String get skill_painting => 'Painting';

  @override
  String get skill_furniture_assembly => 'Furniture assembly';

  @override
  String get skill_carpentry => 'Carpentry';

  @override
  String get skill_locks => 'Locks & keys';

  @override
  String get skill_garden => 'Garden work';

  @override
  String get skill_small_repairs => 'Small repairs';

  @override
  String get skill_home_cleaning => 'Home cleaning';

  @override
  String get skill_ironing => 'Ironing';

  @override
  String get skill_windows => 'Window cleaning';

  @override
  String get skill_moving_help => 'Moving help';

  @override
  String get skill_organizing => 'Home organising';

  @override
  String get skill_laundry => 'Laundry';

  @override
  String get skill_home_cooking => 'Home cooking';

  @override
  String get skill_baking => 'Baking & pastries';

  @override
  String get skill_grocery_shopping => 'Grocery shopping';

  @override
  String get skill_meal_delivery => 'Meal delivery';

  @override
  String get skill_special_diet => 'Special-diet meals';

  @override
  String get skill_childcare => 'Childcare';

  @override
  String get skill_elderly_companion => 'Elderly companionship';

  @override
  String get skill_patient_visit => 'Patient visits';

  @override
  String get skill_pet_care => 'Pet care';

  @override
  String get skill_plant_watering => 'Plant watering';

  @override
  String get skill_house_sitting => 'House sitting';

  @override
  String get skill_math => 'Mathematics';

  @override
  String get skill_science => 'Science';

  @override
  String get skill_homework => 'Homework help';

  @override
  String get skill_exam_prep => 'Exam preparation';

  @override
  String get skill_english => 'English';

  @override
  String get skill_turkish => 'Turkish';

  @override
  String get skill_dutch => 'Dutch';

  @override
  String get skill_german => 'German';

  @override
  String get skill_conversation_practice => 'Conversation practice';

  @override
  String get skill_music => 'Music instrument';

  @override
  String get skill_phone_computer_help => 'Phone / computer help';

  @override
  String get skill_internet_setup => 'Internet setup';

  @override
  String get skill_software => 'Software';

  @override
  String get skill_website => 'Website';

  @override
  String get skill_photo_video => 'Photo / video';

  @override
  String get skill_cv_documents => 'CV & documents';

  @override
  String get skill_car_transport => 'Transport by car';

  @override
  String get skill_airport_ride => 'Airport ride';

  @override
  String get skill_heavy_lifting => 'Heavy lifting help';

  @override
  String get skill_moving_transport => 'Moving transport';

  @override
  String get skill_bike_delivery => 'Bike delivery';

  @override
  String get skill_bike_repair => 'Bicycle repair';

  @override
  String get skill_tire_change => 'Tire change';

  @override
  String get skill_jump_start => 'Jump start';

  @override
  String get skill_car_maintenance => 'Minor car maintenance';

  @override
  String get skill_form_filling => 'Form filling';

  @override
  String get skill_letter_reading => 'Reading letters';

  @override
  String get skill_interpreting => 'Interpreting';

  @override
  String get skill_appointment_companion => 'Appointment companion';

  @override
  String get skill_application_help => 'Application help';

  @override
  String get skill_sewing => 'Sewing';

  @override
  String get skill_clothing_repair => 'Clothing repair';

  @override
  String get skill_knitting => 'Knitting';

  @override
  String get skill_woodwork => 'Woodwork';

  @override
  String get skill_handmade_gifts => 'Handmade gifts';

  @override
  String get skill_walking_buddy => 'Walking buddy';

  @override
  String get skill_running => 'Running';

  @override
  String get skill_cycling_tour => 'Cycling tour';

  @override
  String get skill_yoga => 'Yoga';

  @override
  String get skill_board_games => 'Board / card games';

  @override
  String get skill_chat_companion => 'Chat companion';

  @override
  String get bioLabel => 'About me';

  @override
  String get bioHint => 'A sentence or two about yourself (optional)';

  @override
  String get languagesLabel => 'Languages I speak';

  @override
  String memberSince(String date) {
    return 'Member since $date';
  }

  @override
  String get reviewsLabel => 'Reviews';

  @override
  String get noReviewsYet => 'No reviews yet';

  @override
  String get activeListingsLabel => 'Active listings';

  @override
  String get completedHelpsLabel => 'Completed helps';

  @override
  String get subCategoryLabel => 'More specific (optional)';

  @override
  String get skillsHint => 'Pick up to 12. Shown on your public profile.';

  @override
  String get ratingCommentHint => 'Add a short comment (optional)';

  @override
  String get viewProfile => 'View profile';

  @override
  String get noActiveListings => 'No active listings';

  @override
  String get groupActivity => 'Group activity';

  @override
  String get groupActivityHint =>
      'Selected participants share a group chat and complete together. Capacity is separate: many helpers can also work one-to-one.';

  @override
  String get groupChat => 'Group chat';

  @override
  String spotsUpTo(int count) {
    return 'Up to $count people';
  }

  @override
  String participantsOf(int count, int capacity) {
    return '$count/$capacity participants';
  }

  @override
  String get groupFull => 'Group is full';

  @override
  String get joinGroup => 'Request to join';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsPreferences => 'Preferences';

  @override
  String get settingsPrivacySafety => 'Privacy & safety';

  @override
  String get settingsHelp => 'Help & about';

  @override
  String get joinWaitlist => 'Join waitlist';

  @override
  String get waitlisted => 'Waitlisted';

  @override
  String get waitlistSnack =>
      'You are on the waitlist. If a spot opens, the owner can contact you from there.';

  @override
  String get members => 'Members';

  @override
  String get organizer => 'Organizer';

  @override
  String get removeParticipant => 'Remove from group';

  @override
  String removeParticipantBody(String name) {
    return 'Remove $name from this group? They will lose access to the group chat.';
  }

  @override
  String get participantRemovedSnack => 'Participant removed.';

  @override
  String get cancelEvent => 'Cancel event';

  @override
  String get cancelEventBody =>
      'Cancel this event? All participants will be notified.';

  @override
  String get eventCancelledSnack => 'Event cancelled, participants notified.';

  @override
  String get notifGroupMessageTitle => 'New group message';

  @override
  String notifGroupMessageBody(String actor, String title) {
    return '$actor wrote in $title.';
  }

  @override
  String get notifEventCancelledTitle => 'Event cancelled';

  @override
  String notifEventCancelledBody(String title) {
    return '$title was cancelled by the organizer.';
  }

  @override
  String get notifParticipantRemovedTitle => 'Removed from group';

  @override
  String notifParticipantRemovedBody(String title) {
    return 'You were removed from $title.';
  }

  @override
  String get addPhoto => 'Add photo';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get removePhoto => 'Remove';

  @override
  String get photoTooLarge =>
      'Photo is too large even after compression. Try another one.';

  @override
  String get signInWrongCredentials => 'Email or password is incorrect.';

  @override
  String get signInTooManyAttempts =>
      'Too many attempts. Wait a few minutes and try again.';

  @override
  String get signInNetworkError =>
      'Network error. Check your connection and try again.';

  @override
  String get moderation => 'Moderation';

  @override
  String get moderationSubtitle => 'Review reports, remove listings, ban users';

  @override
  String get noReports => 'No reports here.';

  @override
  String get reportsOpen => 'Open';

  @override
  String get reportsAll => 'All';

  @override
  String get markReviewed => 'Mark reviewed';

  @override
  String get dismissReport => 'Dismiss';

  @override
  String get deleteListing => 'Delete listing';

  @override
  String get deleteReportedContent => 'Delete reported content';

  @override
  String get deleteReportedContentBody =>
      'The reported content will be permanently deleted.';

  @override
  String get reportedContentDeleted => 'Reported content deleted.';

  @override
  String get deleteListingBody =>
      'This listing and its photo will be permanently deleted.';

  @override
  String get banUser => 'Ban user';

  @override
  String banUserBody(String name) {
    return '$name will no longer be able to create listings, apply or send messages.';
  }

  @override
  String get unbanUser => 'Unban user';

  @override
  String get userBanned => 'User banned.';

  @override
  String get userUnbanned => 'User unbanned.';

  @override
  String get listingDeleted => 'Listing deleted.';

  @override
  String reportedBy(String name) {
    return 'Reported by $name';
  }

  @override
  String reportOwner(String name) {
    return 'Listing owner: $name';
  }

  @override
  String get statusReviewed => 'Reviewed';

  @override
  String get statusDismissed => 'Dismissed';

  @override
  String get completeEvent => 'Complete event';

  @override
  String get rateParticipants => 'Rate participants';

  @override
  String get rateOrganizer => 'Rate the organizer';

  @override
  String get submitRatings => 'Submit ratings';

  @override
  String get ratingsSent => 'Thanks, your ratings were saved.';

  @override
  String get eventCompletedSnack =>
      'Event completed. You can rate participants now.';

  @override
  String get notifEventCompletedTitle => 'Event completed';

  @override
  String notifEventCompletedBody(String title) {
    return '\"$title\" is completed. You can rate the organizer in the group chat.';
  }

  @override
  String get tapStarsHint => 'Tap the stars for each person, then submit.';

  @override
  String get viewListing => 'View listing';

  @override
  String get introTitle => 'Introduce yourself';

  @override
  String get introHint =>
      'Optional: when are you available, what can you bring?';

  @override
  String get sendInterest => 'Send interest';

  @override
  String get startChat => 'Start chat';

  @override
  String get selectPerson => 'Select';

  @override
  String get selectedSnack => 'Selected. Others were moved to the waitlist.';

  @override
  String get statusChatting => 'Chatting';

  @override
  String get statusNotSelected => 'Not selected';

  @override
  String get capacityNeedLabel => 'How many people do you need?';

  @override
  String get capacityOfferLabel => 'How many people can join / can you help?';

  @override
  String get capacityHint =>
      'You can chat with up to 5 interested people first, then select. The listing stays open until the spots fill; only then do others move to the waitlist.';

  @override
  String get fullBadge => 'Full';

  @override
  String get capacityUnlimited => 'Unlimited';

  @override
  String get unlimitedBadge => '∞ Unlimited';

  @override
  String get capacityUnlimitedHint =>
      'Everyone interested can be selected and chat with you one-to-one, with no 5-chat limit. The listing never fills up and nobody goes to a waitlist.';

  @override
  String get chatLimitReached =>
      'You already have 5 open chats for this listing. Select or close one first.';

  @override
  String get chatClosedNote => 'This conversation is closed.';

  @override
  String get whoCameTitle => 'Who actually came?';

  @override
  String get whoCameHint => 'Only people who came can rate and be rated.';

  @override
  String get notifChatStartedTitle => 'The owner started a chat';

  @override
  String notifChatStartedBody(String title) {
    return 'For \"$title\" — say hello and agree on the details.';
  }

  @override
  String get notifNotSelectedTitle => 'Another person was selected';

  @override
  String notifNotSelectedBody(String title) {
    return 'For \"$title\" the owner agreed with someone else. You are on the waitlist; we will let you know if a spot opens. Thanks for your interest!';
  }

  @override
  String get notifSpotOpenedTitle => 'A spot opened up';

  @override
  String notifSpotOpenedBody(String title) {
    return 'For \"$title\" a spot opened. The owner may contact you from the waitlist.';
  }

  @override
  String get removeSelected => 'Remove selection';

  @override
  String get reportReviewedSnack => 'Marked as reviewed. Showing all reports.';

  @override
  String get reportDismissedSnack => 'Report dismissed. Showing all reports.';

  @override
  String get withdrawInterest => 'Withdraw';

  @override
  String get giveUpSpot => 'Give up my spot';

  @override
  String get withdrawConfirmTitle => 'Withdraw from this listing?';

  @override
  String get withdrawConfirmBody =>
      'The owner will be notified. If you had a spot, it opens for people on the waitlist.';

  @override
  String get statusWithdrawn => 'Withdrawn';

  @override
  String get withdrawnSnack => 'You withdrew. The owner was notified.';

  @override
  String get notifApplicantWithdrawnTitle => 'Someone withdrew';

  @override
  String notifApplicantWithdrawnBody(String title) {
    return 'For \"$title\" an interested person withdrew.';
  }

  @override
  String get notifListingClosedTitle => 'Listing closed';

  @override
  String notifListingClosedBody(String title) {
    return '\"$title\" was closed or expired, so your interest ended. Thanks for offering!';
  }

  @override
  String get reportReasonPhoto => 'Inappropriate photo';

  @override
  String get photoReportChip => 'Photo report';

  @override
  String get rateLimitReached =>
      'You are doing this too often. Please wait a bit and try again.';

  @override
  String get blockedChatNote =>
      'You blocked this person, so this chat is closed. Unblock them in Settings to write again.';

  @override
  String get appSlogan => 'Lend a hand, nearby';

  @override
  String get heroHeadline => 'Lend a hand.\nHelp your neighbours.';

  @override
  String get favorites => 'Favorites';

  @override
  String get favoriteAdd => 'Save to favorites';

  @override
  String get favoriteRemove => 'Remove from favorites';

  @override
  String get noFavoritesYet => 'No favorites yet';

  @override
  String get noFavoritesHint => 'Tap the heart on a listing to save it here.';

  @override
  String get repeatWeekly => 'Republish automatically when it expires';

  @override
  String get repeatWeeklyHint =>
      'When it expires, this listing is republished automatically with the same lifetime.';

  @override
  String get notifListingRepublishedTitle => 'Listing republished';

  @override
  String get previewYou => 'You';

  @override
  String notifListingRepublishedBody(String title) {
    return '\"$title\" was republished automatically because auto-republish is on.';
  }

  @override
  String timeMinutesAgo(int m) {
    return '${m}m';
  }

  @override
  String timeHoursAgo(int h) {
    return '${h}h';
  }

  @override
  String timeDaysAgo(int d) {
    return '${d}d';
  }

  @override
  String get sendMessage => 'Send message';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get decreaseCapacity => 'Decrease capacity';

  @override
  String get increaseCapacity => 'Increase capacity';

  @override
  String get chatToday => 'Today';

  @override
  String get chatYesterday => 'Yesterday';

  @override
  String get messageCopied => 'Message copied';

  @override
  String get copyMessage => 'Copy message';

  @override
  String get linkCopied => 'Link copied';

  @override
  String get errorStateTitle => 'Something went wrong';

  @override
  String get errorStateHint => 'Check your connection and try again.';

  @override
  String get commonRetry => 'Try again';

  @override
  String get listingDraftRestored => 'Draft restored';

  @override
  String get discardDraft => 'Discard draft';

  @override
  String titleTooShort(int min) {
    return 'Title needs at least $min characters';
  }

  @override
  String descriptionTooShort(int min) {
    return 'Description needs at least $min characters';
  }

  @override
  String get onboardingExploreDemo => 'Explore demo first';

  @override
  String get onboardingNotifTitle => 'Stay in the loop';

  @override
  String get onboardingNotifBody =>
      'Get a gentle reminder before your listing expires — no spam, only your own activity.';

  @override
  String get onboardingNotifEnable => 'Enable notifications';

  @override
  String get onboardingNotifLater => 'Not now';

  @override
  String feedShowMore(int count) {
    return 'Show $count more';
  }

  @override
  String get sendPhoto => 'Send photo';

  @override
  String get photoPreview => '📷 Photo';

  @override
  String get connFilterActive => 'Active';

  @override
  String get connFilterWaiting => 'Waiting';

  @override
  String get connFilterFinished => 'Finished';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get signUpEmailInUse =>
      'An account with this email already exists. Try signing in instead.';

  @override
  String get signUpWeakPassword =>
      'That password is too weak. Use at least 6 characters, ideally longer.';

  @override
  String get signUpInvalidEmail => 'That email address does not look valid.';

  @override
  String get signUpPrivacyPrefix => 'By creating an account you agree to our ';

  @override
  String get sessionExpired => 'Your session ended. Please sign in again.';

  @override
  String get radiusNeedsLocation =>
      'Set your city first so distance filtering can work.';

  @override
  String get setMyCity => 'Set my city';

  @override
  String get ownStatusPending =>
      'Interest sent — waiting for the owner to reply.';

  @override
  String get ownStatusChatting =>
      'You are chatting with the owner about this listing.';

  @override
  String get ownStatusActive => 'You were selected for this listing.';

  @override
  String get ownStatusWaitlisted => 'You are on the waitlist for this listing.';

  @override
  String get ownStatusCompleted => 'This connection is completed.';

  @override
  String get ownStatusEnded => 'Your interest in this listing has ended.';

  @override
  String get placeRequired =>
      'Choose your neighbourhood or city so neighbours know the approximate area.';

  @override
  String get kindCapacityLocked =>
      'Kind and capacity are locked while people are selected. Remove the selection first to change them.';

  @override
  String get photoUploadFailedRetry =>
      'Your listing was saved, but the photo did not upload. Tap save again to retry the photo — no duplicate will be created.';

  @override
  String get actionFailedRetry =>
      'That did not work. Check your connection and try again.';

  @override
  String get listingClosedSnack => 'Listing closed.';

  @override
  String get listingDeletedSnack => 'Listing deleted.';

  @override
  String get listingRepublishedSnack => 'Listing republished.';

  @override
  String chatWithPartner(String name) {
    return 'Chat with $name';
  }

  @override
  String get partnerIntroLabel => 'Their introduction';

  @override
  String get skipRating => 'Complete without rating';

  @override
  String get ratingPickStars =>
      'Tap a star to rate, or complete without rating.';

  @override
  String notifHelpCompletedNoStarsBody(String actor, String listing) {
    return '$actor marked “$listing” completed.';
  }

  @override
  String get groupComposerClosed =>
      'Only selected participants can write in this group chat.';

  @override
  String get notifEventNoShowTitle => 'Marked as not attended';

  @override
  String notifEventNoShowBody(String title) {
    return 'The organizer marked you as not having attended “$title”, so that spot ended. If this is a mistake, contact the organizer.';
  }

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get deleteNotification => 'Delete notification';

  @override
  String get clearReadNotifications => 'Clear read';

  @override
  String get themeLabel => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get notifReminders => 'Expiry reminders';

  @override
  String get notifRemindersSubtitle =>
      'On-device reminders before your listing expires. In-app notifications always stay in your inbox.';

  @override
  String get changePassword => 'Change password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get passwordChanged => 'Your password was changed.';

  @override
  String get passwordChangeFailed =>
      'Password could not be changed. Check your current password and try again.';

  @override
  String get passwordChangeGoogleOnly =>
      'You sign in with Google, so there is no Elver password to change.';

  @override
  String appVersion(String version) {
    return 'Elver v$version';
  }

  @override
  String get demoSignUpCta => 'Create a free account';

  @override
  String get demoBannerBody =>
      'You are exploring sample data. Create an account to post and connect for real.';

  @override
  String get demoOwnerReplied =>
      'Demo: the owner replied and started a chat with you.';

  @override
  String get browseListings => 'Browse listings';

  @override
  String get yourListing => 'Your listing';

  @override
  String get mapTilesFailed =>
      'Map tiles could not load. Check your connection; pins and listings still work.';

  @override
  String get listingLinkUnavailable =>
      'That listing link is no longer available.';

  @override
  String get listingLinkBlocked =>
      'That listing belongs to someone you blocked, so it stays hidden.';

  @override
  String get sendFile => 'Send file';

  @override
  String get filePreview => '📎 File';

  @override
  String get fileTooLarge =>
      'File is too large. Chat files can be at most 700 KB.';

  @override
  String get fileTypeNotAllowed =>
      'That file type cannot be sent. Documents, images, audio and zip up to 700 KB are allowed.';

  @override
  String get fileOpenFailed => 'Could not open that file.';

  @override
  String get fileDownloadHint => 'Tap to open or download';

  @override
  String get mapZoomIn => 'Zoom in';

  @override
  String get mapResetNorth => 'Reset north';

  @override
  String get mapZoomOut => 'Zoom out';

  @override
  String mapClusterCount(int count) {
    return '$count listings here. Tap to zoom in.';
  }

  @override
  String mapPinLabel(String title, String location) {
    return '$title, $location';
  }

  @override
  String get chatPhotoLabel => 'Photo message. Tap to view full screen.';

  @override
  String get messageActionsHint => 'Long-press for message actions';

  @override
  String resultsCappedNote(int count) {
    return 'Showing the newest $count. Older entries are not loaded.';
  }

  @override
  String get mapListView => 'List view';

  @override
  String get photosLabel => 'Photos (up to 4)';

  @override
  String get photosTotalTooLarge =>
      'These photos are too large together. Remove one or pick smaller ones.';

  @override
  String get photoGalleryLabel => 'Listing photos';

  @override
  String typingIndicator(String name) {
    return '$name is typing…';
  }

  @override
  String get typingGeneric => 'Typing…';

  @override
  String get seenLabel => 'Seen';

  @override
  String seenByCount(int count) {
    return 'Seen by $count';
  }

  @override
  String get sentLabel => 'Sent';

  @override
  String get settingsPresence => 'Typing & read receipts';

  @override
  String get settingsPresenceSubtitle =>
      'Show when you are typing and when you have read messages. Turning this off hides other people\'s too.';

  @override
  String get savedSearches => 'Saved searches';

  @override
  String get saveSearch => 'Save this search';

  @override
  String get savedSearchSaved =>
      'Search saved. New matches will appear in your notifications.';

  @override
  String get savedSearchDeleted => 'Saved search deleted.';

  @override
  String get savedSearchEmpty => 'No saved searches yet';

  @override
  String get savedSearchEmptyHint =>
      'Filter the feed, then tap the bookmark to get notified about new matching listings.';

  @override
  String get savedSearchAlertsHint =>
      'Checked when you open the app; new matches land in Notifications.';

  @override
  String get notifSavedSearchTitle => 'New listing for your saved search';

  @override
  String notifSavedSearchBody(String title) {
    return '\"$title\" matches your saved search.';
  }

  @override
  String get notifCommunityJoinRequestTitle => 'New join request';

  @override
  String notifCommunityJoinRequestBody(String actor, String title) {
    return '$actor wants to join \"$title\".';
  }

  @override
  String get notifCommunityJoinApprovedTitle => 'Join request approved';

  @override
  String notifCommunityJoinApprovedBody(String title) {
    return 'You are now a member of \"$title\".';
  }

  @override
  String get notifCommunityJoinRejectedTitle => 'Join request declined';

  @override
  String notifCommunityJoinRejectedBody(String title) {
    return 'Your request to join \"$title\" was declined.';
  }

  @override
  String get inviteFriends => 'Invite friends';

  @override
  String get inviteSubtitle => 'Elver works best with neighbours you know';

  @override
  String get inviteMessage =>
      'Join me on Elver — lend a hand, nearby. Ask for help, offer what you can, meet your neighbours.';

  @override
  String get inviteCopyLink => 'Copy invite link';

  @override
  String get inviteLinkCopied => 'Invite link copied.';

  @override
  String get inviteQrHint => 'Let a neighbour scan this code to open Elver.';

  @override
  String get referralQuestion => 'How did you hear about Elver? (optional)';

  @override
  String get referralNone => 'Prefer not to say';

  @override
  String get referralFriend => 'A friend or neighbour';

  @override
  String get referralQr => 'QR code';

  @override
  String get referralPoster => 'Poster / flyer';

  @override
  String get referralSocial => 'Social media';

  @override
  String get referralInvite => 'Invite link';

  @override
  String get referralOther => 'Other';

  @override
  String get metricsTitle => 'Pilot metrics';

  @override
  String get adminAuditTitle => 'Admin access log';

  @override
  String get metricsUsers => 'Users';

  @override
  String get metricsListings => 'Listings';

  @override
  String get metricsOpenListings => 'Open now';

  @override
  String get metricsOffers => 'Offers';

  @override
  String get metricsRequests => 'Requests';

  @override
  String get metricsApplications => 'Interests';

  @override
  String get metricsMatches => 'Matches';

  @override
  String get metricsCompleted => 'Completed helps';

  @override
  String get metricsResponseRate => 'Response rate';

  @override
  String get metricsCompletionRate => 'Completion rate';

  @override
  String get metricsReferrals => 'Signup sources';

  @override
  String get languageSelectTitle => 'Choose your language';

  @override
  String get languageSelectSubtitle =>
      'You can change this anytime in Settings.';

  @override
  String get languageContinue => 'Continue';

  @override
  String get installApp => 'Install Elver';

  @override
  String get installAppSubtitle => 'Add Elver to your home screen';

  @override
  String get installIosTitle => 'Add Elver to your Home Screen';

  @override
  String get installIosSteps =>
      '1. Tap the Share button in Safari (square with an arrow).\n2. Scroll down and tap \"Add to Home Screen\".\n3. Tap \"Add\" — Elver now opens like an app.';

  @override
  String get installManualTitle => 'Install Elver as an app';

  @override
  String get installManualSteps =>
      '1. Click the install icon at the right end of Chrome\'s address bar, or open the ⋮ menu (Android: same menu).\n2. Choose \"Install Elver…\" / \"Install app\" — not \"Create shortcut\".\n3. Elver opens in its own app window with its own icon. No APK or installer file is downloaded; that is the normal web-app installation.';

  @override
  String get installHintBody =>
      'Add Elver to your home screen for quick access.';

  @override
  String get installNow => 'Install';

  @override
  String get installDismiss => 'Not now';

  @override
  String get inviteQrShare => 'Show QR code & share';

  @override
  String get platformCardSubtitle =>
      'Share the QR code, or open Elver on Android, iPhone and the web.';

  @override
  String get platformPlaySoon => 'Google Play — coming soon';

  @override
  String get platformPlayGet => 'Get it on Google Play';

  @override
  String get platformIosWeb => 'iPhone / Web — open Elver';

  @override
  String get mapLockRotation => 'Lock map rotation (north up)';

  @override
  String get mapUnlockRotation => 'Unlock map rotation';

  @override
  String get selectAllReports => 'Select all';

  @override
  String selectedReportsCount(int count) {
    return '$count selected';
  }

  @override
  String get bulkMarkReviewed => 'Mark reviewed';

  @override
  String get bulkDismiss => 'Dismiss';

  @override
  String get bulkClearSelection => 'Clear';

  @override
  String bulkDoneSnack(int count) {
    return '$count reports updated.';
  }

  @override
  String get reportHistoryTitle => 'Report history';

  @override
  String historyAboutUser(String name) {
    return 'Reports about $name';
  }

  @override
  String historyByUser(String name) {
    return 'Reports filed by $name';
  }

  @override
  String get historyForListing => 'Reports for this listing';

  @override
  String get historyEmpty => 'No reports in this history.';

  @override
  String get warnUser => 'Warn user';

  @override
  String warnUserTitle(String name) {
    return 'Warn $name';
  }

  @override
  String get warnReasonLabel => 'Reason';

  @override
  String get warnNoteLabel => 'Note (optional)';

  @override
  String get warnNoteHint => 'Shown to the user with the warning';

  @override
  String get warnSend => 'Send warning';

  @override
  String get warnSentSnack => 'Warning sent.';

  @override
  String warningsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warnings',
      one: '1 warning',
      zero: 'No warnings',
    );
    return '$_temp0';
  }

  @override
  String get warningsHistoryTitle => 'Warnings';

  @override
  String get warnReasonSpam => 'Spam or repeated posting';

  @override
  String get warnReasonInappropriate => 'Inappropriate behaviour';

  @override
  String get warnReasonSafety => 'Safety concern';

  @override
  String get warnReasonMisleading => 'Misleading listing';

  @override
  String get warnReasonNoShow => 'Did not show up';

  @override
  String get warnReasonOther => 'Other';

  @override
  String get notifAdminWarningTitle => 'A warning from the Elver team';

  @override
  String notifAdminWarningBody(String reason) {
    return 'Reason: $reason. Please follow the community rules so everyone feels safe here.';
  }

  @override
  String get templatePickerTitle => 'Start from a template';

  @override
  String get templatePickerHint =>
      'Pick one and edit it before publishing — nothing is posted automatically.';

  @override
  String get templateAppliedSnack =>
      'Template filled in — edit it to make it yours.';

  @override
  String get templateReplaceTitle => 'Replace what you wrote?';

  @override
  String get templateReplaceBody =>
      'The template will replace the current title and description.';

  @override
  String get tplGroceriesRequestTitle => 'Help with groceries this week';

  @override
  String get tplGroceriesRequestDesc =>
      'I cannot get to the shops this week. Could someone pick up a small bag of groceries for me nearby? I will share the list and pay you back right away.';

  @override
  String get tplLadderBorrowTitle => 'Borrow a ladder for a day';

  @override
  String get tplLadderBorrowDesc =>
      'I need a ladder for a small job at home this weekend. Could I borrow yours for a day? I will pick it up and bring it back clean.';

  @override
  String get tplMovingHelpTitle => 'Extra hands for moving boxes';

  @override
  String get tplMovingHelpDesc =>
      'I am moving nearby and need help carrying boxes and a few pieces of furniture for about two hours. Drinks and snacks are on me.';

  @override
  String get tplLanguagePracticeTitle => 'Practice speaking together';

  @override
  String get tplLanguagePracticeDesc =>
      'I am learning the language and would love to practice speaking over coffee once a week. Happy to help you practice my language in return.';

  @override
  String get tplSoupSharingTitle => 'Extra soup to share';

  @override
  String get tplSoupSharingDesc =>
      'I cook a big pot of soup every week and always have extra portions. Come by with a container and take some home — no need to bring anything.';

  @override
  String get tplWalkingGroupTitle => 'Sunday walking group';

  @override
  String get tplWalkingGroupDesc =>
      'We walk together every Sunday morning at an easy pace, about an hour, and finish with coffee. Everyone is welcome, dogs too.';

  @override
  String get tplBikeRepairTitle => 'I can help repair your bike';

  @override
  String get tplBikeRepairDesc =>
      'Flat tire, loose brakes or a squeaky chain? Bring your bike by and we will fix the basics together. I have tools; you bring any spare parts.';

  @override
  String get tplToolsOfferTitle => 'Borrow my tools';

  @override
  String get tplToolsOfferDesc =>
      'I have a drill, ladder and basic hand tools you can borrow for a few days. Just message me what you need and when.';

  @override
  String get tplLanguageHelpTitle => 'Language help and conversation';

  @override
  String get tplLanguageHelpDesc =>
      'I am happy to help you practice speaking, read letters together or prepare for an appointment. We can meet in a café nearby.';

  @override
  String get tplChildcareSwapTitle => 'Childcare swap with another family';

  @override
  String get tplChildcareSwapDesc =>
      'We would love to swap occasional childcare with a nearby family: we watch your kids one evening, you watch ours another. Let\'s meet first and see if it fits.';

  @override
  String get communitiesTitle => 'Communities';

  @override
  String get communitiesSubtitle => 'Neighbourhood groups near you';

  @override
  String get myCommunities => 'My communities';

  @override
  String get discoverCommunities => 'Discover';

  @override
  String get createCommunity => 'Create community';

  @override
  String get editCommunity => 'Edit community';

  @override
  String get communityName => 'Community name';

  @override
  String get communityNameHint => 'e.g. Strijp Neighbours';

  @override
  String get communityArea => 'Approximate area';

  @override
  String get communityAreaHint =>
      'e.g. Strijp, Eindhoven — neighbourhood only, no exact address';

  @override
  String get communityDescription => 'Description';

  @override
  String get communityDescriptionHint =>
      'What does this community help each other with?';

  @override
  String get communityNameRequired => 'Give the community a name.';

  @override
  String get communityAreaRequired =>
      'Add an approximate area (neighbourhood or city).';

  @override
  String communityMembersCount(int count) {
    return '$count members';
  }

  @override
  String get communityJoined => 'Joined';

  @override
  String get joinCommunity => 'Join';

  @override
  String get leaveCommunity => 'Leave';

  @override
  String get communityOwner => 'Owner';

  @override
  String get communityModerator => 'Moderator';

  @override
  String get makeModerator => 'Make moderator';

  @override
  String get removeModerator => 'Remove moderator';

  @override
  String get removeMember => 'Remove member';

  @override
  String get communityMembersTitle => 'Members';

  @override
  String get communityAnnouncements => 'Announcements';

  @override
  String get postAnnouncement => 'Post announcement';

  @override
  String get announcementTitle => 'Announcement title';

  @override
  String get announcementBody => 'Announcement';

  @override
  String get noAnnouncements => 'No announcements yet.';

  @override
  String get announcementsMembersOnly =>
      'Join this community to read its announcements.';

  @override
  String get communityListingsMembersOnly =>
      'Join this community to see its listings.';

  @override
  String get communityListings => 'Listings in this community';

  @override
  String get noCommunityListings => 'No listings here yet. Post the first one!';

  @override
  String get communitySearchHint => 'Search communities or areas…';

  @override
  String get noCommunitiesFound => 'No communities found';

  @override
  String get noCommunitiesHint =>
      'Try another search, or create the first community for your neighbourhood.';

  @override
  String get deleteCommunity => 'Delete community';

  @override
  String get deleteCommunityBody =>
      'This deletes the community and its announcements for everyone. Listings stay, but lose their community tag. This cannot be undone.';

  @override
  String get deleteCommunityFailed =>
      'Community could not be deleted. Please try again.';

  @override
  String get communitySaveFailed =>
      'Could not save the community. Please try again.';

  @override
  String get communityJoinFailed =>
      'Could not update your membership. Please try again.';

  @override
  String get listingCommunity => 'Community (optional)';

  @override
  String get listingCommunityNone => 'No community — general feed only';

  @override
  String get listingCommunityHint =>
      'Only communities you joined. Choose below who can see the listing.';

  @override
  String get myCommunitiesFilter => 'My communities';

  @override
  String get translationStatusTitle => 'Translation status';

  @override
  String get translationReady => 'Ready — translations run on this device.';

  @override
  String get translationPreparing => 'Preparing translation…';

  @override
  String translationDownloadingModel(String language) {
    return 'Downloading the $language translation model…';
  }

  @override
  String translationDownloadingProgress(int percent) {
    return 'Downloading translation model… $percent%';
  }

  @override
  String get translationModelDownloaded => 'Downloaded';

  @override
  String get translationModelNotDownloaded => 'Not downloaded yet';

  @override
  String get translationModelDownloading => 'Downloading…';

  @override
  String get translationModelAvailable => 'Available in this browser';

  @override
  String get translationModelDownloadable => 'Will download when needed';

  @override
  String get translationUnavailableBrowser =>
      'Translation is not available in this browser. Original texts are shown.';

  @override
  String get translationUnavailable =>
      'Translation unavailable — showing the original.';

  @override
  String get translationOffline =>
      'You appear to be offline. Translation models cannot download right now; original texts are shown.';

  @override
  String get translationFailed =>
      'Translation could not be prepared. Check your connection and try again.';

  @override
  String get translationRetry => 'Retry translation';

  @override
  String get translationDownloadModel => 'Download model';

  @override
  String get translationCheckAgain => 'Check again';

  @override
  String get translationModelsHint =>
      'Models download once per language (about 30 MB each) and then work offline. Nothing you read leaves this device.';

  @override
  String get translationWebHint =>
      'This browser translates on-device. Models download once per language pair, then work offline.';

  @override
  String get alreadyInterestedSnack =>
      'Your interest is already open for this listing.';

  @override
  String selectConfirmBody(String name, int capacity, int active) {
    return 'Select $name? They take one of the $capacity spot(s) ($active filled so far). Other interested people stay in the running while spots remain.';
  }

  @override
  String selectConfirmLastSpot(String name, int capacity) {
    return 'Select $name? This fills the last of the $capacity spot(s). Everyone else who showed interest moves to the waitlist and is notified; if a spot opens again they can be picked from there.';
  }

  @override
  String selectConfirmUnlimited(String name) {
    return 'Select $name? This offer has unlimited spots, so nobody else moves to a waitlist.';
  }

  @override
  String get listingVisibility => 'Who can see this listing?';

  @override
  String get visibilityCommunityOnly => 'Community only';

  @override
  String get visibilityPublic => 'Everyone';

  @override
  String get visibilityCommunityHint =>
      'Only members of this community can see it. It stays out of the general feed, map and search.';

  @override
  String get visibilityPublicHint =>
      'Everyone can see it in the general feed, tagged with this community.';

  @override
  String get communityOnlyBadge => 'Community only';

  @override
  String get joinModeLabel => 'Who can join?';

  @override
  String get joinModeOpen => 'Open — anyone can join';

  @override
  String get joinModeApproval => 'Approval — you approve requests';

  @override
  String get joinModeHint =>
      'With approval, neighbours request to join and you (or a moderator) approve them. An invite code or QR link still joins immediately.';

  @override
  String get approvalBadge => 'Approval to join';

  @override
  String get requestToJoin => 'Request to join';

  @override
  String get joinPending => 'Request pending';

  @override
  String get joinPendingHint =>
      'The community owner or a moderator will review your request. You will get a notification.';

  @override
  String get cancelJoinRequest => 'Withdraw request';

  @override
  String get joinRejected => 'Request declined';

  @override
  String get joinRejectedHint =>
      'Your request was declined. You can try again, or join with an invite code.';

  @override
  String get haveInviteCode => 'I have an invite code';

  @override
  String get inviteCodeLabel => 'Invite code';

  @override
  String get joinWithCode => 'Join with code';

  @override
  String get inviteCodeInvalid =>
      'That invite code is not valid for this community.';

  @override
  String get joinRequestSent =>
      'Request sent. You will be notified when it is reviewed.';

  @override
  String get joinRequestsTitle => 'Join requests';

  @override
  String get approveJoin => 'Approve';

  @override
  String get noJoinRequests => 'No pending join requests.';

  @override
  String get communityInviteTitle => 'Invite neighbours';

  @override
  String get communityInviteHint =>
      'Anyone with this link or code joins immediately, even when approval is on. Regenerate the code to invalidate old links.';

  @override
  String get regenerateCode => 'Regenerate code';

  @override
  String get regenerateCodeConfirm =>
      'The old code and links stop working. Continue?';

  @override
  String get disableCode => 'Disable code';

  @override
  String get codeDisabled =>
      'Invite code is off. Regenerate to turn it back on.';

  @override
  String get copyInviteText => 'Copy invite text';

  @override
  String communityInviteMessage(String name, String url, String code) {
    return 'Join our Elver community \"$name\" — neighbours helping neighbours nearby. $url (invite code: $code)';
  }

  @override
  String get communityChat => 'Community chat';

  @override
  String get communityChatHint =>
      'Members only. Exact addresses are shared here only if you choose to.';

  @override
  String get pinnedAnnouncement => 'Pinned announcement';

  @override
  String get pinMessage => 'Pin as announcement';

  @override
  String get unpinMessage => 'Unpin';

  @override
  String get deleteMessage => 'Delete message';

  @override
  String get deleteMessageBody =>
      'This message will be deleted for everyone in this chat.';

  @override
  String get chatMembersOnly =>
      'Join this community to read and write in its chat.';

  @override
  String unreadCount(int count) {
    return '$count unread';
  }

  @override
  String get pilotTemplateTitle => 'Start an Eindhoven neighbourhood pilot';

  @override
  String get pilotTemplateHint =>
      'A ready-made approval-only community for your street or neighbourhood. Edit the name and area, then invite neighbours with the QR poster.';

  @override
  String get pilotTemplateName => 'Our street in Eindhoven';

  @override
  String get pilotTemplateArea => 'Eindhoven';

  @override
  String get pilotTemplateDescription =>
      'Neighbours in our part of Eindhoven helping each other: lend tools, share skills, ask for a hand nearby. Only our approximate area is shown — exact addresses stay in chat, shared by choice.';

  @override
  String get posterTitle => 'QR poster';

  @override
  String get posterHeadline => 'Neighbours helping neighbours';

  @override
  String posterSubtitle(String name) {
    return 'Scan to join \"$name\" on Elver — lend a hand, nearby.';
  }

  @override
  String get posterScanHint =>
      'Point your camera at the code. No exact address is ever shown publicly.';

  @override
  String get communityMetricsTitle => 'Communities (pilot)';

  @override
  String get metricsMembers => 'Members';

  @override
  String get metricsPendingJoins => 'Pending joins';

  @override
  String get communityLinkUnavailable =>
      'That community link is no longer available.';

  @override
  String get openPoster => 'QR poster';

  @override
  String get notifCommunityListingRemovedTitle =>
      'Your listings left the community';

  @override
  String notifCommunityListingRemovedBody(String title) {
    return 'You were removed from \"$title\". Your public listings stay in the general feed without the community tag; community-only listings were closed. Nothing was deleted.';
  }

  @override
  String get leaveCommunityConfirm =>
      'Leave this community? Your listings here leave the community too: public ones stay in the general feed without the tag, community-only ones are closed.';

  @override
  String get removeMemberConfirm =>
      'Remove this member? Their listings leave the community too: public ones stay in the general feed without the tag, community-only ones are closed, and the owner is notified.';

  @override
  String get notifCommunityOwnershipTransferredTitle =>
      'You now own a community';

  @override
  String notifCommunityOwnershipTransferredBody(String title) {
    return 'The owner of \"$title\" deleted their account, so ownership passed to you as the longest-standing moderator or member. The community, its chat and its invite link keep working.';
  }

  @override
  String get notifCommunityOwnerChangedTitle => 'Community owner changed';

  @override
  String notifCommunityOwnerChangedBody(String title) {
    return 'The owner of \"$title\" deleted their account. Ownership passed to the longest-standing moderator or member; the community keeps working as before.';
  }

  @override
  String get feedbackTitle => 'Send feedback';

  @override
  String get feedbackSubtitle =>
      'Tell us what works, what doesn\'t, and what you\'d like to see. Every message is read.';

  @override
  String get feedbackPrivacyNote =>
      'Only what you write here is sent, plus the app version, platform and language. Your account and listings are not attached.';

  @override
  String get feedbackCategorySuggestion => 'Suggestion';

  @override
  String get feedbackCategoryBug => 'Bug';

  @override
  String get feedbackCategoryOther => 'Other';

  @override
  String get feedbackNameHint => 'Your name (optional)';

  @override
  String get feedbackEmailHint => 'Email for a reply (optional)';

  @override
  String get feedbackMessageHint => 'Your feedback';

  @override
  String get feedbackMessageRequired => 'Please write a few words first.';

  @override
  String get feedbackSend => 'Send';

  @override
  String get feedbackSending => 'Sending…';

  @override
  String get feedbackSentTitle => 'Thank you!';

  @override
  String get feedbackSentSub =>
      'Your feedback was sent. It helps make Elver better for the neighbourhood.';

  @override
  String get feedbackError =>
      'It couldn\'t be sent. Check your connection and try again, or copy it for email.';

  @override
  String get feedbackRetry => 'Try again';

  @override
  String get feedbackSendViaEmail => 'Copy for email';

  @override
  String get feedbackCopied =>
      'Feedback copied — paste it into your email app.';

  @override
  String get feedbackSettingsSubtitle =>
      'Bug, suggestion or idea — write to us';

  @override
  String get chatArchiveTitle => 'Chat archive';

  @override
  String get chatArchiveNote =>
      'This help is completed, so the chat is read-only. The history stays here for you.';

  @override
  String get chatArchiveOpen => 'Archive';

  @override
  String get chatMessageAgain => 'Message again';

  @override
  String chatReopenIncoming(String name) {
    return '$name would like to message again about this completed help.';
  }

  @override
  String get chatReopenRequestSent =>
      'Request sent. If they accept, this chat reopens.';

  @override
  String get chatReopenDeclinedNote =>
      'The request was declined. You can ask again after a week.';

  @override
  String get chatReopenAccept => 'Accept';

  @override
  String get chatReopenDecline => 'Decline';

  @override
  String get chatArchiveDelete => 'Delete archive';

  @override
  String get chatArchiveDeleteTitle => 'Delete this archive?';

  @override
  String get chatArchiveDeleteBody =>
      'It disappears from your view only. The other person keeps their copy.';

  @override
  String get chatArchiveDeletedSnack => 'Archive deleted from your view.';

  @override
  String get chatReopenSentSnack => 'Request sent.';

  @override
  String get chatReopenedSnack => 'Chat reopened. You can message again.';

  @override
  String get chatReopenDeclinedSnack => 'Request declined.';

  @override
  String get groupChatArchiveNote =>
      'This group activity is finished, so the group chat is read-only. To ask something, message the organizer again from the completed connection.';

  @override
  String get notifChatReopenRequestTitle => 'Message again request';

  @override
  String notifChatReopenRequestBody(String actor, String title) {
    return '$actor would like to message again about \"$title\".';
  }

  @override
  String get notifChatReopenAcceptedTitle => 'Chat reopened';

  @override
  String notifChatReopenAcceptedBody(String actor, String title) {
    return '$actor accepted. You can message again about \"$title\".';
  }

  @override
  String get notifChatReopenDeclinedTitle => 'Request declined';

  @override
  String notifChatReopenDeclinedBody(String actor, String title) {
    return '$actor declined messaging again about \"$title\".';
  }

  @override
  String get connHintPendingApplicant =>
      'Your interest was sent. The owner has not replied yet.';

  @override
  String get connHintPendingOwner =>
      'This person is interested. Review and start a chat or select them.';

  @override
  String get connHintChatting => 'You are chatting. Nobody is selected yet.';

  @override
  String get connHintActive =>
      'Selected. The help is agreed and the chat is open.';

  @override
  String get connHintWaitlisted =>
      'All spots are full. You are on the waitlist if a spot opens.';

  @override
  String get connHintWaitlistedOwner =>
      'All spots are full. This person waits in case a spot opens.';

  @override
  String get connHintRejected => 'The owner declined this interest.';

  @override
  String get connHintRejectedOwner => 'You declined this interest.';

  @override
  String get connHintNotSelected =>
      'Another person was selected for this listing.';

  @override
  String get connHintWithdrawn => 'This interest was withdrawn.';

  @override
  String get connHintRemoved =>
      'This person was removed from the selected participants.';

  @override
  String get connHintCompleted =>
      'Completed. The chat history is in the archive.';

  @override
  String get connHintReopenRequested =>
      'A request to message again is waiting for an answer.';

  @override
  String get connHintListingExpired => 'The listing itself has expired.';

  @override
  String get connHintListingClosed => 'The listing itself is closed.';

  @override
  String get connStatusRemoved => 'Removed';

  @override
  String get navEvents => 'Events';

  @override
  String get eventsTitle => 'Neighbourhood events';

  @override
  String get eventsSubtitle =>
      'Group activities with a date — join, meet, help together.';

  @override
  String get eventsEmpty =>
      'No upcoming events yet. Start one with a group listing and a date.';

  @override
  String get addToCalendar => 'Add to calendar';

  @override
  String get eventDateLabel => 'Event date & time (group activities)';

  @override
  String get eventDatePick => 'Pick date & time';

  @override
  String get eventDateClear => 'Clear date';

  @override
  String placesLeft(int count) {
    return '$count places left';
  }

  @override
  String get digestTitle => 'Neighbourhood pulse';

  @override
  String digestBody(int listings, int events, int communities) {
    String _temp0 = intl.Intl.pluralLogic(
      listings,
      locale: localeName,
      other: '$listings open listings',
      one: '1 open listing',
    );
    String _temp1 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: '$events upcoming events',
      one: '1 upcoming event',
    );
    String _temp2 = intl.Intl.pluralLogic(
      communities,
      locale: localeName,
      other: '$communities communities near you',
      one: '1 community near you',
    );
    return '$_temp0 · $_temp1 · $_temp2';
  }
}
