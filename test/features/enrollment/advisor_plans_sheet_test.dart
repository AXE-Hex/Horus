import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:horus/features/enrollment/data/repositories/advisor_repository.dart';
import 'package:horus/features/enrollment/presentation/providers/advisor_provider.dart';
import 'package:horus/features/enrollment/presentation/screens/advisor_approval_screen.dart';
import 'package:horus/features/enrollment/presentation/widgets/advisor_plans_sheet.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

class _AdvisorIdentity extends AuthController {
  @override
  AuthState build() => AuthState(
    user: User(
      id: 'advisor',
      aud: 'authenticated',
      appMetadata: const {},
      userMetadata: const {},
      createdAt: '2026-01-01T00:00:00Z',
    ),
    profile: ProfileModel(
      id: 'advisor',
      email: 'advisor@example.invalid',
      fullName: 'Fixture Advisor',
      collegeId: 'college-a',
      roles: const [UserRole.academicAdvisor],
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: {RolePermission.adviseStudents.code},
  );

  void revokeAssignmentCapability() {
    state = state.copyWith(permissionCodes: {});
  }
}

class _NoRequests extends AdvisorRequestsNotifier {
  @override
  Future<List<RegistrationRequest>> build() async => const [];
}

class _NoteRepository implements AdvisorRepository {
  _NoteRepository(this.conflict);
  final bool conflict;
  var saves = 0;
  var note = 'Original guidance';
  var revision = 2;

  @override
  Future<void> saveAssignedPlanNote({
    required String studentId,
    required String itemId,
    required int expectedRevision,
    required String note,
  }) async {
    expect(studentId, 'student-a');
    expect(itemId, 'plan-1');
    expect(expectedRevision, revision);
    saves++;
    if (conflict) {
      throw const MappedAppException(
        kind: AppErrorKind.conflict,
        code: 'ADVISOR_PLAN_NOTE_CHANGED',
        message: null,
      );
    }
    this.note = note;
    revision++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets(
    'assigned plan sheet scopes requests and hides data on revocation',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));

      final auth = _AdvisorIdentity();
      var directoryRequests = 0;
      var planRequests = 0;

      await tester.pumpWidget(
        TranslationProvider(
          child: ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(() => auth),
              advisorRequestsProvider.overrideWith(_NoRequests.new),
              advisorStudentsProvider.overrideWith((ref) async {
                directoryRequests++;
                return const [
                  AdvisorStudent(
                    id: 'student-a',
                    fullName: 'Assigned Student',
                    email: 'student@example.invalid',
                    studentNumber: null,
                    advisorId: 'advisor',
                    avatarUrl: null,
                    departmentId: null,
                    collegeId: 'college-a',
                  ),
                ];
              }),
              assignedAdvisorActionPlanProvider.overrideWith((
                ref,
                studentId,
              ) async {
                expect(studentId, 'student-a');
                planRequests++;
                return [
                  ActionPlanItemRecord(
                    id: 'plan-1',
                    studentId: 'student-a',
                    semester: 'Fall',
                    year: 1,
                    status: ActionPlanStatus.planned,
                    createdAt: DateTime.utc(2026),
                    courseName: 'Assigned Course',
                  ),
                ];
              }),
            ],
            child: MaterialApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(2)),
                child: child!,
              ),
              home: const AdvisorApprovalScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(t.enrollment.assigned_students));
      await tester.pumpAndSettle();
      expect(find.text('Assigned Student'), findsOneWidget);
      await tester.tap(find.text('Assigned Student'));
      await tester.pumpAndSettle();
      expect(find.text('Assigned Course'), findsOneWidget);
      expect(planRequests, 1);
      await tester.tap(
        find.descendant(
          of: find.byType(AdvisorPlansSheet),
          matching: find.byType(BackButton),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Assigned Student'), findsOneWidget);
      expect(directoryRequests, 2);
      await tester.tap(find.text('Assigned Student'));
      await tester.pumpAndSettle();
      expect(find.text('Assigned Course'), findsOneWidget);

      auth.revokeAssignmentCapability();
      await tester.pumpAndSettle();
      expect(find.text('Assigned Course'), findsNothing);
      expect(find.text('Assigned Student'), findsNothing);
      expect(find.text(t.resource_errors.forbidden), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final outcome in ['saved', 'stale', 'revoked']) {
    testWidgets('advisor note editor handles $outcome', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final auth = _AdvisorIdentity();
      final repository = _NoteRepository(outcome == 'stale');

      await tester.pumpWidget(
        TranslationProvider(
          child: ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(() => auth),
              advisorRequestsProvider.overrideWith(_NoRequests.new),
              advisorRepositoryProvider.overrideWithValue(repository),
              advisorStudentsProvider.overrideWith(
                (ref) async => const [
                  AdvisorStudent(
                    id: 'student-a',
                    fullName: 'Assigned Student',
                    email: 'student@example.invalid',
                    studentNumber: null,
                    advisorId: 'advisor',
                    avatarUrl: null,
                    departmentId: null,
                    collegeId: 'college-a',
                  ),
                ],
              ),
              assignedAdvisorActionPlanProvider.overrideWith(
                (ref, studentId) async => [
                  ActionPlanItemRecord(
                    id: 'plan-1',
                    studentId: studentId,
                    semester: 'Fall',
                    year: 1,
                    status: ActionPlanStatus.planned,
                    createdAt: DateTime.utc(2026),
                    courseName: 'Assigned Course',
                    notes: repository.note,
                    advisorNoteRevision: repository.revision,
                  ),
                ],
              ),
            ],
            child: MaterialApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(2)),
                child: child!,
              ),
              home: const AdvisorApprovalScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(t.enrollment.assigned_students));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Assigned Student'));
      await tester.pumpAndSettle();
      expect(find.text('Original guidance'), findsOneWidget);
      final editNote = find.byTooltip(t.enrollment.edit_plan_note);
      await tester.ensureVisible(editNote);
      await tester.pumpAndSettle();
      await tester.tap(editNote.hitTestable());
      await tester.pumpAndSettle();
      expect(find.text(t.enrollment.plan_note_visibility), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'New planning guidance');

      if (outcome == 'revoked') {
        auth.revokeAssignmentCapability();
        await tester.pumpAndSettle();
        expect(find.byType(TextField), findsNothing);
        expect(find.text('New planning guidance'), findsNothing);
        expect(find.text(t.shared.save), findsNothing);
        expect(repository.saves, 0);
      } else {
        final save = find.widgetWithText(FilledButton, t.shared.save);
        await tester.tap(save);
        await tester.pumpAndSettle();
        expect(repository.saves, 1);
        if (outcome == 'stale') {
          expect(find.text(t.resource_errors.conflict), findsOneWidget);
          expect(tester.widget<FilledButton>(save).onPressed, isNull);
          expect(repository.note, 'Original guidance');
        } else {
          expect(find.byType(TextField), findsNothing);
          expect(find.text('New planning guidance'), findsOneWidget);
          expect(find.text('Original guidance'), findsNothing);
        }
      }
      expect(tester.takeException(), isNull);
    });
  }
}
