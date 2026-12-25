import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// PWA translation via Chrome's built-in Translator + Language
/// Detector APIs (desktop Chrome/Edge). Fully on-device, no server,
/// no key. Browsers without the API (Safari, Firefox, Android Chrome
/// for now) return null and the original text is shown.
final Map<String, JSObject> _translators = {};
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

Future<(String, String)?> webTranslate(String text, String targetCode) async {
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
      final availability = _string(await _await((factory as JSObject)
          .callMethod(
              'availability'.toJS,
              _options(
                  {'sourceLanguage': source, 'targetLanguage': targetCode}))));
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
      translator = await _await((factory).callMethod(
          'create'.toJS,
          _options(
              {'sourceLanguage': source, 'targetLanguage': targetCode})))
          as JSObject?;
      if (translator == null) return null;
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
