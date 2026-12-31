import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../core/locale_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/translation_service.dart';
import '../../core/translation_status.dart';
import '../../l10n/app_localizations.dart';

/// Settings card: on-device translation state for the app language
/// — ready / downloading (with progress where the platform reports
/// it) / offline / unavailable in this browser / failed — plus the
/// per-language model list and a download/retry action.
class TranslationStatusCard extends StatefulWidget {
  const TranslationStatusCard({super.key});

  @override
  State<TranslationStatusCard> createState() => _TranslationStatusCardState();
}

class _TranslationStatusCardState extends State<TranslationStatusCard> {
  List<LanguageModelStatus> _statuses = const [];
  bool _loading = true;
  bool _busy = false;
  String? _targetCode;

  @override
  void initState() {
    super.initState();
    TranslationStatusCenter.notifier.addListener(_onStatus);
  }

  void _onStatus() {
    if (!mounted) return;
    setState(() {});
    // A finished download changes the per-language list.
    final phase = TranslationStatusCenter.current.phase;
    if (phase == TranslationPhase.ready ||
        phase == TranslationPhase.failed ||
        phase == TranslationPhase.offline) {
      _refresh();
    }
  }

  @override
  void dispose() {
    TranslationStatusCenter.notifier.removeListener(_onStatus);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final code = Localizations.localeOf(context).languageCode;
    if (code != _targetCode) {
      _targetCode = code;
      _refresh();
    }
  }

  Future<void> _refresh() async {
    final code = _targetCode;
    if (code == null) return;
    final statuses = await TranslationService.modelStatuses(code);
    if (!mounted || code != _targetCode) return;
    setState(() {
      _statuses = statuses;
      _loading = false;
    });
  }

  Future<void> _downloadOrRetry() async {
    final code = _targetCode;
    if (code == null || _busy) return;
    setState(() => _busy = true);
    try {
      await TranslationService.downloadModel(code);
      await _refresh();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _stateLabel(AppLocalizations l10n, ModelState state) {
    return switch (state) {
      ModelState.downloaded => l10n.translationModelDownloaded,
      ModelState.notDownloaded => l10n.translationModelNotDownloaded,
      ModelState.downloading => l10n.translationModelDownloading,
      ModelState.available => l10n.translationModelAvailable,
      ModelState.downloadable => l10n.translationModelDownloadable,
      ModelState.unavailable => l10n.translationUnavailable,
      ModelState.unknown => l10n.translationPreparing,
    };
  }

  IconData _stateIcon(ModelState state) {
    return switch (state) {
      ModelState.downloaded ||
      ModelState.available =>
        Icons.check_circle_rounded,
      ModelState.downloading => Icons.downloading_rounded,
      ModelState.unavailable => Icons.block_rounded,
      _ => Icons.cloud_download_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppColors.mutedOf(context);
    final status = TranslationStatusCenter.current;
    final target = _targetCode ?? 'en';
    final targetStatus = _statuses
        .where((s) => s.code == target)
        .map((s) => s.state)
        .firstOrNull;
    final targetReady = targetStatus == ModelState.downloaded ||
        targetStatus == ModelState.available;
    final browserUnavailable = kIsWeb &&
        _statuses.isNotEmpty &&
        _statuses.every((s) => s.state == ModelState.unavailable);

    final (IconData icon, String headline) = switch (status.phase) {
      TranslationPhase.downloading => (
          Icons.downloading_rounded,
          status.progress != null
              ? l10n.translationDownloadingProgress(
                  (status.progress! * 100).round())
              : l10n.translationDownloadingModel(
                  languageNativeNames[status.languageCode] ??
                      languageNativeNames[target] ??
                      target),
        ),
      TranslationPhase.offline => (
          Icons.cloud_off_outlined,
          l10n.translationOffline
        ),
      TranslationPhase.unavailable => (
          Icons.block_rounded,
          l10n.translationUnavailableBrowser
        ),
      TranslationPhase.failed => (
          Icons.error_outline_rounded,
          l10n.translationFailed
        ),
      TranslationPhase.translating ||
      TranslationPhase.ready ||
      TranslationPhase.idle =>
        targetReady || status.phase == TranslationPhase.ready
            ? (Icons.check_circle_rounded, l10n.translationReady)
            : browserUnavailable
                ? (Icons.block_rounded, l10n.translationUnavailableBrowser)
                : (Icons.translate_rounded, l10n.translationPreparing),
    };

    final showAction = !browserUnavailable &&
        status.phase != TranslationPhase.downloading &&
        (!targetReady ||
            status.phase == TranslationPhase.failed ||
            status.phase == TranslationPhase.offline);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primaryOf(context), size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.translationStatusTitle,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textOf(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(headline,
              style: TextStyle(fontSize: 12.5, height: 1.35, color: muted)),
          if (status.phase == TranslationPhase.downloading) ...[
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: status.progress,
              color: AppColors.primary,
              backgroundColor: AppColors.primary.withOpacity(0.15),
            ),
          ],
          const SizedBox(height: 10),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            for (final s in _statuses)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Icon(_stateIcon(s.state),
                        size: 16,
                        color: s.state == ModelState.downloaded ||
                                s.state == ModelState.available
                            ? AppColors.primaryOf(context)
                            : muted),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        languageNativeNames[s.code] ?? s.code,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: s.code == target
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: AppColors.textOf(context),
                        ),
                      ),
                    ),
                    Text(_stateLabel(l10n, s.state),
                        style: TextStyle(fontSize: 12, color: muted)),
                  ],
                ),
              ),
          const SizedBox(height: 8),
          Text(
            kIsWeb ? l10n.translationWebHint : l10n.translationModelsHint,
            style: TextStyle(fontSize: 11.5, height: 1.35, color: muted),
          ),
          if (showAction) ...[
            const SizedBox(height: 10),
            FilledButton.tonalIcon(
              onPressed: _busy ? null : _downloadOrRetry,
              icon: _busy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      status.phase == TranslationPhase.failed ||
                              status.phase == TranslationPhase.offline
                          ? Icons.refresh_rounded
                          : Icons.cloud_download_outlined,
                      size: 18,
                    ),
              label: Text(
                status.phase == TranslationPhase.failed ||
                        status.phase == TranslationPhase.offline
                    ? l10n.translationRetry
                    : kIsWeb
                        ? l10n.translationCheckAgain
                        : l10n.translationDownloadModel,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
