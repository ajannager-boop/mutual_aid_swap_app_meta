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

Future<String?> _detectLanguage(String text) async {
  final factory = globalContext.getProperty('LanguageDetector'.toJS);
  if (factory == null || factory.isUndefinedOrNull) return null;
  _detector ??= await _await(
      (factory as JSObject).callMethod('create'.toJS)) as JSObject?;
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
      if (availability == null || availability == 'unavailable') return null;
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
