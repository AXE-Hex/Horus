import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_folder_repository.dart';
import 'package:horus/features/academic/presentation/widgets/course_draft_files_dialog.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthClientOptions, SupabaseClient, User;

import 'course_file_repository_test.dart' show response;

const _folder = (id: 'test-folder', name: 'Test materials');
const _title = 'Lecture handout';
const _fixture = '%PDF-1.7\nSynthetic bytes checked by separate Edge tests\n';

class _PdfActor extends AuthController {
  @override
  AuthState build() => _stateFor('first-user');

  void changeAccount() => state = _stateFor('second-user');

  AuthState _stateFor(String id) => AuthState(
    user: User(
      id: id,
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-01-01T00:00:00Z',
    ),
    profile: ProfileModel(
      id: id,
      email: 'academic-test@example.invalid',
      fullName: 'Test user',
      roles: const [UserRole.professor],
      collegeId: 'test-college',
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: {RolePermission.uploadMaterials.code},
  );
}

Future<_PdfActor> _openFolder(
  WidgetTester tester,
  Future<http.Response> Function(http.Request) handler,
) async {
  final client = (await tester.runAsync(
    () async => SupabaseClient(
      'http://localhost:54321',
      'test-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient(handler),
    ),
  ))!;
  addTearDown(() => tester.runAsync(client.dispose));
  final actor = _PdfActor();
  await tester.pumpWidget(
    TranslationProvider(
      child: ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(() => actor),
          academicDraftFolderRepositoryProvider.overrideWithValue(
            AcademicDraftFolderRepository(client),
          ),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () {
                  final scope = ref.read(authenticatedUiScopeProvider);
                  showDialog<void>(
                    context: context,
                    builder: (_) => CourseDraftFilesDialog(
                      courseId: 'test-course',
                      folder: _folder,
                      scope: scope,
                    ),
                  );
                },
                child: const Text('Open test folder'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open test folder'));
  return actor;
}

Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  final timer = Stopwatch()..start();
  while (finder.evaluate().isEmpty &&
      timer.elapsed < const Duration(seconds: 15)) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 25));
  }
  expect(finder, findsOneWidget);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('draft folder accepts a PDF and refreshes after its receipt', (
    tester,
  ) async {
    await LocaleSettings.setLocale(AppLocale.en);
    final uploads = <Map<String, dynamic>>[];
    await _openFolder(tester, (request) async {
      if (request.url.path.endsWith('/list_academic_draft_files')) {
        return response(request, [
          for (final upload in uploads)
            {
              'id': upload['fileId'],
              'title': upload['title'],
              'mime_type': 'application/pdf',
            },
        ]);
      }
      expect(request.url.path, '/functions/v1/academic-draft-upload');
      expect(request.headers['content-type'], 'application/pdf');
      expect(utf8.decode(request.bodyBytes), _fixture);
      final payload =
          jsonDecode(Uri.decodeComponent(request.headers['x-horus-upload']!))
              as Map<String, dynamic>;
      expect(payload['courseId'], 'test-course');
      expect(payload['folderId'], _folder.id);
      uploads.add(payload);
      return response(request, {'id': payload['fileId']});
    });
    final temporary = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('horus-pdf-test-'),
    ))!;
    addTearDown(() => tester.runAsync(() => temporary.delete(recursive: true)));
    final pdf = File.fromUri(temporary.uri.resolve('handout.pdf'));
    final image = File.fromUri(temporary.uri.resolve('incorrect.png'));
    await tester.runAsync(() async {
      await pdf.writeAsString(_fixture);
      await image.writeAsString('wrong selected format');
    });
    var selected = image.path;
    const picker = MethodChannel('plugins.flutter.io/file_selector');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(picker, (_) async => [selected]);
    addTearDown(() => messenger.setMockMethodCallHandler(picker, null));

    final open = find.text(t.course_workspace.upload_draft_pdf);
    await _waitFor(tester, open);
    await tester.tap(open);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), _title);
    final pick = find.text(t.course_workspace.choose_draft_pdf);
    await tester.tap(pick);
    await _waitFor(
      tester,
      find.text(t.course_workspace.draft_pdf_format_error),
    );
    expect(uploads, isEmpty);

    selected = pdf.path;
    await tester.tap(pick);
    await _waitFor(tester, find.text('handout.pdf'));
    await tester.tap(find.text(t.academic.upload));
    await _waitFor(tester, find.widgetWithText(ListTile, _title));
    expect(uploads, hasLength(1));
    expect(find.text(t.course_workspace.download_material), findsOneWidget);
  });

  for (final switchAccount in [false, true]) {
    testWidgets(
      'authorized PDF launch respects account switching ($switchAccount)',
      (tester) async {
        await LocaleSettings.setLocale(AppLocale.en);
        final signing = Completer<void>();
        final release = Completer<void>();
        final opened = <Uri>[];
        const launcher = MethodChannel('plugins.flutter.io/url_launcher');
        final messenger = tester.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(launcher, (call) async {
          if (call.method == 'launch') {
            opened.add(Uri.parse((call.arguments as Map)['url'] as String));
          }
          return true;
        });
        addTearDown(() => messenger.setMockMethodCallHandler(launcher, null));
        final actor = await _openFolder(tester, (request) async {
          if (request.url.path.endsWith('/list_academic_draft_files')) {
            return response(request, [
              {
                'id': 'draft-id',
                'title': _title,
                'mime_type': 'application/pdf',
              },
            ]);
          }
          if (request.url.path.endsWith('/resolve_academic_draft_file_blob')) {
            expect(jsonDecode(request.body), {'p_file_id': 'draft-id'});
            return response(request, 'blob-id');
          }
          expect(
            request.url.path,
            '/storage/v1/object/sign/academic_drafts/blob-id',
          );
          expect(jsonDecode(request.body), {'expiresIn': 60});
          signing.complete();
          await release.future;
          return response(request, {
            'signedURL': '/object/sign/academic_drafts/blob-id?token=test',
          });
        });
        final document = find.text(_title);
        await _waitFor(tester, document);
        await tester.tap(document);
        await tester.pump();
        await tester.runAsync(
          () => signing.future.timeout(const Duration(seconds: 10)),
        );
        if (switchAccount) {
          actor.changeAccount();
          await tester.pump();
        }
        release.complete();
        if (!switchAccount) {
          await _waitFor(tester, document);
          expect(opened.single.queryParameters['download'], 'draft-id.pdf');
        } else {
          await tester.pumpAndSettle();
          expect(opened, isEmpty);
          expect(document, findsNothing);
        }
      },
    );
  }
}
