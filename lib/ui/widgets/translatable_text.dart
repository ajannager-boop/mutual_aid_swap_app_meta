import 'package:flutter/material.dart';

import '../../core/locale_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/translation_service.dart';
import '../../core/translation_status.dart';
import '../../l10n/app_localizations.dart';
import 'chat_bits.dart';

/// Other people's text (chat messages, listing title/description),
/// translated on-device into the app language by default
/// (Ercan, 2026-12-25), with a one-tap toggle back to the original
/// wording. While translating — or when translation is unavailable
/// (web, unknown language, model download failed) — the original
/// text is shown, so content is never hidden.
class TranslatableText extends StatefulWidget {
  final String original;
  final TextStyle style;
  final Color mutedColor;
  final int? maxLines;

  /// Cards hide the "Translating…" line to avoid layout jitter;
  /// the original text simply swaps when the translation lands.
  final bool showLoading;

  const TranslatableText({
    super.key,
    required this.original,
    required this.style,
    required this.mutedColor,
    this.maxLines,
    this.showLoading = true,
  });

  @override
  State<TranslatableText> createState() => _TranslatableTextState();
}

class _TranslatableTextState extends State<TranslatableText> {
  TranslationResult? _result;
  TranslationOutcome? _outcome;
  bool _loading = true;
  bool _showOriginal = false;
  String? _targetCode;
  // Generation guard: a slow translation for stale text/locale
  // must never overwrite the current one.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    TranslationStatusCenter.notifier.addListener(_onStatus);
  }

  void _onStatus() {
    if (mounted && _loading) setState(() {});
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
      _load(code);
    }
  }

  @override
  void didUpdateWidget(TranslatableText oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Recycled list item with new text: retranslate instead of
    // showing the previous item's translation.
    if (oldWidget.original != widget.original && _targetCode != null) {
      _result = null;
      _outcome = null;
      _showOriginal = false;
      _load(_targetCode!);
    }
  }

  Future<void> _load(String code) async {
    final generation = ++_generation;
    final original = widget.original;
    bool stale() =>
        !mounted || generation != _generation || _targetCode != code;
    setState(() => _loading = true);
    var attempt = await TranslationService.translateDetailed(original, code);
    var result = attempt.result;
    // First attempt done: drop the "Translating…" line even if we
    // keep retrying below, so same-language text does not sit under
    // a loading label for the whole retry window.
    if (!stale()) {
      setState(() {
        _result = result;
        _outcome = attempt.outcome;
        _loading = false;
        if (result != null) _showOriginal = false;
      });
    }
    // A failure can be transient (web model download racing other
    // language pairs failed once for nl>en, 2026-12-25). Retry a
    // couple of times before settling on the original; same-language
    // or undetected text is final and never retried or flagged.
    for (final delay in const [Duration(seconds: 4), Duration(seconds: 8)]) {
      if (result != null || stale()) break;
      if (attempt.outcome == TranslationOutcome.sameLanguage ||
          attempt.outcome == TranslationOutcome.undetected ||
          attempt.outcome == TranslationOutcome.skipped) {
        break;
      }
      await Future<void>.delayed(delay);
      if (stale()) return;
      attempt = await TranslationService.translateDetailed(original, code);
      result = attempt.result;
    }
    if (stale()) return;
    setState(() {
      _result = result;
      _outcome = attempt.outcome;
      _loading = false;
      _showOriginal = false;
    });
  }

  bool get _downloading =>
      TranslationStatusCenter.current.phase == TranslationPhase.downloading;

  double? get _downloadProgress =>
      _downloading ? TranslationStatusCenter.current.progress : null;

  /// Offline/failed hints show everywhere (with retry); the
  /// unavailable note only on detail surfaces, so a browser without
  /// translation does not stamp every card in the feed.
  bool get _showOutcomeHint =>
      _outcome == TranslationOutcome.offline ||
      _outcome == TranslationOutcome.failed ||
      (_outcome == TranslationOutcome.unavailable && widget.showLoading);

  String _loadingLabel(AppLocalizations l10n) {
    final status = TranslationStatusCenter.current;
    if (status.phase == TranslationPhase.downloading) {
      final progress = status.progress;
      if (progress != null) {
        return l10n.translationDownloadingProgress((progress * 100).round());
      }
      final name = languageNativeNames[status.languageCode];
      if (name != null) return l10n.translationDownloadingModel(name);
      return l10n.translationPreparing;
    }
    return l10n.translating;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final translated = _result?.text;
    final showingTranslated = translated != null && !_showOriginal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Linkified so URLs stay tappable (tap copies; no
        // url_launcher dependency) in both the translated and
        // the original wording; the toggle below is unchanged.
        LinkifiedText(
          text: showingTranslated ? translated : widget.original,
          style: widget.style,
          linkColor: AppColors.primaryOf(context),
          maxLines: widget.maxLines,
        ),
        if (_loading && (widget.showLoading || _downloading))
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 11,
                  height: 11,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.6,
                    value: _downloadProgress,
                    color: widget.mutedColor,
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(_loadingLabel(l10n),
                      style:
                          TextStyle(fontSize: 10.5, color: widget.mutedColor)),
                ),
              ],
            ),
          )
        else if (translated == null && _showOutcomeHint)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _outcome == TranslationOutcome.offline
                      ? Icons.cloud_off_outlined
                      : Icons.translate_rounded,
                  size: 12,
                  color: widget.mutedColor,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    _outcome == TranslationOutcome.offline
                        ? l10n.translationOffline
                        : _outcome == TranslationOutcome.failed
                            ? l10n.translationFailed
                            : l10n.translationUnavailable,
                    style: TextStyle(fontSize: 10.5, color: widget.mutedColor),
                  ),
                ),
                if (_outcome == TranslationOutcome.offline ||
                    _outcome == TranslationOutcome.failed) ...[
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: () {
                      final code = _targetCode;
                      if (code != null) _load(code);
                    },
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 3),
                        child: Text(
                          l10n.translationRetry,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryOf(context),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          )
        else if (translated != null)
          Semantics(
            button: true,
            label: showingTranslated ? l10n.showOriginal : l10n.showTranslation,
            child: InkWell(
              onTap: () => setState(() => _showOriginal = !_showOriginal),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.translate_rounded,
                          size: 12, color: widget.mutedColor),
                      const SizedBox(width: 4),
                      Text(
                        showingTranslated
                            ? l10n.showOriginal
                            : l10n.showTranslation,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryOf(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
