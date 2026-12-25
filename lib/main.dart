import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mutual_aid_swap_app/core/demo/demo_store.dart';
import 'package:mutual_aid_swap_app/core/locale_provider.dart';
import 'package:mutual_aid_swap_app/l10n/app_localizations.dart';
import 'package:mutual_aid_swap_app/core/app_check_config.dart';
import 'package:mutual_aid_swap_app/core/firebase_options.dart';
import 'package:mutual_aid_swap_app/core/providers.dart';
import 'package:mutual_aid_swap_app/core/theme/app_theme.dart';
import 'package:mutual_aid_swap_app/core/theme/theme_provider.dart';
import 'package:mutual_aid_swap_app/ui/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Placeholder config ile Firebase başlatmak Android'de açılışı kilitliyor;
  // gerçek config girilene kadar demo modunda açılır. Gerçek config'te bile
  // başlatma takılırsa uygulama yine açılsın diye zaman aşımı var.
  final firebaseOptions = DefaultFirebaseOptions.currentPlatform;
  if (!firebaseOptions.apiKey.contains('PLACEHOLDER')) {
    try {
      // Android reads its config from google-services.json; passing
      // explicit options there can stall startup, so only web (and
      // other platforms) pass options explicitly.
      await (kIsWeb
              ? Firebase.initializeApp(options: firebaseOptions)
              : Firebase.initializeApp())
          .timeout(const Duration(seconds: 8));
      debugPrint('Firebase initialized for ${firebaseOptions.projectId}');
      await _activateAppCheck();
    } catch (e) {
      debugPrint('Firebase init failed, demo fallback: $e');
    }
  }
  await DemoStore.instance.init();
  runApp(const ProviderScope(child: MyApp()));
}

/// App Check attests that requests come from our real app builds.
/// Activation failures must never block startup (demo/offline use),
/// and enforcement stays off in the console until token metrics are
/// verified for Android (Play Integrity + debug allowlist) and web
/// (reCAPTCHA Enterprise site key in [AppCheckConfig]).
Future<void> _activateAppCheck() async {
  try {
    await FirebaseAppCheck.instance
        .activate(
          androidProvider:
              kDebugMode ? AndroidProvider.debug : AndroidProvider.playIntegrity,
          appleProvider:
              kDebugMode ? AppleProvider.debug : AppleProvider.appAttest,
          webProvider: AppCheckConfig.recaptchaEnterpriseSiteKey.isEmpty
              ? null
              : ReCaptchaEnterpriseProvider(AppCheckConfig.recaptchaEnterpriseSiteKey),
        )
        .timeout(const Duration(seconds: 8));
    final token = await FirebaseAppCheck.instance
        .getToken()
        .timeout(const Duration(seconds: 8));
    debugPrint(
        'App Check active, token ${token == null ? 'missing' : 'received'}');
  } catch (e) {
    debugPrint('App Check activation failed (continuing): $e');
  }
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  void initState() {
    super.initState();
    final store = DemoStore.instance;
    ref.read(themeModeProvider.notifier).state =
        store.themeMode == 'dark' ? ThemeMode.dark : ThemeMode.light;
    ref.read(demoModeProvider.notifier).state = store.demoMode;
    if (store.languageCode.isNotEmpty) {
      ref.read(localeProvider.notifier).state = Locale(store.languageCode);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    return MaterialApp(
      title: 'Paylaş — Yardımlaşma Ağı',
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: mode,
      home: const SplashScreen(),
    );
  }
}