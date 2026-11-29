import 'dart:typed_data';

import 'course_pdf_document.dart';

const canOpenCoursePdfDocument = false;

Future<CoursePdfDocument> openCoursePdfDocument(Uint8List data) async {
  throw UnsupportedError('Internal PDF rendering is unavailable here.');
}
