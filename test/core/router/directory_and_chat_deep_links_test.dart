import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/route_arguments.dart';
import 'package:horus/features/onboarding/presentation/screens/college_details_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/academic_staff_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/staff_rating_detail_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/submit_rating_screen.dart';
import 'package:horus/features/academic/presentation/screens/professor_chat_screen.dart';
import 'support/deep_link_fixture.dart';

void main() {
  for (final path in [
    '/academic-staff?collegeId=$collegeId',
    '/academic-staff?collegeKey=${allColleges.first.id}',
  ]) {
    testWidgets('academic staff restores scoped college: $path', (
      tester,
    ) async {
      await pumpLink(tester, path, BackendFixture());
      expect(find.byType(AcademicStaffScreen), findsOneWidget);
      expect(find.text('Linked Staff'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('college detail restores catalog via backend college code', (
    tester,
  ) async {
    await pumpLink(
      tester,
      '/college-details?collegeId=$collegeId',
      BackendFixture(),
    );
    expect(find.byType(CollegeDetailsScreen), findsOneWidget);
    expect(find.text(allColleges.first.nameEn), findsWidgets);
    expect(tester.takeException(), isNull);
  });
  for (final path in [
    '/staff-rating-detail?staffId=$targetId',
    '/submit-rating?staffId=$targetId',
  ]) {
    testWidgets(
      'staff rating restores identity without enabling persistence: $path',
      (tester) async {
        await pumpLink(tester, path, BackendFixture());
        if (path.startsWith('/staff-rating-detail')) {
          expect(find.byType(StaffRatingDetailScreen), findsOneWidget);
          expect(find.text('Linked Staff'), findsWidgets);
          expect(find.text('—'), findsWidgets);
        } else {
          expect(find.byType(SubmitRatingScreen), findsOneWidget);
          expect(find.textContaining('Linked Staff'), findsOneWidget);
          await tester.drag(
            find.descendant(
              of: find.byType(SubmitRatingScreen),
              matching: find.byType(ListView),
            ),
            const Offset(0, -500),
          );
          await tester.pumpAndSettle();
          expect(
            tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
            isNull,
          );
        }
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('professor chat restores explicit ID to current team lookup', (
    tester,
  ) async {
    await pumpLink(
      tester,
      '/professor-chat?professorId=$targetId',
      BackendFixture(),
    );
    expect(find.byType(ProfessorChatScreen), findsOneWidget);
    expect(find.text(t.messaging.no_conversations), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  for (final path in [
    '/academic-staff?collegeId=$collegeId',
    '/college-details?collegeId=$collegeId',
    '/staff-rating-detail?staffId=$targetId',
    '/submit-rating?staffId=$targetId',
    '/professor-chat?professorId=$targetId',
  ]) {
    testWidgets('remaining direct route denies missing capability: $path', (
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
      expect(find.text('More destination'), findsOneWidget);
      expect(backend.reads, 0);
    });
  }
  for (final path in [
    '/academic-staff?collegeId=bad',
    '/college-details?collegeKey=unknown',
    '/staff-rating-detail?staffId=bad',
    '/submit-rating?staffId=bad',
    '/professor-chat?professorId=bad',
  ]) {
    testWidgets('missing or malformed remaining target recovers: $path', (
      tester,
    ) async {
      final backend = BackendFixture();
      await pumpLink(tester, path, backend);
      expect(find.byType(RouteArgumentRecoveryScreen), findsOneWidget);
      expect(backend.reads, 0);
    });
  }
  testWidgets('rating backend-hidden identity stays empty', (tester) async {
    await pumpLink(
      tester,
      '/staff-rating-detail?staffId=$targetId',
      BackendFixture()..visible = false,
    );
    expect(find.text(t.academic.no_data), findsWidgets);
    expect(find.byType(StaffRatingDetailScreen), findsNothing);
  });
}
