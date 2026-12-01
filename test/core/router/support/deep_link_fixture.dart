import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/core/router/routes/academic_routes.dart';
import 'package:horus/core/router/routes/home_routes.dart';
import 'package:horus/core/router/routes/onboarding_routes.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/data/repositories/professor_repository.dart';
import 'package:horus/features/institutional/institutional.dart';
import 'package:horus/features/profiles/data/repositories/profile_directory_repository.dart';
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, AuthClientOptions, User;

const selfId = '11111111-1111-1111-1111-111111111111';
const targetId = '22222222-2222-2222-2222-222222222222';
const collegeId = '33333333-3333-3333-3333-333333333333';
const departmentId = '44444444-4444-4444-4444-444444444444';

class FixtureAuth extends AuthController {
  FixtureAuth(this.identity);
  final AuthState identity;
  @override
  AuthState build() => identity;
  void changeIdentity(AuthState identity) => state = identity;
}

AuthState fixtureAuth({String id = selfId, Set<String>? permissions}) =>
    AuthState(
      user: User(
        id: id,
        appMetadata: const {},
        userMetadata: const {},
        aud: 'authenticated',
        createdAt: '2026-10-04T00:00:00Z',
      ),
      profile: ProfileModel(
        id: id,
        email: 'test@example.invalid',
        fullName: 'Test Professor',
        roles: const [UserRole.professor],
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
      ),
      permissionCodes:
          permissions ??
          const {
            'profiles.read',
            'courses.manage',
            'teaching_assistants.manage',
            'groups.manage',
            'ratings.submit',
            'forums.access',
            'messaging.access',
          },
    );

class BackendFixture {
  int reads = 0;
  final requests = <Uri>[];
  int messagingEligibilityChecks = 0;
  bool visible = true;
  bool fail = false;

  Future<http.Response> respond(http.Request request) async {
    if (request.url.path.endsWith('/can_message_college_member')) {
      messagingEligibilityChecks++;
      return http.Response(
        'false',
        200,
        request: request,
        headers: {'content-type': 'application/json'},
      );
    }
    reads++;
    requests.add(request.url);
    if (fail) {
      return http.Response(
        jsonEncode({'code': '42501', 'message': 'private denied details'}),
        403,
        headers: {'content-type': 'application/json'},
        request: request,
      );
    }
    final table = request.url.pathSegments.last;
    final id = request.url.queryParameters['id']?.replaceFirst('eq.', '');
    final rows = !visible
        ? <Object>[]
        : switch (table) {
            'profiles' => [
              {
                'id': id,
                'full_name': id == selfId
                    ? 'Self Professor'
                    : 'Linked Professor',
                'created_at': '2026-01-01T00:00:00Z',
                'updated_at': '2026-01-01T00:00:00Z',
              },
            ],
            'colleges' => [
              {
                'id': collegeId,
                'code': allColleges.first.id,
                'name_en': 'Linked College',
                'name_ar': 'الكلية',
                'created_at': '2026-01-01T00:00:00Z',
              },
            ],
            'profile_directory' => [
              {
                'id': targetId,
                'full_name': 'Linked Staff',
                'full_name_ar': 'موظف',
                'role_codes': ['professor'],
                'college_id': collegeId,
                'created_at': '2026-01-01T00:00:00Z',
              },
            ],
            'departments' =>
              id == null
                  ? <Object>[]
                  : [
                      {
                        'id': departmentId,
                        'college_id': collegeId,
                        'name_en': 'Linked Department',
                        'name_ar': 'القسم',
                        'created_at': '2026-01-01T00:00:00Z',
                      },
                    ],
            _ => <Object>[],
          };
    return http.Response(
      jsonEncode(rows),
      200,
      headers: {'content-type': 'application/json'},
      request: request,
    );
  }
}

Future<({GoRouter router, FixtureAuth auth})> pumpLink(
  WidgetTester tester,
  String path,
  BackendFixture backend, {
  ({AuthState? identity, Object? extra}) scenario = (
    identity: null,
    extra: null,
  ),
}) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
  final client = (await tester.runAsync(
    () async => SupabaseClient(
      'http://localhost:54321',
      'test-public-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient(backend.respond),
    ),
  ))!;
  addTearDown(() => tester.runAsync(client.dispose));
  final auth = FixtureAuth(scenario.identity ?? fixtureAuth());
  final user = auth.identity.user;
  if (user != null) {
    await tester.runAsync(
      () => client.auth.recoverSession(
        jsonEncode({
          'access_token': 'fixture-test-token',
          'refresh_token': 'fixture-test-refresh',
          'token_type': 'bearer',
          'expires_in': 3600,
          'expires_at': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
          'user': user.toJson(),
        }),
      ),
    );
  }
  final container = ProviderContainer(
    overrides: [
      authControllerProvider.overrideWith(() => auth),
      professorRepositoryProvider.overrideWithValue(
        ProfessorRepository(client),
      ),
      institutionalRepositoryProvider.overrideWithValue(
        InstitutionalRepository(client),
      ),
      profileDirectoryRepositoryProvider.overrideWithValue(
        ProfileDirectoryRepository(client),
      ),
      conversationRepositoryProvider.overrideWithValue(
        ConversationRepository(client),
      ),
    ],
  );
  addTearDown(container.dispose);
  final router = GoRouter(
    initialLocation: path,
    initialExtra: scenario.extra,
    redirect: (_, state) => redirectForAuthState(
      state.uri.path,
      container.read(authControllerProvider),
    ),
    routes: [
      ...academicRoutes,
      ...homeRoutes,
      ...onboardingRoutes.where(
        (route) =>
            route is GoRoute &&
            [
              '/department-detail',
              '/college-departments',
              '/college-details',
              '/academic-staff',
              '/staff-rating-detail',
              '/submit-rating',
            ].contains(route.path),
      ),
      GoRoute(
        path: '/feed',
        builder: (_, _) => const Scaffold(body: Text('Feed destination')),
      ),
      GoRoute(
        path: '/login',
        builder: (_, _) => const Scaffold(body: Text('Login destination')),
      ),
      GoRoute(
        path: '/courses',
        builder: (_, _) => const Scaffold(body: Text('Courses destination')),
      ),
      GoRoute(
        path: '/university',
        builder: (_, _) => const Scaffold(body: Text('University destination')),
      ),
      GoRoute(
        path: '/colleges-selection',
        builder: (_, _) => const Scaffold(body: Text('Colleges destination')),
      ),
      GoRoute(
        path: '/more',
        builder: (_, _) => const Scaffold(body: Text('More destination')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    TranslationProvider(
      child: UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          routerConfig: router,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (router: router, auth: auth);
}
