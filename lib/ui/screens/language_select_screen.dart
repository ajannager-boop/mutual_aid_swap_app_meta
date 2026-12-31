import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_store.dart';
import '../../core/locale_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/brand_hero.dart';
import 'onboarding_screen.dart';

/// First-launch language selection: shown once, before onboarding,
/// only on a fresh install. Existing users are migrated to
/// "language chosen" and never see this (prefs_migration.dart).
/// Tapping a language applies it immediately so the screen itself
/// previews the choice; Continue proceeds to onboarding.
///
/// Direction D layout: brand hero (logo, headline with orange
/// underline, painterly illustration, invite QR card) beside a
/// white language card on wide screens; stacked on phones.
class LanguageSelectScreen extends ConsumerStatefulWidget {
  const LanguageSelectScreen({super.key});

  @override
  ConsumerState<LanguageSelectScreen> createState() =>
      _LanguageSelectScreenState();
}

// No flag emoji: they render as tofu boxes in Flutter web /
// on Windows (no colour-emoji fallback), so options carry a
// language-code badge instead.

class _LanguageSelectScreenState extends ConsumerState<LanguageSelectScreen> {
  String _selected = '';

  @override
  void initState() {
    super.initState();
    // Preselect the device language when supported, so most people
    // just tap Continue.
    final device = WidgetsBinding.instance.platformDispatcher.locale;
    _selected = supportedLanguageCodes.contains(device.languageCode)
        ? device.languageCode
        : 'en';
  }

  void _pick(String code) {
    setState(() => _selected = code);
    DemoStore.instance.setLanguageCode(code);
    ref.read(localeProvider.notifier).state = Locale(code);
  }

  void _continue() {
    DemoStore.instance.setLanguageCode(_selected);
    DemoStore.instance.setLanguageChosen();
    ref.read(localeProvider.notifier).state = Locale(_selected);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const OnboardingScreen()),
    );
  }

  Widget _brandColumn(BuildContext context, {required bool wide}) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const BrandLogoRow(size: 46),
        const SizedBox(height: 22),
        BrandHeadline(text: l10n.heroHeadline, fontSize: wide ? 42 : 34),
        const SizedBox(height: 20),
        BrandIllustration(height: wide ? 300 : 200),
        const SizedBox(height: 16),
        const InviteQrCard(),
      ],
    );
  }

  Widget _languageCard(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dark = AppColors.isDark(context);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.borderOf(context)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withOpacity(dark ? 0.35 : 0.08),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.languageSelectTitle,
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: AppColors.textOf(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.languageSelectSubtitle,
            style: TextStyle(fontSize: 13.5, color: AppColors.mutedOf(context)),
          ),
          const SizedBox(height: 18),
          for (final code in supportedLanguageCodes) ...[
            _LanguageOption(
              code: code,
              label: languageNativeNames[code] ?? code,
              selected: _selected == code,
              onTap: () => _pick(code),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 6),
          SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: _continue,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(l10n.languageContinue,
                      style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = AppColors.isDark(context);
    return Scaffold(
      backgroundColor: dark ? AppColors.darkBackground : AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;
            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                    horizontal: wide ? 48 : 22, vertical: 28),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: wide ? 1080 : 460),
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                                flex: 6,
                                child: _brandColumn(context, wide: true)),
                            const SizedBox(width: 44),
                            Expanded(flex: 5, child: _languageCard(context)),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _brandColumn(context, wide: false),
                            const SizedBox(height: 20),
                            _languageCard(context),
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String code;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.code,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppColors.isDark(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            color: selected
                ? (dark ? AppColors.darkBorder : AppColors.sage)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.borderOf(context),
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: dark ? AppColors.darkBorder : AppColors.peach,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  code.toUpperCase(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: dark ? AppColors.darkText : AppColors.accentDeep,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: AppColors.textOf(context),
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                color: selected
                    ? AppColors.primaryOf(context)
                    : AppColors.mutedOf(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
