import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import 'empty_state.dart';

/// Stream-failure placeholder with a retry action, shown where
/// a blank screen or an endless spinner used to appear when a
/// Firestore stream errored (offline, permission, …). Callers
/// resubscribe in [onRetry]; already-loaded content should keep
/// showing instead of swapping to this.
class ErrorState extends StatelessWidget {
  final VoidCallback onRetry;
  const ErrorState({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          EmptyState(
            icon: Icons.cloud_off_rounded,
            title: l10n.errorStateTitle,
            hint: l10n.errorStateHint,
          ),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(l10n.commonRetry),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
