import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:horus/features/enrollment/data/repositories/advisor_repository.dart';
import 'package:horus/features/enrollment/presentation/providers/advisor_provider.dart';
import 'package:horus/features/enrollment/presentation/screens/advisor_approval_screen.dart';
import 'package:horus/features/enrollment/presentation/screens/dean_advisor_assignment_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, AuthClientOptions, User;

class _Dean extends AuthController {
  AuthState _actor(String college) => AuthState(
    user: User(
      id: 'dean',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-01-01T00:00:00Z',
    ),
    profile: ProfileModel(
      id: 'dean',
      email: 'dean@example.invalid',
      fullName: 'Dean',
      roles: const [UserRole.dean],
      collegeId: college,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: {RolePermission.assignAdvisors.code},
  );
  @override
  AuthState build() => _actor('college-a');
  void changeCollege(String college) => state = _actor(college);
}

void main() {
  for (final (path, screen) in [
    ('/advisor-approval', const AdvisorApprovalScreen()),
    ('/dean-assignment', const DeanAdvisorAssignmentScreen()),
  ]) {
    testWidgets('$path can return to Dashboard after direct entry', (
      tester,
    ) async {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final router = GoRouter(
        initialLocation: path,
        routes: [
          GoRoute(path: path, builder: (_, _) => screen),
          GoRoute(
            path: '/university',
            builder: (_, _) => const Scaffold(body: Text('Dashboard')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(_Dean.new),
            collegeStudentsProvider.overrideWith((ref, college) async => []),
            collegeAdvisorsProvider.overrideWith((ref, college) async => []),
          ],
          child: TranslationProvider(
            child: MaterialApp.router(routerConfig: router),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(router.canPop(), isFalse);
      expect(find.byType(BackButton), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/university');
      expect(find.text('Dashboard'), findsOneWidget);
    });
  }

  testWidgets('a historical advisor outside the directory stays assigned', (
    tester,
  ) async {
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(_Dean.new),
          collegeAdvisorsProvider.overrideWith((ref, college) async => []),
          collegeStudentsProvider.overrideWith(
            (ref, college) async => [
              AdvisorStudent(
                id: 'student',
                fullName: 'Synthetic student',
                email: 'student@example.invalid',
                studentNumber: null,
                advisorId: 'historical-advisor',
                avatarUrl: null,
                departmentId: null,
                collegeId: college,
              ),
            ],
          ),
        ],
        child: TranslationProvider(
          child: const MaterialApp(home: DeanAdvisorAssignmentScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(t.enrollment.assigned), findsOneWidget);
    final dropdown = find.byType(DropdownButtonFormField<String?>);
    expect(
      tester.state<FormFieldState<String?>>(dropdown).value,
      'historical-advisor',
    );
    expect(find.text(t.course_workspace.not_available), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final (transition, status) in [
    ('current', 200),
    ('current', 403),
    ('menuChanged', 200),
    ('menuRoundtrip', 200),
    ('pendingChanged', 200),
    ('pendingChanged', 403),
  ]) {
    testWidgets(
      'advisor assignment owns $transition completion with HTTP $status',
      (tester) async {
        await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
        final response = Completer<http.Response>();
        http.Request? waiting;
        final client = (await tester.runAsync(
          () async => SupabaseClient(
            'http://localhost:54321',
            'test-key',
            authOptions: const AuthClientOptions(autoRefreshToken: false),
            httpClient: MockClient((request) async {
              expect(request.url.path, endsWith('/rpc/assign_student_advisor'));
              waiting = request;
              if (!transition.startsWith('menu')) {
                expect(jsonDecode(request.body), {
                  'p_student_id': 'student-college-a',
                  'p_advisor_id': 'advisor-college-a',
                });
              }
              return response.future;
            }),
          ),
        ))!;
        final auth = _Dean();
        final loads = <String, int>{};
        final container = ProviderContainer(
          overrides: [
            authControllerProvider.overrideWith(() => auth),
            advisorRepositoryProvider.overrideWithValue(
              AdvisorRepository(client),
            ),
            collegeAdvisorsProvider.overrideWith(
              (ref, college) async => [
                AdvisorInfo(
                  id: 'advisor-$college',
                  fullName: 'Advisor $college',
                  email: 'advisor@example.invalid',
                ),
              ],
            ),
            collegeStudentsProvider.overrideWith((ref, college) async {
              loads[college] = (loads[college] ?? 0) + 1;
              return [
                AdvisorStudent(
                  id: 'student-$college',
                  fullName: 'Student $college',
                  email: 'student@example.invalid',
                  studentNumber: null,
                  advisorId: null,
                  avatarUrl: null,
                  departmentId: null,
                  collegeId: college,
                ),
              ];
            }),
          ],
        );
        final other = container.listen(
          collegeStudentsProvider('unrelated-college'),
          (_, _) {},
        );
        await tester.runAsync(
          () => container.read(
            collegeStudentsProvider('unrelated-college').future,
          ),
        );
        addTearDown(() async {
          if (!response.isCompleted && waiting != null) {
            response.complete(http.Response('', 204, request: waiting));
          }
          other.close();
          container.dispose();
          await tester.runAsync(client.dispose);
        });
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TranslationProvider(
              child: const MaterialApp(home: DeanAdvisorAssignmentScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byType(DropdownButtonFormField<String?>));
        await tester.pumpAndSettle();
        if (transition.startsWith('menu')) {
          auth.changeCollege('college-b');
          if (transition == 'menuRoundtrip') auth.changeCollege('college-a');
          await tester.pumpAndSettle();
        }
        final choice = find.text('Advisor college-a');
        if (choice.evaluate().isNotEmpty) {
          await tester.tap(choice.last);
          await tester.pump();
          await tester.runAsync(() async {});
        }
        final obsoleteMenu = transition.startsWith('menu');
        if (obsoleteMenu) expect(choice, findsNothing);
        expect(
          waiting == null,
          obsoleteMenu,
          reason: 'Obsolete academic choices must not dispatch a mutation',
        );
        if (transition == 'current' && waiting != null) {
          final dropdown = find.byType(DropdownButtonFormField<String?>);
          expect(
            tester.widget<DropdownButtonFormField<String?>>(dropdown).onChanged,
            isNull,
            reason: 'An active assignment disables the selector',
          );
        }
        if (transition == 'pendingChanged') {
          auth.changeCollege('college-b');
          await tester.pumpAndSettle();
        }
        final beforeCompletion = Map<String, int>.of(loads);
        if (waiting != null) {
          response.complete(
            http.Response(
              status == 200
                  ? 'null'
                  : jsonEncode({
                      'code': '42501',
                      'message': 'Private fixture denial',
                    }),
              status,
              request: waiting,
              headers: {'content-type': 'application/json'},
            ),
          );
          await tester.runAsync(() async {});
          await tester.pumpAndSettle();
        }
        final ownsCompletion = transition == 'current';
        expect(
          find.text(t.enrollment.advisor_updated_successfully),
          ownsCompletion && status == 200 ? findsOneWidget : findsNothing,
        );
        expect(
          find.text(t.academic.error),
          ownsCompletion && status == 403 ? findsOneWidget : findsNothing,
        );
        expect(find.text('Private fixture denial'), findsNothing);
        if (ownsCompletion && status == 403) {
          final dropdown = find.byType(DropdownButtonFormField<String?>);
          expect(tester.state<FormFieldState<String?>>(dropdown).value, isNull);
          expect(
            tester.widget<DropdownButtonFormField<String?>>(dropdown).onChanged,
            isNotNull,
          );
        }
        expect(
          loads['unrelated-college'],
          1,
          reason:
              'A single assignment must not invalidate unrelated college rosters',
        );
        if (ownsCompletion && status == 200) {
          expect(loads['college-a'], 2);
        } else {
          expect(loads, beforeCompletion);
        }
        expect(tester.takeException(), isNull);
      },
    );
  }
}
