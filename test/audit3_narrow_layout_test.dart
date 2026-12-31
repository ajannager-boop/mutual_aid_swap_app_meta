// Regression tests for the 2026-12-31 third visual audit:
// narrow screens (320dp), large text scale (1.3), long DE/NL
// labels, landscape, and dark mode must not overflow.
//
// Real Roboto is loaded from the Flutter SDK so text metrics
// match Android; without it the square Ahem test font inflates
// every label and drowns real overflows in false positives.
// If the SDK fonts are unavailable the layout tests skip.
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mutual_aid_swap_app/core/demo/demo_store.dart';
import 'package:mutual_aid_swap_app/core/models/application_model.dart';
import 'package:mutual_aid_swap_app/core/models/request_model.dart';
import 'package:mutual_aid_swap_app/core/theme/app_theme.dart';
import 'package:mutual_aid_swap_app/l10n/app_localizations.dart';
import 'package:mutual_aid_swap_app/ui/screens/chat_screen.dart';
import 'package:mutual_aid_swap_app/ui/screens/communities_screen.dart';
import 'package:mutual_aid_swap_app/ui/screens/feedback_screen.dart';
import 'package:mutual_aid_swap_app/ui/screens/group_chat_screen.dart';
import 'package:mutual_aid_swap_app/ui/screens/home_screen.dart';
import 'package:mutual_aid_swap_app/ui/screens/invite_screen.dart';
import 'package:mutual_aid_swap_app/ui/screens/language_select_screen.dart';
import 'package:mutual_aid_swap_app/ui/screens/login_screen.dart';
import 'package:mutual_aid_swap_app/ui/screens/moderation_screen.dart';
import 'package:mutual_aid_swap_app/ui/screens/my_requests_screen.dart';
import 'package:mutual_aid_swap_app/ui/screens/notifications_screen.dart';
import 'package:mutual_aid_swap_app/ui/screens/onboarding_screen.dart';
import 'package:mutual_aid_swap_app/ui/screens/profile_edit_screen.dart';
import 'package:mutual_aid_swap_app/ui/screens/public_profile_screen.dart';
import 'package:mutual_aid_swap_app/ui/screens/request_detail_screen.dart';
import 'package:mutual_aid_swap_app/ui/screens/request_form.dart';
import 'package:mutual_aid_swap_app/ui/screens/saved_searches_screen.dart';
import 'package:mutual_aid_swap_app/ui/screens/settings_screen.dart';
import 'package:mutual_aid_swap_app/ui/screens/signup_screen.dart';
import 'package:mutual_aid_swap_app/ui/widgets/empty_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

bool _fontsLoaded = false;

Future<void> _loadRoboto() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final dir = Directory(
      '$root/bin/cache/dart-sdk/bin/resources/devtools/assets/fonts/Roboto');
  if (!dir.existsSync()) return;
  final loader = FontLoader('Roboto');
  for (final name in [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
    'Roboto-Black.ttf',
  ]) {
    final file = File('${dir.path}/$name');
    if (!file.existsSync()) return;
    final bytes = file.readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
  _fontsLoaded = true;
}

/// App theme with Roboto forced into text styles: a null family
/// falls back to Ahem in tests even when Roboto is loaded.
ThemeData _robotoTheme({bool dark = false}) {
  final base = dark ? AppTheme.dark() : AppTheme.light();
  TextStyle? f(TextStyle? s) => s?.copyWith(fontFamily: 'Roboto');
  ButtonStyle btn(ButtonStyle? s) => (s ?? const ButtonStyle()).copyWith(
      textStyle: WidgetStatePropertyAll(f(s?.textStyle?.resolve({})) ??
          const TextStyle(fontFamily: 'Roboto')));
  return base.copyWith(
    textTheme: base.textTheme.apply(fontFamily: 'Roboto'),
    primaryTextTheme: base.primaryTextTheme.apply(fontFamily: 'Roboto'),
    filledButtonTheme:
        FilledButtonThemeData(style: btn(base.filledButtonTheme.style)),
    outlinedButtonTheme:
        OutlinedButtonThemeData(style: btn(base.outlinedButtonTheme.style)),
    textButtonTheme:
        TextButtonThemeData(style: btn(base.textButtonTheme.style)),
    chipTheme: base.chipTheme.copyWith(
        labelStyle: f(base.chipTheme.labelStyle),
        secondaryLabelStyle: f(base.chipTheme.secondaryLabelStyle)),
    segmentedButtonTheme:
        SegmentedButtonThemeData(style: btn(base.segmentedButtonTheme.style)),
    navigationBarTheme: base.navigationBarTheme.copyWith(
      labelTextStyle: WidgetStateProperty.resolveWith((states) =>
          f(base.navigationBarTheme.labelTextStyle!.resolve(states))),
    ),
    inputDecorationTheme: base.inputDecorationTheme.copyWith(
      labelStyle: f(base.inputDecorationTheme.labelStyle),
      hintStyle: const TextStyle(fontFamily: 'Roboto'),
      helperStyle: const TextStyle(fontFamily: 'Roboto'),
      errorStyle: const TextStyle(fontFamily: 'Roboto'),
    ),
    dialogTheme: base.dialogTheme
        .copyWith(titleTextStyle: f(base.dialogTheme.titleTextStyle)),
    snackBarTheme: base.snackBarTheme
        .copyWith(contentTextStyle: f(base.snackBarTheme.contentTextStyle)),
    appBarTheme: base.appBarTheme
        .copyWith(titleTextStyle: f(base.appBarTheme.titleTextStyle)),
    listTileTheme: base.listTileTheme.copyWith(
      titleTextStyle: const TextStyle(fontFamily: 'Roboto', fontSize: 16),
      subtitleTextStyle: const TextStyle(fontFamily: 'Roboto', fontSize: 14),
    ),
    tooltipTheme:
        base.tooltipTheme.copyWith(textStyle: f(base.tooltipTheme.textStyle)),
  );
}

RequestModel _listing({String kind = 'offer'}) => RequestModel(
      id: 'r1',
      ownerId: 'owner1',
      ownerName: 'Elif D.',
      title: 'Gartenschlauch und Verlängerungsleiter ausleihen',
      description: 'Beschreibung ' * 20,
      offerCategory: 'tools',
      kind: kind,
      city: 'Eindhoven',
      countryCode: 'NL',
      locationLabel: 'Grasrijk, Eindhoven',
      capacity: 12,
      participants: const ['owner1'],
      expiresAt: DateTime.now().add(const Duration(days: 20)),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    DemoStore.instance.demoMode = true;
    DemoStore.instance.translateMessages = false;
    await DemoStore.instance.init();
    DemoStore.instance.demoMode = true;
    DemoStore.instance.translateMessages = false;
    await _loadRoboto();
  });

  final screens = <String, Widget Function()>{
    'home': () => const HomeScreen(),
    'communities': () => const CommunitiesScreen(),
    'settings': () => const SettingsScreen(),
    'myRequests': () => const MyRequestsScreen(),
    'notifications': () => const NotificationsScreen(),
    'login': () => const LoginScreen(),
    'signup': () => const SignupScreen(),
    'language': () => const LanguageSelectScreen(),
    'onboarding': () => const OnboardingScreen(),
    'profileEdit': () => const ProfileEditScreen(),
    'feedback': () => const FeedbackScreen(),
    'invite': () => const InviteScreen(),
    'savedSearches': () => const SavedSearchesScreen(),
    'requestForm': () => const RequestFormDialog(),
    'moderation': () => const ModerationScreen(),
    'publicProfile': () =>
        const PublicProfileScreen(uid: 'seed-ayse', fallbackName: 'Ayşe K.'),
    'chat': () => ChatScreen(
          request: _listing(),
          application: ApplicationModel(
            id: 'a1',
            requestId: 'r1',
            ownerId: 'owner1',
            applicantId: DemoStore.demoUid,
            status: 'chatting',
          ),
        ),
    'groupChat': () => GroupChatScreen(request: _listing(kind: 'event')),
    'detail': () => RequestDetailScreen(request: _listing(kind: 'event')),
  };

  // (width, height, textScale, locale, dark)
  const configs = [
    (320.0, 640.0, 1.3, 'de', false),
    (320.0, 640.0, 1.0, 'de', false),
    (360.0, 640.0, 1.3, 'nl', false),
    (640.0, 360.0, 1.0, 'de', false), // landscape
    (360.0, 640.0, 1.3, 'de', true), // dark
    (412.0, 915.0, 1.3, 'tr', false),
    (412.0, 915.0, 1.0, 'de', false),
  ];

  for (final entry in screens.entries) {
    for (final config in configs) {
      testWidgets(
          '${entry.key} ${config.$1}x${config.$2} ts${config.$3} '
          '${config.$4}${config.$5 ? ' dark' : ''} no overflow',
          (tester) async {
        if (!_fontsLoaded) {
          markTestSkipped('Roboto not found in Flutter SDK');
          return;
        }
        tester.view.physicalSize = Size(config.$1, config.$2);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(ProviderScope(
          child: MaterialApp(
            theme: _robotoTheme(dark: config.$5),
            locale: Locale(config.$4),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(config.$3)),
              child: DefaultTextStyle.merge(
                style: const TextStyle(fontFamily: 'Roboto'),
                child: child!,
              ),
            ),
            home: entry.value(),
          ),
        ));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull,
            reason: '${entry.key} overflowed at $config');
      });
    }
  }

  testWidgets('EmptyState fits a short bounded height', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            height: 220,
            child: EmptyState(
              icon: Icons.inbox_outlined,
              title: 'Noch keine Anzeigen',
              hint: 'Erstelle deine erste Anzeige und finde Hilfe '
                  'in deiner Nachbarschaft.',
              actionLabel: 'Anzeige erstellen',
              actionIcon: Icons.add_rounded,
              onAction: _noop,
            ),
          ),
        ),
      ),
    ));
    expect(tester.takeException(), isNull);
  });

  test('theme: dialog insets, snackbar action, tooltip, badge', () {
    final theme = AppTheme.light();
    expect(theme.dialogTheme.insetPadding,
        const EdgeInsets.symmetric(horizontal: 20, vertical: 24));
    // Action text must be readable on the primaryDark bar.
    expect(theme.snackBarTheme.actionTextColor, const Color(0xFFFFB74D));
    expect(theme.badgeTheme.backgroundColor, AppColors.badgeRed);
    expect(theme.progressIndicatorTheme.color, AppColors.primary);
    expect(
        AppTheme.dark().progressIndicatorTheme.color, AppColors.primaryLight);
  });

  test('accentDeep on peach keeps AA contrast', () {
    double lum(Color c) {
      double f(double v) => v <= 0.03928
          ? v / 12.92
          : math.pow((v + 0.055) / 1.055, 2.4) as double;
      return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
    }

    final a = lum(AppColors.accentDeep);
    final b = lum(AppColors.peach);
    final ratio = (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
    expect(ratio, greaterThanOrEqualTo(4.5));
  });
}

void _noop() {}
