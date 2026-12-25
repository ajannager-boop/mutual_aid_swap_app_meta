import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/translation_service.dart';
import '../../l10n/app_localizations.dart';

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

  const TranslatableText({
    super.key,
    required this.original,
    required this.style,
    required this.mutedColor,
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
    final result =
        await TranslationService.translateTo(widget.original, code);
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
        Text(
          showingTranslated ? translated : widget.original,
          style: widget.style,
        ),
        if (_loading)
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
