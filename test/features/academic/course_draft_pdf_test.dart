import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_folder_repository.dart';
import 'package:horus/features/academic/domain/academic_draft_text_format.dart';
import 'package:horus/features/academic/presentation/widgets/course_draft_files_dialog.dart';
import 'package:horus/features/academic/presentation/widgets/course_draft_folders_dialog.dart';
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

class _TextDraftRepository extends AcademicDraftFolderRepository {
  _TextDraftRepository(super.client, {this.failOnce = false});

  final bool failOnce;
  int _requests = 0;

  @override
  Future<({String text, bool truncated})> previewText(
    String fileId, {
    required AcademicDraftTextFormat format,
    required http.Client transport,
    required bool Function() isCurrent,
  }) async {
    expect(fileId, 'text-1');
    expect(format, AcademicDraftTextFormat.markdown);
    expect(isCurrent(), isTrue);
    if (failOnce) {
      if (_requests++ == 0) throw StateError('Fixture preview unavailable');
      return (text: ' \n', truncated: false);
    }
    return (text: '<b>عرض النص</b>', truncated: true);
  }
}

Future<_PdfActor> _openFolder(
  WidgetTester tester,
  Future<http.Response> Function(http.Request) handler, {
  bool findFolders = false,
  bool? pdfPreviewAvailable,
  double textScale = 1,
  AcademicDraftFolderRepository Function(SupabaseClient)? repository,
}) async {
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
          if (pdfPreviewAvailable != null)
            coursePdfPreviewAvailableProvider.overrideWithValue(
              pdfPreviewAvailable,
            ),
          academicDraftFolderRepositoryProvider.overrideWithValue(
            repository?.call(client) ?? AcademicDraftFolderRepository(client),
          ),
        ],
        child: MaterialApp(
          locale: LocaleSettings.currentLocale.flutterLocale,
          supportedLocales: AppLocaleUtils.supportedLocales,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () {
                  final scope = ref.read(authenticatedUiScopeProvider);
                  showDialog<void>(
                    context: context,
                    builder: (_) => findFolders
                        ? CourseDraftFoldersDialog(
                            courseId: 'test-course',
                            scope: scope,
                          )
                        : CourseDraftFilesDialog(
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
    }, pdfPreviewAvailable: true);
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
    expect(find.text(t.course_workspace.preview_pdf), findsOneWidget);
  });

  testWidgets(
    'PDF draft search sorts within its folder and resets on account change',
    (tester) async {
      await LocaleSettings.setLocale(AppLocale.en);
      final criteria = <Map<String, dynamic>>[];
      final actor = await _openFolder(tester, (request) async {
        if (request.url.path.endsWith('/list_academic_draft_files')) {
          return response(request, [
            {
              'id': 'old',
              'title': 'Other draft',
              'mime_type': 'application/pdf',
            },
          ]);
        }
        expect(request.url.path, '/rest/v1/rpc/search_academic_draft_files');
        final query = jsonDecode(request.body) as Map<String, dynamic>;
        expect(query['p_folder_id'], _folder.id);
        expect(query['p_course_id'], 'test-course');
        expect(query['p_offset'], 0);
        expect(query['p_limit'], AcademicDraftFolderRepository.pageSize);
        expect(query['p_archived'], false);
        criteria.add(query);
        return response(request, [
          {
            'id': 'draft-lecture',
            'title': _title,
            'mime_type': 'application/pdf',
          },
        ]);
      });
      await _waitFor(tester, find.text('Other draft'));
      await tester.tap(find.byTooltip(t.course_workspace.draft_search_files));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), ' lecture ');
      await tester.pump(const Duration(milliseconds: 300));
      await _waitFor(tester, find.text(_title));
      expect(criteria.single['p_query'], 'lecture');
      expect(criteria.single['p_sort'], 'recent');

      await tester.tap(find.byTooltip(t.course_workspace.draft_sort_files));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.course_workspace.draft_sort_title));
      await _waitFor(tester, find.text(_title));
      expect(criteria.last['p_sort'], 'title');
      expect(criteria, hasLength(2));

      await tester.enterText(find.byType(TextField), 'not yet applied');
      actor.changeAccount();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(criteria, hasLength(2));
      expect(find.text(_title), findsNothing);
      expect(find.byType(TextField), findsNothing);
    },
  );

  testWidgets('draft search retries and ignores a superseded result', (
    tester,
  ) async {
    LocaleSettings.setLocaleSync(AppLocale.en);
    final stale = Completer<http.Response>();
    http.Request? staleRequest;
    var currentRequests = 0;
    await _openFolder(tester, (request) async {
      if (request.url.path.endsWith('/list_academic_draft_files')) {
        return response(request, [
          {
            'id': 'initial',
            'title': 'Initial draft',
            'mime_type': 'application/pdf',
          },
        ]);
      }
      final query = jsonDecode(request.body) as Map<String, dynamic>;
      if (query['p_query'] == 'older') {
        staleRequest = request;
        return stale.future;
      }
      expect(query['p_query'], 'current');
      currentRequests++;
      if (currentRequests == 1) {
        return http.Response(
          '{"code":"XX000","message":"Fixture failure"}',
          500,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }
      return response(request, [
        {
          'id': 'current',
          'title': 'Current draft',
          'mime_type': 'application/pdf',
        },
      ]);
    });
    await _waitFor(tester, find.text('Initial draft'));
    await tester.tap(find.byTooltip(t.course_workspace.draft_search_files));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'older');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(staleRequest, isNotNull);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'current');
    await tester.pump(const Duration(milliseconds: 300));
    final retry = find.text(t.shared.retry);
    await _waitFor(tester, retry);
    await tester.tap(retry);
    await _waitFor(tester, find.text('Current draft'));
    expect(currentRequests, 2);

    stale.complete(
      response(staleRequest!, [
        {
          'id': 'stale',
          'title': 'Superseded draft',
          'mime_type': 'application/pdf',
        },
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.text('Current draft'), findsOneWidget);
    expect(find.text('Superseded draft'), findsNothing);
  });

  testWidgets(
    'nested folder search remains usable in Arabic at 320 px and 200 percent',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 760);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.ar));
      final received = <Map<String, dynamic>>[];
      const parentName = 'مجلد عينات البحث';
      const childName = 'نتيجة في مجلد فرعي';
      final actor = await _openFolder(
        tester,
        (request) async {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          if (request.url.path.endsWith('/search_academic_draft_folders')) {
            received.add(body);
            expect(body['p_course_id'], 'test-course');
            expect(body['p_parent_id'], 'root-draft');
            expect(body['p_offset'], 0);
            expect(body['p_archived'], false);
            return response(
              request,
              body['p_query'] == 'لا يوجد'
                  ? []
                  : [
                      {'id': 'nested-draft', 'name': childName},
                    ],
            );
          }
          expect(request.url.path, endsWith('/list_academic_draft_folders'));
          return response(request, [
            if (body['p_parent_id'] == null)
              {'id': 'root-draft', 'name': parentName}
            else
              {'id': 'nested-draft', 'name': childName},
          ]);
        },
        findFolders: true,
        textScale: 2,
      );
      await _waitFor(tester, find.widgetWithText(ListTile, parentName));
      final row = find.widgetWithText(ListTile, parentName);
      expect(Directionality.of(tester.element(row)), TextDirection.rtl);
      await tester.tap(row);
      await _waitFor(tester, find.text(childName));
      await tester.tap(find.byTooltip(t.course_workspace.draft_search_folders));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'لا يوجد');
      await tester.pump(const Duration(milliseconds: 300));
      await _waitFor(
        tester,
        find.text(t.course_workspace.draft_folder_search_empty),
      );
      expect(received.single['p_sort'], 'title');

      await tester.enterText(find.byType(TextField), 'نتيجة');
      await tester.pump(const Duration(milliseconds: 300));
      await _waitFor(tester, find.text(childName));
      await tester.tap(find.byTooltip(t.course_workspace.draft_sort_files));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.course_workspace.draft_sort_created));
      await _waitFor(tester, find.text(childName));
      expect(received.last['p_sort'], 'created');
      expect(received.last['p_query'], 'نتيجة');

      await tester.enterText(find.byType(TextField), 'pending');
      actor.changeAccount();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(received, hasLength(3));
      expect(find.text(childName), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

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
        }, pdfPreviewAvailable: false);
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

  for (final (locale, scale) in [(AppLocale.ar, 1.0), (AppLocale.en, 2.0)]) {
    testWidgets(
      'draft file titles and menus fit a 320 px dialog in ${locale.name} at ${scale}x',
      (tester) async {
        tester.view.physicalSize = const Size(320, 760);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.runAsync(() => LocaleSettings.setLocale(locale));
        addTearDown(() => LocaleSettings.setLocale(AppLocale.en));
        const title = 'Laboratory image for the weekly seminar.webp';
        await _openFolder(tester, (request) async {
          expect(request.url.path, endsWith('/list_academic_draft_files'));
          return response(request, [
            {'id': 'image-1', 'title': title, 'mime_type': 'image/webp'},
          ]);
        }, textScale: scale);

        final titleText = find.text(title);
        await _waitFor(tester, titleText);
        expect(tester.getSize(titleText).width, greaterThanOrEqualTo(100));
        final fileMenu = find.descendant(
          of: find.ancestor(of: titleText, matching: find.byType(ListTile)),
          matching: find.byTooltip(t.navigation.more),
        );
        expect(
          tester.getSize(fileMenu).shortestSide,
          greaterThanOrEqualTo(kMinInteractiveDimension),
        );
        await tester.ensureVisible(fileMenu);
        await tester.tap(fileMenu);
        await tester.pumpAndSettle();
        expect(find.text(t.course_workspace.download_material), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'private text remains readable at 320 px and closes on account change',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 760);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.ar));
      final actor = await _openFolder(
        tester,
        (request) async {
          expect(request.url.path, endsWith('/list_academic_draft_files'));
          return response(request, [
            {
              'id': 'text-1',
              'title': 'مستند للاختبار',
              'mime_type': 'text/markdown',
            },
          ]);
        },
        textScale: 2,
        repository: _TextDraftRepository.new,
      );
      final row = find.widgetWithText(ListTile, 'مستند للاختبار');
      await _waitFor(tester, row);
      await tester.tap(find.byTooltip(t.academic.upload));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.course_workspace.upload_draft_text));
      await tester.pumpAndSettle();
      expect(find.text(t.course_workspace.choose_draft_text), findsOneWidget);
      await tester.tap(find.text(t.shared.cancel));
      await tester.pumpAndSettle();
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      final rowTitle = find.text('مستند للاختبار');
      await tester.ensureVisible(rowTitle);
      await tester.pumpAndSettle();
      await tester.tap(rowTitle.hitTestable());
      await _waitFor(tester, find.text('<b>عرض النص</b>'));
      expect(
        find.text(t.course_workspace.draft_text_preview_truncated),
        findsOneWidget,
      );
      expect(
        find.byTooltip(t.course_workspace.download_material),
        findsOneWidget,
      );
      expect(
        Directionality.of(tester.element(find.text('<b>عرض النص</b>'))),
        TextDirection.rtl,
      );
      expect(
        tester.widget<Text>(find.text('<b>عرض النص</b>')).textDirection,
        TextDirection.ltr,
      );
      expect(tester.takeException(), isNull);
      actor.changeAccount();
      await tester.pumpAndSettle();
      expect(find.text('<b>عرض النص</b>'), findsNothing);
      expect(find.text('مستند للاختبار'), findsNothing);
      expect(
        find.byTooltip(t.course_workspace.download_material),
        findsNothing,
      );
    },
  );

  testWidgets(
    'text preview offers retry and identifies a whitespace-only document',
    (tester) async {
      LocaleSettings.setLocaleSync(AppLocale.en);
      await _openFolder(tester, (request) async {
        expect(request.url.path, endsWith('/list_academic_draft_files'));
        return response(request, [
          {
            'id': 'text-1',
            'title': 'Text fixture',
            'mime_type': 'text/markdown',
          },
        ]);
      }, repository: (client) => _TextDraftRepository(client, failOnce: true));
      final title = find.text('Text fixture');
      await _waitFor(tester, title);
      await tester.tap(title);
      final retry = find.text(t.shared.retry);
      await _waitFor(tester, retry);
      await tester.tap(retry);
      await _waitFor(
        tester,
        find.text(t.course_workspace.draft_text_preview_empty),
      );
      expect(
        find.byTooltip(t.course_workspace.download_material),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
