// Regression tests for the 2026-12-31 fifth visual audit:
// pushed screens must not stretch edge-to-edge on desktop, the
// invite card must stack in the narrow desktop rail, and the
// home kind filter keeps a 48dp tap target without overflowing
// its sticky header.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mutual_aid_swap_app/core/demo/demo_store.dart';
import 'package:mutual_aid_swap_app/core/models/application_model.dart';
import 'package:mutual_aid_swap_app/core/models/request_model.dart';
import 'package:mutual_aid_swap_app/core/theme/app_theme.dart';
import 'package:mutual_aid_swap_app/l10n/app_localizations.dart';
import 'package:mutual_aid_swap_app/ui/screens/chat_screen.dart';
import 'package:mutual_aid_swap_app/ui/screens/home_screen.dart';
import 'package:mutual_aid_swap_app/ui/screens/onboarding_screen.dart';
import 'package:mutual_aid_swap_app/ui/screens/request_detail_screen.dart';
import 'package:mutual_aid_swap_app/ui/screens/settings_screen.dart';
import 'package:mutual_aid_swap_app/ui/widgets/brand_hero.dart';
import 'package:mutual_aid_swap_app/ui/widgets/centered_content.dart';
import 'package:shared_preferences/shared_preferences.dart';

RequestModel _listing() => RequestModel(
      id: 'r1',
      ownerId: 'owner1',
      ownerName: 'Elif D.',
      title: 'Bahçe hortumu ödünç verebilirim',
      description: 'Açıklama',
      offerCategory: 'home',
      kind: 'offer',
      city: 'Eindhoven',
      countryCode: 'NL',
      locationLabel: 'Grasrijk, Eindhoven',
      expiresAt: DateTime.now().add(const Duration(days: 20)),
    );

Future<void> _pump(WidgetTester tester, Widget screen,
    {double width = 1280, double height = 800}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: screen,
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(seconds: 2));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    DemoStore.instance.demoMode = true;
    DemoStore.instance.translateMessages = false;
    await DemoStore.instance.init();
    DemoStore.instance.demoMode = true;
    DemoStore.instance.translateMessages = false;
  });

  final wideScreens = <String, (Widget Function(), double)>{
    'detail': (() => RequestDetailScreen(request: _listing()), 820),
    'settings': (() => const SettingsScreen(), 760),
    'onboarding': (() => const OnboardingScreen(), 640),
    'chat': (
      () => ChatScreen(
            request: _listing(),
            application: ApplicationModel(
              id: 'a1',
              requestId: 'r1',
              ownerId: 'owner1',
              applicantId: DemoStore.demoUid,
              status: 'chatting',
            ),
          ),
      820
    ),
  };

  for (final entry in wideScreens.entries) {
    testWidgets('${entry.key} content is centred at desktop width',
        (tester) async {
      await _pump(tester, entry.value.$1());
      expect(tester.takeException(), isNull);
      final content = find.byType(CenteredContent);
      expect(content, findsOneWidget);
      final column = find.descendant(
          of: content, matching: find.byType(ConstrainedBox));
      expect(tester.getSize(column.first).width,
          lessThanOrEqualTo(entry.value.$2));
      // Centred: left edge well inside the 1280 viewport.
      expect(tester.getTopLeft(column.first).dx, greaterThan(100));
    });
  }

  testWidgets('invite card stacks in the narrow desktop rail',
      (tester) async {
    await _pump(
      tester,
      const Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: 196, child: InviteQrCard()),
        ),
      ),
      width: 390,
      height: 844,
    );
    expect(tester.takeException(), isNull);
    // Title gets the full card width (no mid-word squeeze).
    final title = find.textContaining('davet');
    expect(title, findsOneWidget);
    expect(tester.getSize(title).width, greaterThan(120));
  });

  testWidgets('home kind filter keeps 48dp target, no sticky overflow',
      (tester) async {
    await _pump(tester, const HomeScreen(), width: 390, height: 844);
    expect(tester.takeException(), isNull);
    final segment = find.ancestor(
      of: find.text('Tümü').first,
      matching: find.byType(AnimatedContainer),
    );
    expect(segment, findsWidgets);
    expect(tester.getSize(segment.first).height, greaterThanOrEqualTo(48));
  });
}
