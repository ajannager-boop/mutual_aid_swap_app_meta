import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_store.dart';
import '../../core/locale_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';

/// Language picker usable before login (onboarding, login, sign-up)
/// and in Settings. Shows native language names so it is findable
/// even when the current UI language is not understood. [onDark]
/// renders it for the hero-gradient surfaces.
class LanguagePickerButton extends ConsumerWidget {
  final bool onDark;
  const LanguagePickerButton({super.key, this.onDark = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final current = ref.watch(localeProvider)?.languageCode ?? '';
    final label = languageNativeNames[current] ?? l10n.languageSystem;
    final fg = onDark ? Colors.white : AppColors.primaryOf(context);
    return PopupMenuButton<String>(
      tooltip: l10n.selectLanguage,
      initialValue: current,
      onSelected: (code) {
        DemoStore.instance.setLanguageCode(code);
        DemoStore.instance.setLanguageChosen();
        ref.read(localeProvider.notifier).state =
            code.isEmpty ? null : Locale(code);
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: '',
          child: Row(children: [
            Icon(
                current.isEmpty ? Icons.check_rounded : Icons.language_rounded),
            const SizedBox(width: 10),
            Text(l10n.languageSystem),
          ]),
        ),
        for (final code in supportedLanguageCodes)
          PopupMenuItem(
            value: code,
            child: Row(children: [
              Icon(current == code
                  ? Icons.check_rounded
                  : Icons.language_rounded),
              const SizedBox(width: 10),
              Text(languageNativeNames[code]!),
            ]),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: onDark
              ? Colors.white.withOpacity(0.16)
              : AppColors.softOf(context),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
              color: onDark
                  ? Colors.white.withOpacity(0.35)
                  : AppColors.borderOf(context)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.language_rounded, size: 17, color: fg),
          const SizedBox(width: 6),
          // "Systemsprache" + Skip overflowed 320dp onboarding;
          // cap the pill label and ellipsize instead.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 132),
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700, color: fg)),
          ),
          Icon(Icons.arrow_drop_down_rounded, size: 18, color: fg),
        ]),
      ),
    );
  }
}
