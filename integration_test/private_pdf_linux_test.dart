import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:horus/core/app/horus_app.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/app_router.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_folder_repository.dart';
import 'package:horus/features/academic/presentation/widgets/course_pdf_document.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';
import 'package:uuid/uuid.dart';

import 'support/horus_harness.dart';

Future<void> _wait(WidgetTester tester, Finder matcher) async {
  final deadline = DateTime.now().add(const Duration(seconds: 30));
  while (matcher.evaluate().isEmpty && DateTime.now().isBefore(deadline)) {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(matcher, findsOneWidget);
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  testWidgets('Linux opens and searches a private PDF through actual HORUS', (
    tester,
  ) async {
    expect(canOpenCoursePdfDocument, isTrue);
    final fixture =
        jsonDecode(
              await File(
                const String.fromEnvironment('HORUS_PDF_FIXTURE_FILE'),
              ).readAsString(),
            )
            as Map<String, dynamic>;
    expect(fixture['url'], 'http://127.0.0.1:59436');
    final client = localSupabaseTestClient(
      url: fixture['url'] as String,
      publishableKey: fixture['key'] as String,
    );
    final harness = HorusIntegrationHarness(tester);
    final canvas = GlobalKey();
    await binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => binding.setSurfaceSize(null));
    LocaleSettings.setLocaleSync(AppLocale.en);
    await harness.boot(client: client, snapshotKey: canvas);
    try {
      await harness.signIn(
        fixture['email'] as String,
        fixture['password'] as String,
      );
      expect(
        client.auth.currentUser?.id,
        'd0000000-0000-4000-8000-000000000005',
      );
      expect(harness.hasPermission(RolePermission.uploadMaterials), isTrue);
      const course = 'c1000000-0000-4000-8000-000000000001';
      final folderName = 'Native PDF ${const Uuid().v4().substring(0, 8)}';
      final folder = await client.rpc<String>(
        'create_academic_draft_folder',
        params: {
          'p_course_id': course,
          'p_parent_id': null,
          'p_name': folderName,
        },
      );
      final id = const Uuid().v4();
      const title = 'Private synthetic Linux PDF';
      final content = await File(fixture['pdf'] as String).readAsBytes();
      final upload = await client.functions.invoke(
        'academic-draft-upload',
        body: content,
        headers: {
          'Content-Type': 'application/pdf',
          'X-Horus-Upload': Uri.encodeComponent(
            jsonEncode({
              'courseId': course,
              'folderId': folder,
              'fileId': id,
              'title': title,
            }),
          ),
        },
      );
      expect(upload.status, 200);
      final app = ProviderScope.containerOf(
        tester.element(find.byType(HorusApp)),
        listen: false,
      );
      app.read(routerProvider).go('/courses/$course/materials');
      final folders = find.text(t.course_workspace.draft_folders);
      await _wait(tester, folders);
      await tester.tap(folders);
      final folderSearch = find.byTooltip(
        t.course_workspace.draft_search_folders,
      );
      await _wait(tester, folderSearch);
      await tester.tap(folderSearch);
      final folderInput = find.byType(TextField);
      await _wait(tester, folderInput);
      await tester.enterText(folderInput, folderName);
      final ownFolder = find.widgetWithText(ListTile, folderName);
      await _wait(tester, ownFolder);
      await tester.tap(ownFolder);
      final files = find.text(t.course_workspace.draft_files);
      await _wait(tester, files);
      await tester.tap(files);
      final pdf = find.text(title);
      await _wait(tester, pdf);
      await tester.tap(pdf);
      Finder count(int number) => find.text(
        t.course_workspace.pdf_page_count(
          current: number.toString(),
          total: '2',
        ),
      );
      final rendered = find.byType(InteractiveViewer);
      await _wait(tester, rendered);
      expect(count(1), findsOneWidget);
      await tester.tap(find.byTooltip(t.extracted.next));
      await tester.pump();
      await _wait(tester, rendered);
      expect(count(2), findsOneWidget);
      await tester.tap(find.byTooltip(t.course_workspace.pdf_zoom_in));
      await tester.tap(find.byTooltip(t.course_workspace.pdf_fit_width));
      await tester.pump();
      final search = find.byTooltip(t.course_workspace.pdf_search);
      await tester.tap(search);
      Finder pdfField(String label) => find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.decoration?.labelText == label,
      );
      final input = pdfField(t.course_workspace.pdf_search);
      await _wait(tester, input);
      await tester.enterText(input, 'HORUS sample page one');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await _wait(tester, count(1));
      await _wait(tester, rendered);
      expect(
        find.byTooltip(t.course_workspace.download_material),
        findsOneWidget,
      );
      final signed = await app
          .read(academicDraftFolderRepositoryProvider)
          .downloadPdfUrl(id);
      expect(signed.queryParameters['download'], '$id.pdf');
      final original = await http.get(signed);
      expect(original.statusCode, 200);
      expect(original.bodyBytes, orderedEquals(content));
      await tester.tap(count(1));
      final pageInput = pdfField(t.course_workspace.pdf_go_to_page);
      await _wait(tester, pageInput);
      await tester.enterText(pageInput, '2');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await _wait(tester, count(2));
      await _wait(tester, rendered);
      final boundary =
          canvas.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1);
      try {
        final png = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        await File(
          fixture['screenshot'] as String,
        ).writeAsBytes(png.buffer.asUint8List());
      } finally {
        image.dispose();
      }
      await harness.logout();
      await tester.pump();
      expect(find.text(title), findsNothing);
      expect(rendered, findsNothing);
      expect(tester.takeException(), isNull);
    } finally {
      await harness.dispose();
      await client.dispose();
    }
  });
}
