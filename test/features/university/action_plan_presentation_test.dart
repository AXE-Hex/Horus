import 'dart:async';

import 'package:horus/features/academic/presentation/providers/action_plan_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/presentation/screens/action_plan_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

class _FixtureAuth extends AuthController {
  _FixtureAuth(this.value);

  final AuthState value;

  @override
  AuthState build() => value;
}

AuthState _auth() {
  final user = User(
    id: 'action-plan-test-user',
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  );
  return AuthState(
    user: user,
    profile: ProfileModel(
      id: user.id,
      email: 'action-plan@example.invalid',
      fullName: 'Action Plan Test',
      roles: const [UserRole.student],
      isActive: true,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
  );
}

ActionPlanItemRecord _record({
  required String id,
  required ActionPlanStatus status,
}) => ActionPlanItemRecord(
  id: id,
  studentId: 'action-plan-test-user',
  semester: '2026-Fall',
  year: 1,
  status: status,
  createdAt: DateTime.utc(2026, 9),
  courseId: 'course-$id',
  courseName: 'Course $id',
);

void main() {
  testWidgets('action plan retains the current status-count summary', (
    tester,
  ) async {
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(() => _FixtureAuth(_auth())),
            actionPlanProvider.overrideWith((ref, studentId) async {
              expect(studentId, 'action-plan-test-user');
              return [
                _record(id: 'passed', status: ActionPlanStatus.passed),
                _record(id: 'planned', status: ActionPlanStatus.planned),
              ];
            }),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ActionPlanScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('50%'), findsOneWidget);
    expect(find.text('Course passed'), findsOneWidget);
    expect(find.text('Course planned'), findsOneWidget);
    expect(find.text(t.action_plan.status.passed), findsOneWidget);
    expect(find.text(t.action_plan.status.planned), findsOneWidget);
    expect(find.textContaining('2026-Fall'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('action plan can recover and go back from every data state', (
    tester,
  ) async {
    final firstRequest = Completer<List<ActionPlanItemRecord>>();
    var requests = 0;
    final router = GoRouter(
      initialLocation: '/action-plan',
      routes: [
        GoRoute(
          path: '/action-plan',
          builder: (_, _) => const ActionPlanScreen(),
        ),
        GoRoute(
          path: '/university',
          builder: (_, _) =>
              const Scaffold(body: Text('University destination')),
        ),
      ],
    );
    addTearDown(router.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 720);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          retry: (_, _) => null,
          overrides: [
            authControllerProvider.overrideWith(() => _FixtureAuth(_auth())),
            actionPlanProvider.overrideWith((ref, studentId) {
              requests++;
              return requests == 1 ? firstRequest.future : Future.value([]);
            }),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.darkTheme,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2)),
              child: child!,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(BackButton), findsOneWidget);
    expect(find.text(t.academic.action_plan_title), findsOneWidget);

    firstRequest.completeError(StateError('Fixture service unavailable'));
    await tester.pumpAndSettle();
    expect(find.text(t.shared.retry), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    await tester.tap(find.text(t.shared.retry));
    await tester.pumpAndSettle();

    expect(requests, 2);
    expect(find.text(t.academic.no_data), findsOneWidget);
    expect(find.text(t.shared.coming_soon), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('University destination'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('action plan rejects fetching a different account', () async {
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        authControllerProvider.overrideWith(() => _FixtureAuth(_auth())),
      ],
    );
    addTearDown(container.dispose);
    expect(
      await container.read(actionPlanProvider('another-student').future),
      isEmpty,
    );
  });
  testWidgets('Arabic plan preserves course name, status and grade order', (
    tester,
  ) async {
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.ar));
    addTearDown(() async {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
    });
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 720);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(() => _FixtureAuth(_auth())),
            actionPlanProvider.overrideWith(
              (ref, _) async => [
                ActionPlanItemRecord(
                  id: 'a',
                  studentId: 'action-plan-test-user',
                  semester: '2026-Fall',
                  year: 1,
                  status: ActionPlanStatus.passed,
                  createdAt: DateTime.utc(2026),
                  courseName: 'Biology',
                  courseNameAr: 'علم الأحياء',
                  gradeLetter: 'B+',
                ),
              ],
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2)),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: child!,
              ),
            ),
            home: const ActionPlanScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('علم الأحياء'), findsOneWidget);
    expect(find.text('Biology'), findsNothing);
    expect(find.text(t.action_plan.status.passed), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('B+')).textDirection,
      TextDirection.ltr,
    );
    expect(tester.takeException(), isNull);
  });
}
