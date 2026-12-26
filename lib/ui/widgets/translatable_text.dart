import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/translation_service.dart';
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
  bool _loading = true;
  bool _showOriginal = false;
  String? _targetCode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final code = Localizations.localeOf(context).languageCode;
    if (code != _targetCode) {
      _targetCode = code;
      _load(code);
    }
  }

  Future<void> _load(String code) async {
    setState(() => _loading = true);
    var result = await TranslationService.translateTo(widget.original, code);
    // First attempt done: drop the "Translating…" line even if we
    // keep retrying below, so same-language text does not sit under
    // a loading label for the whole retry window.
    if (mounted && _targetCode == code) {
      setState(() {
        _result = result;
        _loading = false;
        if (result != null) _showOriginal = false;
      });
    }
    // A null can be transient (web model download racing other
    // language pairs failed once for nl>en, 2026-12-25). Retry a
    // couple of times before settling on the original; same-language
    // text just returns null again cheaply.
    for (final delay in const [Duration(seconds: 4), Duration(seconds: 8)]) {
      if (result != null || !mounted || _targetCode != code) break;
      await Future<void>.delayed(delay);
      if (!mounted || _targetCode != code) return;
      result = await TranslationService.translateTo(widget.original, code);
    }
    if (!mounted) return;
    setState(() {
      _result = result;
      _loading = false;
      _showOriginal = false;
    });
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
          linkColor: AppColors.primary,
          maxLines: widget.maxLines,
        ),
        if (_loading && widget.showLoading)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(l10n.translating,
                style: TextStyle(fontSize: 10.5, color: widget.mutedColor)),
          )
        else if (translated != null)
          InkWell(
            onTap: () => setState(() => _showOriginal = !_showOriginal),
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
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
