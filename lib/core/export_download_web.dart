import 'dart:convert';
import 'dart:js_interop';

/// Web: triggers a browser download of [contents] as [filename]
/// via a Blob + temporary anchor. Returns false on any failure so
/// the caller can fall back to the clipboard.
bool downloadTextFile(String filename, String contents) {
  try {
    final bytes = utf8.encode(contents);
    final blob = _Blob(
      [bytes.toJS].toJS,
      _BlobOptions(type: 'application/json;charset=utf-8'),
    );
    final url = _URL.createObjectURL(blob);
    final anchor = _document.createElement('a') as _Anchor;
    anchor.href = url;
    anchor.download = filename;
    anchor.click();
    _URL.revokeObjectURL(url);
    return true;
  } catch (_) {
    return false;
  }
}

@JS('document')
external _Document get _document;

extension type _Document(JSObject _) implements JSObject {
  external JSObject createElement(String tag);
}

extension type _Anchor(JSObject _) implements JSObject {
  external set href(String value);
  external set download(String value);
  external void click();
}

@JS('Blob')
extension type _Blob._(JSObject _) implements JSObject {
  external factory _Blob(JSArray<JSUint8Array> parts, _BlobOptions options);
}

extension type _BlobOptions._(JSObject _) implements JSObject {
  external factory _BlobOptions({String type});
}

@JS('URL')
extension type _URL(JSObject _) implements JSObject {
  external static String createObjectURL(JSObject blob);
  external static void revokeObjectURL(String url);
}
