import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('nl'),
    Locale('tr')
  ];

  /// No description provided for @commonSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get commonSkip;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get commonGetStarted;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get commonSend;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get commonLoading;

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Asking for help is easy'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In en, this message translates to:
  /// **'Describe what you need, pick a category and share it. People in your neighbourhood will see you.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'Offer, match, help each other'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In en, this message translates to:
  /// **'Post what you can offer and show interest in requests. The owner chooses who to chat with, then you agree the details together.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In en, this message translates to:
  /// **'Let the kindness cycle begin'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In en, this message translates to:
  /// **'Earn trust as you help and become a valued part of your community.'**
  String get onboarding3Body;

  /// No description provided for @loginWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginWelcome;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to discover requests and offers around you.'**
  String get loginSubtitle;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotPassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orDivider;

  /// No description provided for @continueDemo.
  ///
  /// In en, this message translates to:
  /// **'Continue as demo'**
  String get continueDemo;

  /// No description provided for @noAccountSignUp.
  ///
  /// In en, this message translates to:
  /// **'No account yet? Sign up'**
  String get noAccountSignUp;

  /// No description provided for @validEmailError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get validEmailError;

  /// No description provided for @enterPasswordError.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterPasswordError;

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed. Check your details or use demo mode.'**
  String get signInFailed;

  /// No description provided for @passwordReset.
  ///
  /// In en, this message translates to:
  /// **'Password reset'**
  String get passwordReset;

  /// No description provided for @passwordResetSent.
  ///
  /// In en, this message translates to:
  /// **'A password reset link was sent to your email.'**
  String get passwordResetSent;

  /// No description provided for @passwordResetFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send. If Firebase is not connected, use demo mode.'**
  String get passwordResetFailed;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get navMap;

  /// No description provided for @navConnections.
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get navConnections;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @addRequest.
  ///
  /// In en, this message translates to:
  /// **'New listing'**
  String get addRequest;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get greeting;

  /// No description provided for @greetingQuestion.
  ///
  /// In en, this message translates to:
  /// **'Who are we helping today?'**
  String get greetingQuestion;

  /// No description provided for @searchRequestsHint.
  ///
  /// In en, this message translates to:
  /// **'Search listings...'**
  String get searchRequestsHint;

  /// No description provided for @categoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoryAll;

  /// No description provided for @activeRequests.
  ///
  /// In en, this message translates to:
  /// **'Active listings'**
  String get activeRequests;

  /// No description provided for @sortTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortTooltip;

  /// No description provided for @demoMode.
  ///
  /// In en, this message translates to:
  /// **'Demo mode'**
  String get demoMode;

  /// No description provided for @nearMe.
  ///
  /// In en, this message translates to:
  /// **'Near me · {location}'**
  String nearMe(String location);

  /// No description provided for @noRequestsFound.
  ///
  /// In en, this message translates to:
  /// **'No matching listings'**
  String get noRequestsFound;

  /// No description provided for @noRequestsHint.
  ///
  /// In en, this message translates to:
  /// **'Try another category or create a new listing.'**
  String get noRequestsHint;

  /// No description provided for @iCanHelp.
  ///
  /// In en, this message translates to:
  /// **'I can help'**
  String get iCanHelp;

  /// No description provided for @expired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expired;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark theme'**
  String get darkTheme;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select language'**
  String get selectLanguage;

  /// No description provided for @daysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day left} other{{count} days left}}'**
  String daysLeft(int count);

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get commonReject;

  /// No description provided for @commonComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get commonComplete;

  /// No description provided for @commonGiveUp.
  ///
  /// In en, this message translates to:
  /// **'Never mind'**
  String get commonGiveUp;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @enterYourName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterYourName;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @userFallback.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get userFallback;

  /// No description provided for @requestFallback.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get requestFallback;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Join us'**
  String get signUpTitle;

  /// No description provided for @signUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask for help, help others, earn trust.'**
  String get signUpSubtitle;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @signUpFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-up failed. If Firebase is not connected, use demo mode.'**
  String get signUpFailed;

  /// No description provided for @signUpNote.
  ///
  /// In en, this message translates to:
  /// **'Your email stays private. It is never shown on your public profile.'**
  String get signUpNote;

  /// No description provided for @newRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new request'**
  String get newRequestTitle;

  /// No description provided for @requestTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get requestTitleLabel;

  /// No description provided for @requestDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get requestDescriptionLabel;

  /// No description provided for @eventDateInTextHint.
  ///
  /// In en, this message translates to:
  /// **'Meeting or event? Write the date and time here in the text.'**
  String get eventDateInTextHint;

  /// No description provided for @rewardNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'In return (optional)'**
  String get rewardNoteLabel;

  /// No description provided for @durationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get durationLabel;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @saveError.
  ///
  /// In en, this message translates to:
  /// **'Save error: {error}'**
  String saveError(String error);

  /// No description provided for @requestedBy.
  ///
  /// In en, this message translates to:
  /// **'Requested by'**
  String get requestedBy;

  /// No description provided for @inReturn.
  ///
  /// In en, this message translates to:
  /// **'In return'**
  String get inReturn;

  /// No description provided for @deadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get deadline;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Kindness grows when shared'**
  String get appTagline;

  /// No description provided for @completeHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete the help'**
  String get completeHelpTitle;

  /// No description provided for @howWasExperience.
  ///
  /// In en, this message translates to:
  /// **'How was your experience? Give a rating:'**
  String get howWasExperience;

  /// No description provided for @completeAndRateTooltip.
  ///
  /// In en, this message translates to:
  /// **'Complete and rate'**
  String get completeAndRateTooltip;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @noMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet — write the first one'**
  String get noMessagesYet;

  /// No description provided for @writeMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message...'**
  String get writeMessageHint;

  /// No description provided for @connectionCompletedThanks.
  ///
  /// In en, this message translates to:
  /// **'Connection completed. Thank you!'**
  String get connectionCompletedThanks;

  /// No description provided for @ownListingHint.
  ///
  /// In en, this message translates to:
  /// **'This is your own listing'**
  String get ownListingHint;

  /// No description provided for @ownListingManage.
  ///
  /// In en, this message translates to:
  /// **'Manage in My listings'**
  String get ownListingManage;

  /// No description provided for @reviewInterest.
  ///
  /// In en, this message translates to:
  /// **'Review interest'**
  String get reviewInterest;

  /// No description provided for @myRequests.
  ///
  /// In en, this message translates to:
  /// **'My listings'**
  String get myRequests;

  /// No description provided for @noRequestsYet.
  ///
  /// In en, this message translates to:
  /// **'No listings yet'**
  String get noRequestsYet;

  /// No description provided for @noRequestsYetHint.
  ///
  /// In en, this message translates to:
  /// **'Start with \"New listing\" on the home screen.'**
  String get noRequestsYetHint;

  /// No description provided for @deleteRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this request?'**
  String get deleteRequestTitle;

  /// No description provided for @deleteRequestBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will be permanently deleted.'**
  String deleteRequestBody(String title);

  /// No description provided for @connectionAcceptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection accepted'**
  String get connectionAcceptedTitle;

  /// No description provided for @connectionRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection rejected'**
  String get connectionRejectedTitle;

  /// No description provided for @statusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get statusOpen;

  /// No description provided for @statusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get statusClosed;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusRejected;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotifications;

  /// No description provided for @noNotificationsHint.
  ///
  /// In en, this message translates to:
  /// **'Request and connection activity will appear here.'**
  String get noNotificationsHint;

  /// No description provided for @timeNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get timeNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String minutesAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String hoursAgo(int count);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} d ago'**
  String daysAgo(int count);

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @skillsLabel.
  ///
  /// In en, this message translates to:
  /// **'Skills / what you can offer'**
  String get skillsLabel;

  /// No description provided for @couldNotSaveRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not save, please try again.'**
  String get couldNotSaveRetry;

  /// No description provided for @interestSavedSnack.
  ///
  /// In en, this message translates to:
  /// **'Interest saved — added to the Connections tab.'**
  String get interestSavedSnack;

  /// No description provided for @interestFailedSnack.
  ///
  /// In en, this message translates to:
  /// **'Could not save your interest, please try again.'**
  String get interestFailedSnack;

  /// No description provided for @requestNoLongerAvailable.
  ///
  /// In en, this message translates to:
  /// **'This request is no longer available.'**
  String get requestNoLongerAvailable;

  /// No description provided for @openRequestsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 open listing} other{{count} open listings}}'**
  String openRequestsCount(int count);

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get sortNewest;

  /// No description provided for @sortEndingSoon.
  ///
  /// In en, this message translates to:
  /// **'Ending soon'**
  String get sortEndingSoon;

  /// No description provided for @nearbyRequests.
  ///
  /// In en, this message translates to:
  /// **'Nearby requests'**
  String get nearbyRequests;

  /// No description provided for @nearbyRequestsHint.
  ///
  /// In en, this message translates to:
  /// **'Requests and offers around you. Pins show the approximate area, not an exact address.'**
  String get nearbyRequestsHint;

  /// No description provided for @connectionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Requests you are interested in and their status'**
  String get connectionsSubtitle;

  /// No description provided for @noConnectionsYet.
  ///
  /// In en, this message translates to:
  /// **'No connections yet'**
  String get noConnectionsYet;

  /// No description provided for @noConnectionsHint.
  ///
  /// In en, this message translates to:
  /// **'When you tap \"I can help\" on a request, it appears here.'**
  String get noConnectionsHint;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @statInterests.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get statInterests;

  /// No description provided for @statHelps.
  ///
  /// In en, this message translates to:
  /// **'Helps'**
  String get statHelps;

  /// No description provided for @statRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get statRating;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Your account, profile, listings, applications and your sent messages will be permanently deleted. Communities you own pass to the longest-standing moderator or member (or are deleted if you are their only member). Ratings other people gave you may remain without your profile. This cannot be undone.'**
  String get deleteAccountBody;

  /// No description provided for @deleteMyAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteMyAccount;

  /// No description provided for @cannotBeUndone.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone'**
  String get cannotBeUndone;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @privacySubtitle.
  ///
  /// In en, this message translates to:
  /// **'How is your data used?'**
  String get privacySubtitle;

  /// No description provided for @privacyBody.
  ///
  /// In en, this message translates to:
  /// **'In demo mode, everything stays on your device and nothing is sent to a server.\n\nWith an account, your data is stored in Google Firebase (Auth + Firestore). Your email is private and never shown on your public profile; only an approximate neighbourhood area is shown, never an exact address or street number — share that in chat only if you choose.\n\nOther people\'s listings and messages are translated on your device where supported. Your data lives in your account. You can delete your account in Settings; deletion removes your profile, listings, applications and your sent messages.'**
  String get privacyBody;

  /// No description provided for @helpFaq.
  ///
  /// In en, this message translates to:
  /// **'Help & FAQ'**
  String get helpFaq;

  /// No description provided for @helpFaqSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Frequently asked questions'**
  String get helpFaqSubtitle;

  /// No description provided for @helpFaqBody.
  ///
  /// In en, this message translates to:
  /// **'• How do I create a listing? Use “New listing” on the home screen.\n• What does “I can help” do? It sends your interest (with an optional intro). The owner can chat with a few people, then selects who gets the spot — follow the status in Connections.\n• Group full? Join the waitlist and we will let you know if a spot opens.\n• How do I complete a help? In the chat, tap the complete button; rating is optional.\n• Why is my location approximate? Only your neighbourhood area is public. Share an exact address in chat only if you choose.\n• What is demo mode? Sample data on your device only; create an account to connect for real.'**
  String get helpFaqBody;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About the app'**
  String get aboutApp;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'Elver — Lend a hand, nearby\n\nA neighbourhood mutual-aid platform. Ask for help, offer what you can, and let kindness grow when shared.'**
  String get aboutBody;

  /// No description provided for @durationDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String durationDays(int count);

  /// No description provided for @kindRequest.
  ///
  /// In en, this message translates to:
  /// **'I need help'**
  String get kindRequest;

  /// No description provided for @kindOffer.
  ///
  /// In en, this message translates to:
  /// **'I can offer'**
  String get kindOffer;

  /// No description provided for @badgeRequest.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get badgeRequest;

  /// No description provided for @badgeOffer.
  ///
  /// In en, this message translates to:
  /// **'Offer'**
  String get badgeOffer;

  /// No description provided for @filterRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get filterRequests;

  /// No description provided for @filterOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get filterOffers;

  /// No description provided for @newOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Create an offer'**
  String get newOfferTitle;

  /// No description provided for @editListingTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit listing'**
  String get editListingTitle;

  /// No description provided for @iAmInterested.
  ///
  /// In en, this message translates to:
  /// **'I\'m interested'**
  String get iAmInterested;

  /// No description provided for @offeredBy.
  ///
  /// In en, this message translates to:
  /// **'Offered by'**
  String get offeredBy;

  /// No description provided for @matchesYourSkills.
  ///
  /// In en, this message translates to:
  /// **'Matches your skills'**
  String get matchesYourSkills;

  /// No description provided for @matchesYourRequest.
  ///
  /// In en, this message translates to:
  /// **'Matches your request'**
  String get matchesYourRequest;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @blockUser.
  ///
  /// In en, this message translates to:
  /// **'Block user'**
  String get blockUser;

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @blockedUsers.
  ///
  /// In en, this message translates to:
  /// **'Blocked users'**
  String get blockedUsers;

  /// No description provided for @noBlockedUsers.
  ///
  /// In en, this message translates to:
  /// **'You have not blocked anyone.'**
  String get noBlockedUsers;

  /// No description provided for @reportListingTitle.
  ///
  /// In en, this message translates to:
  /// **'Report this listing'**
  String get reportListingTitle;

  /// No description provided for @reportReasonSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or scam'**
  String get reportReasonSpam;

  /// No description provided for @reportReasonInappropriate.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate content'**
  String get reportReasonInappropriate;

  /// No description provided for @reportReasonSafety.
  ///
  /// In en, this message translates to:
  /// **'Safety concern'**
  String get reportReasonSafety;

  /// No description provided for @reportReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reportReasonOther;

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Thanks, your report was sent. We will review it.'**
  String get reportSent;

  /// No description provided for @blockConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String blockConfirmTitle(String name);

  /// No description provided for @blockConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You will no longer see their listings. You can unblock them later in Settings.'**
  String get blockConfirmBody;

  /// No description provided for @userBlocked.
  ///
  /// In en, this message translates to:
  /// **'User blocked. Their listings are hidden.'**
  String get userBlocked;

  /// No description provided for @safetyTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stay safe'**
  String get safetyTipsTitle;

  /// No description provided for @safetyTipsBody.
  ///
  /// In en, this message translates to:
  /// **'Listings only show an approximate area. Meet in a public place first when you can, tell someone where you are going, and share your exact address in chat only after you have agreed and feel comfortable. Never share payment details.'**
  String get safetyTipsBody;

  /// No description provided for @waitingForAcceptance.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get waitingForAcceptance;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters'**
  String get passwordTooShort;

  /// No description provided for @signInRequired.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again to continue.'**
  String get signInRequired;

  /// No description provided for @notifApplicationReceivedTitle.
  ///
  /// In en, this message translates to:
  /// **'New interest'**
  String get notifApplicationReceivedTitle;

  /// No description provided for @notifApplicationReceivedBody.
  ///
  /// In en, this message translates to:
  /// **'{actor} is interested in “{listing}”.'**
  String notifApplicationReceivedBody(String actor, String listing);

  /// No description provided for @notifApplicationAcceptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Interest accepted'**
  String get notifApplicationAcceptedTitle;

  /// No description provided for @notifApplicationAcceptedBody.
  ///
  /// In en, this message translates to:
  /// **'Your interest in “{listing}” was accepted. You can start chatting.'**
  String notifApplicationAcceptedBody(String listing);

  /// No description provided for @notifApplicationRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Interest declined'**
  String get notifApplicationRejectedTitle;

  /// No description provided for @notifApplicationRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Your interest in “{listing}” was declined this time.'**
  String notifApplicationRejectedBody(String listing);

  /// No description provided for @notifMessageReceivedTitle.
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get notifMessageReceivedTitle;

  /// No description provided for @notifMessageReceivedBody.
  ///
  /// In en, this message translates to:
  /// **'{actor} sent you a message about “{listing}”.'**
  String notifMessageReceivedBody(String actor, String listing);

  /// No description provided for @notifHelpCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Help completed'**
  String get notifHelpCompletedTitle;

  /// No description provided for @notifHelpCompletedBody.
  ///
  /// In en, this message translates to:
  /// **'{actor} marked “{listing}” completed and rated {stars} stars.'**
  String notifHelpCompletedBody(String actor, String listing, int stars);

  /// No description provided for @mapApproximateArea.
  ///
  /// In en, this message translates to:
  /// **'Approximate area'**
  String get mapApproximateArea;

  /// No description provided for @mapNoListings.
  ///
  /// In en, this message translates to:
  /// **'No listings on the map yet'**
  String get mapNoListings;

  /// No description provided for @mapListingsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} listings'**
  String mapListingsCount(int count);

  /// No description provided for @mapDistanceKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km away'**
  String mapDistanceKm(String km);

  /// No description provided for @mapYourArea.
  ///
  /// In en, this message translates to:
  /// **'Your area'**
  String get mapYourArea;

  /// No description provided for @sortDistance.
  ///
  /// In en, this message translates to:
  /// **'Nearest first'**
  String get sortDistance;

  /// No description provided for @recentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get recentSearches;

  /// No description provided for @clearRecentSearches.
  ///
  /// In en, this message translates to:
  /// **'Clear recents'**
  String get clearRecentSearches;

  /// No description provided for @clearAllFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear all filters'**
  String get clearAllFilters;

  /// No description provided for @similarListings.
  ///
  /// In en, this message translates to:
  /// **'Similar listings'**
  String get similarListings;

  /// No description provided for @shareListing.
  ///
  /// In en, this message translates to:
  /// **'Share listing'**
  String get shareListing;

  /// No description provided for @listingLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Listing link copied'**
  String get listingLinkCopied;

  /// No description provided for @radiusAll.
  ///
  /// In en, this message translates to:
  /// **'Any distance'**
  String get radiusAll;

  /// No description provided for @radiusKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String radiusKm(int km);

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailBody.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email to build trust and get a verified badge on your listings.'**
  String get verifyEmailBody;

  /// No description provided for @verifyEmailResend.
  ///
  /// In en, this message translates to:
  /// **'Resend email'**
  String get verifyEmailResend;

  /// No description provided for @verifyEmailCheck.
  ///
  /// In en, this message translates to:
  /// **'I verified'**
  String get verifyEmailCheck;

  /// No description provided for @verifyEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Verification email sent. Check your inbox.'**
  String get verifyEmailSent;

  /// No description provided for @verifyEmailDone.
  ///
  /// In en, this message translates to:
  /// **'Email verified. Thank you!'**
  String get verifyEmailDone;

  /// No description provided for @verifyEmailPending.
  ///
  /// In en, this message translates to:
  /// **'Not verified yet. Open the link in your email, then try again.'**
  String get verifyEmailPending;

  /// No description provided for @verifiedBadge.
  ///
  /// In en, this message translates to:
  /// **'Verified email'**
  String get verifiedBadge;

  /// No description provided for @profileCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get profileCompleteTitle;

  /// No description provided for @profileCompleteBody.
  ///
  /// In en, this message translates to:
  /// **'Add your city and skills so neighbours can find and trust you.'**
  String get profileCompleteBody;

  /// No description provided for @profileCompleteAction.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileCompleteAction;

  /// No description provided for @placeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search street, neighbourhood or city'**
  String get placeSearchHint;

  /// No description provided for @placeSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No place found. Try another spelling.'**
  String get placeSearchEmpty;

  /// No description provided for @placeSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'Place search unavailable. Check your connection.'**
  String get placeSearchFailed;

  /// No description provided for @locationPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Only your street area, neighbourhood and city are shown publicly — never your house number or exact address. Share your exact address in chat only if you choose to.'**
  String get locationPrivacyNote;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useMyLocation;

  /// No description provided for @locatingArea.
  ///
  /// In en, this message translates to:
  /// **'Finding your area…'**
  String get locatingArea;

  /// No description provided for @detectedAreaTitle.
  ///
  /// In en, this message translates to:
  /// **'Detected area'**
  String get detectedAreaTitle;

  /// No description provided for @useDetectedArea.
  ///
  /// In en, this message translates to:
  /// **'Use this area'**
  String get useDetectedArea;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied. Search for your street or neighbourhood instead.'**
  String get locationDenied;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Location unavailable right now. Search for your street or neighbourhood instead.'**
  String get locationUnavailable;

  /// No description provided for @showOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get showOriginal;

  /// No description provided for @showTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get showTranslation;

  /// No description provided for @translating.
  ///
  /// In en, this message translates to:
  /// **'Translating…'**
  String get translating;

  /// No description provided for @settingsTranslateMessages.
  ///
  /// In en, this message translates to:
  /// **'Translate incoming messages'**
  String get settingsTranslateMessages;

  /// No description provided for @settingsTranslateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Translated on your device into the app language. Tap “Original” on any message to see what was written.'**
  String get settingsTranslateSubtitle;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @googleNotEnabled.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is not enabled yet. Please use email for now.'**
  String get googleNotEnabled;

  /// No description provided for @accountExistsDifferent.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists with a different sign-in method. Sign in with your password first.'**
  String get accountExistsDifferent;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Account could not be deleted. Please try again.'**
  String get deleteAccountFailed;

  /// No description provided for @deleteNeedsRelogin.
  ///
  /// In en, this message translates to:
  /// **'For security, sign out and sign in again, then delete your account right away.'**
  String get deleteNeedsRelogin;

  /// No description provided for @listingsWithinKm.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 listing within {km} km} other{{count} listings within {km} km}}'**
  String listingsWithinKm(int count, int km);

  /// No description provided for @republish.
  ///
  /// In en, this message translates to:
  /// **'Republish'**
  String get republish;

  /// No description provided for @incomingInterests.
  ///
  /// In en, this message translates to:
  /// **'Incoming interests ({count})'**
  String incomingInterests(int count);

  /// No description provided for @myOffersTab.
  ///
  /// In en, this message translates to:
  /// **'My offers'**
  String get myOffersTab;

  /// No description provided for @myRequestsTab.
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get myRequestsTab;

  /// No description provided for @activeTab.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeTab;

  /// No description provided for @notifListingExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing expired'**
  String get notifListingExpiredTitle;

  /// No description provided for @notifListingExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'“{listing}” has expired and is now inactive. Tap to republish it.'**
  String notifListingExpiredBody(String listing);

  /// No description provided for @cat_home_repair.
  ///
  /// In en, this message translates to:
  /// **'Home & repairs'**
  String get cat_home_repair;

  /// No description provided for @cat_cleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning & housework'**
  String get cat_cleaning;

  /// No description provided for @cat_food.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get cat_food;

  /// No description provided for @cat_care.
  ///
  /// In en, this message translates to:
  /// **'Care & companionship'**
  String get cat_care;

  /// No description provided for @cat_education.
  ///
  /// In en, this message translates to:
  /// **'Education & language'**
  String get cat_education;

  /// No description provided for @cat_tech.
  ///
  /// In en, this message translates to:
  /// **'Technology'**
  String get cat_tech;

  /// No description provided for @cat_transport.
  ///
  /// In en, this message translates to:
  /// **'Transport & moving'**
  String get cat_transport;

  /// No description provided for @cat_vehicle.
  ///
  /// In en, this message translates to:
  /// **'Car & bicycle'**
  String get cat_vehicle;

  /// No description provided for @cat_official.
  ///
  /// In en, this message translates to:
  /// **'Official matters & interpreting'**
  String get cat_official;

  /// No description provided for @cat_crafts.
  ///
  /// In en, this message translates to:
  /// **'Crafts & making'**
  String get cat_crafts;

  /// No description provided for @cat_social.
  ///
  /// In en, this message translates to:
  /// **'Sport & socialising'**
  String get cat_social;

  /// No description provided for @cat_other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get cat_other;

  /// No description provided for @skill_electrical.
  ///
  /// In en, this message translates to:
  /// **'Electrical'**
  String get skill_electrical;

  /// No description provided for @skill_plumbing.
  ///
  /// In en, this message translates to:
  /// **'Plumbing'**
  String get skill_plumbing;

  /// No description provided for @skill_painting.
  ///
  /// In en, this message translates to:
  /// **'Painting'**
  String get skill_painting;

  /// No description provided for @skill_furniture_assembly.
  ///
  /// In en, this message translates to:
  /// **'Furniture assembly'**
  String get skill_furniture_assembly;

  /// No description provided for @skill_carpentry.
  ///
  /// In en, this message translates to:
  /// **'Carpentry'**
  String get skill_carpentry;

  /// No description provided for @skill_locks.
  ///
  /// In en, this message translates to:
  /// **'Locks & keys'**
  String get skill_locks;

  /// No description provided for @skill_garden.
  ///
  /// In en, this message translates to:
  /// **'Garden work'**
  String get skill_garden;

  /// No description provided for @skill_small_repairs.
  ///
  /// In en, this message translates to:
  /// **'Small repairs'**
  String get skill_small_repairs;

  /// No description provided for @skill_home_cleaning.
  ///
  /// In en, this message translates to:
  /// **'Home cleaning'**
  String get skill_home_cleaning;

  /// No description provided for @skill_ironing.
  ///
  /// In en, this message translates to:
  /// **'Ironing'**
  String get skill_ironing;

  /// No description provided for @skill_windows.
  ///
  /// In en, this message translates to:
  /// **'Window cleaning'**
  String get skill_windows;

  /// No description provided for @skill_moving_help.
  ///
  /// In en, this message translates to:
  /// **'Moving help'**
  String get skill_moving_help;

  /// No description provided for @skill_organizing.
  ///
  /// In en, this message translates to:
  /// **'Home organising'**
  String get skill_organizing;

  /// No description provided for @skill_laundry.
  ///
  /// In en, this message translates to:
  /// **'Laundry'**
  String get skill_laundry;

  /// No description provided for @skill_home_cooking.
  ///
  /// In en, this message translates to:
  /// **'Home cooking'**
  String get skill_home_cooking;

  /// No description provided for @skill_baking.
  ///
  /// In en, this message translates to:
  /// **'Baking & pastries'**
  String get skill_baking;

  /// No description provided for @skill_grocery_shopping.
  ///
  /// In en, this message translates to:
  /// **'Grocery shopping'**
  String get skill_grocery_shopping;

  /// No description provided for @skill_meal_delivery.
  ///
  /// In en, this message translates to:
  /// **'Meal delivery'**
  String get skill_meal_delivery;

  /// No description provided for @skill_special_diet.
  ///
  /// In en, this message translates to:
  /// **'Special-diet meals'**
  String get skill_special_diet;

  /// No description provided for @skill_childcare.
  ///
  /// In en, this message translates to:
  /// **'Childcare'**
  String get skill_childcare;

  /// No description provided for @skill_elderly_companion.
  ///
  /// In en, this message translates to:
  /// **'Elderly companionship'**
  String get skill_elderly_companion;

  /// No description provided for @skill_patient_visit.
  ///
  /// In en, this message translates to:
  /// **'Patient visits'**
  String get skill_patient_visit;

  /// No description provided for @skill_pet_care.
  ///
  /// In en, this message translates to:
  /// **'Pet care'**
  String get skill_pet_care;

  /// No description provided for @skill_plant_watering.
  ///
  /// In en, this message translates to:
  /// **'Plant watering'**
  String get skill_plant_watering;

  /// No description provided for @skill_house_sitting.
  ///
  /// In en, this message translates to:
  /// **'House sitting'**
  String get skill_house_sitting;

  /// No description provided for @skill_math.
  ///
  /// In en, this message translates to:
  /// **'Mathematics'**
  String get skill_math;

  /// No description provided for @skill_science.
  ///
  /// In en, this message translates to:
  /// **'Science'**
  String get skill_science;

  /// No description provided for @skill_homework.
  ///
  /// In en, this message translates to:
  /// **'Homework help'**
  String get skill_homework;

  /// No description provided for @skill_exam_prep.
  ///
  /// In en, this message translates to:
  /// **'Exam preparation'**
  String get skill_exam_prep;

  /// No description provided for @skill_english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get skill_english;

  /// No description provided for @skill_turkish.
  ///
  /// In en, this message translates to:
  /// **'Turkish'**
  String get skill_turkish;

  /// No description provided for @skill_dutch.
  ///
  /// In en, this message translates to:
  /// **'Dutch'**
  String get skill_dutch;

  /// No description provided for @skill_german.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get skill_german;

  /// No description provided for @skill_conversation_practice.
  ///
  /// In en, this message translates to:
  /// **'Conversation practice'**
  String get skill_conversation_practice;

  /// No description provided for @skill_music.
  ///
  /// In en, this message translates to:
  /// **'Music instrument'**
  String get skill_music;

  /// No description provided for @skill_phone_computer_help.
  ///
  /// In en, this message translates to:
  /// **'Phone / computer help'**
  String get skill_phone_computer_help;

  /// No description provided for @skill_internet_setup.
  ///
  /// In en, this message translates to:
  /// **'Internet setup'**
  String get skill_internet_setup;

  /// No description provided for @skill_software.
  ///
  /// In en, this message translates to:
  /// **'Software'**
  String get skill_software;

  /// No description provided for @skill_website.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get skill_website;

  /// No description provided for @skill_photo_video.
  ///
  /// In en, this message translates to:
  /// **'Photo / video'**
  String get skill_photo_video;

  /// No description provided for @skill_cv_documents.
  ///
  /// In en, this message translates to:
  /// **'CV & documents'**
  String get skill_cv_documents;

  /// No description provided for @skill_car_transport.
  ///
  /// In en, this message translates to:
  /// **'Transport by car'**
  String get skill_car_transport;

  /// No description provided for @skill_airport_ride.
  ///
  /// In en, this message translates to:
  /// **'Airport ride'**
  String get skill_airport_ride;

  /// No description provided for @skill_heavy_lifting.
  ///
  /// In en, this message translates to:
  /// **'Heavy lifting help'**
  String get skill_heavy_lifting;

  /// No description provided for @skill_moving_transport.
  ///
  /// In en, this message translates to:
  /// **'Moving transport'**
  String get skill_moving_transport;

  /// No description provided for @skill_bike_delivery.
  ///
  /// In en, this message translates to:
  /// **'Bike delivery'**
  String get skill_bike_delivery;

  /// No description provided for @skill_bike_repair.
  ///
  /// In en, this message translates to:
  /// **'Bicycle repair'**
  String get skill_bike_repair;

  /// No description provided for @skill_tire_change.
  ///
  /// In en, this message translates to:
  /// **'Tire change'**
  String get skill_tire_change;

  /// No description provided for @skill_jump_start.
  ///
  /// In en, this message translates to:
  /// **'Jump start'**
  String get skill_jump_start;

  /// No description provided for @skill_car_maintenance.
  ///
  /// In en, this message translates to:
  /// **'Minor car maintenance'**
  String get skill_car_maintenance;

  /// No description provided for @skill_form_filling.
  ///
  /// In en, this message translates to:
  /// **'Form filling'**
  String get skill_form_filling;

  /// No description provided for @skill_letter_reading.
  ///
  /// In en, this message translates to:
  /// **'Reading letters'**
  String get skill_letter_reading;

  /// No description provided for @skill_interpreting.
  ///
  /// In en, this message translates to:
  /// **'Interpreting'**
  String get skill_interpreting;

  /// No description provided for @skill_appointment_companion.
  ///
  /// In en, this message translates to:
  /// **'Appointment companion'**
  String get skill_appointment_companion;

  /// No description provided for @skill_application_help.
  ///
  /// In en, this message translates to:
  /// **'Application help'**
  String get skill_application_help;

  /// No description provided for @skill_sewing.
  ///
  /// In en, this message translates to:
  /// **'Sewing'**
  String get skill_sewing;

  /// No description provided for @skill_clothing_repair.
  ///
  /// In en, this message translates to:
  /// **'Clothing repair'**
  String get skill_clothing_repair;

  /// No description provided for @skill_knitting.
  ///
  /// In en, this message translates to:
  /// **'Knitting'**
  String get skill_knitting;

  /// No description provided for @skill_woodwork.
  ///
  /// In en, this message translates to:
  /// **'Woodwork'**
  String get skill_woodwork;

  /// No description provided for @skill_handmade_gifts.
  ///
  /// In en, this message translates to:
  /// **'Handmade gifts'**
  String get skill_handmade_gifts;

  /// No description provided for @skill_walking_buddy.
  ///
  /// In en, this message translates to:
  /// **'Walking buddy'**
  String get skill_walking_buddy;

  /// No description provided for @skill_running.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get skill_running;

  /// No description provided for @skill_cycling_tour.
  ///
  /// In en, this message translates to:
  /// **'Cycling tour'**
  String get skill_cycling_tour;

  /// No description provided for @skill_yoga.
  ///
  /// In en, this message translates to:
  /// **'Yoga'**
  String get skill_yoga;

  /// No description provided for @skill_board_games.
  ///
  /// In en, this message translates to:
  /// **'Board / card games'**
  String get skill_board_games;

  /// No description provided for @skill_chat_companion.
  ///
  /// In en, this message translates to:
  /// **'Chat companion'**
  String get skill_chat_companion;

  /// No description provided for @bioLabel.
  ///
  /// In en, this message translates to:
  /// **'About me'**
  String get bioLabel;

  /// No description provided for @bioHint.
  ///
  /// In en, this message translates to:
  /// **'A sentence or two about yourself (optional)'**
  String get bioHint;

  /// No description provided for @languagesLabel.
  ///
  /// In en, this message translates to:
  /// **'Languages I speak'**
  String get languagesLabel;

  /// No description provided for @memberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since {date}'**
  String memberSince(String date);

  /// No description provided for @reviewsLabel.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviewsLabel;

  /// No description provided for @noReviewsYet.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get noReviewsYet;

  /// No description provided for @activeListingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Active listings'**
  String get activeListingsLabel;

  /// No description provided for @completedHelpsLabel.
  ///
  /// In en, this message translates to:
  /// **'Completed helps'**
  String get completedHelpsLabel;

  /// No description provided for @subCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'More specific (optional)'**
  String get subCategoryLabel;

  /// No description provided for @skillsHint.
  ///
  /// In en, this message translates to:
  /// **'Pick up to 12. Shown on your public profile.'**
  String get skillsHint;

  /// No description provided for @ratingCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Add a short comment (optional)'**
  String get ratingCommentHint;

  /// No description provided for @viewProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get viewProfile;

  /// No description provided for @noActiveListings.
  ///
  /// In en, this message translates to:
  /// **'No active listings'**
  String get noActiveListings;

  /// No description provided for @groupActivity.
  ///
  /// In en, this message translates to:
  /// **'Group activity'**
  String get groupActivity;

  /// No description provided for @groupActivityHint.
  ///
  /// In en, this message translates to:
  /// **'Selected participants share a group chat and complete together. Capacity is separate: many helpers can also work one-to-one.'**
  String get groupActivityHint;

  /// No description provided for @groupChat.
  ///
  /// In en, this message translates to:
  /// **'Group chat'**
  String get groupChat;

  /// No description provided for @spotsUpTo.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} people'**
  String spotsUpTo(int count);

  /// No description provided for @participantsOf.
  ///
  /// In en, this message translates to:
  /// **'{count}/{capacity} participants'**
  String participantsOf(int count, int capacity);

  /// No description provided for @groupFull.
  ///
  /// In en, this message translates to:
  /// **'Group is full'**
  String get groupFull;

  /// No description provided for @joinGroup.
  ///
  /// In en, this message translates to:
  /// **'Request to join'**
  String get joinGroup;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsPreferences;

  /// No description provided for @settingsPrivacySafety.
  ///
  /// In en, this message translates to:
  /// **'Privacy & safety'**
  String get settingsPrivacySafety;

  /// No description provided for @settingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Help & about'**
  String get settingsHelp;

  /// No description provided for @joinWaitlist.
  ///
  /// In en, this message translates to:
  /// **'Join waitlist'**
  String get joinWaitlist;

  /// No description provided for @waitlisted.
  ///
  /// In en, this message translates to:
  /// **'Waitlisted'**
  String get waitlisted;

  /// No description provided for @waitlistSnack.
  ///
  /// In en, this message translates to:
  /// **'You are on the waitlist. If a spot opens, the owner can contact you from there.'**
  String get waitlistSnack;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// No description provided for @organizer.
  ///
  /// In en, this message translates to:
  /// **'Organizer'**
  String get organizer;

  /// No description provided for @removeParticipant.
  ///
  /// In en, this message translates to:
  /// **'Remove from group'**
  String get removeParticipant;

  /// No description provided for @removeParticipantBody.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from this group? They will lose access to the group chat.'**
  String removeParticipantBody(String name);

  /// No description provided for @participantRemovedSnack.
  ///
  /// In en, this message translates to:
  /// **'Participant removed.'**
  String get participantRemovedSnack;

  /// No description provided for @cancelEvent.
  ///
  /// In en, this message translates to:
  /// **'Cancel event'**
  String get cancelEvent;

  /// No description provided for @cancelEventBody.
  ///
  /// In en, this message translates to:
  /// **'Cancel this event? All participants will be notified.'**
  String get cancelEventBody;

  /// No description provided for @eventCancelledSnack.
  ///
  /// In en, this message translates to:
  /// **'Event cancelled, participants notified.'**
  String get eventCancelledSnack;

  /// No description provided for @notifGroupMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'New group message'**
  String get notifGroupMessageTitle;

  /// No description provided for @notifGroupMessageBody.
  ///
  /// In en, this message translates to:
  /// **'{actor} wrote in {title}.'**
  String notifGroupMessageBody(String actor, String title);

  /// No description provided for @notifEventCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'Event cancelled'**
  String get notifEventCancelledTitle;

  /// No description provided for @notifEventCancelledBody.
  ///
  /// In en, this message translates to:
  /// **'{title} was cancelled by the organizer.'**
  String notifEventCancelledBody(String title);

  /// No description provided for @notifParticipantRemovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Removed from group'**
  String get notifParticipantRemovedTitle;

  /// No description provided for @notifParticipantRemovedBody.
  ///
  /// In en, this message translates to:
  /// **'You were removed from {title}.'**
  String notifParticipantRemovedBody(String title);

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removePhoto;

  /// No description provided for @photoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Photo is too large even after compression. Try another one.'**
  String get photoTooLarge;

  /// No description provided for @signInWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect.'**
  String get signInWrongCredentials;

  /// No description provided for @signInTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a few minutes and try again.'**
  String get signInTooManyAttempts;

  /// No description provided for @signInNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network error. Check your connection and try again.'**
  String get signInNetworkError;

  /// No description provided for @moderation.
  ///
  /// In en, this message translates to:
  /// **'Moderation'**
  String get moderation;

  /// No description provided for @moderationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review reports, remove listings, ban users'**
  String get moderationSubtitle;

  /// No description provided for @noReports.
  ///
  /// In en, this message translates to:
  /// **'No reports here.'**
  String get noReports;

  /// No description provided for @reportsOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get reportsOpen;

  /// No description provided for @reportsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get reportsAll;

  /// No description provided for @markReviewed.
  ///
  /// In en, this message translates to:
  /// **'Mark reviewed'**
  String get markReviewed;

  /// No description provided for @dismissReport.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismissReport;

  /// No description provided for @deleteListing.
  ///
  /// In en, this message translates to:
  /// **'Delete listing'**
  String get deleteListing;

  /// No description provided for @deleteReportedContent.
  ///
  /// In en, this message translates to:
  /// **'Delete reported content'**
  String get deleteReportedContent;

  /// No description provided for @deleteReportedContentBody.
  ///
  /// In en, this message translates to:
  /// **'The reported content will be permanently deleted.'**
  String get deleteReportedContentBody;

  /// No description provided for @reportedContentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Reported content deleted.'**
  String get reportedContentDeleted;

  /// No description provided for @deleteListingBody.
  ///
  /// In en, this message translates to:
  /// **'This listing and its photo will be permanently deleted.'**
  String get deleteListingBody;

  /// No description provided for @banUser.
  ///
  /// In en, this message translates to:
  /// **'Ban user'**
  String get banUser;

  /// No description provided for @banUserBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will no longer be able to create listings, apply or send messages.'**
  String banUserBody(String name);

  /// No description provided for @unbanUser.
  ///
  /// In en, this message translates to:
  /// **'Unban user'**
  String get unbanUser;

  /// No description provided for @userBanned.
  ///
  /// In en, this message translates to:
  /// **'User banned.'**
  String get userBanned;

  /// No description provided for @userUnbanned.
  ///
  /// In en, this message translates to:
  /// **'User unbanned.'**
  String get userUnbanned;

  /// No description provided for @listingDeleted.
  ///
  /// In en, this message translates to:
  /// **'Listing deleted.'**
  String get listingDeleted;

  /// No description provided for @reportedBy.
  ///
  /// In en, this message translates to:
  /// **'Reported by {name}'**
  String reportedBy(String name);

  /// No description provided for @reportOwner.
  ///
  /// In en, this message translates to:
  /// **'Listing owner: {name}'**
  String reportOwner(String name);

  /// No description provided for @statusReviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get statusReviewed;

  /// No description provided for @statusDismissed.
  ///
  /// In en, this message translates to:
  /// **'Dismissed'**
  String get statusDismissed;

  /// No description provided for @completeEvent.
  ///
  /// In en, this message translates to:
  /// **'Complete event'**
  String get completeEvent;

  /// No description provided for @rateParticipants.
  ///
  /// In en, this message translates to:
  /// **'Rate participants'**
  String get rateParticipants;

  /// No description provided for @rateOrganizer.
  ///
  /// In en, this message translates to:
  /// **'Rate the organizer'**
  String get rateOrganizer;

  /// No description provided for @submitRatings.
  ///
  /// In en, this message translates to:
  /// **'Submit ratings'**
  String get submitRatings;

  /// No description provided for @ratingsSent.
  ///
  /// In en, this message translates to:
  /// **'Thanks, your ratings were saved.'**
  String get ratingsSent;

  /// No description provided for @eventCompletedSnack.
  ///
  /// In en, this message translates to:
  /// **'Event completed. You can rate participants now.'**
  String get eventCompletedSnack;

  /// No description provided for @notifEventCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Event completed'**
  String get notifEventCompletedTitle;

  /// No description provided for @notifEventCompletedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" is completed. You can rate the organizer in the group chat.'**
  String notifEventCompletedBody(String title);

  /// No description provided for @tapStarsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the stars for each person, then submit.'**
  String get tapStarsHint;

  /// No description provided for @viewListing.
  ///
  /// In en, this message translates to:
  /// **'View listing'**
  String get viewListing;

  /// No description provided for @introTitle.
  ///
  /// In en, this message translates to:
  /// **'Introduce yourself'**
  String get introTitle;

  /// No description provided for @introHint.
  ///
  /// In en, this message translates to:
  /// **'Optional: when are you available, what can you bring?'**
  String get introHint;

  /// No description provided for @sendInterest.
  ///
  /// In en, this message translates to:
  /// **'Send interest'**
  String get sendInterest;

  /// No description provided for @startChat.
  ///
  /// In en, this message translates to:
  /// **'Start chat'**
  String get startChat;

  /// No description provided for @selectPerson.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectPerson;

  /// No description provided for @selectedSnack.
  ///
  /// In en, this message translates to:
  /// **'Selected. Others were moved to the waitlist.'**
  String get selectedSnack;

  /// No description provided for @statusChatting.
  ///
  /// In en, this message translates to:
  /// **'Chatting'**
  String get statusChatting;

  /// No description provided for @statusNotSelected.
  ///
  /// In en, this message translates to:
  /// **'Not selected'**
  String get statusNotSelected;

  /// No description provided for @capacityNeedLabel.
  ///
  /// In en, this message translates to:
  /// **'How many people do you need?'**
  String get capacityNeedLabel;

  /// No description provided for @capacityOfferLabel.
  ///
  /// In en, this message translates to:
  /// **'How many people can join / can you help?'**
  String get capacityOfferLabel;

  /// No description provided for @capacityHint.
  ///
  /// In en, this message translates to:
  /// **'You can chat with up to 5 interested people first, then select. The listing stays open until the spots fill; only then do others move to the waitlist.'**
  String get capacityHint;

  /// No description provided for @fullBadge.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get fullBadge;

  /// No description provided for @capacityUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get capacityUnlimited;

  /// No description provided for @unlimitedBadge.
  ///
  /// In en, this message translates to:
  /// **'∞ Unlimited'**
  String get unlimitedBadge;

  /// No description provided for @capacityUnlimitedHint.
  ///
  /// In en, this message translates to:
  /// **'Everyone interested can be selected and chat with you one-to-one, with no 5-chat limit. The listing never fills up and nobody goes to a waitlist.'**
  String get capacityUnlimitedHint;

  /// No description provided for @chatLimitReached.
  ///
  /// In en, this message translates to:
  /// **'You already have 5 open chats for this listing. Select or close one first.'**
  String get chatLimitReached;

  /// No description provided for @chatClosedNote.
  ///
  /// In en, this message translates to:
  /// **'This conversation is closed.'**
  String get chatClosedNote;

  /// No description provided for @whoCameTitle.
  ///
  /// In en, this message translates to:
  /// **'Who actually came?'**
  String get whoCameTitle;

  /// No description provided for @whoCameHint.
  ///
  /// In en, this message translates to:
  /// **'Only people who came can rate and be rated.'**
  String get whoCameHint;

  /// No description provided for @notifChatStartedTitle.
  ///
  /// In en, this message translates to:
  /// **'The owner started a chat'**
  String get notifChatStartedTitle;

  /// No description provided for @notifChatStartedBody.
  ///
  /// In en, this message translates to:
  /// **'For \"{title}\" — say hello and agree on the details.'**
  String notifChatStartedBody(String title);

  /// No description provided for @notifNotSelectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Another person was selected'**
  String get notifNotSelectedTitle;

  /// No description provided for @notifNotSelectedBody.
  ///
  /// In en, this message translates to:
  /// **'For \"{title}\" the owner agreed with someone else. You are on the waitlist; we will let you know if a spot opens. Thanks for your interest!'**
  String notifNotSelectedBody(String title);

  /// No description provided for @notifSpotOpenedTitle.
  ///
  /// In en, this message translates to:
  /// **'A spot opened up'**
  String get notifSpotOpenedTitle;

  /// No description provided for @notifSpotOpenedBody.
  ///
  /// In en, this message translates to:
  /// **'For \"{title}\" a spot opened. The owner may contact you from the waitlist.'**
  String notifSpotOpenedBody(String title);

  /// No description provided for @removeSelected.
  ///
  /// In en, this message translates to:
  /// **'Remove selection'**
  String get removeSelected;

  /// No description provided for @reportReviewedSnack.
  ///
  /// In en, this message translates to:
  /// **'Marked as reviewed. Showing all reports.'**
  String get reportReviewedSnack;

  /// No description provided for @reportDismissedSnack.
  ///
  /// In en, this message translates to:
  /// **'Report dismissed. Showing all reports.'**
  String get reportDismissedSnack;

  /// No description provided for @withdrawInterest.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdrawInterest;

  /// No description provided for @giveUpSpot.
  ///
  /// In en, this message translates to:
  /// **'Give up my spot'**
  String get giveUpSpot;

  /// No description provided for @withdrawConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdraw from this listing?'**
  String get withdrawConfirmTitle;

  /// No description provided for @withdrawConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The owner will be notified. If you had a spot, it opens for people on the waitlist.'**
  String get withdrawConfirmBody;

  /// No description provided for @statusWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get statusWithdrawn;

  /// No description provided for @withdrawnSnack.
  ///
  /// In en, this message translates to:
  /// **'You withdrew. The owner was notified.'**
  String get withdrawnSnack;

  /// No description provided for @notifApplicantWithdrawnTitle.
  ///
  /// In en, this message translates to:
  /// **'Someone withdrew'**
  String get notifApplicantWithdrawnTitle;

  /// No description provided for @notifApplicantWithdrawnBody.
  ///
  /// In en, this message translates to:
  /// **'For \"{title}\" an interested person withdrew.'**
  String notifApplicantWithdrawnBody(String title);

  /// No description provided for @notifListingClosedTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing closed'**
  String get notifListingClosedTitle;

  /// No description provided for @notifListingClosedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" was closed or expired, so your interest ended. Thanks for offering!'**
  String notifListingClosedBody(String title);

  /// No description provided for @reportReasonPhoto.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate photo'**
  String get reportReasonPhoto;

  /// No description provided for @photoReportChip.
  ///
  /// In en, this message translates to:
  /// **'Photo report'**
  String get photoReportChip;

  /// No description provided for @rateLimitReached.
  ///
  /// In en, this message translates to:
  /// **'You are doing this too often. Please wait a bit and try again.'**
  String get rateLimitReached;

  /// No description provided for @blockedChatNote.
  ///
  /// In en, this message translates to:
  /// **'You blocked this person, so this chat is closed. Unblock them in Settings to write again.'**
  String get blockedChatNote;

  /// No description provided for @appSlogan.
  ///
  /// In en, this message translates to:
  /// **'Lend a hand, nearby'**
  String get appSlogan;

  /// No description provided for @heroHeadline.
  ///
  /// In en, this message translates to:
  /// **'Lend a hand.\nHelp your neighbours.'**
  String get heroHeadline;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @favoriteAdd.
  ///
  /// In en, this message translates to:
  /// **'Save to favorites'**
  String get favoriteAdd;

  /// No description provided for @favoriteRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get favoriteRemove;

  /// No description provided for @noFavoritesYet.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get noFavoritesYet;

  /// No description provided for @noFavoritesHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on a listing to save it here.'**
  String get noFavoritesHint;

  /// No description provided for @repeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Republish automatically when it expires'**
  String get repeatWeekly;

  /// No description provided for @repeatWeeklyHint.
  ///
  /// In en, this message translates to:
  /// **'When it expires, this listing is republished automatically with the same lifetime.'**
  String get repeatWeeklyHint;

  /// No description provided for @notifListingRepublishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing republished'**
  String get notifListingRepublishedTitle;

  /// No description provided for @previewYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get previewYou;

  /// No description provided for @notifListingRepublishedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" was republished automatically because auto-republish is on.'**
  String notifListingRepublishedBody(String title);

  /// No description provided for @timeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{m}m'**
  String timeMinutesAgo(int m);

  /// No description provided for @timeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{h}h'**
  String timeHoursAgo(int h);

  /// No description provided for @timeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{d}d'**
  String timeDaysAgo(int d);

  /// No description provided for @sendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get sendMessage;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @decreaseCapacity.
  ///
  /// In en, this message translates to:
  /// **'Decrease capacity'**
  String get decreaseCapacity;

  /// No description provided for @increaseCapacity.
  ///
  /// In en, this message translates to:
  /// **'Increase capacity'**
  String get increaseCapacity;

  /// No description provided for @chatToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get chatToday;

  /// No description provided for @chatYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get chatYesterday;

  /// No description provided for @messageCopied.
  ///
  /// In en, this message translates to:
  /// **'Message copied'**
  String get messageCopied;

  /// No description provided for @copyMessage.
  ///
  /// In en, this message translates to:
  /// **'Copy message'**
  String get copyMessage;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get linkCopied;

  /// No description provided for @errorStateTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorStateTitle;

  /// No description provided for @errorStateHint.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get errorStateHint;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// No description provided for @listingDraftRestored.
  ///
  /// In en, this message translates to:
  /// **'Draft restored'**
  String get listingDraftRestored;

  /// No description provided for @discardDraft.
  ///
  /// In en, this message translates to:
  /// **'Discard draft'**
  String get discardDraft;

  /// No description provided for @titleTooShort.
  ///
  /// In en, this message translates to:
  /// **'Title needs at least {min} characters'**
  String titleTooShort(int min);

  /// No description provided for @descriptionTooShort.
  ///
  /// In en, this message translates to:
  /// **'Description needs at least {min} characters'**
  String descriptionTooShort(int min);

  /// No description provided for @onboardingExploreDemo.
  ///
  /// In en, this message translates to:
  /// **'Explore demo first'**
  String get onboardingExploreDemo;

  /// No description provided for @onboardingNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Stay in the loop'**
  String get onboardingNotifTitle;

  /// No description provided for @onboardingNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Get a gentle reminder before your listing expires — no spam, only your own activity.'**
  String get onboardingNotifBody;

  /// No description provided for @onboardingNotifEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get onboardingNotifEnable;

  /// No description provided for @onboardingNotifLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get onboardingNotifLater;

  /// No description provided for @feedShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show {count} more'**
  String feedShowMore(int count);

  /// No description provided for @sendPhoto.
  ///
  /// In en, this message translates to:
  /// **'Send photo'**
  String get sendPhoto;

  /// No description provided for @photoPreview.
  ///
  /// In en, this message translates to:
  /// **'📷 Photo'**
  String get photoPreview;

  /// No description provided for @connFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get connFilterActive;

  /// No description provided for @connFilterWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get connFilterWaiting;

  /// No description provided for @connFilterFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get connFilterFinished;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @signUpEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists. Try signing in instead.'**
  String get signUpEmailInUse;

  /// No description provided for @signUpWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'That password is too weak. Use at least 6 characters, ideally longer.'**
  String get signUpWeakPassword;

  /// No description provided for @signUpInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'That email address does not look valid.'**
  String get signUpInvalidEmail;

  /// No description provided for @signUpPrivacyPrefix.
  ///
  /// In en, this message translates to:
  /// **'By creating an account you agree to our '**
  String get signUpPrivacyPrefix;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session ended. Please sign in again.'**
  String get sessionExpired;

  /// No description provided for @radiusNeedsLocation.
  ///
  /// In en, this message translates to:
  /// **'Set your city first so distance filtering can work.'**
  String get radiusNeedsLocation;

  /// No description provided for @setMyCity.
  ///
  /// In en, this message translates to:
  /// **'Set my city'**
  String get setMyCity;

  /// No description provided for @ownStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Interest sent — waiting for the owner to reply.'**
  String get ownStatusPending;

  /// No description provided for @ownStatusChatting.
  ///
  /// In en, this message translates to:
  /// **'You are chatting with the owner about this listing.'**
  String get ownStatusChatting;

  /// No description provided for @ownStatusActive.
  ///
  /// In en, this message translates to:
  /// **'You were selected for this listing.'**
  String get ownStatusActive;

  /// No description provided for @ownStatusWaitlisted.
  ///
  /// In en, this message translates to:
  /// **'You are on the waitlist for this listing.'**
  String get ownStatusWaitlisted;

  /// No description provided for @ownStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'This connection is completed.'**
  String get ownStatusCompleted;

  /// No description provided for @ownStatusEnded.
  ///
  /// In en, this message translates to:
  /// **'Your interest in this listing has ended.'**
  String get ownStatusEnded;

  /// No description provided for @placeRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose your neighbourhood or city so neighbours know the approximate area.'**
  String get placeRequired;

  /// No description provided for @kindCapacityLocked.
  ///
  /// In en, this message translates to:
  /// **'Kind and capacity are locked while people are selected. Remove the selection first to change them.'**
  String get kindCapacityLocked;

  /// No description provided for @photoUploadFailedRetry.
  ///
  /// In en, this message translates to:
  /// **'Your listing was saved, but the photo did not upload. Tap save again to retry the photo — no duplicate will be created.'**
  String get photoUploadFailedRetry;

  /// No description provided for @actionFailedRetry.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Check your connection and try again.'**
  String get actionFailedRetry;

  /// No description provided for @listingClosedSnack.
  ///
  /// In en, this message translates to:
  /// **'Listing closed.'**
  String get listingClosedSnack;

  /// No description provided for @listingDeletedSnack.
  ///
  /// In en, this message translates to:
  /// **'Listing deleted.'**
  String get listingDeletedSnack;

  /// No description provided for @listingRepublishedSnack.
  ///
  /// In en, this message translates to:
  /// **'Listing republished.'**
  String get listingRepublishedSnack;

  /// No description provided for @chatWithPartner.
  ///
  /// In en, this message translates to:
  /// **'Chat with {name}'**
  String chatWithPartner(String name);

  /// No description provided for @partnerIntroLabel.
  ///
  /// In en, this message translates to:
  /// **'Their introduction'**
  String get partnerIntroLabel;

  /// No description provided for @skipRating.
  ///
  /// In en, this message translates to:
  /// **'Complete without rating'**
  String get skipRating;

  /// No description provided for @ratingPickStars.
  ///
  /// In en, this message translates to:
  /// **'Tap a star to rate, or complete without rating.'**
  String get ratingPickStars;

  /// No description provided for @notifHelpCompletedNoStarsBody.
  ///
  /// In en, this message translates to:
  /// **'{actor} marked “{listing}” completed.'**
  String notifHelpCompletedNoStarsBody(String actor, String listing);

  /// No description provided for @groupComposerClosed.
  ///
  /// In en, this message translates to:
  /// **'Only selected participants can write in this group chat.'**
  String get groupComposerClosed;

  /// No description provided for @notifEventNoShowTitle.
  ///
  /// In en, this message translates to:
  /// **'Marked as not attended'**
  String get notifEventNoShowTitle;

  /// No description provided for @notifEventNoShowBody.
  ///
  /// In en, this message translates to:
  /// **'The organizer marked you as not having attended “{title}”, so that spot ended. If this is a mistake, contact the organizer.'**
  String notifEventNoShowBody(String title);

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @deleteNotification.
  ///
  /// In en, this message translates to:
  /// **'Delete notification'**
  String get deleteNotification;

  /// No description provided for @clearReadNotifications.
  ///
  /// In en, this message translates to:
  /// **'Clear read'**
  String get clearReadNotifications;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @notifReminders.
  ///
  /// In en, this message translates to:
  /// **'Expiry reminders'**
  String get notifReminders;

  /// No description provided for @notifRemindersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'On-device reminders before your listing expires. In-app notifications always stay in your inbox.'**
  String get notifRemindersSubtitle;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Your password was changed.'**
  String get passwordChanged;

  /// No description provided for @passwordChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Password could not be changed. Check your current password and try again.'**
  String get passwordChangeFailed;

  /// No description provided for @passwordChangeGoogleOnly.
  ///
  /// In en, this message translates to:
  /// **'You sign in with Google, so there is no Elver password to change.'**
  String get passwordChangeGoogleOnly;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Elver v{version}'**
  String appVersion(String version);

  /// No description provided for @demoSignUpCta.
  ///
  /// In en, this message translates to:
  /// **'Create a free account'**
  String get demoSignUpCta;

  /// No description provided for @demoBannerBody.
  ///
  /// In en, this message translates to:
  /// **'You are exploring sample data. Create an account to post and connect for real.'**
  String get demoBannerBody;

  /// No description provided for @demoOwnerReplied.
  ///
  /// In en, this message translates to:
  /// **'Demo: the owner replied and started a chat with you.'**
  String get demoOwnerReplied;

  /// No description provided for @browseListings.
  ///
  /// In en, this message translates to:
  /// **'Browse listings'**
  String get browseListings;

  /// No description provided for @yourListing.
  ///
  /// In en, this message translates to:
  /// **'Your listing'**
  String get yourListing;

  /// No description provided for @mapTilesFailed.
  ///
  /// In en, this message translates to:
  /// **'Map tiles could not load. Check your connection; pins and listings still work.'**
  String get mapTilesFailed;

  /// No description provided for @listingLinkUnavailable.
  ///
  /// In en, this message translates to:
  /// **'That listing link is no longer available.'**
  String get listingLinkUnavailable;

  /// No description provided for @listingLinkBlocked.
  ///
  /// In en, this message translates to:
  /// **'That listing belongs to someone you blocked, so it stays hidden.'**
  String get listingLinkBlocked;

  /// No description provided for @sendFile.
  ///
  /// In en, this message translates to:
  /// **'Send file'**
  String get sendFile;

  /// No description provided for @filePreview.
  ///
  /// In en, this message translates to:
  /// **'📎 File'**
  String get filePreview;

  /// No description provided for @fileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'File is too large. Chat files can be at most 700 KB.'**
  String get fileTooLarge;

  /// No description provided for @fileTypeNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'That file type cannot be sent. Documents, images, audio and zip up to 700 KB are allowed.'**
  String get fileTypeNotAllowed;

  /// No description provided for @fileOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open that file.'**
  String get fileOpenFailed;

  /// No description provided for @fileDownloadHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to open or download'**
  String get fileDownloadHint;

  /// No description provided for @mapZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get mapZoomIn;

  /// No description provided for @mapResetNorth.
  ///
  /// In en, this message translates to:
  /// **'Reset north'**
  String get mapResetNorth;

  /// No description provided for @mapZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get mapZoomOut;

  /// No description provided for @mapClusterCount.
  ///
  /// In en, this message translates to:
  /// **'{count} listings here. Tap to zoom in.'**
  String mapClusterCount(int count);

  /// No description provided for @mapPinLabel.
  ///
  /// In en, this message translates to:
  /// **'{title}, {location}'**
  String mapPinLabel(String title, String location);

  /// No description provided for @chatPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Photo message. Tap to view full screen.'**
  String get chatPhotoLabel;

  /// No description provided for @messageActionsHint.
  ///
  /// In en, this message translates to:
  /// **'Long-press for message actions'**
  String get messageActionsHint;

  /// No description provided for @resultsCappedNote.
  ///
  /// In en, this message translates to:
  /// **'Showing the newest {count}. Older entries are not loaded.'**
  String resultsCappedNote(int count);

  /// No description provided for @mapListView.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get mapListView;

  /// No description provided for @photosLabel.
  ///
  /// In en, this message translates to:
  /// **'Photos (up to 4)'**
  String get photosLabel;

  /// No description provided for @photosTotalTooLarge.
  ///
  /// In en, this message translates to:
  /// **'These photos are too large together. Remove one or pick smaller ones.'**
  String get photosTotalTooLarge;

  /// No description provided for @photoGalleryLabel.
  ///
  /// In en, this message translates to:
  /// **'Listing photos'**
  String get photoGalleryLabel;

  /// No description provided for @typingIndicator.
  ///
  /// In en, this message translates to:
  /// **'{name} is typing…'**
  String typingIndicator(String name);

  /// No description provided for @typingGeneric.
  ///
  /// In en, this message translates to:
  /// **'Typing…'**
  String get typingGeneric;

  /// No description provided for @seenLabel.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get seenLabel;

  /// No description provided for @seenByCount.
  ///
  /// In en, this message translates to:
  /// **'Seen by {count}'**
  String seenByCount(int count);

  /// No description provided for @sentLabel.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sentLabel;

  /// No description provided for @settingsPresence.
  ///
  /// In en, this message translates to:
  /// **'Typing & read receipts'**
  String get settingsPresence;

  /// No description provided for @settingsPresenceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show when you are typing and when you have read messages. Turning this off hides other people\'s too.'**
  String get settingsPresenceSubtitle;

  /// No description provided for @savedSearches.
  ///
  /// In en, this message translates to:
  /// **'Saved searches'**
  String get savedSearches;

  /// No description provided for @saveSearch.
  ///
  /// In en, this message translates to:
  /// **'Save this search'**
  String get saveSearch;

  /// No description provided for @savedSearchSaved.
  ///
  /// In en, this message translates to:
  /// **'Search saved. New matches will appear in your notifications.'**
  String get savedSearchSaved;

  /// No description provided for @savedSearchDeleted.
  ///
  /// In en, this message translates to:
  /// **'Saved search deleted.'**
  String get savedSearchDeleted;

  /// No description provided for @savedSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved searches yet'**
  String get savedSearchEmpty;

  /// No description provided for @savedSearchEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Filter the feed, then tap the bookmark to get notified about new matching listings.'**
  String get savedSearchEmptyHint;

  /// No description provided for @savedSearchAlertsHint.
  ///
  /// In en, this message translates to:
  /// **'Checked when you open the app; new matches land in Notifications.'**
  String get savedSearchAlertsHint;

  /// No description provided for @notifSavedSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'New listing for your saved search'**
  String get notifSavedSearchTitle;

  /// No description provided for @notifSavedSearchBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" matches your saved search.'**
  String notifSavedSearchBody(String title);

  /// No description provided for @notifCommunityJoinRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'New join request'**
  String get notifCommunityJoinRequestTitle;

  /// No description provided for @notifCommunityJoinRequestBody.
  ///
  /// In en, this message translates to:
  /// **'{actor} wants to join \"{title}\".'**
  String notifCommunityJoinRequestBody(String actor, String title);

  /// No description provided for @notifCommunityJoinApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Join request approved'**
  String get notifCommunityJoinApprovedTitle;

  /// No description provided for @notifCommunityJoinApprovedBody.
  ///
  /// In en, this message translates to:
  /// **'You are now a member of \"{title}\".'**
  String notifCommunityJoinApprovedBody(String title);

  /// No description provided for @notifCommunityJoinRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Join request declined'**
  String get notifCommunityJoinRejectedTitle;

  /// No description provided for @notifCommunityJoinRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Your request to join \"{title}\" was declined.'**
  String notifCommunityJoinRejectedBody(String title);

  /// No description provided for @inviteFriends.
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get inviteFriends;

  /// No description provided for @inviteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Elver works best with neighbours you know'**
  String get inviteSubtitle;

  /// No description provided for @inviteMessage.
  ///
  /// In en, this message translates to:
  /// **'Join me on Elver — lend a hand, nearby. Ask for help, offer what you can, meet your neighbours.'**
  String get inviteMessage;

  /// No description provided for @inviteCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy invite link'**
  String get inviteCopyLink;

  /// No description provided for @inviteLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite link copied.'**
  String get inviteLinkCopied;

  /// No description provided for @inviteQrHint.
  ///
  /// In en, this message translates to:
  /// **'Let a neighbour scan this code to open Elver.'**
  String get inviteQrHint;

  /// No description provided for @referralQuestion.
  ///
  /// In en, this message translates to:
  /// **'How did you hear about Elver? (optional)'**
  String get referralQuestion;

  /// No description provided for @referralNone.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get referralNone;

  /// No description provided for @referralFriend.
  ///
  /// In en, this message translates to:
  /// **'A friend or neighbour'**
  String get referralFriend;

  /// No description provided for @referralQr.
  ///
  /// In en, this message translates to:
  /// **'QR code'**
  String get referralQr;

  /// No description provided for @referralPoster.
  ///
  /// In en, this message translates to:
  /// **'Poster / flyer'**
  String get referralPoster;

  /// No description provided for @referralSocial.
  ///
  /// In en, this message translates to:
  /// **'Social media'**
  String get referralSocial;

  /// No description provided for @referralInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite link'**
  String get referralInvite;

  /// No description provided for @referralOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get referralOther;

  /// No description provided for @metricsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pilot metrics'**
  String get metricsTitle;

  /// No description provided for @adminAuditTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin access log'**
  String get adminAuditTitle;

  /// No description provided for @metricsUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get metricsUsers;

  /// No description provided for @metricsListings.
  ///
  /// In en, this message translates to:
  /// **'Listings'**
  String get metricsListings;

  /// No description provided for @metricsOpenListings.
  ///
  /// In en, this message translates to:
  /// **'Open now'**
  String get metricsOpenListings;

  /// No description provided for @metricsOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get metricsOffers;

  /// No description provided for @metricsRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get metricsRequests;

  /// No description provided for @metricsApplications.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get metricsApplications;

  /// No description provided for @metricsMatches.
  ///
  /// In en, this message translates to:
  /// **'Matches'**
  String get metricsMatches;

  /// No description provided for @metricsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed helps'**
  String get metricsCompleted;

  /// No description provided for @metricsResponseRate.
  ///
  /// In en, this message translates to:
  /// **'Response rate'**
  String get metricsResponseRate;

  /// No description provided for @metricsCompletionRate.
  ///
  /// In en, this message translates to:
  /// **'Completion rate'**
  String get metricsCompletionRate;

  /// No description provided for @metricsReferrals.
  ///
  /// In en, this message translates to:
  /// **'Signup sources'**
  String get metricsReferrals;

  /// No description provided for @languageSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get languageSelectTitle;

  /// No description provided for @languageSelectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can change this anytime in Settings.'**
  String get languageSelectSubtitle;

  /// No description provided for @languageContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get languageContinue;

  /// No description provided for @installApp.
  ///
  /// In en, this message translates to:
  /// **'Install Elver'**
  String get installApp;

  /// No description provided for @installAppSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add Elver to your home screen'**
  String get installAppSubtitle;

  /// No description provided for @installIosTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Elver to your Home Screen'**
  String get installIosTitle;

  /// No description provided for @installIosSteps.
  ///
  /// In en, this message translates to:
  /// **'1. Tap the Share button in Safari (square with an arrow).\n2. Scroll down and tap \"Add to Home Screen\".\n3. Tap \"Add\" — Elver now opens like an app.'**
  String get installIosSteps;

  /// No description provided for @installManualTitle.
  ///
  /// In en, this message translates to:
  /// **'Install Elver as an app'**
  String get installManualTitle;

  /// No description provided for @installManualSteps.
  ///
  /// In en, this message translates to:
  /// **'1. Click the install icon at the right end of Chrome\'s address bar, or open the ⋮ menu (Android: same menu).\n2. Choose \"Install Elver…\" / \"Install app\" — not \"Create shortcut\".\n3. Elver opens in its own app window with its own icon. No APK or installer file is downloaded; that is the normal web-app installation.'**
  String get installManualSteps;

  /// No description provided for @installHintBody.
  ///
  /// In en, this message translates to:
  /// **'Add Elver to your home screen for quick access.'**
  String get installHintBody;

  /// No description provided for @installNow.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get installNow;

  /// No description provided for @installDismiss.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get installDismiss;

  /// No description provided for @inviteQrShare.
  ///
  /// In en, this message translates to:
  /// **'Show QR code & share'**
  String get inviteQrShare;

  /// No description provided for @platformCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share the QR code, or open Elver on Android, iPhone and the web.'**
  String get platformCardSubtitle;

  /// No description provided for @platformPlaySoon.
  ///
  /// In en, this message translates to:
  /// **'Google Play — coming soon'**
  String get platformPlaySoon;

  /// No description provided for @platformPlayGet.
  ///
  /// In en, this message translates to:
  /// **'Get it on Google Play'**
  String get platformPlayGet;

  /// No description provided for @platformIosWeb.
  ///
  /// In en, this message translates to:
  /// **'iPhone / Web — open Elver'**
  String get platformIosWeb;

  /// No description provided for @mapLockRotation.
  ///
  /// In en, this message translates to:
  /// **'Lock map rotation (north up)'**
  String get mapLockRotation;

  /// No description provided for @mapUnlockRotation.
  ///
  /// In en, this message translates to:
  /// **'Unlock map rotation'**
  String get mapUnlockRotation;

  /// No description provided for @selectAllReports.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAllReports;

  /// No description provided for @selectedReportsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedReportsCount(int count);

  /// No description provided for @bulkMarkReviewed.
  ///
  /// In en, this message translates to:
  /// **'Mark reviewed'**
  String get bulkMarkReviewed;

  /// No description provided for @bulkDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get bulkDismiss;

  /// No description provided for @bulkClearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get bulkClearSelection;

  /// No description provided for @bulkDoneSnack.
  ///
  /// In en, this message translates to:
  /// **'{count} reports updated.'**
  String bulkDoneSnack(int count);

  /// No description provided for @reportHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Report history'**
  String get reportHistoryTitle;

  /// No description provided for @historyAboutUser.
  ///
  /// In en, this message translates to:
  /// **'Reports about {name}'**
  String historyAboutUser(String name);

  /// No description provided for @historyByUser.
  ///
  /// In en, this message translates to:
  /// **'Reports filed by {name}'**
  String historyByUser(String name);

  /// No description provided for @historyForListing.
  ///
  /// In en, this message translates to:
  /// **'Reports for this listing'**
  String get historyForListing;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reports in this history.'**
  String get historyEmpty;

  /// No description provided for @warnUser.
  ///
  /// In en, this message translates to:
  /// **'Warn user'**
  String get warnUser;

  /// No description provided for @warnUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Warn {name}'**
  String warnUserTitle(String name);

  /// No description provided for @warnReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get warnReasonLabel;

  /// No description provided for @warnNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get warnNoteLabel;

  /// No description provided for @warnNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Shown to the user with the warning'**
  String get warnNoteHint;

  /// No description provided for @warnSend.
  ///
  /// In en, this message translates to:
  /// **'Send warning'**
  String get warnSend;

  /// No description provided for @warnSentSnack.
  ///
  /// In en, this message translates to:
  /// **'Warning sent.'**
  String get warnSentSnack;

  /// No description provided for @warningsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No warnings} =1{1 warning} other{{count} warnings}}'**
  String warningsCount(int count);

  /// No description provided for @warningsHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Warnings'**
  String get warningsHistoryTitle;

  /// No description provided for @warnReasonSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or repeated posting'**
  String get warnReasonSpam;

  /// No description provided for @warnReasonInappropriate.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate behaviour'**
  String get warnReasonInappropriate;

  /// No description provided for @warnReasonSafety.
  ///
  /// In en, this message translates to:
  /// **'Safety concern'**
  String get warnReasonSafety;

  /// No description provided for @warnReasonMisleading.
  ///
  /// In en, this message translates to:
  /// **'Misleading listing'**
  String get warnReasonMisleading;

  /// No description provided for @warnReasonNoShow.
  ///
  /// In en, this message translates to:
  /// **'Did not show up'**
  String get warnReasonNoShow;

  /// No description provided for @warnReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get warnReasonOther;

  /// No description provided for @notifAdminWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'A warning from the Elver team'**
  String get notifAdminWarningTitle;

  /// No description provided for @notifAdminWarningBody.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}. Please follow the community rules so everyone feels safe here.'**
  String notifAdminWarningBody(String reason);

  /// No description provided for @templatePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Start from a template'**
  String get templatePickerTitle;

  /// No description provided for @templatePickerHint.
  ///
  /// In en, this message translates to:
  /// **'Pick one and edit it before publishing — nothing is posted automatically.'**
  String get templatePickerHint;

  /// No description provided for @templateAppliedSnack.
  ///
  /// In en, this message translates to:
  /// **'Template filled in — edit it to make it yours.'**
  String get templateAppliedSnack;

  /// No description provided for @templateReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace what you wrote?'**
  String get templateReplaceTitle;

  /// No description provided for @templateReplaceBody.
  ///
  /// In en, this message translates to:
  /// **'The template will replace the current title and description.'**
  String get templateReplaceBody;

  /// No description provided for @tplGroceriesRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Help with groceries this week'**
  String get tplGroceriesRequestTitle;

  /// No description provided for @tplGroceriesRequestDesc.
  ///
  /// In en, this message translates to:
  /// **'I cannot get to the shops this week. Could someone pick up a small bag of groceries for me nearby? I will share the list and pay you back right away.'**
  String get tplGroceriesRequestDesc;

  /// No description provided for @tplLadderBorrowTitle.
  ///
  /// In en, this message translates to:
  /// **'Borrow a ladder for a day'**
  String get tplLadderBorrowTitle;

  /// No description provided for @tplLadderBorrowDesc.
  ///
  /// In en, this message translates to:
  /// **'I need a ladder for a small job at home this weekend. Could I borrow yours for a day? I will pick it up and bring it back clean.'**
  String get tplLadderBorrowDesc;

  /// No description provided for @tplMovingHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Extra hands for moving boxes'**
  String get tplMovingHelpTitle;

  /// No description provided for @tplMovingHelpDesc.
  ///
  /// In en, this message translates to:
  /// **'I am moving nearby and need help carrying boxes and a few pieces of furniture for about two hours. Drinks and snacks are on me.'**
  String get tplMovingHelpDesc;

  /// No description provided for @tplLanguagePracticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice speaking together'**
  String get tplLanguagePracticeTitle;

  /// No description provided for @tplLanguagePracticeDesc.
  ///
  /// In en, this message translates to:
  /// **'I am learning the language and would love to practice speaking over coffee once a week. Happy to help you practice my language in return.'**
  String get tplLanguagePracticeDesc;

  /// No description provided for @tplSoupSharingTitle.
  ///
  /// In en, this message translates to:
  /// **'Extra soup to share'**
  String get tplSoupSharingTitle;

  /// No description provided for @tplSoupSharingDesc.
  ///
  /// In en, this message translates to:
  /// **'I cook a big pot of soup every week and always have extra portions. Come by with a container and take some home — no need to bring anything.'**
  String get tplSoupSharingDesc;

  /// No description provided for @tplWalkingGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Sunday walking group'**
  String get tplWalkingGroupTitle;

  /// No description provided for @tplWalkingGroupDesc.
  ///
  /// In en, this message translates to:
  /// **'We walk together every Sunday morning at an easy pace, about an hour, and finish with coffee. Everyone is welcome, dogs too.'**
  String get tplWalkingGroupDesc;

  /// No description provided for @tplBikeRepairTitle.
  ///
  /// In en, this message translates to:
  /// **'I can help repair your bike'**
  String get tplBikeRepairTitle;

  /// No description provided for @tplBikeRepairDesc.
  ///
  /// In en, this message translates to:
  /// **'Flat tire, loose brakes or a squeaky chain? Bring your bike by and we will fix the basics together. I have tools; you bring any spare parts.'**
  String get tplBikeRepairDesc;

  /// No description provided for @tplToolsOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Borrow my tools'**
  String get tplToolsOfferTitle;

  /// No description provided for @tplToolsOfferDesc.
  ///
  /// In en, this message translates to:
  /// **'I have a drill, ladder and basic hand tools you can borrow for a few days. Just message me what you need and when.'**
  String get tplToolsOfferDesc;

  /// No description provided for @tplLanguageHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Language help and conversation'**
  String get tplLanguageHelpTitle;

  /// No description provided for @tplLanguageHelpDesc.
  ///
  /// In en, this message translates to:
  /// **'I am happy to help you practice speaking, read letters together or prepare for an appointment. We can meet in a café nearby.'**
  String get tplLanguageHelpDesc;

  /// No description provided for @tplChildcareSwapTitle.
  ///
  /// In en, this message translates to:
  /// **'Childcare swap with another family'**
  String get tplChildcareSwapTitle;

  /// No description provided for @tplChildcareSwapDesc.
  ///
  /// In en, this message translates to:
  /// **'We would love to swap occasional childcare with a nearby family: we watch your kids one evening, you watch ours another. Let\'s meet first and see if it fits.'**
  String get tplChildcareSwapDesc;

  /// No description provided for @communitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Communities'**
  String get communitiesTitle;

  /// No description provided for @communitiesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Neighbourhood groups near you'**
  String get communitiesSubtitle;

  /// No description provided for @myCommunities.
  ///
  /// In en, this message translates to:
  /// **'My communities'**
  String get myCommunities;

  /// No description provided for @discoverCommunities.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get discoverCommunities;

  /// No description provided for @createCommunity.
  ///
  /// In en, this message translates to:
  /// **'Create community'**
  String get createCommunity;

  /// No description provided for @editCommunity.
  ///
  /// In en, this message translates to:
  /// **'Edit community'**
  String get editCommunity;

  /// No description provided for @communityName.
  ///
  /// In en, this message translates to:
  /// **'Community name'**
  String get communityName;

  /// No description provided for @communityNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Strijp Neighbours'**
  String get communityNameHint;

  /// No description provided for @communityArea.
  ///
  /// In en, this message translates to:
  /// **'Approximate area'**
  String get communityArea;

  /// No description provided for @communityAreaHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Strijp, Eindhoven — neighbourhood only, no exact address'**
  String get communityAreaHint;

  /// No description provided for @communityDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get communityDescription;

  /// No description provided for @communityDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'What does this community help each other with?'**
  String get communityDescriptionHint;

  /// No description provided for @communityNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Give the community a name.'**
  String get communityNameRequired;

  /// No description provided for @communityAreaRequired.
  ///
  /// In en, this message translates to:
  /// **'Add an approximate area (neighbourhood or city).'**
  String get communityAreaRequired;

  /// No description provided for @communityMembersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} members'**
  String communityMembersCount(int count);

  /// No description provided for @communityJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get communityJoined;

  /// No description provided for @joinCommunity.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get joinCommunity;

  /// No description provided for @leaveCommunity.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leaveCommunity;

  /// No description provided for @communityOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get communityOwner;

  /// No description provided for @communityModerator.
  ///
  /// In en, this message translates to:
  /// **'Moderator'**
  String get communityModerator;

  /// No description provided for @makeModerator.
  ///
  /// In en, this message translates to:
  /// **'Make moderator'**
  String get makeModerator;

  /// No description provided for @removeModerator.
  ///
  /// In en, this message translates to:
  /// **'Remove moderator'**
  String get removeModerator;

  /// No description provided for @removeMember.
  ///
  /// In en, this message translates to:
  /// **'Remove member'**
  String get removeMember;

  /// No description provided for @communityMembersTitle.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get communityMembersTitle;

  /// No description provided for @communityAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get communityAnnouncements;

  /// No description provided for @postAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Post announcement'**
  String get postAnnouncement;

  /// No description provided for @announcementTitle.
  ///
  /// In en, this message translates to:
  /// **'Announcement title'**
  String get announcementTitle;

  /// No description provided for @announcementBody.
  ///
  /// In en, this message translates to:
  /// **'Announcement'**
  String get announcementBody;

  /// No description provided for @noAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'No announcements yet.'**
  String get noAnnouncements;

  /// No description provided for @announcementsMembersOnly.
  ///
  /// In en, this message translates to:
  /// **'Join this community to read its announcements.'**
  String get announcementsMembersOnly;

  /// No description provided for @communityListingsMembersOnly.
  ///
  /// In en, this message translates to:
  /// **'Join this community to see its listings.'**
  String get communityListingsMembersOnly;

  /// No description provided for @communityListings.
  ///
  /// In en, this message translates to:
  /// **'Listings in this community'**
  String get communityListings;

  /// No description provided for @noCommunityListings.
  ///
  /// In en, this message translates to:
  /// **'No listings here yet. Post the first one!'**
  String get noCommunityListings;

  /// No description provided for @communitySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search communities or areas…'**
  String get communitySearchHint;

  /// No description provided for @noCommunitiesFound.
  ///
  /// In en, this message translates to:
  /// **'No communities found'**
  String get noCommunitiesFound;

  /// No description provided for @noCommunitiesHint.
  ///
  /// In en, this message translates to:
  /// **'Try another search, or create the first community for your neighbourhood.'**
  String get noCommunitiesHint;

  /// No description provided for @deleteCommunity.
  ///
  /// In en, this message translates to:
  /// **'Delete community'**
  String get deleteCommunity;

  /// No description provided for @deleteCommunityBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes the community and its announcements for everyone. Listings stay, but lose their community tag. This cannot be undone.'**
  String get deleteCommunityBody;

  /// No description provided for @deleteCommunityFailed.
  ///
  /// In en, this message translates to:
  /// **'Community could not be deleted. Please try again.'**
  String get deleteCommunityFailed;

  /// No description provided for @communitySaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the community. Please try again.'**
  String get communitySaveFailed;

  /// No description provided for @communityJoinFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update your membership. Please try again.'**
  String get communityJoinFailed;

  /// No description provided for @listingCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community (optional)'**
  String get listingCommunity;

  /// No description provided for @listingCommunityNone.
  ///
  /// In en, this message translates to:
  /// **'No community — general feed only'**
  String get listingCommunityNone;

  /// No description provided for @listingCommunityHint.
  ///
  /// In en, this message translates to:
  /// **'Only communities you joined. Choose below who can see the listing.'**
  String get listingCommunityHint;

  /// No description provided for @myCommunitiesFilter.
  ///
  /// In en, this message translates to:
  /// **'My communities'**
  String get myCommunitiesFilter;

  /// No description provided for @translationStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Translation status'**
  String get translationStatusTitle;

  /// No description provided for @translationReady.
  ///
  /// In en, this message translates to:
  /// **'Ready — translations run on this device.'**
  String get translationReady;

  /// No description provided for @translationPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing translation…'**
  String get translationPreparing;

  /// No description provided for @translationDownloadingModel.
  ///
  /// In en, this message translates to:
  /// **'Downloading the {language} translation model…'**
  String translationDownloadingModel(String language);

  /// No description provided for @translationDownloadingProgress.
  ///
  /// In en, this message translates to:
  /// **'Downloading translation model… {percent}%'**
  String translationDownloadingProgress(int percent);

  /// No description provided for @translationModelDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get translationModelDownloaded;

  /// No description provided for @translationModelNotDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded yet'**
  String get translationModelNotDownloaded;

  /// No description provided for @translationModelDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get translationModelDownloading;

  /// No description provided for @translationModelAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available in this browser'**
  String get translationModelAvailable;

  /// No description provided for @translationModelDownloadable.
  ///
  /// In en, this message translates to:
  /// **'Will download when needed'**
  String get translationModelDownloadable;

  /// No description provided for @translationUnavailableBrowser.
  ///
  /// In en, this message translates to:
  /// **'Translation is not available in this browser. Original texts are shown.'**
  String get translationUnavailableBrowser;

  /// No description provided for @translationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Translation unavailable — showing the original.'**
  String get translationUnavailable;

  /// No description provided for @translationOffline.
  ///
  /// In en, this message translates to:
  /// **'You appear to be offline. Translation models cannot download right now; original texts are shown.'**
  String get translationOffline;

  /// No description provided for @translationFailed.
  ///
  /// In en, this message translates to:
  /// **'Translation could not be prepared. Check your connection and try again.'**
  String get translationFailed;

  /// No description provided for @translationRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry translation'**
  String get translationRetry;

  /// No description provided for @translationDownloadModel.
  ///
  /// In en, this message translates to:
  /// **'Download model'**
  String get translationDownloadModel;

  /// No description provided for @translationCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get translationCheckAgain;

  /// No description provided for @translationModelsHint.
  ///
  /// In en, this message translates to:
  /// **'Models download once per language (about 30 MB each) and then work offline. Nothing you read leaves this device.'**
  String get translationModelsHint;

  /// No description provided for @translationWebHint.
  ///
  /// In en, this message translates to:
  /// **'This browser translates on-device. Models download once per language pair, then work offline.'**
  String get translationWebHint;

  /// No description provided for @alreadyInterestedSnack.
  ///
  /// In en, this message translates to:
  /// **'Your interest is already open for this listing.'**
  String get alreadyInterestedSnack;

  /// No description provided for @selectConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Select {name}? They take one of the {capacity} spot(s) ({active} filled so far). Other interested people stay in the running while spots remain.'**
  String selectConfirmBody(String name, int capacity, int active);

  /// No description provided for @selectConfirmLastSpot.
  ///
  /// In en, this message translates to:
  /// **'Select {name}? This fills the last of the {capacity} spot(s). Everyone else who showed interest moves to the waitlist and is notified; if a spot opens again they can be picked from there.'**
  String selectConfirmLastSpot(String name, int capacity);

  /// No description provided for @selectConfirmUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Select {name}? This offer has unlimited spots, so nobody else moves to a waitlist.'**
  String selectConfirmUnlimited(String name);

  /// No description provided for @listingVisibility.
  ///
  /// In en, this message translates to:
  /// **'Who can see this listing?'**
  String get listingVisibility;

  /// No description provided for @visibilityCommunityOnly.
  ///
  /// In en, this message translates to:
  /// **'Community only'**
  String get visibilityCommunityOnly;

  /// No description provided for @visibilityPublic.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get visibilityPublic;

  /// No description provided for @visibilityCommunityHint.
  ///
  /// In en, this message translates to:
  /// **'Only members of this community can see it. It stays out of the general feed, map and search.'**
  String get visibilityCommunityHint;

  /// No description provided for @visibilityPublicHint.
  ///
  /// In en, this message translates to:
  /// **'Everyone can see it in the general feed, tagged with this community.'**
  String get visibilityPublicHint;

  /// No description provided for @communityOnlyBadge.
  ///
  /// In en, this message translates to:
  /// **'Community only'**
  String get communityOnlyBadge;

  /// No description provided for @joinModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Who can join?'**
  String get joinModeLabel;

  /// No description provided for @joinModeOpen.
  ///
  /// In en, this message translates to:
  /// **'Open — anyone can join'**
  String get joinModeOpen;

  /// No description provided for @joinModeApproval.
  ///
  /// In en, this message translates to:
  /// **'Approval — you approve requests'**
  String get joinModeApproval;

  /// No description provided for @joinModeHint.
  ///
  /// In en, this message translates to:
  /// **'With approval, neighbours request to join and you (or a moderator) approve them. An invite code or QR link still joins immediately.'**
  String get joinModeHint;

  /// No description provided for @approvalBadge.
  ///
  /// In en, this message translates to:
  /// **'Approval to join'**
  String get approvalBadge;

  /// No description provided for @requestToJoin.
  ///
  /// In en, this message translates to:
  /// **'Request to join'**
  String get requestToJoin;

  /// No description provided for @joinPending.
  ///
  /// In en, this message translates to:
  /// **'Request pending'**
  String get joinPending;

  /// No description provided for @joinPendingHint.
  ///
  /// In en, this message translates to:
  /// **'The community owner or a moderator will review your request. You will get a notification.'**
  String get joinPendingHint;

  /// No description provided for @cancelJoinRequest.
  ///
  /// In en, this message translates to:
  /// **'Withdraw request'**
  String get cancelJoinRequest;

  /// No description provided for @joinRejected.
  ///
  /// In en, this message translates to:
  /// **'Request declined'**
  String get joinRejected;

  /// No description provided for @joinRejectedHint.
  ///
  /// In en, this message translates to:
  /// **'Your request was declined. You can try again, or join with an invite code.'**
  String get joinRejectedHint;

  /// No description provided for @haveInviteCode.
  ///
  /// In en, this message translates to:
  /// **'I have an invite code'**
  String get haveInviteCode;

  /// No description provided for @inviteCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get inviteCodeLabel;

  /// No description provided for @joinWithCode.
  ///
  /// In en, this message translates to:
  /// **'Join with code'**
  String get joinWithCode;

  /// No description provided for @inviteCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'That invite code is not valid for this community.'**
  String get inviteCodeInvalid;

  /// No description provided for @joinRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent. You will be notified when it is reviewed.'**
  String get joinRequestSent;

  /// No description provided for @joinRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Join requests'**
  String get joinRequestsTitle;

  /// No description provided for @approveJoin.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approveJoin;

  /// No description provided for @noJoinRequests.
  ///
  /// In en, this message translates to:
  /// **'No pending join requests.'**
  String get noJoinRequests;

  /// No description provided for @communityInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite neighbours'**
  String get communityInviteTitle;

  /// No description provided for @communityInviteHint.
  ///
  /// In en, this message translates to:
  /// **'Anyone with this link or code joins immediately, even when approval is on. Regenerate the code to invalidate old links.'**
  String get communityInviteHint;

  /// No description provided for @regenerateCode.
  ///
  /// In en, this message translates to:
  /// **'Regenerate code'**
  String get regenerateCode;

  /// No description provided for @regenerateCodeConfirm.
  ///
  /// In en, this message translates to:
  /// **'The old code and links stop working. Continue?'**
  String get regenerateCodeConfirm;

  /// No description provided for @disableCode.
  ///
  /// In en, this message translates to:
  /// **'Disable code'**
  String get disableCode;

  /// No description provided for @codeDisabled.
  ///
  /// In en, this message translates to:
  /// **'Invite code is off. Regenerate to turn it back on.'**
  String get codeDisabled;

  /// No description provided for @copyInviteText.
  ///
  /// In en, this message translates to:
  /// **'Copy invite text'**
  String get copyInviteText;

  /// No description provided for @communityInviteMessage.
  ///
  /// In en, this message translates to:
  /// **'Join our Elver community \"{name}\" — neighbours helping neighbours nearby. {url} (invite code: {code})'**
  String communityInviteMessage(String name, String url, String code);

  /// No description provided for @communityChat.
  ///
  /// In en, this message translates to:
  /// **'Community chat'**
  String get communityChat;

  /// No description provided for @communityChatHint.
  ///
  /// In en, this message translates to:
  /// **'Members only. Exact addresses are shared here only if you choose to.'**
  String get communityChatHint;

  /// No description provided for @pinnedAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Pinned announcement'**
  String get pinnedAnnouncement;

  /// No description provided for @pinMessage.
  ///
  /// In en, this message translates to:
  /// **'Pin as announcement'**
  String get pinMessage;

  /// No description provided for @unpinMessage.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpinMessage;

  /// No description provided for @deleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete message'**
  String get deleteMessage;

  /// No description provided for @deleteMessageBody.
  ///
  /// In en, this message translates to:
  /// **'This message will be deleted for everyone in this chat.'**
  String get deleteMessageBody;

  /// No description provided for @chatMembersOnly.
  ///
  /// In en, this message translates to:
  /// **'Join this community to read and write in its chat.'**
  String get chatMembersOnly;

  /// No description provided for @unreadCount.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String unreadCount(int count);

  /// No description provided for @pilotTemplateTitle.
  ///
  /// In en, this message translates to:
  /// **'Start an Eindhoven neighbourhood pilot'**
  String get pilotTemplateTitle;

  /// No description provided for @pilotTemplateHint.
  ///
  /// In en, this message translates to:
  /// **'A ready-made approval-only community for your street or neighbourhood. Edit the name and area, then invite neighbours with the QR poster.'**
  String get pilotTemplateHint;

  /// No description provided for @pilotTemplateName.
  ///
  /// In en, this message translates to:
  /// **'Our street in Eindhoven'**
  String get pilotTemplateName;

  /// No description provided for @pilotTemplateArea.
  ///
  /// In en, this message translates to:
  /// **'Eindhoven'**
  String get pilotTemplateArea;

  /// No description provided for @pilotTemplateDescription.
  ///
  /// In en, this message translates to:
  /// **'Neighbours in our part of Eindhoven helping each other: lend tools, share skills, ask for a hand nearby. Only our approximate area is shown — exact addresses stay in chat, shared by choice.'**
  String get pilotTemplateDescription;

  /// No description provided for @posterTitle.
  ///
  /// In en, this message translates to:
  /// **'QR poster'**
  String get posterTitle;

  /// No description provided for @posterHeadline.
  ///
  /// In en, this message translates to:
  /// **'Neighbours helping neighbours'**
  String get posterHeadline;

  /// No description provided for @posterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scan to join \"{name}\" on Elver — lend a hand, nearby.'**
  String posterSubtitle(String name);

  /// No description provided for @posterScanHint.
  ///
  /// In en, this message translates to:
  /// **'Point your camera at the code. No exact address is ever shown publicly.'**
  String get posterScanHint;

  /// No description provided for @communityMetricsTitle.
  ///
  /// In en, this message translates to:
  /// **'Communities (pilot)'**
  String get communityMetricsTitle;

  /// No description provided for @metricsMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get metricsMembers;

  /// No description provided for @metricsPendingJoins.
  ///
  /// In en, this message translates to:
  /// **'Pending joins'**
  String get metricsPendingJoins;

  /// No description provided for @communityLinkUnavailable.
  ///
  /// In en, this message translates to:
  /// **'That community link is no longer available.'**
  String get communityLinkUnavailable;

  /// No description provided for @openPoster.
  ///
  /// In en, this message translates to:
  /// **'QR poster'**
  String get openPoster;

  /// No description provided for @notifCommunityListingRemovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your listings left the community'**
  String get notifCommunityListingRemovedTitle;

  /// No description provided for @notifCommunityListingRemovedBody.
  ///
  /// In en, this message translates to:
  /// **'You were removed from \"{title}\". Your public listings stay in the general feed without the community tag; community-only listings were closed. Nothing was deleted.'**
  String notifCommunityListingRemovedBody(String title);

  /// No description provided for @leaveCommunityConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave this community? Your listings here leave the community too: public ones stay in the general feed without the tag, community-only ones are closed.'**
  String get leaveCommunityConfirm;

  /// No description provided for @removeMemberConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove this member? Their listings leave the community too: public ones stay in the general feed without the tag, community-only ones are closed, and the owner is notified.'**
  String get removeMemberConfirm;

  /// No description provided for @notifCommunityOwnershipTransferredTitle.
  ///
  /// In en, this message translates to:
  /// **'You now own a community'**
  String get notifCommunityOwnershipTransferredTitle;

  /// No description provided for @notifCommunityOwnershipTransferredBody.
  ///
  /// In en, this message translates to:
  /// **'The owner of \"{title}\" deleted their account, so ownership passed to you as the longest-standing moderator or member. The community, its chat and its invite link keep working.'**
  String notifCommunityOwnershipTransferredBody(String title);

  /// No description provided for @notifCommunityOwnerChangedTitle.
  ///
  /// In en, this message translates to:
  /// **'Community owner changed'**
  String get notifCommunityOwnerChangedTitle;

  /// No description provided for @notifCommunityOwnerChangedBody.
  ///
  /// In en, this message translates to:
  /// **'The owner of \"{title}\" deleted their account. Ownership passed to the longest-standing moderator or member; the community keeps working as before.'**
  String notifCommunityOwnerChangedBody(String title);

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackTitle;

  /// No description provided for @feedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us what works, what doesn\'t, and what you\'d like to see. Every message is read.'**
  String get feedbackSubtitle;

  /// No description provided for @feedbackPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Only what you write here is sent, plus the app version, platform and language. Your account and listings are not attached.'**
  String get feedbackPrivacyNote;

  /// No description provided for @feedbackCategorySuggestion.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get feedbackCategorySuggestion;

  /// No description provided for @feedbackCategoryBug.
  ///
  /// In en, this message translates to:
  /// **'Bug'**
  String get feedbackCategoryBug;

  /// No description provided for @feedbackCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get feedbackCategoryOther;

  /// No description provided for @feedbackNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name (optional)'**
  String get feedbackNameHint;

  /// No description provided for @feedbackEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Email for a reply (optional)'**
  String get feedbackEmailHint;

  /// No description provided for @feedbackMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Your feedback'**
  String get feedbackMessageHint;

  /// No description provided for @feedbackMessageRequired.
  ///
  /// In en, this message translates to:
  /// **'Please write a few words first.'**
  String get feedbackMessageRequired;

  /// No description provided for @feedbackSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get feedbackSend;

  /// No description provided for @feedbackSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get feedbackSending;

  /// No description provided for @feedbackSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Thank you!'**
  String get feedbackSentTitle;

  /// No description provided for @feedbackSentSub.
  ///
  /// In en, this message translates to:
  /// **'Your feedback was sent. It helps make Elver better for the neighbourhood.'**
  String get feedbackSentSub;

  /// No description provided for @feedbackError.
  ///
  /// In en, this message translates to:
  /// **'It couldn\'t be sent. Check your connection and try again, or copy it for email.'**
  String get feedbackError;

  /// No description provided for @feedbackRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get feedbackRetry;

  /// No description provided for @feedbackSendViaEmail.
  ///
  /// In en, this message translates to:
  /// **'Copy for email'**
  String get feedbackSendViaEmail;

  /// No description provided for @feedbackCopied.
  ///
  /// In en, this message translates to:
  /// **'Feedback copied — paste it into your email app.'**
  String get feedbackCopied;

  /// No description provided for @feedbackSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Bug, suggestion or idea — write to us'**
  String get feedbackSettingsSubtitle;

  /// No description provided for @chatArchiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat archive'**
  String get chatArchiveTitle;

  /// No description provided for @chatArchiveNote.
  ///
  /// In en, this message translates to:
  /// **'This help is completed, so the chat is read-only. The history stays here for you.'**
  String get chatArchiveNote;

  /// No description provided for @chatArchiveOpen.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get chatArchiveOpen;

  /// No description provided for @chatMessageAgain.
  ///
  /// In en, this message translates to:
  /// **'Message again'**
  String get chatMessageAgain;

  /// No description provided for @chatReopenIncoming.
  ///
  /// In en, this message translates to:
  /// **'{name} would like to message again about this completed help.'**
  String chatReopenIncoming(String name);

  /// No description provided for @chatReopenRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent. If they accept, this chat reopens.'**
  String get chatReopenRequestSent;

  /// No description provided for @chatReopenDeclinedNote.
  ///
  /// In en, this message translates to:
  /// **'The request was declined. You can ask again after a week.'**
  String get chatReopenDeclinedNote;

  /// No description provided for @chatReopenAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get chatReopenAccept;

  /// No description provided for @chatReopenDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get chatReopenDecline;

  /// No description provided for @chatArchiveDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete archive'**
  String get chatArchiveDelete;

  /// No description provided for @chatArchiveDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this archive?'**
  String get chatArchiveDeleteTitle;

  /// No description provided for @chatArchiveDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It disappears from your view only. The other person keeps their copy.'**
  String get chatArchiveDeleteBody;

  /// No description provided for @chatArchiveDeletedSnack.
  ///
  /// In en, this message translates to:
  /// **'Archive deleted from your view.'**
  String get chatArchiveDeletedSnack;

  /// No description provided for @chatReopenSentSnack.
  ///
  /// In en, this message translates to:
  /// **'Request sent.'**
  String get chatReopenSentSnack;

  /// No description provided for @chatReopenedSnack.
  ///
  /// In en, this message translates to:
  /// **'Chat reopened. You can message again.'**
  String get chatReopenedSnack;

  /// No description provided for @chatReopenDeclinedSnack.
  ///
  /// In en, this message translates to:
  /// **'Request declined.'**
  String get chatReopenDeclinedSnack;

  /// No description provided for @groupChatArchiveNote.
  ///
  /// In en, this message translates to:
  /// **'This group activity is finished, so the group chat is read-only. To ask something, message the organizer again from the completed connection.'**
  String get groupChatArchiveNote;

  /// No description provided for @notifChatReopenRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Message again request'**
  String get notifChatReopenRequestTitle;

  /// No description provided for @notifChatReopenRequestBody.
  ///
  /// In en, this message translates to:
  /// **'{actor} would like to message again about \"{title}\".'**
  String notifChatReopenRequestBody(String actor, String title);

  /// No description provided for @notifChatReopenAcceptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat reopened'**
  String get notifChatReopenAcceptedTitle;

  /// No description provided for @notifChatReopenAcceptedBody.
  ///
  /// In en, this message translates to:
  /// **'{actor} accepted. You can message again about \"{title}\".'**
  String notifChatReopenAcceptedBody(String actor, String title);

  /// No description provided for @notifChatReopenDeclinedTitle.
  ///
  /// In en, this message translates to:
  /// **'Request declined'**
  String get notifChatReopenDeclinedTitle;

  /// No description provided for @notifChatReopenDeclinedBody.
  ///
  /// In en, this message translates to:
  /// **'{actor} declined messaging again about \"{title}\".'**
  String notifChatReopenDeclinedBody(String actor, String title);

  /// No description provided for @connHintPendingApplicant.
  ///
  /// In en, this message translates to:
  /// **'Your interest was sent. The owner has not replied yet.'**
  String get connHintPendingApplicant;

  /// No description provided for @connHintPendingOwner.
  ///
  /// In en, this message translates to:
  /// **'This person is interested. Review and start a chat or select them.'**
  String get connHintPendingOwner;

  /// No description provided for @connHintChatting.
  ///
  /// In en, this message translates to:
  /// **'You are chatting. Nobody is selected yet.'**
  String get connHintChatting;

  /// No description provided for @connHintActive.
  ///
  /// In en, this message translates to:
  /// **'Selected. The help is agreed and the chat is open.'**
  String get connHintActive;

  /// No description provided for @connHintWaitlisted.
  ///
  /// In en, this message translates to:
  /// **'All spots are full. You are on the waitlist if a spot opens.'**
  String get connHintWaitlisted;

  /// No description provided for @connHintWaitlistedOwner.
  ///
  /// In en, this message translates to:
  /// **'All spots are full. This person waits in case a spot opens.'**
  String get connHintWaitlistedOwner;

  /// No description provided for @connHintRejected.
  ///
  /// In en, this message translates to:
  /// **'The owner declined this interest.'**
  String get connHintRejected;

  /// No description provided for @connHintRejectedOwner.
  ///
  /// In en, this message translates to:
  /// **'You declined this interest.'**
  String get connHintRejectedOwner;

  /// No description provided for @connHintNotSelected.
  ///
  /// In en, this message translates to:
  /// **'Another person was selected for this listing.'**
  String get connHintNotSelected;

  /// No description provided for @connHintWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'This interest was withdrawn.'**
  String get connHintWithdrawn;

  /// No description provided for @connHintRemoved.
  ///
  /// In en, this message translates to:
  /// **'This person was removed from the selected participants.'**
  String get connHintRemoved;

  /// No description provided for @connHintCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed. The chat history is in the archive.'**
  String get connHintCompleted;

  /// No description provided for @connHintReopenRequested.
  ///
  /// In en, this message translates to:
  /// **'A request to message again is waiting for an answer.'**
  String get connHintReopenRequested;

  /// No description provided for @connHintListingExpired.
  ///
  /// In en, this message translates to:
  /// **'The listing itself has expired.'**
  String get connHintListingExpired;

  /// No description provided for @connHintListingClosed.
  ///
  /// In en, this message translates to:
  /// **'The listing itself is closed.'**
  String get connHintListingClosed;

  /// No description provided for @connStatusRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get connStatusRemoved;

  /// No description provided for @navEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get navEvents;

  /// No description provided for @eventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Neighbourhood events'**
  String get eventsTitle;

  /// No description provided for @eventsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Group activities with a date — join, meet, help together.'**
  String get eventsSubtitle;

  /// No description provided for @eventsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No upcoming events yet. Start one with a group listing and a date.'**
  String get eventsEmpty;

  /// No description provided for @addToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get addToCalendar;

  /// No description provided for @eventDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Event date & time (group activities)'**
  String get eventDateLabel;

  /// No description provided for @eventDatePick.
  ///
  /// In en, this message translates to:
  /// **'Pick date & time'**
  String get eventDatePick;

  /// No description provided for @eventDateClear.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get eventDateClear;

  /// No description provided for @placesLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} places left'**
  String placesLeft(int count);

  /// No description provided for @digestTitle.
  ///
  /// In en, this message translates to:
  /// **'Neighbourhood pulse'**
  String get digestTitle;

  /// No description provided for @digestBody.
  ///
  /// In en, this message translates to:
  /// **'{listings, plural, =1{1 open listing} other{{listings} open listings}} · {events, plural, =1{1 upcoming event} other{{events} upcoming events}} · {communities, plural, =1{1 community near you} other{{communities} communities near you}}'**
  String digestBody(int listings, int events, int communities);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'nl', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'nl':
      return AppLocalizationsNl();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
