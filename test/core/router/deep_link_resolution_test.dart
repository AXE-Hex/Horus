import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/route_arguments.dart';
import 'package:horus/features/academic/data/models/professor_profile_models.dart';
import 'package:horus/features/academic/presentation/screens/manage_groups_screen.dart';
import 'package:horus/features/academic/presentation/screens/manage_tas_screen.dart';
import 'package:horus/features/academic/presentation/screens/professor_profile_screen.dart';
import 'package:horus/features/colleges/presentation/screens/college_portal_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/college_departments_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/department_detail_screen.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'support/deep_link_fixture.dart';

void main() {
  testWidgets(
    'public staff profile opens for a student without management grants',
    (tester) async {
      final backend = BackendFixture();
      await pumpLink(
        tester,
        '/professor-profile?professorId=$targetId',
        backend,
        scenario: (
          identity: fixtureAuth(
            permissions: {'profiles.read', 'forums.access', 'messaging.access'},
          ),
          extra: null,
        ),
      );
      expect(find.byType(ProfessorProfileScreen), findsOneWidget);
      expect(find.text('Linked Professor'), findsOneWidget);
      expect(find.byType(ManageTasScreen), findsNothing);
      expect(find.byType(ManageGroupsScreen), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  for (final route in ['/manage-tas', '/manage-groups']) {
    testWidgets('direct $route loads current manager without extra', (
      tester,
    ) async {
      final backend = BackendFixture();
      await pumpLink(tester, route, backend);
      if (route == '/manage-tas') {
        expect(find.byType(ManageTasScreen), findsOneWidget);
      } else {
        expect(find.byType(ManageGroupsScreen), findsOneWidget);
      }
      expect(backend.reads, greaterThan(0));
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('TA manager preserves a verified course ID from the route', (
    tester,
  ) async {
    const assignedCourseId = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
    final backend = BackendFixture();
    await pumpLink(tester, '/manage-tas?courseId=$assignedCourseId', backend);
    final manager = tester.widget<ManageTasScreen>(
      find.byType(ManageTasScreen),
    );
    expect(manager.courseId, assignedCourseId);
    expect(backend.requests.single.pathSegments.last, 'teaching_assistants');
    expect(
      backend.requests.single.queryParameters['course_id'],
      'eq.$assignedCourseId',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'invalid TA course link is recoverable without fetching assignments',
    (tester) async {
      final backend = BackendFixture();
      await pumpLink(tester, '/manage-tas?courseId=invalid', backend);
      expect(find.byType(RouteArgumentRecoveryScreen), findsOneWidget);
      expect(backend.requests, isEmpty);
    },
  );

  testWidgets('professor URL resolves its ID rather than current identity', (
    tester,
  ) async {
    await pumpLink(
      tester,
      '/professor-profile?professorId=$targetId',
      BackendFixture(),
    );
    expect(find.byType(ProfessorProfileScreen), findsOneWidget);
    expect(find.text('Linked Professor'), findsOneWidget);
    expect(find.text('Self Professor'), findsNothing);
  });
  for (final path in [
    '/professor-profile',
    '/professor-profile?professorId=not-a-uuid',
  ]) {
    testWidgets('unidentified profile stays recoverable: $path', (
      tester,
    ) async {
      final backend = BackendFixture();
      await pumpLink(tester, path, backend);
      expect(find.byType(RouteArgumentRecoveryScreen), findsOneWidget);
      expect(backend.reads, 0);
    });
  }
  for (final path in [
    '/manage-groups',
    '/professor-profile?professorId=$targetId',
    '/department-detail?departmentId=$departmentId',
  ]) {
    testWidgets('missing capability denies deep link before fetch: $path', (
      tester,
    ) async {
      final backend = BackendFixture();
      await pumpLink(
        tester,
        path,
        backend,
        scenario: (
          identity: fixtureAuth(permissions: {'profiles.self_edit'}),
          extra: null,
        ),
      );
      expect(find.byType(RouteArgumentRecoveryScreen), findsNothing);
      expect(find.text('More destination'), findsOneWidget);
      expect(backend.reads, 0);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('RLS-hidden profile displays no data and no other identity', (
    tester,
  ) async {
    await pumpLink(
      tester,
      '/professor-profile?professorId=$targetId',
      BackendFixture()..visible = false,
    );
    expect(find.text(t.academic.no_data), findsWidgets);
    expect(find.byType(ProfessorProfileScreen), findsNothing);
  });
  testWidgets('backend denial remains safe and retry recovers', (tester) async {
    final backend = BackendFixture()..fail = true;
    await pumpLink(tester, '/professor-profile?professorId=$targetId', backend);
    expect(find.byType(HorusErrorState), findsOneWidget);
    expect(find.text('private denied details'), findsNothing);
    backend.fail = false;
    await tester.tap(find.text(t.shared.retry));
    await tester.pumpAndSettle();
    expect(find.text('Linked Professor'), findsOneWidget);
  });
  testWidgets('identity switch clears previously resolved professor data', (
    tester,
  ) async {
    final backend = BackendFixture();
    final session = await pumpLink(
      tester,
      '/professor-profile?professorId=$targetId',
      backend,
    );
    expect(find.text('Linked Professor'), findsOneWidget);
    backend.visible = false;
    session.auth.changeIdentity(
      fixtureAuth(id: '55555555-5555-5555-5555-555555555555'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Linked Professor'), findsNothing);
    expect(find.text(t.academic.no_data), findsWidgets);
  });
  testWidgets('department URL resolves typed current department', (
    tester,
  ) async {
    await pumpLink(
      tester,
      '/department-detail?departmentId=$departmentId',
      BackendFixture(),
    );
    expect(find.byType(DepartmentDetailScreen), findsOneWidget);
    expect(find.text('Linked Department'), findsOneWidget);
  });
  testWidgets('college UUID resolves department list without payload', (
    tester,
  ) async {
    await pumpLink(
      tester,
      '/college-departments?collegeId=$collegeId',
      BackendFixture(),
    );
    expect(find.byType(CollegeDepartmentsScreen), findsOneWidget);
    expect(find.text('Linked College'), findsOneWidget);
  });
  testWidgets('college portal restores catalog key and safely scopes backend', (
    tester,
  ) async {
    await pumpLink(
      tester,
      '/college-portal?collegeKey=${allColleges.first.id}',
      BackendFixture(),
    );
    expect(find.byType(CollegePortalScreen), findsOneWidget);
    expect(find.text(allColleges.first.nameEn), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('legacy profile payload still opens without a route ID', (
    tester,
  ) async {
    final backend = BackendFixture();
    await pumpLink(
      tester,
      '/professor-profile',
      backend,
      scenario: (
        identity: null,
        extra: ProfessorProfile(
          id: targetId,
          name: 'Legacy Professor',
          role: '',
          department: '',
          generalRating: 0,
          curriculumRating: 0,
          email: '',
          officeSymbol: '',
          bio: '',
        ),
      ),
    );
    expect(find.text('Legacy Professor'), findsOneWidget);
    expect(backend.reads, 0);
    expect(backend.messagingEligibilityChecks, 1);
    expect(find.text(t.messaging.new_message), findsNothing);
  });

  for (final path in [
    '/manage-groups',
    '/department-detail?departmentId=$departmentId',
  ]) {
    testWidgets('direct resolved route keeps domain back fallback: $path', (
      tester,
    ) async {
      await pumpLink(tester, path, BackendFixture());
      await tester.tap(find.byType(IconButton).first);
      await tester.pumpAndSettle();
      expect(
        find.text(
          path.startsWith('/manage')
              ? 'Courses destination'
              : 'Colleges destination',
        ),
        findsOneWidget,
      );
    });
  }

  for (final path in [
    '/department-detail?departmentId=bad-id',
    '/college-departments?collegeId=bad-id',
    '/college-portal?collegeKey=unknown',
  ]) {
    testWidgets(
      'invalid institution target is recoverable without fetch: $path',
      (tester) async {
        final backend = BackendFixture();
        await pumpLink(tester, path, backend);
        expect(find.byType(RouteArgumentRecoveryScreen), findsOneWidget);
        expect(backend.reads, 0);
      },
    );
  }

  testWidgets('signed-out deep link reaches login before data reads', (
    tester,
  ) async {
    final backend = BackendFixture();
    await pumpLink(
      tester,
      '/department-detail?departmentId=$departmentId',
      backend,
      scenario: (identity: const AuthState(), extra: null),
    );
    expect(find.text('Login destination'), findsOneWidget);
    expect(backend.reads, 0);
  });
}
