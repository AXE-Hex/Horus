import 'dart:typed_data';

export 'course_pdf_document_stub.dart'
    if (dart.library.js_interop) 'course_pdf_document_web.dart'
    if (dart.library.io) 'course_pdf_document_linux.dart'
    show canOpenCoursePdfDocument, openCoursePdfDocument;

abstract interface class CoursePdfDocument {
  int get pageCount;

  Future<Uint8List> render(int page);

  Future<int> find(String query, int startAfter);

  Future<void> close();
}
