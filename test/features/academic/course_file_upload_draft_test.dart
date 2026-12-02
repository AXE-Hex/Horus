import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/academic/data/repositories/professor_repository.dart';
import 'package:horus/features/academic/presentation/widgets/course_file_upload_dialog.dart';
import 'package:horus/shared/widgets/app_button.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, AuthClientOptions, User;

import '../../support/supabase_session.dart';

const _first = '11111111-1111-1111-1111-111111111111';
const _second = '22222222-2222-2222-2222-222222222222';
const _course = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
const _otherCourse = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';

class _Uploader extends AuthController {
  AuthState _actor(String user, String college) => AuthState(
    user: User(
      id: user,
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-01-01T00:00:00Z',
    ),
    profile: ProfileModel(
      id: user,
      email: 'uploader@example.invalid',
      fullName: 'Uploader',
      roles: const [UserRole.professor],
      collegeId: college,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: {RolePermission.uploadMaterials.code},
  );
  @override
  AuthState build() => _actor(_first, 'college-a');
  void change(String user, String college) => state = _actor(user, college);
  void refresh() => state = state.copyWith(isLoading: true);
}

Future<void> _waitFor(WidgetTester tester, bool Function() ready) async {
  final deadline = Stopwatch()..start();
  while (!ready() && deadline.elapsed < const Duration(seconds: 10)) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 20));
  }
  expect(ready(), isTrue);
}

void main() {
  for (final transition in [
    'current',
    'doubleTap',
    'busyRefresh',
    'account',
    'college',
    'roundtrip',
    'refresh',
    'pickerRefresh',
    'invalidReplacement',
    'unsupportedReplacement',
    'storageFailureRetry',
    'resource',
  ]) {
    testWidgets('course upload draft belongs to $transition context', (
      tester,
    ) async {
      final compact =
          transition == 'refresh' || transition == 'unsupportedReplacement';
      final locale = compact ? AppLocale.ar : AppLocale.en;
      if (compact) {
        tester.view.physicalSize = const Size(320, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
      }
      await tester.runAsync(() => LocaleSettings.setLocale(locale));
      final storageStarted = Completer<void>();
      final finishStorage = Completer<void>();
      var uploads = 0;
      var metadata = 0;
      final client = (await tester.runAsync(() async {
        final client = SupabaseClient(
          'http://localhost:54321',
          'test-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
          httpClient: MockClient((request) async {
            Object body;
            if (request.url.path.endsWith('/courses')) {
              expect(request.method, 'GET');
              expect(request.url.queryParameters['professor_id'], 'eq.$_first');
              body = [
                {
                  'id': _course,
                  'department_id': 'department-a',
                  'code': 'COURSE',
                  'name_en': 'Fixture course',
                  'name_ar': null,
                  'description': null,
                  'credit_hours': 3,
                  'is_active': true,
                },
              ];
            } else if (request.url.path.endsWith('/shared_files')) {
              metadata++;
              final row = jsonDecode(request.body) as Map<String, dynamic>;
              expect(row['uploader_id'], _first);
              expect(row['course_id'], _course);
              expect(row['title'], 'Private upload draft');
              body = {...row, 'created_at': '2026-01-01T00:00:00Z'};
            } else {
              expect(request.method, 'POST');
              expect(
                request.url.path,
                contains('/storage/v1/object/course_files/$_course/$_first/'),
              );
              uploads++;
              if (transition == 'storageFailureRetry' && uploads == 1) {
                return http.Response(
                  jsonEncode({'message': 'Synthetic Storage unavailable'}),
                  503,
                  request: request,
                  headers: {'content-type': 'application/json'},
                );
              }
              if (transition == 'busyRefresh') {
                storageStarted.complete();
                await finishStorage.future;
              }
              body = {'Key': request.url.path};
            }
            return http.Response(
              jsonEncode(body),
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }),
        );
        await restoreTestSession(client, _first);
        return client;
      }))!;
      addTearDown(() async {
        if (!finishStorage.isCompleted) finishStorage.complete();
        await tester.runAsync(() async {});
        await tester.pump();
        await tester.runAsync(client.dispose);
      });
      final temporary = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('horus-course-draft-'),
      ))!;
      final file = File('${temporary.path}/private-draft.pdf');
      final empty = File('${temporary.path}/empty.pdf');
      final unsupported = File('${temporary.path}/unsupported.csv');
      var nextFile = file;
      await tester.runAsync(
        () => file.writeAsString('%PDF-1.7\nFictional course upload fixture\n'),
      );
      if (transition == 'invalidReplacement') {
        await tester.runAsync(() => empty.writeAsString(''));
      } else if (transition == 'unsupportedReplacement') {
        await tester.runAsync(() => unsupported.writeAsString('lesson,week'));
      }
      const picker = MethodChannel('plugins.flutter.io/file_selector');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(picker, (
        call,
      ) async {
        expect(call.method, 'openFile');
        return [nextFile.path];
      });
      addTearDown(() async {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          picker,
          null,
        );
        await tester.runAsync(() => temporary.delete(recursive: true));
      });
      final auth = _Uploader();
      final course = ValueNotifier(_course);
      addTearDown(course.dispose);
      await tester.pumpWidget(
        TranslationProvider(
          child: ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(() => auth),
              supabaseClientProvider.overrideWithValue(client),
              professorRepositoryProvider.overrideWithValue(
                ProfessorRepository(client),
              ),
            ],
            child: MaterialApp(
              locale: locale.flutterLocale,
              supportedLocales: AppLocaleUtils.supportedLocales,
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(compact ? 2 : 1)),
                child: child!,
              ),
              home: Consumer(
                builder: (context, ref, child) {
                  ref.watch(authControllerProvider);
                  return Scaffold(
                    body: TextButton(
                      onPressed: () => showDialog<bool>(
                        context: context,
                        builder: (_) => ValueListenableBuilder<String>(
                          valueListenable: course,
                          builder: (_, id, _) => CourseFileUploadDialog(
                            courseId: transition == 'pickerRefresh' ? null : id,
                            courseCode: 'COURSE',
                          ),
                        ),
                      ),
                      child: Text(t.academic.upload_new_file),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.academic.upload_new_file));
      await tester.pumpAndSettle();
      if (transition == 'pickerRefresh') {
        await _waitFor(
          tester,
          () => find
              .byType(DropdownButtonFormField<String>)
              .evaluate()
              .isNotEmpty,
        );
        await tester.tap(find.byType(DropdownButtonFormField<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('COURSE').last);
        await tester.pumpAndSettle();
      }
      await tester.enterText(find.byType(EditableText), 'Private upload draft');
      final pickFile = find.text(t.academic.file_will_be_uploaded_to_cloud);
      await tester.ensureVisible(pickFile);
      await tester.pumpAndSettle();
      await tester.tap(pickFile);
      await _waitFor(
        tester,
        () => find.text('private-draft.pdf').evaluate().isNotEmpty,
      );
      if (transition == 'storageFailureRetry') {
        final upload = find.text(t.academic.upload);
        await tester.tap(upload);
        final failure = find.text(t.resource_errors.upload_failed);
        await _waitFor(tester, () => failure.evaluate().isNotEmpty);
        expect(find.text('private-draft.pdf'), findsOneWidget);
        expect(uploads, 1);
        expect(metadata, 0);

        await tester.tap(upload);
        await _waitFor(
          tester,
          () => find.byType(CourseFileUploadDialog).evaluate().isEmpty,
        );
        expect(uploads, 2);
        expect(metadata, 1);
      } else if (transition == 'invalidReplacement' ||
          transition == 'unsupportedReplacement') {
        nextFile = transition == 'invalidReplacement' ? empty : unsupported;
        final previousFile = find.text('private-draft.pdf');
        await tester.ensureVisible(previousFile);
        await tester.pumpAndSettle();
        await tester.tap(previousFile);
        final validationError = find.text(
          transition == 'invalidReplacement'
              ? t.academic.upload_file_size_error
              : t.academic.upload_file_type_error,
        );
        await _waitFor(tester, () => validationError.evaluate().isNotEmpty);
        expect(find.text('unsupported.csv'), findsNothing);
        final uploadButton = find.widgetWithText(
          HorusButton,
          t.academic.upload,
        );
        expect(find.text('private-draft.pdf'), findsNothing);
        expect(tester.widget<HorusButton>(uploadButton).onPressed, isNull);
        expect(uploads, 0);
        expect(metadata, 0);

        nextFile = file;
        await tester.tap(pickFile);
        await _waitFor(
          tester,
          () => find.text('private-draft.pdf').evaluate().isNotEmpty,
        );
        expect(validationError, findsNothing);
        await tester.ensureVisible(uploadButton);
        await tester.pumpAndSettle();
        await tester.tap(uploadButton);

        await _waitFor(
          tester,
          () => find.byType(CourseFileUploadDialog).evaluate().isEmpty,
        );
        expect(uploads, 1);
        expect(metadata, 1);
      } else if (transition == 'current' ||
          transition == 'busyRefresh' ||
          transition == 'doubleTap') {
        await tester.tap(find.text(t.academic.upload));
        if (transition == 'doubleTap') {
          await tester.tap(find.text(t.academic.upload));
        }
        if (transition == 'busyRefresh') {
          await _waitFor(tester, () => storageStarted.isCompleted);
          auth.refresh();
          await tester.pump();
          expect(find.text('private-draft.pdf'), findsNothing);
          final context = tester.element(find.byType(CourseFileUploadDialog));
          await tester.runAsync(() => Navigator.of(context).maybePop());
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
          await tester.pump();
          expect(
            find.byType(CourseFileUploadDialog),
            findsOneWidget,
            reason:
                'Auth loading must preserve the existing in-flight upload Back guard',
          );
          auth.change(_first, 'college-a');
          await tester.pump();
          finishStorage.complete();
        }
        await _waitFor(
          tester,
          () => find.byType(CourseFileUploadDialog).evaluate().isEmpty,
        );
        expect(uploads, 1);
        expect(metadata, 1);
      } else {
        if (transition == 'account') {
          await tester.runAsync(() => restoreTestSession(client, _second));
          auth.change(_second, 'college-b');
        } else if (transition == 'college') {
          auth.change(_first, 'college-b');
        } else if (transition == 'roundtrip') {
          auth.change(_second, 'college-b');
          auth.change(_first, 'college-a');
        } else if (transition == 'resource') {
          course.value = _otherCourse;
        } else {
          auth.refresh();
          await tester.pump();
          expect(find.text('private-draft.pdf'), findsNothing);
          expect(find.text('Private upload draft'), findsNothing);
          auth.change(_first, 'college-a');
        }
        await tester.pumpAndSettle();
        final preserved =
            transition == 'refresh' || transition == 'pickerRefresh';
        expect(
          find.text('private-draft.pdf'),
          preserved ? findsOneWidget : findsNothing,
        );
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText))
              .controller
              .text,
          preserved ? 'Private upload draft' : '',
        );
        if (transition == 'pickerRefresh') {
          expect(find.text('COURSE'), findsOneWidget);
        }
        expect(uploads, 0);
        expect(metadata, 0);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
