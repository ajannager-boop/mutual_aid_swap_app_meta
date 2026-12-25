import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// PWA translation via Chrome's built-in Translator + Language
/// Detector APIs (desktop Chrome/Edge). Fully on-device, no server,
/// no key. Browsers without the API (Safari, Firefox, Android Chrome
/// for now) return null and the original text is shown.
final Map<String, JSObject> _translators = {};
final Map<String, Future<JSObject?>> _translatorCreations = {};
JSObject? _detector;

JSObject _options(Map<String, String> values) {
  final obj = JSObject();
  values.forEach((k, v) => obj.setProperty(k.toJS, v.toJS));
  return obj;
}

Future<JSAny?> _await(JSAny? value) async =>
    value is JSPromise ? await value.toDart : value;

String? _string(JSAny? value) => value is JSString ? value.toDart : null;

/// Chrome requires transient user activation to download a
/// translation/language model. Listings render on page load, before
/// any gesture, so create() silently failed and originals stayed
/// (reported 2026-12-25: Turkish UI, English listing untranslated).
/// Wait for the first pointer/key interaction, then proceed; the
/// pending translations resolve right after the user's first tap.
Future<void> _waitForActivation() async {
  try {
    final nav = globalContext.getProperty('navigator'.toJS);
    if (nav is JSObject) {
      final ua = nav.getProperty('userActivation'.toJS);
      if (ua is JSObject) {
        final active = ua.getProperty('hasBeenActive'.toJS);
        if (active is JSBoolean && active.toDart) return;
      }
    }
    final doc = globalContext.getProperty('document'.toJS);
    if (doc is! JSObject) return;
    final completer = Completer<void>();
    void done(JSAny? _) {
      if (!completer.isCompleted) completer.complete();
    }

    final cb = done.toJS;
    final once = JSObject()..setProperty('once'.toJS, true.toJS);
    doc.callMethod('addEventListener'.toJS, 'pointerdown'.toJS, cb, once);
    doc.callMethod('addEventListener'.toJS, 'keydown'.toJS, cb, once);
    await completer.future;
  } catch (_) {
    // If activation plumbing fails, fall through and try create().
  }
}

Future<String?> _detectLanguage(String text) async {
  final factory = globalContext.getProperty('LanguageDetector'.toJS);
  if (factory == null || factory.isUndefinedOrNull) return null;
  if (_detector == null) {
    await _waitForActivation();
    _detector = await _await(
        (factory as JSObject).callMethod('create'.toJS)) as JSObject?;
  }
  if (_detector == null) return null;
  final results =
      await _await(_detector!.callMethod('detect'.toJS, text.toJS));
  if (results is! JSArray || results.length == 0) return null;
  final first = results[0];
  if (first is! JSObject) return null;
  final confidence = first.getProperty('confidence'.toJS);
  if (confidence is JSNumber && confidence.toDartDouble < 0.5) return null;
  return _string(first.getProperty('detectedLanguage'.toJS));
}

Future<JSObject?> _createTranslator(
    JSObject factory, String source, String targetCode) async {
  final options =
      _options({'sourceLanguage': source, 'targetLanguage': targetCode});
  final availability =
      _string(await _await(factory.callMethod('availability'.toJS, options)));
  if (availability == null ||
      availability == 'unavailable' ||
      availability == 'no') {
    return null;
  }
  if (availability != 'available' && availability != 'readily') {
    // downloadable / downloading / after-download: model fetch
    // needs a user gesture first.
    await _waitForActivation();
  }
  for (var attempt = 0; attempt < 3; attempt++) {
    try {
      final created =
          await _await(factory.callMethod('create'.toJS, options))
              as JSObject?;
      if (created != null) return created;
    } catch (_) {
      // Model download can fail transiently while other pairs fetch.
    }
    await Future<void>.delayed(const Duration(seconds: 3));
  }
  return null;
}


bool _diagDone = false;

/// Hidden support diagnostic: open the PWA with ?tdiag=1 to see which
/// Chrome Translator language pairs this browser actually supports
/// (nl/de cards stayed untranslated while tr worked, 2026-12-25,
/// and DevTools was unreachable in the automated session).
Future<void> _maybeRunDiag() async {
  if (_diagDone) return;
  _diagDone = true;
  try {
    // Uri.base follows the <base href="/"> tag and drops the query;
    // read window.location.search directly.
    final flag = globalContext.getProperty('__tdiag'.toJS);
    if (flag is! JSBoolean || !flag.toDart) return;
    final lines = <String>['Translator diag'];
    final factory = globalContext.getProperty('Translator'.toJS);
    lines.add('Translator: ${factory == null || factory.isUndefinedOrNull ? 'missing' : 'present'}');
    if (factory is JSObject) {
      for (final pair in [
        ('nl', 'en'), ('de', 'en'), ('tr', 'en'),
        ('en', 'tr'), ('en', 'nl'), ('en', 'de'),
      ]) {
        try {
          final a = _string(await _await(factory.callMethod(
              'availability'.toJS,
              _options({
                'sourceLanguage': pair.$1,
                'targetLanguage': pair.$2
              }))));
          lines.add('${pair.$1}>${pair.$2}: $a');
        } catch (e) {
          lines.add('${pair.$1}>${pair.$2}: ERROR $e');
        }
      }
    }
    final doc = globalContext.getProperty('document'.toJS) as JSObject;
    final div = doc.callMethod('createElement'.toJS, 'pre'.toJS) as JSObject;
    div.setProperty('textContent'.toJS, lines.join('\n').toJS);
    div.setProperty(
        'style'.toJS,
        ('position:fixed;inset:auto 8px 8px 8px;z-index:99999;'
                'background:#111;color:#0f0;padding:12px;'
                'font:13px monospace;white-space:pre-wrap;'
                'border-radius:8px;max-height:60vh;overflow:auto')
            .toJS);
    (doc.getProperty('body'.toJS) as JSObject)
        .callMethod('appendChild'.toJS, div);
    for (final sample in [
      'Boodschappen voor mijn moeder',
      'Hilfe beim Streichen angeboten',
      'Ev yemekleri paylaşıyorum',
    ]) {
      try {
        lines.add('detect "$sample" -> ${await _detectLanguage(sample)}');
      } catch (e) {
        lines.add('detect "$sample" -> ERROR $e');
      }
      div.setProperty('textContent'.toJS, lines.join('\n').toJS);
    }
  } catch (_) {}
}

Future<(String, String)?> webTranslate(String text, String targetCode) async {
  unawaited(_maybeRunDiag());
  try {
    final factory = globalContext.getProperty('Translator'.toJS);
    if (factory == null || factory.isUndefinedOrNull) return null;
    final source = await _detectLanguage(text);
    if (source == null || source == 'und' || source == targetCode) {
      return null;
    }
    final key = '$source>$targetCode';
    var translator = _translators[key];
    if (translator == null) {
      // Many cards translate at once; share one creation per pair so
      // concurrent model downloads don't race each other.
      translator = await (_translatorCreations[key] ??=
          _createTranslator(factory as JSObject, source, targetCode));
      if (translator == null) {
        _translatorCreations.remove(key);
        return null;
      }
      _translators[key] = translator;
    }
    final translated =
        _string(await _await(translator.callMethod('translate'.toJS, text.toJS)));
    if (translated == null ||
        translated.trim().isEmpty ||
        translated.trim() == text.trim()) {
      return null;
    }
    return (translated, source);
  } catch (_) {
    return null;
  }
}
