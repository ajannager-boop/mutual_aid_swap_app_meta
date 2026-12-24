import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mutual_aid_swap_app/core/demo/demo_store.dart';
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
      await Firebase.initializeApp(options: firebaseOptions)
          .timeout(const Duration(seconds: 5));
    } catch (_) {
      // Firebase başlatılamazsa uygulama demo modunda açılır.
    }
  }
  await DemoStore.instance.init();
  runApp(const ProviderScope(child: MyApp()));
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
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(themeModeProvider);
    return MaterialApp(
      title: 'Paylaş — Yardımlaşma Ağı',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: mode,
      home: const SplashScreen(),
    );
  }
}