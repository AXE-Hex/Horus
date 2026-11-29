import 'dart:js_interop';
import 'dart:typed_data';

import 'course_pdf_document.dart';

@JS('horusDraftPdf.open')
external JSPromise<_WebPdf> _open(JSUint8Array bytes);

extension type _WebPdf(JSObject _) implements JSObject {
  external JSNumber get pageCount;
  external JSPromise<JSUint8Array> render(JSNumber page);
  external JSPromise<JSNumber> find(JSString query, JSNumber startAfter);
  external JSPromise<JSAny?> close();
}

const canOpenCoursePdfDocument = true;

Future<CoursePdfDocument> openCoursePdfDocument(Uint8List data) async =>
    _BrowserCoursePdfDocument(await _open(data.toJS).toDart);

class _BrowserCoursePdfDocument implements CoursePdfDocument {
  _BrowserCoursePdfDocument(this._pdf);

  final _WebPdf _pdf;

  @override
  int get pageCount => _pdf.pageCount.toDartInt;

  @override
  Future<Uint8List> render(int page) async =>
      (await _pdf.render(page.toJS).toDart).toDart;

  @override
  Future<int> find(String query, int startAfter) async =>
      (await _pdf.find(query.toJS, startAfter.toJS).toDart).toDartInt;

  @override
  Future<void> close() async {
    await _pdf.close().toDart;
  }
}
