import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/academic/data/repositories/course_file_repository.dart';
import 'package:horus/features/academic/presentation/widgets/course_file_actions.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, User, AuthClientOptions;

const _course = '11111111-1111-1111-1111-111111111111';
const _owner = '22222222-2222-2222-2222-222222222222';
const _file = '33333333-3333-3333-3333-333333333333';
const _path = '$_course/$_owner/$_file/lecture.pdf';

class _Reader extends AuthController {
  AuthState _student(String college) => AuthState(
    user: User(
      id: _owner,
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-01-01T00:00:00Z',
    ),
    profile: ProfileModel(
      id: _owner,
      email: 'reader@example.invalid',
      fullName: 'Reader',
      roles: const [UserRole.student],
      collegeId: college,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: {RolePermission.enrollCourses.code},
  );
  @override
  AuthState build() => _student('college-a');
  void refresh() => state = state.copyWith(isLoading: true);
  void clear() => state = AuthState();
  void changeCollege(String college) => state = _student(college);
}

void main() {
  for (final transition in [
    'none',
    'college',
    'roundtrip',
    'loading',
    'signedOut',
  ]) {
    final changeScope = transition != 'none';
    testWidgets(
      'signed file access respects the $transition scope transition',
      (tester) async {
        await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
        final opened = <String>[];
        const launcher = MethodChannel('plugins.flutter.io/url_launcher');
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          launcher,
          (call) async {
            if (call.method == 'launch') {
              opened.add((call.arguments as Map)['url'] as String);
            }
            return true;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            launcher,
            null,
          ),
        );
        final signing = Completer<void>();
        final release = Completer<void>();
        final client = (await tester.runAsync(
          () async => SupabaseClient(
            'http://localhost:56321',
            'test-key',
            authOptions: const AuthClientOptions(autoRefreshToken: false),
            httpClient: MockClient((request) async {
              final Object payload;
              if (request.url.path.endsWith('/shared_files')) {
                payload = {
                  'id': _file,
                  'uploader_id': _owner,
                  'course_id': _course,
                  'title': 'Lecture',
                  'file_path': _path,
                  'file_type': 'pdf',
                  'file_size': 4,
                  'download_count': 0,
                  'is_public': true,
                  'created_at': '2026-01-01T00:00:00Z',
                };
              } else {
                expect(
                  request.url.path,
                  '/storage/v1/object/sign/course_files/$_path',
                );
                signing.complete();
                await release.future;
                payload = {
                  'signedURL': '/object/sign/course_files/$_path?token=fixture',
                };
              }
              return http.Response(
                jsonEncode(payload),
                200,
                request: request,
                headers: {'content-type': 'application/json'},
              );
            }),
          ),
        ))!;
        addTearDown(() => tester.runAsync(client.dispose));
        final identity = _Reader();
        await tester.pumpWidget(
          TranslationProvider(
            child: ProviderScope(
              overrides: [
                authControllerProvider.overrideWith(() => identity),
                courseFileRepositoryProvider.overrideWithValue(
                  CourseFileRepository(client),
                ),
              ],
              child: const MaterialApp(
                home: Scaffold(
                  body: Center(
                    child: CourseFileActions(courseId: _course, fileId: _file),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.byTooltip(t.course_workspace.open_material));
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.course_workspace.open_material));
        await tester.pump();
        await tester.runAsync(() => signing.future);
        if (changeScope) {
          if (transition == 'loading') {
            identity.refresh();
          } else if (transition == 'signedOut') {
            identity.clear();
          } else {
            identity.changeCollege('college-b');
            if (transition == 'roundtrip') identity.changeCollege('college-a');
          }
          await tester.pump();
        }
        await tester.runAsync(() async {
          release.complete();
          await Future<void>(() {});
        });
        await tester.pumpAndSettle();
        expect(opened, changeScope ? isEmpty : hasLength(1));
        if (!changeScope) {
          expect(Uri.parse(opened.single).queryParameters['token'], 'fixture');
        }
        expect(
          tester
              .widget<PopupMenuButton<Object>>(
                find.byWidgetPredicate(
                  (widget) =>
                      widget is PopupMenuButton<Object> &&
                      widget.tooltip == t.course_workspace.open_material,
                ),
              )
              .enabled,
          transition != 'loading' && transition != 'signedOut',
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
