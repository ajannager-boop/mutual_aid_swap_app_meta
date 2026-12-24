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
  String get loginSubtitle => 'Sign in to discover help requests around you.';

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
  String get addRequest => 'Add request';

  @override
  String get greeting => 'Hello';

  @override
  String get greetingQuestion => 'Who are we helping today?';

  @override
  String get searchRequestsHint => 'Search requests...';

  @override
  String get categoryAll => 'All';

  @override
  String get activeRequests => 'Active requests';

  @override
  String get sortTooltip => 'Sort';

  @override
  String get demoMode => 'Demo mode';

  @override
  String nearMe(String location) {
    return 'Near me · $location';
  }

  @override
  String get noRequestsFound => 'No matching requests';

  @override
  String get noRequestsHint => 'Try another category or add a new request.';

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
}
