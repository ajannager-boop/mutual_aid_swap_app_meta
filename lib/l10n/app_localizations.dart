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
  /// **'Post what you can offer, connect around requests and start chatting right away.'**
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

  /// No description provided for @demoLoginHint.
  ///
  /// In en, this message translates to:
  /// **'Demo login: admin / admin'**
  String get demoLoginHint;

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

  /// No description provided for @categoryFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get categoryFood;

  /// No description provided for @categoryCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get categoryCleaning;

  /// No description provided for @categoryHandcraft.
  ///
  /// In en, this message translates to:
  /// **'Handcraft'**
  String get categoryHandcraft;

  /// No description provided for @categoryRepair.
  ///
  /// In en, this message translates to:
  /// **'Repair'**
  String get categoryRepair;

  /// No description provided for @categoryLessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get categoryLessons;

  /// No description provided for @categoryShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get categoryShopping;

  /// No description provided for @categoryCare.
  ///
  /// In en, this message translates to:
  /// **'Care'**
  String get categoryCare;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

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

  /// No description provided for @commonAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get commonAccept;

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

  /// No description provided for @editRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit request'**
  String get editRequestTitle;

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

  /// No description provided for @rewardNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'In return / thank-you note (optional)'**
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

  /// No description provided for @enterTitleDescription.
  ///
  /// In en, this message translates to:
  /// **'Please enter a title and description'**
  String get enterTitleDescription;

  /// No description provided for @saveError.
  ///
  /// In en, this message translates to:
  /// **'Save error: {error}'**
  String saveError(String error);

  /// No description provided for @requestPublishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Request published'**
  String get requestPublishedTitle;

  /// No description provided for @requestPublishedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" was shared.'**
  String requestPublishedBody(String title);

  /// No description provided for @requestUpdatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Request updated'**
  String get requestUpdatedTitle;

  /// No description provided for @requestUpdatedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" was updated.'**
  String requestUpdatedBody(String title);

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

  /// No description provided for @communityNetwork.
  ///
  /// In en, this message translates to:
  /// **'Mutual Aid Network'**
  String get communityNetwork;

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

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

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

  /// No description provided for @chatMessageSentBody.
  ///
  /// In en, this message translates to:
  /// **'You sent a message in the \"{title}\" chat.'**
  String chatMessageSentBody(String title);

  /// No description provided for @completedWithStarsBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" was completed and rated {stars} stars.'**
  String completedWithStarsBody(String title, int stars);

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

  /// No description provided for @requestDeletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Request deleted'**
  String get requestDeletedTitle;

  /// No description provided for @requestDeletedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" was deleted.'**
  String requestDeletedBody(String title);

  /// No description provided for @requestClosedTitle.
  ///
  /// In en, this message translates to:
  /// **'Request closed'**
  String get requestClosedTitle;

  /// No description provided for @requestClosedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" was closed.'**
  String requestClosedBody(String title);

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

  /// No description provided for @interestAcceptedBody.
  ///
  /// In en, this message translates to:
  /// **'The interest was accepted, you can start chatting.'**
  String get interestAcceptedBody;

  /// No description provided for @interestRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'The interest was rejected.'**
  String get interestRejectedBody;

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

  /// No description provided for @locationDistrict.
  ///
  /// In en, this message translates to:
  /// **'Location (neighbourhood / district)'**
  String get locationDistrict;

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

  /// No description provided for @interestSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Interest sent'**
  String get interestSentTitle;

  /// No description provided for @interestSentBody.
  ///
  /// In en, this message translates to:
  /// **'Your interest in \"{title}\" was saved. You can start chatting from the Connections tab.'**
  String interestSentBody(String title);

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
  /// **'{count} open listings'**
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
  /// **'Your account, profile, listings, applications and your sent messages will be permanently deleted. Ratings other people gave you may remain without your profile. This cannot be undone.'**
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
  /// **'In demo mode, all data is stored only on your device and never sent to a server.\n\nIn Firebase mode, data is stored in Google Firebase (Auth + Firestore). Your location is shared only at neighbourhood/district level; your exact location is never shared.'**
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
  /// **'• How do I create a request? Use the \"Add request\" button on the home screen.\n• What does \"I can help\" do? It sends a connection request; you can start chatting from the Connections tab.\n• How do I complete a help? Use the ✓ button in the chat screen to complete it and give a rating.\n• What is demo mode? A serverless mode with sample data; your data stays on your device.'**
  String get helpFaqBody;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About the app'**
  String get aboutApp;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'Elver — Lend a hand, nearby\nVersion 1.0.0\n\nA neighbourhood mutual-aid and support platform. Kindness grows when shared.'**
  String get aboutBody;

  /// No description provided for @durationDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String durationDays(int count);

  /// No description provided for @newMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get newMessageTitle;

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

  /// No description provided for @listingPublishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing published'**
  String get listingPublishedTitle;

  /// No description provided for @listingUpdatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing updated'**
  String get listingUpdatedTitle;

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
  /// **'Search your city (worldwide)'**
  String get placeSearchHint;

  /// No description provided for @placeSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No city found. Try another spelling.'**
  String get placeSearchEmpty;

  /// No description provided for @placeSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'City search unavailable. Check your connection.'**
  String get placeSearchFailed;

  /// No description provided for @locationPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Only your approximate area (city) is shown publicly. Share your exact address in chat only if you choose to.'**
  String get locationPrivacyNote;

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
  /// **'{count} listings within {km} km'**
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

  /// No description provided for @viewListingHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to view listing'**
  String get viewListingHint;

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
  /// **'Accept several people and chat together as a group.'**
  String get groupActivityHint;

  /// No description provided for @capacityLabel.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get capacityLabel;

  /// No description provided for @eventDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Event date & time'**
  String get eventDateLabel;

  /// No description provided for @pickDateTime.
  ///
  /// In en, this message translates to:
  /// **'Pick date & time'**
  String get pickDateTime;

  /// No description provided for @groupChat.
  ///
  /// In en, this message translates to:
  /// **'Group chat'**
  String get groupChat;

  /// No description provided for @spotsUpTo.
  ///
  /// In en, this message translates to:
  /// **'Group · up to {count} people'**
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
  /// **'Join group'**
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
  /// **'Group is full — you are on the waitlist. We will notify you if a spot opens.'**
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

  /// No description provided for @rsvpComing.
  ///
  /// In en, this message translates to:
  /// **'I am coming'**
  String get rsvpComing;

  /// No description provided for @rsvpNotComing.
  ///
  /// In en, this message translates to:
  /// **'Can not make it'**
  String get rsvpNotComing;

  /// No description provided for @comingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} coming'**
  String comingCount(int count);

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

  /// No description provided for @notifEventReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Event coming up'**
  String get notifEventReminderTitle;

  /// No description provided for @notifEventReminderBody.
  ///
  /// In en, this message translates to:
  /// **'{title} starts within 24 hours.'**
  String notifEventReminderBody(String title);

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

  /// No description provided for @completeEventBody.
  ///
  /// In en, this message translates to:
  /// **'Mark this event as completed? Participants can then rate each other.'**
  String get completeEventBody;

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
  /// **'When the spots fill, new interest goes to the waitlist. You can chat with several people first, then select.'**
  String get capacityHint;

  /// No description provided for @fullBadge.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get fullBadge;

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

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get clearDate;

  /// No description provided for @appSlogan.
  ///
  /// In en, this message translates to:
  /// **'Lend a hand, nearby'**
  String get appSlogan;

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
  /// **'Repeat weekly'**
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
  /// **'\"{title}\" was republished automatically because weekly repeat is on.'**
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
  /// **'Get a gentle reminder before your listing expires and before group events you joined — no spam, only your own activity.'**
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

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get exportData;

  /// No description provided for @exportDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Profile, listings, applications and favorites as JSON'**
  String get exportDataSubtitle;

  /// No description provided for @exportDataCopied.
  ///
  /// In en, this message translates to:
  /// **'Your data was copied as JSON ({size}). Paste it somewhere safe.'**
  String exportDataCopied(String size);

  /// No description provided for @exportDataDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Your data was downloaded as JSON ({size}).'**
  String exportDataDownloaded(String size);

  /// No description provided for @exportDataFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed. Please try again.'**
  String get exportDataFailed;

  /// No description provided for @feedShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show {count} more'**
  String feedShowMore(int count);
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
