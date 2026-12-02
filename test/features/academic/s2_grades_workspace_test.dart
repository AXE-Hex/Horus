import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:horus/features/academic/data/repositories/s2_grading_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/data/models/s2_grade_workspace.dart';
import 'package:horus/features/academic/presentation/providers/course_workspace_provider.dart';
import 'package:horus/features/academic/presentation/providers/semester_provider.dart';
import 'package:horus/features/academic/presentation/providers/s2_grading_provider.dart';
import 'package:horus/features/academic/presentation/screens/course_workspace_screen.dart';
import 'package:horus/features/academic/presentation/screens/course_grades_screen.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show User, SupabaseClient, AuthClientOptions;

class _FixtureAuth extends AuthController {
  _FixtureAuth(this.value);
  final AuthState value;

  @override
  AuthState build() => value;
  void change(AuthState next) => state = next;
}

AuthState _auth(Set<String> permissions, UserRole role, {String? collegeId}) {
  final user = User(
    id: 's2-grade-test-user',
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  );
  return AuthState(
    user: user,
    profile: ProfileModel(
      id: user.id,
      email: 'grade-test@example.invalid',
      fullName: 'Grade Test',
      collegeId: collegeId,
      roles: [role],
      isActive: true,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: permissions,
  );
}

Course _course() => Course(
  id: 'course-123',
  code: 'BIO101',
  name: 'Biology',
  credits: 3,
  departmentId: 'dept-1',
);

S2GradeWorkspace _workspace({
  required bool lead,
  bool professor = false,
  String state = 'DRAFT',
  bool hasStudents = true,
}) => S2GradeWorkspace(
  contextId: 'context-1',
  courseId: 'course-123',
  semesterId: 'term-1',
  workflowState: state,
  isLead: lead,
  isProfessor: professor,
  components: const [
    S2GradeComponent(
      id: 'component-1',
      key: 'coursework',
      labelEn: 'Coursework',
      labelAr: 'أعمال الفصل',
      kind: 'STANDARD',
      maximumCents: 7000,
      displayOrder: 0,
    ),
    S2GradeComponent(
      id: 'component-2',
      key: 'final',
      labelEn: 'Final exam',
      labelAr: 'الاختبار النهائي',
      kind: 'FINAL_EXAM',
      maximumCents: 3000,
      displayOrder: 1,
    ),
  ],
  students: !hasStudents
      ? const []
      : const [
          S2GradeStudent(
            attemptId: 'attempt-1',
            studentId: 'student-1',
            nameEn: 'Student One',
            nameAr: 'الطالب الأول',
            marks: {'component-1': 5000},
            finalExamAbsent: false,
          ),
        ],
  preview: !hasStudents
      ? const []
      : const [
          S2GradePreview(
            attemptId: 'attempt-1',
            studentId: 'student-1',
            status: 'READY',
            totalCents: 9200,
            resultCode: 'A',
          ),
        ],
);

Future<void> _pump(
  WidgetTester tester, {
  required AuthState auth,
  _FixtureAuth? identity,
  S2GradingRepository? repository,
  S2GradeWorkspace? workspace,
  AppLocale locale = AppLocale.en,
  bool dark = false,
  Size size = const Size(1440, 1200),
}) async {
  LocaleSettings.setLocale(locale);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    TranslationProvider(
      child: ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(
            () => identity ?? _FixtureAuth(auth),
          ),
          if (repository != null)
            s2GradingRepositoryProvider.overrideWithValue(repository),
          courseWorkspaceCourseProvider.overrideWith(
            (ref, id) async => _course(),
          ),
          currentSemesterProvider.overrideWith(
            (ref) async => const AcademicSemester(
              id: 'term-1',
              code: 'FALL-2026',
              nameEn: 'Fall 2026',
            ),
          ),
          s2GradeWorkspaceProvider.overrideWith((ref, key) async => workspace),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          locale: locale.flutterLocale,
          home: const CourseWorkspaceScreen(
            courseId: 'course-123',
            section: CourseWorkspaceSection.grades,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final action in ['edit', 'delete', 'grants', 'submit']) {
    for (final transition in ['none', 'college', 'roundtrip', 'refresh']) {
      testWidgets('grade $action dialog owns $transition context', (
        tester,
      ) async {
        final auth = _auth({
          RolePermission.manageGrades.code,
        }, UserRole.professor);
        final identity = _FixtureAuth(auth);
        await _pump(
          tester,
          auth: auth,
          identity: identity,
          workspace: _workspace(lead: true),
        );
        final submit = find.text(t.course_workspace.s2_grades.submit);
        if (action == 'submit') {
          await tester.scrollUntilVisible(
            submit,
            250,
            scrollable: find
                .descendant(
                  of: find.byType(CourseGradesScreen),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
        }
        await tester.tap(switch (action) {
          'submit' => submit,
          'edit' => find.widgetWithIcon(IconButton, Icons.edit_outlined).first,
          'delete' =>
            find.widgetWithIcon(IconButton, Icons.delete_outline).first,
          _ => find.text(t.course_workspace.s2_grades.manage_ta_access).first,
        });
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        if (transition == 'refresh') {
          if (action == 'edit') {
            await tester.enterText(
              find
                  .descendant(
                    of: find.byType(AlertDialog),
                    matching: find.byType(TextField),
                  )
                  .first,
              'Retained draft',
            );
          }
          identity.change(auth.copyWith(isLoading: true));
          await tester.pump();
          expect(find.byType(AlertDialog), findsNothing);
          identity.change(auth);
          await tester.pumpAndSettle();
          expect(find.byType(AlertDialog), findsOneWidget);
          if (action == 'edit') {
            final field = tester.widget<TextField>(
              find
                  .descendant(
                    of: find.byType(AlertDialog),
                    matching: find.byType(TextField),
                  )
                  .first,
            );
            expect(field.controller!.text, 'Retained draft');
          }
        } else if (transition != 'none') {
          identity.change(
            _auth(
              {RolePermission.manageGrades.code},
              UserRole.professor,
              collegeId: 'new-college',
            ),
          );
          if (transition == 'roundtrip') identity.change(auth);
          await tester.pumpAndSettle();
          expect(find.byType(AlertDialog), findsNothing);
        }
        if (transition == 'none' || transition == 'refresh') {
          await tester.tap(
            find.descendant(
              of: find.byType(AlertDialog),
              matching: find.text(t.course_workspace.s2_grades.cancel),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byType(AlertDialog), findsNothing);
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
  testWidgets('obsolete grade dialog cannot pop a newer route', (tester) async {
    final auth = _auth({RolePermission.manageGrades.code}, UserRole.professor);
    final identity = _FixtureAuth(auth);
    await _pump(
      tester,
      auth: auth,
      identity: identity,
      workspace: _workspace(lead: true),
    );
    await tester.tap(
      find.widgetWithIcon(IconButton, Icons.edit_outlined).first,
    );
    await tester.pumpAndSettle();
    final navigator = Navigator.of(
      tester.element(find.byType(AlertDialog)),
      rootNavigator: true,
    );
    unawaited(
      navigator.push<void>(
        MaterialPageRoute(
          builder: (_) => const Scaffold(body: Text('New destination')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    identity.change(
      _auth(
        {RolePermission.manageGrades.code},
        UserRole.professor,
        collegeId: 'new-college',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('New destination'), findsOneWidget);
    navigator.pop();
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Grade structure'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final action in ['Cancel', 'Save']) {
    testWidgets('component editor releases controllers after $action', (
      tester,
    ) async {
      await _pump(
        tester,
        auth: _auth({RolePermission.manageGrades.code}, UserRole.professor),
        workspace: _workspace(lead: true),
      );
      await tester.tap(find.text('Add component'));
      await tester.pumpAndSettle();
      final controllers = tester
          .widgetList<TextField>(
            find.descendant(
              of: find.byType(AlertDialog),
              matching: find.byType(TextField),
            ),
          )
          .map((field) => field.controller!)
          .toList();
      expect(controllers, hasLength(5));
      // Empty required fields exercise the early validation return on Save.
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(action),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      for (final controller in controllers) {
        expect(() => controller.addListener(() {}), throwsFlutterError);
      }
      expect(tester.takeException(), isNull);
    });
  }
  test(
    'exact decimal parsing uses integer cents and rejects excess precision',
    () {
      expect(s2ParseCents('10'), 1000);
      expect(s2ParseCents('10.0'), 1000);
      expect(s2ParseCents('12.50'), 1250);
      expect(s2ParseCents('91.99'), 9199);
      expect(s2ParseCents('12.345'), isNull);
      expect(s2ParseCents('-0.01'), isNull);
      expect(s2CentsText(9199), '91.99');
    },
  );

  for (final changeScope in [false, true]) {
    testWidgets(
      'grade save-to-submit ${changeScope ? 'stops after scope change' : 'completes for the current scope'}',
      (tester) async {
        final started = Completer<void>();
        final release = Completer<void>();
        final calls = <String>[];
        final client = (await tester.runAsync(
          () async => SupabaseClient(
            'http://localhost:56321',
            'test-key',
            authOptions: const AuthClientOptions(autoRefreshToken: false),
            httpClient: MockClient((request) async {
              final rpc = request.url.pathSegments.last;
              calls.add(rpc);
              if (rpc == 'save_s2_grade_mark_batch') {
                started.complete();
                await release.future;
              }
              return http.Response(
                'null',
                200,
                request: request,
                headers: {'content-type': 'application/json'},
              );
            }),
          ),
        ))!;
        addTearDown(() => tester.runAsync(client.dispose));
        final auth = _auth({
          RolePermission.manageGrades.code,
        }, UserRole.professor);
        final identity = _FixtureAuth(auth);
        await _pump(
          tester,
          auth: auth,
          identity: identity,
          repository: S2GradingRepository(client),
          workspace: _workspace(lead: true),
        );
        await tester.enterText(find.byType(TextField).first, '51');
        final submit = find.text(t.course_workspace.s2_grades.submit);
        await tester.scrollUntilVisible(
          submit,
          300,
          scrollable: find
              .descendant(
                of: find.byType(CourseGradesScreen),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.tap(submit);
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.course_workspace.s2_grades.confirm));
        await tester.pump();
        await tester.runAsync(() => started.future);
        if (changeScope) {
          identity.change(
            _auth(
              {RolePermission.manageGrades.code},
              UserRole.professor,
              collegeId: 'college-b',
            ),
          );
          await tester.pump();
          expect(
            tester
                .widget<TextField>(find.byType(TextField).first)
                .controller!
                .text,
            '50.00',
          );
        }
        await tester.runAsync(() async {
          release.complete();
          await release.future;
        });
        await tester.pumpAndSettle();
        expect(calls, [
          'save_s2_grade_mark_batch',
          if (!changeScope) 'submit_s2_grading_context',
        ]);
        expect(
          find.text(t.course_workspace.s2_grades.submitted_ok),
          changeScope ? findsNothing : findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets(
    'student course Grades deep link remains unavailable and hides draft marks',
    (tester) async {
      await _pump(
        tester,
        auth: _auth({RolePermission.enrollCourses.code}, UserRole.student),
      );
      expect(find.text(t.course_workspace.not_available), findsOneWidget);
      expect(find.text('Student One'), findsNothing);
    },
  );

  testWidgets('Lead sees structure, exact total, ABS, preview and Submit', (
    tester,
  ) async {
    await _pump(
      tester,
      auth: _auth({RolePermission.manageGrades.code}, UserRole.professor),
      workspace: _workspace(lead: true),
    );
    expect(find.text('Grade structure'), findsOneWidget);
    expect(find.textContaining('100.00 / 100.00'), findsOneWidget);
    expect(find.text('Add component'), findsOneWidget);
    expect(find.text('Manage TA access'), findsNWidgets(2));
    expect(find.text('Absent from final exam'), findsOneWidget);
    expect(find.text(t.course_workspace.s2_grades.submit), findsOneWidget);
    expect(find.textContaining('92.00 · A'), findsOneWidget);
    expect(
      find.textContaining('not a published student result'),
      findsOneWidget,
    );
  });

  testWidgets(
    'TA sees only granted marks and has no structure, ABS, or submit controls',
    (tester) async {
      await _pump(
        tester,
        auth: _auth({
          RolePermission.manageAttendance.code,
        }, UserRole.teachingAssistant),
        workspace: _workspace(lead: false),
      );
      expect(find.text('Student marks'), findsOneWidget);
      expect(find.text('Grade structure'), findsNothing);
      expect(find.text('Add component'), findsNothing);
      expect(find.text('Absent from final exam'), findsNothing);
      expect(find.text(t.course_workspace.s2_grades.submit), findsNothing);
    },
  );

  testWidgets(
    'assigned non-Lead Professor can enter marks but not structure or ABS',
    (tester) async {
      await _pump(
        tester,
        auth: _auth({RolePermission.manageGrades.code}, UserRole.professor),
        workspace: _workspace(lead: false, professor: true),
      );
      expect(find.text('Student marks'), findsOneWidget);
      expect(find.text('Grade structure'), findsNothing);
      expect(find.text('Absent from final exam'), findsNothing);
      expect(find.text(t.course_workspace.s2_grades.submit), findsNothing);
    },
  );

  testWidgets('an empty roster does not expose grade submission', (
    tester,
  ) async {
    final copy = t.course_workspace.s2_grades;
    for (final size in [const Size(390, 844), const Size(1440, 1200)]) {
      await _pump(
        tester,
        auth: _auth({RolePermission.manageGrades.code}, UserRole.professor),
        workspace: _workspace(lead: true, hasStudents: false),
        size: size,
      );
      expect(find.text(copy.no_students), findsOneWidget);
      expect(find.text(copy.submit), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('submitted context is read-only for teaching staff', (
    tester,
  ) async {
    await _pump(
      tester,
      auth: _auth({RolePermission.manageGrades.code}, UserRole.professor),
      workspace: _workspace(lead: true, state: 'SUBMITTED'),
    );
    expect(find.text('Submitted — editing is locked'), findsOneWidget);
    expect(find.text('Add component'), findsNothing);
    expect(find.text(t.course_workspace.s2_grades.submit), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Student marks'),
      250,
      scrollable: find
          .descendant(
            of: find.byType(CourseGradesScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(
      tester.widget<TextField>(find.byType(TextField).first).enabled,
      isFalse,
    );
  });

  testWidgets(
    'compact Grades uses student selection instead of a squeezed matrix',
    (tester) async {
      await _pump(
        tester,
        auth: _auth({RolePermission.manageGrades.code}, UserRole.professor),
        workspace: _workspace(lead: true),
        size: const Size(390, 844),
      );
      expect(find.byType(DataTable), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Choose a student'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(CourseGradesScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('Choose a student'), findsOneWidget);
      expect(find.text('Student One'), findsWidgets);
    },
  );

  testWidgets(
    'Grades stays usable across compact, medium, and expanded widths',
    (tester) async {
      for (final width in [
        320.0,
        390.0,
        600.0,
        768.0,
        1024.0,
        1440.0,
        1920.0,
      ]) {
        await _pump(
          tester,
          auth: _auth({RolePermission.manageGrades.code}, UserRole.professor),
          workspace: _workspace(lead: true),
          size: Size(width, 960),
        );
        expect(tester.takeException(), isNull, reason: 'width: $width');
        expect(
          find.text('Grade structure'),
          findsOneWidget,
          reason: 'width: $width',
        );
        expect(
          find.byType(DataTable),
          tester.getSize(find.byType(CourseGradesScreen)).width < 720
              ? findsNothing
              : findsOneWidget,
          reason: 'width: $width',
        );
      }
    },
  );

  testWidgets(
    'Arabic RTL and dark theme retain localized component hierarchy',
    (tester) async {
      await _pump(
        tester,
        auth: _auth({RolePermission.manageGrades.code}, UserRole.professor),
        workspace: _workspace(lead: true),
        locale: AppLocale.ar,
        dark: true,
      );
      expect(find.text('هيكل الدرجات'), findsOneWidget);
      expect(find.text('أعمال الفصل'), findsWidgets);
    },
  );
}
