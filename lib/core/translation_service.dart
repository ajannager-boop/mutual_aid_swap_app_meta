import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_mlkit_language_id/google_mlkit_language_id.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'web_translator.dart';

class TranslationResult {
  final String text;
  final String sourceLanguage;
  const TranslationResult(this.text, this.sourceLanguage);
}

/// On-device chat translation via ML Kit.
///
/// Messages never leave the phone: language identification and
/// translation run locally, language models (~30 MB each) download
/// once per language. On the PWA, Chrome's built-in Translator API
/// does the same on-device where available; other browsers show the
/// original text. Results are cached per session so
/// scrolling a thread does not re-translate.
abstract final class TranslationService {
  static final Map<String, TranslationResult?> _cache = {};
  static final Map<String, Future<TranslationResult?>> _inFlight = {};

  static Future<TranslationResult?> translateTo(
      String text, String targetCode) {
    final trimmed = text.trim();
    if (trimmed.length < 2 || !trimmed.contains(RegExp(r'[A-Za-zÀ-ÿ]'))) {
      return Future.value(null);
    }
    final key = '$targetCode\n$trimmed';
    if (_cache.containsKey(key)) return Future.value(_cache[key]);
    return _inFlight.putIfAbsent(key, () async {
      try {
        final result = kIsWeb
            ? await webTranslate(trimmed, targetCode)
                .timeout(const Duration(seconds: 90))
                .then((r) =>
                    r == null ? null : TranslationResult(r.$1, r.$2))
            : await _translate(trimmed, targetCode)
                .timeout(const Duration(seconds: 90));
        // Never cache failures: a transient model-download error
        // (web) would otherwise pin the original text for the whole
        // session and defeat widget retries (2026-12-25, German
        // listing stuck untranslated in English UI).
        if (result != null) _cache[key] = result;
        return result;
      } catch (_) {
        return null;
      } finally {
        _inFlight.remove(key);
      }
    });
  }

  static TranslateLanguage? _language(String code) {
    for (final lang in TranslateLanguage.values) {
      if (lang.bcpCode == code) return lang;
    }
    return null;
  }

  static Future<TranslationResult?> _translate(
      String text, String targetCode) async {
    final target = _language(targetCode);
    if (target == null) return null;

    final identifier = LanguageIdentifier(confidenceThreshold: 0.5);
    String sourceCode;
    try {
      sourceCode = await identifier.identifyLanguage(text);
    } finally {
      await identifier.close();
    }
    if (sourceCode == 'und' || sourceCode == targetCode) return null;
    final source = _language(sourceCode);
    if (source == null) return null;

    final manager = OnDeviceTranslatorModelManager();
    for (final lang in [source, target]) {
      if (!await manager.isModelDownloaded(lang.bcpCode)) {
        final ok = await manager.downloadModel(lang.bcpCode,
            isWifiRequired: false);
        if (!ok) return null;
      }
    }

    final translator =
        OnDeviceTranslator(sourceLanguage: source, targetLanguage: target);
    try {
      final translated = await translator.translateText(text);
      if (translated.trim().isEmpty || translated.trim() == text) {
        return null;
      }
      return TranslationResult(translated, sourceCode);
    } finally {
      await translator.close();
    }
  }
}
