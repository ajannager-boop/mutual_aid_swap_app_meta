import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../core/install_prompt.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';

/// PWA install flow: Android Chrome gets the native
/// beforeinstallprompt replay; iOS Safari (which has no install
/// prompt API) gets the Add-to-Home-Screen instruction sheet.
Future<void> showInstallSheet(BuildContext context) async {
  if (!kIsWeb) return;
  if (canPromptInstall && await promptInstall()) return;
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context)!;
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.install_mobile_rounded,
                      color: AppColors.primaryOf(context)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isIosSafari
                        ? l10n.installIosTitle
                        : l10n.installManualTitle,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              isIosSafari ? l10n.installIosSteps : l10n.installManualSteps,
              style: TextStyle(
                  fontSize: 14, height: 1.55, color: AppColors.textOf(ctx)),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(l10n.commonClose),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
