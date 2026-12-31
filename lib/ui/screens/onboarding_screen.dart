import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/demo/demo_store.dart';
import '../../core/local_notifications.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/brand_hero.dart';
import '../widgets/centered_content.dart';
import '../widgets/decorative_pattern.dart';
import '../widgets/language_picker.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class _OnboardingItem {
  final IconData icon;
  final String title;
  final String description;
  final List<Color> gradient;

  /// The notification-permission priming page: explains the value
  /// first, and the system prompt only appears if the user taps
  /// "Enable notifications" there.
  final bool isNotificationPriming;

  const _OnboardingItem(this.icon, this.title, this.description, this.gradient,
      {this.isNotificationPriming = false});
}

List<_OnboardingItem> _items(AppLocalizations l10n) => [
      _OnboardingItem(
        Icons.emoji_people_rounded,
        l10n.onboarding1Title,
        l10n.onboarding1Body,
        const [Color(0xFF0E6B57), Color(0xFF0B4F3A)],
      ),
      _OnboardingItem(
        Icons.handshake_rounded,
        l10n.onboarding2Title,
        l10n.onboarding2Body,
        const [Color(0xFFF97316), Color(0xFFC2410C)],
      ),
      _OnboardingItem(
        Icons.favorite_rounded,
        l10n.onboarding3Title,
        l10n.onboarding3Body,
        const [Color(0xFF0E6B57), Color(0xFF07382A)],
      ),
      // Only where on-device reminders exist (Android); the web
      // build has no local notifications to prime for.
      if (LocalNotifications.supported)
        _OnboardingItem(
          Icons.notifications_active_rounded,
          l10n.onboardingNotifTitle,
          l10n.onboardingNotifBody,
          const [Color(0xFF0B4F3A), Color(0xFF07382A)],
          isNotificationPriming: true,
        ),
    ];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    DemoStore.instance.setOnboardingSeen();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _exploreDemo() {
    DemoStore.instance.setOnboardingSeen();
    DemoStore.instance.setDemoMode(true);
    ref.read(demoModeProvider.notifier).state = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  Future<void> _finishWithNotifications(bool enabled) async {
    await LocalNotifications.markPrimingDecided(enabled: enabled);
    if (mounted) _finish();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = _items(l10n);
    final isLast = _page == items.length - 1;
    final isPriming = items[_page].isNotificationPriming;
    return Scaffold(
      backgroundColor: AppColors.isDark(context)
          ? AppColors.darkBackground
          : AppColors.background,
      body: SafeArea(
        child: CenteredContent(maxWidth: 640, child: Column(
          children: [
            Row(
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 16),
                  child: LanguagePickerButton(),
                ),
                const Spacer(),
                // Narrow screen / large text: "Systemsprache" pill
                // + "Überspringen" overflowed 320dp, so Skip
                // collapses to an icon button with a tooltip.
                if (MediaQuery.sizeOf(context).width < 380 ||
                    MediaQuery.textScalerOf(context).scale(1) > 1.15)
                  IconButton(
                    tooltip: l10n.commonSkip,
                    onPressed: _finish,
                    icon: Icon(Icons.skip_next_rounded,
                        color: AppColors.mutedOf(context)),
                  )
                else
                  TextButton.icon(
                    onPressed: _finish,
                    icon: const Icon(Icons.skip_next_rounded, size: 18),
                    label: Text(l10n.commonSkip),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.mutedOf(context),
                      textStyle: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final item = items[i];
                  // Scrollable page: illustration + text overflowed
                  // short screens / landscape / 1.3 text scale.
                  return LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints:
                            BoxConstraints(minHeight: constraints.maxHeight),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (i == 0)
                                const BrandIllustration(height: 230)
                              else
                                Container(
                                  width: 210,
                                  height: 210,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: item.gradient,
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: item.gradient.last
                                            .withOpacity(0.35),
                                        blurRadius: 40,
                                        offset: const Offset(0, 18),
                                      ),
                                    ],
                                  ),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      const Positioned.fill(
                                        child: ClipOval(
                                          child:
                                              DecorativePattern(opacity: 0.16),
                                        ),
                                      ),
                                      Icon(item.icon,
                                          size: 92, color: Colors.white),
                                    ],
                                  ),
                                ),
                              const SizedBox(height: 40),
                              Text(
                                item.title,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 27,
                                  height: 1.15,
                                  letterSpacing: -0.4,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textOf(context),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                item.description,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 15,
                                  height: 1.5,
                                  color: AppColors.mutedOf(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(items.length, (i) {
                final active = i == _page;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: active ? 26 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color:
                        active ? AppColors.accent : AppColors.borderOf(context),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 0, 28, 16),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton(
                      onPressed: () {
                        if (isPriming) {
                          _finishWithNotifications(true);
                        } else if (isLast) {
                          _finish();
                        } else {
                          _controller.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutCubic,
                          );
                        }
                      },
                      child: Text(isPriming
                          ? l10n.onboardingNotifEnable
                          : isLast
                              ? l10n.commonGetStarted
                              : l10n.commonNext),
                    ),
                  ),
                  if (isPriming)
                    TextButton(
                      onPressed: () => _finishWithNotifications(false),
                      child: Text(l10n.onboardingNotifLater),
                    )
                  else
                    TextButton.icon(
                      onPressed: _exploreDemo,
                      icon: const Icon(Icons.explore_rounded, size: 18),
                      label: Text(l10n.onboardingExploreDemo),
                    ),
                ],
              ),
            ),
          ],
        )),
      ),
    );
  }
}
