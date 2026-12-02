import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/core/theme/horus_theme_extensions.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/presentation/providers/semester_provider.dart';
import 'package:horus/features/academic/presentation/screens/schedule_builder_screen.dart';
import 'package:horus/features/enrollment/data/repositories/registration_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, User, AuthClientOptions;

class _StaffAuth extends AuthController {
  @override
  AuthState build() => AuthState(
    user: User(
      id: 'prof',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-10-02T00:00:00Z',
    ),
    profile: ProfileModel(
      id: 'prof',
      email: 'local@example.invalid',
      fullName: 'Local Professor',
      roles: const [UserRole.professor],
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: const {'schedules.manage', 'courses.manage'},
  );
}

const causes = [
  'group:DEV-CS101:Group B',
  'section:DEV-CS101:B1',
  'professor:Development Professor',
  'teaching_assistant:Development Teaching Assistant',
  'room:Development Building Runtime-201',
];

void main() {
  for (final width in [360.0, 768.0]) {
    testWidgets(
      'schedule conflicts use the danger role and stay locked at ${width}px',
      (tester) async {
        GoogleFonts.config.allowRuntimeFetching = false;
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final client = (await tester.runAsync(
          () async => SupabaseClient(
            'http://localhost:54321',
            'test-public-key',
            authOptions: const AuthClientOptions(autoRefreshToken: false),
            httpClient: MockClient((request) async {
              final name = request.url.pathSegments.last;
              final Object body = switch (name) {
                'get_schedule_builder_courses' => [
                  {
                    'id': 'course',
                    'code': 'DEV-CS101',
                    'name_en':
                        'Introduction to Programming with a deliberately long name',
                    'department_id': 'dept',
                    'professor_id': 'prof',
                  },
                ],
                'get_schedule_builder_groups' => [
                  {'id': 'group', 'name': 'Main Group B', 'capacity': 90},
                ],
                'get_schedule_builder_sections' => [
                  {'id': 'section', 'name': 'B1', 'capacity': 30},
                ],
                'preview_schedule_time_slots' => [
                  {
                    'start_time': '09:00:00',
                    'end_time': '10:00:00',
                    'conflicts': causes,
                  },
                  {
                    'start_time': '10:00:00',
                    'end_time': '11:00:00',
                    'conflicts': <String>[],
                  },
                ],
                _ => <Object>[],
              };
              return http.Response(
                jsonEncode(body),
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
                authControllerProvider.overrideWith(_StaffAuth.new),
                currentSemesterProvider.overrideWith(
                  (ref) async => const AcademicSemester(
                    id: 'semester',
                    code: 'LOCAL',
                    nameEn: 'Local semester',
                  ),
                ),
                registrationRepositoryProvider.overrideWithValue(
                  RegistrationRepository(client),
                ),
              ],
              child: MaterialApp(
                theme: AppTheme.darkTheme,
                home: const ScheduleBuilderScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final field = find.byKey(const ValueKey('schedule-time-slot'));
        await tester.ensureVisible(field);
        await tester.tap(field);
        await tester.pumpAndSettle();
        final description = '09:00–10:00 · ${causes.join('; ')}';
        final conflictText = find.text(description).last;
        expect(conflictText, findsOneWidget);
        expect(
          tester.widget<Text>(conflictText).style?.color,
          HorusSemanticColors.of(tester.element(conflictText)).danger,
        );
        final item = find.ancestor(
          of: conflictText,
          matching: find.byType(DropdownMenuItem<String>),
        );
        expect(tester.widget<DropdownMenuItem<String>>(item).enabled, isFalse);
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('10:00–11:00').last);
        await tester.pumpAndSettle();
        expect(find.text('Selected: 10:00–11:00'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('registration selection displays a localized date and time', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final client = (await tester.runAsync(
      () async => SupabaseClient(
        'http://localhost:54321',
        'test-public-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) async {
          final body = switch (request.url.pathSegments.last) {
            'get_schedule_builder_courses' => [
              {
                'id': 'course',
                'code': 'DEV-CS101',
                'name_en': 'Introduction to Programming',
                'department_id': 'dept',
                'professor_id': 'prof',
              },
            ],
            _ => const <Object>[],
          };
          return http.Response(
            jsonEncode(body),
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
            authControllerProvider.overrideWith(_StaffAuth.new),
            currentSemesterProvider.overrideWith(
              (ref) async => const AcademicSemester(
                id: 'semester',
                code: 'LOCAL',
                nameEn: 'Local semester',
              ),
            ),
            registrationRepositoryProvider.overrideWithValue(
              RegistrationRepository(client),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ScheduleBuilderScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(t.academic.no_groups), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    await tester.tap(find.text(t.ui.schedule_builder.registration_access));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.ui.schedule_builder.choose_opening_time));
    await tester.pumpAndSettle();
    final date = tester
        .widget<DatePickerDialog>(find.byType(DatePickerDialog))
        .initialDate!;
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    final time = tester
        .widget<TimePickerDialog>(find.byType(TimePickerDialog))
        .initialTime;
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    final locale = MaterialLocalizations.of(
      tester.element(find.byType(ScheduleBuilderScreen)),
    );
    final expected =
        '${locale.formatShortDate(date)} ${locale.formatTimeOfDay(time)}';
    expect(find.text(t.ui.formats.opens_at(value: expected)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
