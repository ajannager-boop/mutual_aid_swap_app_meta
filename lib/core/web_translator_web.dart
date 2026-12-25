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
bool _hasBeenActive() {
  try {
    final nav = globalContext.getProperty('navigator'.toJS);
    if (nav is JSObject) {
      final ua = nav.getProperty('userActivation'.toJS);
      if (ua is JSObject) {
        final active = ua.getProperty('hasBeenActive'.toJS);
        if (active is JSBoolean && active.toDart) return true;
      }
    }
  } catch (_) {}
  return false;
}

Future<void> _waitForActivation() async {
  // Poll hasBeenActive instead of listening for pointerdown on
  // document: the listener version never fired through Flutter's
  // glass pane, so first-load translations stayed pending until a
  // language change rebuilt the widgets after the user had already
  // clicked through Profile (reported 2026-12-25). Polling sees the
  // first tap anywhere and releases every pending translation.
  // Cap the wait so a never-touched page does not hold futures
  // forever; widget retries re-enter and wait again.
  for (var i = 0; i < 750; i++) {
    if (_hasBeenActive()) return;
    await Future<void>.delayed(const Duration(milliseconds: 400));
  }
}

Future<String?> _detectLanguage(String text) async {
  final factory = globalContext.getProperty('LanguageDetector'.toJS);
  if (factory == null || factory.isUndefinedOrNull) return null;
  if (_detector == null) {
    // Only a model download needs a user gesture. When the detector
    // model is already on the device, create immediately so the
    // first page load translates without waiting for a tap.
    String? availability;
    try {
      availability = _string(
          await _await((factory as JSObject).callMethod('availability'.toJS)));
    } catch (_) {}
    if (availability != 'available' && availability != 'readily') {
      await _waitForActivation();
    }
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
        ('tr', 'nl'), ('tr', 'de'), ('nl', 'tr'), ('de', 'tr'),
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

Future<String?> _translatePair(
    JSObject factory, String text, String source, String target) async {
  final key = '$source>$target';
  var translator = _translators[key];
  if (translator == null) {
    // Many cards translate at once; share one creation per pair so
    // concurrent model downloads don't race each other.
    translator = await (_translatorCreations[key] ??=
        _createTranslator(factory, source, target));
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
  return translated;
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
    final direct =
        await _translatePair(factory as JSObject, text, source, targetCode);
    if (direct != null) return (direct, source);
    // Chrome's pair coverage is English-centric: tr>en and en>nl/de
    // work, but tr>nl and tr>de do not (reported 2026-12-25: Dutch/
    // German UI left Turkish listings untranslated while other
    // languages translated). Pivot through English, like ML Kit
    // does on Android.
    if (source != 'en' && targetCode != 'en') {
      final viaEnglish =
          await _translatePair(factory, text, source, 'en');
      if (viaEnglish != null) {
        final pivoted =
            await _translatePair(factory, viaEnglish, 'en', targetCode);
        if (pivoted != null) return (pivoted, source);
      }
    }
    return null;
  } catch (_) {
    return null;
  }
}
