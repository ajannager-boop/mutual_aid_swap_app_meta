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
  String get onboarding1Title => 'Asking for help is easy';

  @override
  String get onboarding1Body =>
      'Describe what you need, pick a category and share it. People in your neighbourhood will see you.';

  @override
  String get onboarding2Title => 'Offer, match, help each other';

  @override
  String get onboarding2Body =>
      'Post what you can offer, connect around requests and start chatting right away.';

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
  String get demoLoginHint => 'Demo login: admin / admin';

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
  String get categoryFood => 'Food';

  @override
  String get categoryCleaning => 'Cleaning';

  @override
  String get categoryHandcraft => 'Handcraft';

  @override
  String get categoryRepair => 'Repair';

  @override
  String get categoryLessons => 'Lessons';

  @override
  String get categoryShopping => 'Shopping';

  @override
  String get categoryCare => 'Care';

  @override
  String get categoryOther => 'Other';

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
  String get commonAccept => 'Accept';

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
  String get editRequestTitle => 'Edit request';

  @override
  String get requestTitleLabel => 'Title';

  @override
  String get requestDescriptionLabel => 'Description';

  @override
  String get rewardNoteLabel => 'In return / thank-you note (optional)';

  @override
  String get durationLabel => 'Duration';

  @override
  String get create => 'Create';

  @override
  String get enterTitleDescription => 'Please enter a title and description';

  @override
  String saveError(String error) {
    return 'Save error: $error';
  }

  @override
  String get requestPublishedTitle => 'Request published';

  @override
  String requestPublishedBody(String title) {
    return '\"$title\" was shared.';
  }

  @override
  String get requestUpdatedTitle => 'Request updated';

  @override
  String requestUpdatedBody(String title) {
    return '\"$title\" was updated.';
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
  String get communityNetwork => 'Mutual Aid Network';

  @override
  String get completeHelpTitle => 'Complete the help';

  @override
  String get howWasExperience => 'How was your experience? Give a rating:';

  @override
  String get completeAndRateTooltip => 'Complete and rate';

  @override
  String get completed => 'Completed';

  @override
  String get online => 'Online';

  @override
  String get noMessagesYet => 'No messages yet — write the first one';

  @override
  String get writeMessageHint => 'Write a message...';

  @override
  String get connectionCompletedThanks => 'Connection completed. Thank you!';

  @override
  String chatMessageSentBody(String title) {
    return 'You sent a message in the \"$title\" chat.';
  }

  @override
  String completedWithStarsBody(String title, int stars) {
    return '\"$title\" was completed and rated $stars stars.';
  }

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
  String get requestDeletedTitle => 'Request deleted';

  @override
  String requestDeletedBody(String title) {
    return '\"$title\" was deleted.';
  }

  @override
  String get requestClosedTitle => 'Request closed';

  @override
  String requestClosedBody(String title) {
    return '\"$title\" was closed.';
  }

  @override
  String get connectionAcceptedTitle => 'Connection accepted';

  @override
  String get connectionRejectedTitle => 'Connection rejected';

  @override
  String get interestAcceptedBody =>
      'The interest was accepted, you can start chatting.';

  @override
  String get interestRejectedBody => 'The interest was rejected.';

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
  String get locationDistrict => 'Location (neighbourhood / district)';

  @override
  String get skillsLabel => 'Skills / what you can offer';

  @override
  String get couldNotSaveRetry => 'Could not save, please try again.';

  @override
  String get interestSentTitle => 'Interest sent';

  @override
  String interestSentBody(String title) {
    return 'Your interest in \"$title\" was saved. You can start chatting from the Connections tab.';
  }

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
    return '$count open listings';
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
      'Your account, profile, listings, applications and your sent messages will be permanently deleted. Ratings other people gave you may remain without your profile. This cannot be undone.';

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
      'In demo mode, all data is stored only on your device and never sent to a server.\n\nIn Firebase mode, data is stored in Google Firebase (Auth + Firestore). Your location is shared only at neighbourhood/district level; your exact location is never shared.';

  @override
  String get helpFaq => 'Help & FAQ';

  @override
  String get helpFaqSubtitle => 'Frequently asked questions';

  @override
  String get helpFaqBody =>
      '• How do I create a request? Use the \"Add request\" button on the home screen.\n• What does \"I can help\" do? It sends a connection request; you can start chatting from the Connections tab.\n• How do I complete a help? Use the ✓ button in the chat screen to complete it and give a rating.\n• What is demo mode? A serverless mode with sample data; your data stays on your device.';

  @override
  String get aboutApp => 'About the app';

  @override
  String get aboutBody =>
      'Elver — Lend a hand, nearby\nVersion 1.0.0\n\nA neighbourhood mutual-aid and support platform. Kindness grows when shared.';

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
  String get newMessageTitle => 'New message';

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
  String get listingPublishedTitle => 'Listing published';

  @override
  String get listingUpdatedTitle => 'Listing updated';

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
  String get placeSearchHint => 'Search your city (worldwide)';

  @override
  String get placeSearchEmpty => 'No city found. Try another spelling.';

  @override
  String get placeSearchFailed =>
      'City search unavailable. Check your connection.';

  @override
  String get locationPrivacyNote =>
      'Only your approximate area (city) is shown publicly. Share your exact address in chat only if you choose to.';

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
    return '$count listings within $km km';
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
  String get viewListingHint => 'Tap to view listing';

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
      'Accept several people and chat together as a group.';

  @override
  String get capacityLabel => 'Participants';

  @override
  String get eventDateLabel => 'Event date & time';

  @override
  String get pickDateTime => 'Pick date & time';

  @override
  String get groupChat => 'Group chat';

  @override
  String spotsUpTo(int count) {
    return 'Group · up to $count people';
  }

  @override
  String participantsOf(int count, int capacity) {
    return '$count/$capacity participants';
  }

  @override
  String get groupFull => 'Group is full';

  @override
  String get joinGroup => 'Join group';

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
      'Group is full — you are on the waitlist. We will notify you if a spot opens.';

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
  String get rsvpComing => 'I am coming';

  @override
  String get rsvpNotComing => 'Can not make it';

  @override
  String comingCount(int count) {
    return '$count coming';
  }

  @override
  String get notifGroupMessageTitle => 'New group message';

  @override
  String notifGroupMessageBody(String actor, String title) {
    return '$actor wrote in $title.';
  }

  @override
  String get notifEventReminderTitle => 'Event coming up';

  @override
  String notifEventReminderBody(String title) {
    return '$title starts within 24 hours.';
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
  String get completeEventBody =>
      'Mark this event as completed? Participants can then rate each other.';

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
      'When the spots fill, new interest goes to the waitlist. You can chat with several people first, then select.';

  @override
  String get fullBadge => 'Full';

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
  String get clearDate => 'Clear date';

  @override
  String get appSlogan => 'Lend a hand, nearby';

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
  String get repeatWeekly => 'Repeat weekly';

  @override
  String get repeatWeeklyHint =>
      'When it expires, this listing is republished automatically with the same lifetime.';

  @override
  String get notifListingRepublishedTitle => 'Listing republished';

  @override
  String get previewYou => 'You';

  @override
  String notifListingRepublishedBody(String title) {
    return '\"$title\" was republished automatically because weekly repeat is on.';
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
      'Get a gentle reminder before your listing expires and before group events you joined — no spam, only your own activity.';

  @override
  String get onboardingNotifEnable => 'Enable notifications';

  @override
  String get onboardingNotifLater => 'Not now';

  @override
  String get exportData => 'Export my data';

  @override
  String get exportDataSubtitle =>
      'Profile, listings, applications and favorites as JSON';

  @override
  String exportDataCopied(String size) {
    return 'Your data was copied as JSON ($size). Paste it somewhere safe.';
  }

  @override
  String exportDataDownloaded(String size) {
    return 'Your data was downloaded as JSON ($size).';
  }

  @override
  String get exportDataFailed => 'Export failed. Please try again.';

  @override
  String feedShowMore(int count) {
    return 'Show $count more';
  }
}
