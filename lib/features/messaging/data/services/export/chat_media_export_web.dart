import 'dart:js_interop';
import 'dart:typed_data';
import 'package:file_selector/file_selector.dart';

@JS('navigator.share')
external JSFunction? get _shareFunction;
@JS('navigator.canShare')
external JSFunction? get _canShareFunction;
@JS('navigator.share')
external JSPromise<JSAny?> _browserShare(_ShareData data);
@JS('navigator.canShare')
external bool _browserCanShare(_ShareData data);
extension type _FileOptions._(JSObject _) implements JSObject {
  external factory _FileOptions({String type});
}
@JS('File')
extension type _BrowserFile._(JSObject _) implements JSObject {
  external factory _BrowserFile(
    JSArray<JSAny> parts,
    String filename,
    _FileOptions options,
  );
}
extension type _ShareData._(JSObject _) implements JSObject {
  external factory _ShareData({JSArray<_BrowserFile> files});
}
bool get canShareChatMedia =>
    _shareFunction != null && _canShareFunction != null;
Future<bool> exportChatMedia(
  Uint8List bytes,
  String filename,
  String mime, {
  required bool share,
  required Future<void> cancellation,
}) async {
  if (share) {
    final file = _BrowserFile(
      <JSAny>[bytes.toJS].toJS,
      filename,
      _FileOptions(type: mime),
    );
    final data = _ShareData(files: [file].toJS);
    if (!canShareChatMedia || !_browserCanShare(data)) {
      throw UnsupportedError('Browser file sharing unavailable');
    }
    await _browserShare(data).toDart;
  } else {
    await XFile.fromData(
      bytes,
      mimeType: mime,
      name: filename,
    ).saveTo(filename);
  }
  return true;
}
