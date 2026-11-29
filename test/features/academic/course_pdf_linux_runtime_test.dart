import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/academic/presentation/widgets/course_pdf_document.dart';

const _runNative = bool.fromEnvironment('HORUS_VERIFY_LINUX_PDF');

Uint8List _fixture() {
  String page(int contents) =>
      '<</Type /Page /Parent 2 0 R /MediaBox [0 0 400 300] '
      '/Resources <</Font <</F1 7 0 R>>>> /Contents $contents 0 R>>';
  String stream(String label) {
    final text = 'BT /F1 20 Tf 50 200 Td ($label) Tj ET\n';
    return '<</Length ${text.length}>>\nstream\n${text}endstream';
  }

  final objects = [
    '<</Type /Catalog /Pages 2 0 R>>',
    '<</Type /Pages /Kids [3 0 R 4 0 R] /Count 2>>',
    page(5),
    page(6),
    stream('First isolated Linux page'),
    stream('Second isolated Linux page'),
    '<</Type /Font /Subtype /Type1 /BaseFont /Helvetica>>',
  ];
  final pdf = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[];
  for (var index = 0; index < objects.length; index++) {
    offsets.add(pdf.length);
    pdf.writeln('${index + 1} 0 obj\n${objects[index]}\nendobj');
  }
  final xref = pdf.length;
  pdf.writeln('xref\n0 ${objects.length + 1}\n0000000000 65535 f ');
  for (final offset in offsets) {
    pdf.writeln('${'$offset'.padLeft(10, '0')} 00000 n ');
  }
  pdf.writeln('trailer\n<</Size ${objects.length + 1} /Root 1 0 R>>');
  pdf.writeln('startxref\n$xref\n%%EOF');
  return Uint8List.fromList(pdf.toString().codeUnits);
}

void main() {
  test('native PDF sandbox renders, searches, supersedes and closes', () async {
    expect(canOpenCoursePdfDocument, isTrue);
    final document = await openCoursePdfDocument(_fixture());
    addTearDown(document.close);
    expect(document.pageCount, 2);
    final first = await document.render(1);
    expect(first.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
    expect(ByteData.sublistView(first).getUint32(16), 1600);
    expect(await document.find('Second isolated Linux page', 0), 2);
    expect(await document.find('First isolated Linux page', 2), 1);
    expect(await document.find('Not in this fixture', 0), 0);

    final obsolete = expectLater(document.render(1), throwsStateError);
    final latest = await document.render(2);
    await obsolete;
    expect(latest, isNot(orderedEquals(first)));

    await document.close();
    await expectLater(document.render(1), throwsStateError);
  }, skip: _runNative ? false : 'Requires the isolated Linux PDF runtime');

  test('native PDF sandbox rejects malformed and oversized data', () async {
    await expectLater(
      openCoursePdfDocument(Uint8List.fromList('%PDF-1.7\n%%EOF'.codeUnits)),
      throwsA(isA<Exception>()),
    );
    await expectLater(
      openCoursePdfDocument(Uint8List(5 * 1024 * 1024 + 1)),
      throwsFormatException,
    );
  }, skip: _runNative ? false : 'Requires the isolated Linux PDF runtime');

  test('native PDF sandbox rejects encrypted documents', () async {
    final encrypted = await File(
      'test/fixtures/academic/encrypted-preview.pdf',
    ).readAsBytes();
    await expectLater(
      openCoursePdfDocument(encrypted),
      throwsA(isA<Exception>()),
    );
  }, skip: _runNative ? false : 'Requires the isolated Linux PDF runtime');
}
