import 'dart:async';
import 'dart:convert';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/presentation/providers/semester_provider.dart';
import 'package:horus/features/academic/presentation/screens/schedule_builder_screen.dart';
import 'package:horus/features/enrollment/data/repositories/registration_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, User, AuthClientOptions;

class _Identity extends AuthController {
  @override
  AuthState build() => _staff('first');
  void activate(String id) => state = _staff(id);
  void refresh() => state = state.copyWith(isLoading: true);
}

AuthState _staff(String id) => AuthState(
  user: User(
    id: id,
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  ),
  profile: ProfileModel(
    id: id,
    email: '$id@example.invalid',
    fullName: id,
    roles: const [UserRole.professor],
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
  ),
  permissionCodes: const {'schedules.manage', 'courses.manage'},
);
void main() {
  testWidgets('account switch removes previous schedule builder course data', (
    tester,
  ) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    var actor = 'first';
    final client = (await tester.runAsync(
      () async => SupabaseClient(
        'http://localhost:56321',
        'test-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient(
          (request) async => http.Response(
            jsonEncode(
              request.url.pathSegments.last == 'get_schedule_builder_courses'
                  ? [
                      {
                        'id': 'course-$actor',
                        'code': actor,
                        'name_en': 'PRIVATE $actor',
                        'department_id': 'department',
                        'professor_id': actor,
                      },
                    ]
                  : request.url.pathSegments.last ==
                        'get_schedule_builder_groups'
                  ? [
                      {
                        'id': 'group-$actor',
                        'name': 'Group $actor',
                        'capacity': 90,
                      },
                    ]
                  : request.url.pathSegments.last ==
                        'preview_schedule_time_slots'
                  ? [
                      {
                        'start_time': '09:00:00',
                        'end_time': '10:00:00',
                        'conflicts': <String>[],
                      },
                    ]
                  : <Object>[],
            ),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          ),
        ),
      ),
    ))!;
    final identity = _Identity();
    final overrides = [
      authControllerProvider.overrideWith(() => identity),
      currentSemesterProvider.overrideWith(
        (ref) async =>
            const AcademicSemester(id: 'term', code: 'TERM', nameEn: 'Term'),
      ),
      registrationRepositoryProvider.overrideWithValue(
        RegistrationRepository(client),
      ),
    ];
    addTearDown(() => tester.runAsync(client.dispose));
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: overrides,
          child: const MaterialApp(home: ScheduleBuilderScreen()),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('PRIVATE first'), findsWidgets);
    // A security-critical refresh may hide content, but must not discard
    // the editor or reload it when the exact same scope is confirmed.
    actor = 'first-reloaded';
    identity.refresh();
    await tester.pump();
    expect(find.textContaining('PRIVATE first'), findsNothing);
    identity.activate('first');
    await tester.pumpAndSettle();
    expect(find.textContaining('PRIVATE first'), findsWidgets);
    expect(find.textContaining('PRIVATE first-reloaded'), findsNothing);
    actor = 'second';
    identity.activate('second');
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('PRIVATE first'), findsNothing);
    expect(find.textContaining('PRIVATE second'), findsWidgets);
    // A session round trip before the next frame must still drop the old cache.
    actor = 'second-reloaded';
    identity.activate('first');
    identity.activate('second');
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('PRIVATE second-reloaded'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a slower group lookup cannot replace the selected group sections',
    (tester) async {
      tester.view.physicalSize = const Size(900, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      GoogleFonts.config.allowRuntimeFetching = false;
      final delayedSections = Completer<void>();
      final client = (await tester.runAsync(
        () async => SupabaseClient(
          'http://localhost:56321',
          'test-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
          httpClient: MockClient((request) async {
            Object data = <Object>[];
            switch (request.url.pathSegments.last) {
              case 'get_schedule_builder_groups':
                data = [
                  for (final name in ['Alpha', 'Beta', 'Gamma'])
                    {'id': name, 'name': name, 'capacity': 90},
                ];
              case 'get_schedule_builder_sections':
                final group = (jsonDecode(request.body) as Map)['p_group_id'];
                if (group == 'Beta') await delayedSections.future;
                data = [
                  {
                    'id': 'section-$group',
                    'name': '$group laboratory',
                    'capacity': 45,
                  },
                ];
            }
            return http.Response(
              jsonEncode(data),
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }),
        ),
      ))!;
      addTearDown(() => tester.runAsync(client.dispose));
      await tester.pumpWidget(
        TranslationProvider(
          child: ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(_Identity.new),
              currentSemesterProvider.overrideWith(
                (_) async => const AcademicSemester(
                  id: 'term',
                  code: 'TERM',
                  nameEn: 'Term',
                ),
              ),
              registrationRepositoryProvider.overrideWithValue(
                RegistrationRepository(client),
              ),
            ],
            child: const MaterialApp(home: ScheduleBuilderScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Future<void> selectGroup(String current, String target) async {
        final picker = find.widgetWithText(
          DropdownButtonFormField<String>,
          '$current (90)',
        );
        await tester.tap(picker);
        await tester.pumpAndSettle();
        await tester.tap(find.text('$target (90)').last);
        await tester.pumpAndSettle();
      }

      await selectGroup('Alpha', 'Beta');
      await selectGroup('Beta', 'Gamma');
      delayedSections.complete();
      await tester.pumpAndSettle();

      final picker = find.widgetWithText(
        DropdownButtonFormField<String>,
        t.ui.schedule_builder.all_sections_main_group_meeting,
      );
      await tester.tap(picker);
      await tester.pumpAndSettle();
      expect(find.textContaining('Gamma laboratory'), findsOneWidget);
      expect(find.textContaining('Beta laboratory'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
