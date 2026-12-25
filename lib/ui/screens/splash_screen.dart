import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/demo/demo_store.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/app_logo.dart';
import '../widgets/decorative_pattern.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  NavigatorState? _navigator;
  bool _decided = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Capture the navigator while the element is active. Looking it up
    // after the delay crashed with "deactivated widget's ancestor"
    // (mounted is still true while deactivated during a tree rebuild),
    // which surfaced as a red screen on relaunch (2026-12-25).
    _navigator ??= Navigator.of(context);
    if (!_decided) {
      _decided = true;
      _decide();
    }
  }

  Future<void> _decide() async {
    await Future.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;
    final store = DemoStore.instance;
    Widget next;
    if (!store.onboardingSeen) {
      next = const OnboardingScreen();
    } else {
      var loggedIn = store.demoMode;
      if (!loggedIn) {
        try {
          loggedIn = FirebaseAuth.instance.currentUser != null;
        } catch (_) {
          loggedIn = false;
        }
      }
      next = loggedIn ? const HomeScreen() : const LoginScreen();
    }
    _navigator?.pushReplacement(
      MaterialPageRoute(builder: (_) => next),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.heroGradient),
        child: Stack(
          children: [
            const Positioned.fill(child: DecorativePattern(opacity: 0.12)),
            Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.scale(
                      scale: 0.85 + value * 0.15,
                      child: child,
                    ),
                  );
                },
                child: const AppLogo(size: 78),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 44,
              child: Center(
                child: Text(
                  AppLocalizations.of(context)!.appTagline,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 13,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}