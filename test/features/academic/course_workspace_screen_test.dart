import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/presentation/providers/course_workspace_provider.dart';
import 'package:horus/features/academic/presentation/screens/course_workspace_screen.dart';
import 'package:horus/features/academic/presentation/providers/course_catalog_provider.dart';
import 'package:horus/features/academic/presentation/screens/courses_screen.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

class _FixtureAuth extends AuthController {
  _FixtureAuth(this.value);

  final AuthState value;

  @override
  AuthState build() => value;
}

AuthState _auth() {
  final user = User(
    id: 'course-workspace-test-user',
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  );
  return AuthState(
    user: user,
    profile: ProfileModel(
      id: user.id,
      email: 'courses@example.invalid',
      fullName: 'Course Test',
      roles: const [UserRole.student],
      isActive: true,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: {
      RolePermission.viewProfile.code,
      RolePermission.enrollCourses.code,
    },
  );
}

Course _course() => Course(
  id: 'course-123',
  code: 'BIO101',
  name: 'Biology',
  nameAr: 'الأحياء',
  description: 'An introduction to biology.',
  credits: 3,
  departmentId: 'dept-1',
);

Future<void> _pumpWorkspace(
  WidgetTester tester, {
  AppLocale locale = AppLocale.en,
  CourseWorkspaceSection section = CourseWorkspaceSection.overview,
  bool courseAllowed = true,
}) async {
  await tester.runAsync(
    () => LocaleSettings.setLocale(locale, listenToDeviceLocale: false),
  );
  final initialPath = section == CourseWorkspaceSection.overview
      ? '/courses/course-123'
      : '/courses/course-123/${section.path}';
  final router = GoRouter(
    initialLocation: initialPath,
    routes: [
      GoRoute(
        path: '/courses/:courseId',
        builder: (context, state) =>
            CourseWorkspaceScreen(courseId: state.pathParameters['courseId']!),
        routes: [
          GoRoute(
            path: ':section',
            builder: (context, state) => CourseWorkspaceScreen(
              courseId: state.pathParameters['courseId']!,
              section: CourseWorkspaceSectionX.parse(
                state.pathParameters['section'],
              ),
            ),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    TranslationProvider(
      child: ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(() => _FixtureAuth(_auth())),
          courseWorkspaceCourseProvider.overrideWith((ref, courseId) async {
            expect(courseId, 'course-123');
            return courseAllowed ? _course() : null;
          }),
          courseWorkspaceScheduleProvider.overrideWith((ref, courseId) async {
            expect(courseId, 'course-123');
            return const [];
          }),
          courseWorkspaceAnnouncementsProvider.overrideWith((
            ref,
            courseId,
          ) async {
            expect(courseId, 'course-123');
            return const [];
          }),
          courseWorkspaceMaterialsProvider.overrideWith((ref, courseId) async {
            expect(courseId, 'course-123');
            return const [];
          }),
          courseWorkspaceExamsProvider.overrideWith((ref, courseId) async {
            expect(courseId, 'course-123');
            return const [];
          }),
        ],
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          locale: locale.flutterLocale,
          routerConfig: router,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final width in [390.0, 1200.0]) {
    testWidgets('course sections navigate and retain context at $width px', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await _pumpWorkspace(tester);
      final assignments = find.text('Assignments').first;
      await tester.ensureVisible(assignments);
      await tester.tap(assignments);
      await tester.pumpAndSettle();
      expect(
        find.text('This course area is not available in the current release.'),
        findsOneWidget,
      );
      expect(find.text('BIO101 · Biology'), findsOneWidget);
      final overview = find.text('Overview').first;
      await tester.ensureVisible(overview);
      await tester.tap(overview);
      await tester.pumpAndSettle();
      expect(find.text('An introduction to biology.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('workspace overview renders source-backed course identity', (
    tester,
  ) async {
    await _pumpWorkspace(tester);
    expect(find.text('BIO101'), findsWidgets);
    expect(find.text('Biology'), findsOneWidget);
    expect(find.text('3 Credits'), findsOneWidget);
    expect(find.text('An introduction to biology.'), findsOneWidget);
  });

  testWidgets('course announcements show a truthful empty state', (
    tester,
  ) async {
    await _pumpWorkspace(tester, section: CourseWorkspaceSection.posts);
    expect(find.text('There are no course announcements yet.'), findsOneWidget);
  });

  testWidgets('unsupported assignments remain visibly unavailable', (
    tester,
  ) async {
    await _pumpWorkspace(tester, section: CourseWorkspaceSection.assignments);
    expect(find.text('Assignments'), findsWidgets);
    expect(
      find.text('This course area is not available in the current release.'),
      findsOneWidget,
    );
  });

  testWidgets('Arabic course name is selected when Arabic is active', (
    tester,
  ) async {
    await _pumpWorkspace(tester, locale: AppLocale.ar);
    expect(find.text('الأحياء'), findsOneWidget);
  });

  testWidgets('inaccessible course shows a safe unavailable state', (
    tester,
  ) async {
    await _pumpWorkspace(tester, courseAllowed: false);
    expect(
      find.text('This course is unavailable or you do not have access.'),
      findsOneWidget,
    );
    expect(find.text('An introduction to biology.'), findsNothing);
  });

  test('Files is merged into the Materials workspace destination', () {
    expect(CourseWorkspaceSectionX.contains('files'), isFalse);
    expect(CourseWorkspaceSectionX.contains('materials'), isTrue);
  });

  testWidgets('Courses root renders enrolled course data', (tester) async {
    LocaleSettings.setLocale(AppLocale.en);
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(() => _FixtureAuth(_auth())),
            courseCatalogProvider.overrideWith((ref, profileId) async {
              expect(profileId, 'course-workspace-test-user');
              return CourseCatalogState(
                courses: [_course()],
                enrolledCourseIds: {'course-123'},
                workspaceCourseIds: {'course-123'},
                showCatalog: true,
              );
            }),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const CoursesScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('My Courses'), findsOneWidget);
    expect(find.text('Biology'), findsOneWidget);
    expect(find.text('3 Credits'), findsOneWidget);
  });
}
