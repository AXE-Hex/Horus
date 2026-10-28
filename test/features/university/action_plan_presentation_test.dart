import 'package:horus/features/academic/presentation/providers/action_plan_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
    expect(find.text('Course passed · 2026-Fall'), findsOneWidget);
    expect(find.text('Course planned · 2026-Fall'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
