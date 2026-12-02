import 'package:horus/features/academic/presentation/providers/department_projects_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/splash/presentation/screens/splash_screen.dart';
import 'package:horus/features/students/presentation/screens/digital_id_screen.dart';
import 'package:horus/features/academic/presentation/screens/specialization_projects_screen.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';
import 'package:horus/features/institutional/institutional.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, User;

class FixtureAuth extends AuthController {
  FixtureAuth(this.fixture);
  final AuthState fixture;
  @override
  AuthState build() => fixture;
}

class MutableFixtureAuth extends AuthController {
  MutableFixtureAuth(this.fixture);
  final AuthState fixture;
  @override
  AuthState build() => fixture;
  void setFixture(AuthState next) => state = next;
}

class ProjectFixtureRepository extends AcademicRepository {
  ProjectFixtureRepository(super.client);
  int calls = 0;

  @override
  Future<List<DepartmentProjectModel>> getDepartmentProjects(
    String departmentId,
  ) async {
    calls++;
    return [
      DepartmentProjectModel(
        id: 'project-$calls',
        departmentId: departmentId,
        titleEn: 'Project $calls',
        titleAr: 'مشروع $calls',
        status: DepartmentProjectStatus.active,
        createdAt: DateTime.utc(2026),
      ),
    ];
  }
}

AuthState fixtureAuth({
  String userId = 'fixture-user',
  UserRole role = UserRole.student,
  Set<String> permissions = const {'grades.read'},
  bool banned = false,
  String? studentId,
  String? departmentId,
}) => AuthState(
  user: User(
    id: userId,
    appMetadata: {},
    userMetadata: {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  ),
  profile: ProfileModel(
    id: userId,
    email: 'fixture@example.invalid',
    fullName: 'Test Identity Fixture',
    fullNameAr: 'هوية الاختبار',
    roles: [role],
    isActive: true,
    isBanned: banned,
    studentId: studentId,
    departmentId: departmentId,
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
  ),
  permissionCodes: permissions,
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  for (final scenario in <(String, AuthState, String)>[
    ('signed out', AuthState(), '/welcome'),
    ('student without Feed admission', fixtureAuth(), '/university'),
    (
      'professor',
      fixtureAuth(role: UserRole.professor, permissions: {'grades.manage'}),
      '/university',
    ),
    (
      'dean',
      fixtureAuth(role: UserRole.dean, permissions: {'courses.manage'}),
      '/courses',
    ),
    (
      'rector',
      fixtureAuth(role: UserRole.rector, permissions: {'courses.manage'}),
      '/courses',
    ),
    (
      'guest',
      fixtureAuth(role: UserRole.guest, permissions: {}),
      '/access-pending',
    ),
    ('banned', fixtureAuth(banned: true), '/access-pending'),
  ]) {
    testWidgets('startup routes ${scenario.$1} after identity loads', (
      tester,
    ) async {
      LocaleSettings.setLocale(AppLocale.en);
      final auth = ValueNotifier(scenario.$2.copyWith(isLoading: true));
      addTearDown(auth.dispose);
      final router = GoRouter(
        initialLocation: '/splash',
        refreshListenable: auth,
        redirect: (_, state) =>
            redirectForAuthState(state.uri.toString(), auth.value),
        routes: [
          GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
          for (final route in [
            '/login',
            '/welcome',
            '/dashboard',
            '/professor-dashboard',
            '/control',
            '/university',
            '/feed',
            '/courses',
            '/access-pending',
          ])
            GoRoute(
              path: route,
              builder: (_, _) => Scaffold(body: Text(route)),
            ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pump(const Duration(seconds: 4));
      expect(find.byType(SplashScreen), findsOneWidget);
      expect(router.routeInformationProvider.value.uri.path, '/splash');

      auth.value = scenario.$2;
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, scenario.$3);
      expect(find.text(scenario.$3), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  for (final locale in [AppLocale.en, AppLocale.ar]) {
    testWidgets(
      'real identity fits 320px with large text in ${locale.languageCode}',
      (tester) async {
        tester.view.physicalSize = const Size(320, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.runAsync(
          () => LocaleSettings.setLocale(locale, listenToDeviceLocale: false),
        );
        await tester.pumpWidget(
          TranslationProvider(
            child: ProviderScope(
              overrides: [
                authControllerProvider.overrideWith(
                  () => FixtureAuth(
                    fixtureAuth(
                      permissions: {'profiles.read'},
                      studentId: 'TEST-ID-ONLY',
                    ),
                  ),
                ),
              ],
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: const TextScaler.linear(2)),
                  child: Directionality(
                    textDirection: locale == AppLocale.ar
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    child: child!,
                  ),
                ),
                home: const DigitalIDScreen(),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 3));
        expect(find.text('TEST-ID-ONLY'), findsOneWidget);
        final status = find.text(t.students.identity_active_secure);
        expect(status, findsOneWidget);
        expect(find.byTooltip(t.students.share_identity), findsOneWidget);
        expect(find.byTooltip(t.common.back), findsOneWidget);
        for (final label in [status, find.text(t.students.nfc_pass)]) {
          if (label != status) {
            await tester.scrollUntilVisible(
              label,
              180,
              scrollable: find
                  .descendant(
                    of: find.byType(SingleChildScrollView).first,
                    matching: find.byType(Scrollable),
                  )
                  .first,
            );
          }
          final text = tester.widget<Text>(label);
          final ink = text.style!.color!;
          final surface = AppTheme.lightTheme.colorScheme.surface;
          expect(
            (surface.computeLuminance() + 0.05) /
                (ink.computeLuminance() + 0.05),
            greaterThanOrEqualTo(4.5),
            reason: 'Digital ID text needs contrast on the light surface.',
          );
        }
        await tester.tap(find.byTooltip(t.students.share_identity));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        final sheet = find.byType(BottomSheet);
        expect(sheet, findsOneWidget);
        expect(
          find.descendant(
            of: sheet,
            matching: find.text(t.students.share_identity),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        LocaleSettings.setLocale(AppLocale.en);
      },
    );
  }

  testWidgets('missing identifier does not fabricate a digital ID', (
    tester,
  ) async {
    LocaleSettings.setLocale(AppLocale.en);
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(
              () => FixtureAuth(fixtureAuth()),
            ),
          ],
          child: const MaterialApp(home: DigitalIDScreen()),
        ),
      ),
    );
    expect(find.text(t.students.id_unavailable), findsOneWidget);
    expect(find.text('20230001'), findsNothing);
  });

  for (final scenario in [
    fixtureAuth(permissions: {'profiles.read'}),
    fixtureAuth(permissions: {}, departmentId: 'department-1'),
  ]) {
    testWidgets(
      'project screen denies before fetch with department ${scenario.profile?.departmentId}',
      (tester) async {
        LocaleSettings.setLocale(AppLocale.en);
        await tester.pumpWidget(
          TranslationProvider(
            child: ProviderScope(
              overrides: [
                authControllerProvider.overrideWith(
                  () => FixtureAuth(scenario),
                ),
              ],
              child: const MaterialApp(home: SpecializationProjectsScreen()),
            ),
          ),
        );
        await tester.pump();
        expect(
          find.text(t.extracted.no_projects_available_yet),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  test(
    'project provider refuses a previous or different department identity',
    () async {
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(
            () => FixtureAuth(
              fixtureAuth(
                permissions: {'profiles.read'},
                departmentId: 'department-1',
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      expect(
        await container.read(
          departmentProjectsProvider((
            userId: 'previous-user',
            departmentId: 'department-1',
          )).future,
        ),
        isEmpty,
      );
      expect(
        await container.read(
          departmentProjectsProvider((
            userId: 'fixture-user',
            departmentId: 'other-department',
          )).future,
        ),
        isEmpty,
      );
    },
  );

  test(
    'project cache separates identities and clears on grant revocation',
    () async {
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-public-key',
      );
      addTearDown(client.dispose);
      final repository = ProjectFixtureRepository(client);
      final auth = MutableFixtureAuth(
        fixtureAuth(
          permissions: {'profiles.read'},
          departmentId: 'department-1',
        ),
      );
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => auth),
          academicRepositoryProvider.overrideWith((ref) => repository),
        ],
      );
      addTearDown(container.dispose);
      final oldKey = (userId: 'fixture-user', departmentId: 'department-1');
      expect(
        (await container.read(
          departmentProjectsProvider(oldKey).future,
        )).single.id,
        'project-1',
      );

      auth.setFixture(
        fixtureAuth(
          userId: 'new-user',
          permissions: {'profiles.read'},
          departmentId: 'department-1',
        ),
      );
      expect(
        await container.read(departmentProjectsProvider(oldKey).future),
        isEmpty,
      );
      final newKey = (userId: 'new-user', departmentId: 'department-1');
      expect(
        (await container.read(
          departmentProjectsProvider(newKey).future,
        )).single.id,
        'project-2',
      );

      auth.setFixture(
        fixtureAuth(
          userId: 'new-user',
          departmentId: 'department-1',
          permissions: {},
        ),
      );
      expect(
        await container.read(departmentProjectsProvider(newKey).future),
        isEmpty,
      );
      expect(repository.calls, 2);
    },
  );
}
