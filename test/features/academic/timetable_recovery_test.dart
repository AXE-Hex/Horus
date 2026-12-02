import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';
import 'package:horus/features/academic/presentation/providers/semester_provider.dart';
import 'package:horus/features/academic/presentation/screens/daily_schedule_screen.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, User, PostgrestException, AuthClientOptions;

class _ScheduleAuth extends AuthController {
  @override
  AuthState build() => AuthState(
    user: User(
      id: 'student',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-01-01T00:00:00Z',
    ),
    profile: ProfileModel(
      id: 'student',
      email: 'student@example.invalid',
      fullName: 'Student',
      roles: const [UserRole.student],
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: const {'courses.enroll', 'schedules.read'},
  );
}

class _ScheduleRepository extends AcademicRepository {
  _ScheduleRepository(super.client);
  var registrationReads = 0;

  @override
  Future<List<StudentScheduleRecord>> getStudentSchedule({
    required String studentId,
    required String semester,
    String? semesterId,
  }) async {
    expect(studentId, 'student');
    expect(semester, 'TEST');
    registrationReads++;
    return const [];
  }
}

Future<void> _screen(WidgetTester tester, ProviderContainer container) async {
  await tester.pumpWidget(
    TranslationProvider(
      child: UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: AppLocaleUtils.supportedLocales,
          locale: LocaleSettings.currentLocale.flutterLocale,
          home: const DailyScheduleScreen(),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump();
}

void main() {
  testWidgets(
    'a stalled timetable reaches a recoverable error instead of loading forever',
    (tester) async {
      final pending = Completer<AcademicSemester?>();
      final container = ProviderContainer(
        overrides: [
          currentSemesterProvider.overrideWith((ref) => pending.future),
          authControllerProvider.overrideWith(_ScheduleAuth.new),
        ],
      );
      try {
        await _screen(tester, container);
        expect(find.byType(HorusLoadingState), findsOneWidget);
        await tester.pump(const Duration(seconds: 21));
        await tester.pump();
        expect(find.byType(HorusErrorState), findsOneWidget);
        expect(find.byType(HorusLoadingState), findsNothing);
      } finally {
        pending.complete(null);
        await tester.pumpWidget(const SizedBox());
        container.dispose();
      }
    },
  );

  testWidgets(
    'retry reloads the failed semester dependency and reaches a real empty timetable',
    (tester) async {
      var semesterReads = 0;
      final client = (await tester.runAsync(
        () async => SupabaseClient(
          'http://localhost:56321',
          'test-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        ),
      ))!;
      final repository = _ScheduleRepository(client);
      addTearDown(client.dispose);
      final container = ProviderContainer(
        retry: (count, error) => null,
        overrides: [
          academicRepositoryProvider.overrideWithValue(repository),
          authControllerProvider.overrideWith(_ScheduleAuth.new),
          currentSemesterProvider.overrideWith((ref) async {
            semesterReads++;
            if (semesterReads == 1) {
              throw const PostgrestException(
                message: 'Synthetic missing column',
                code: '42703',
              );
            }
            return const AcademicSemester(
              id: 'term',
              code: 'TEST',
              nameEn: 'Test term',
            );
          }),
        ],
      );
      try {
        await _screen(tester, container);
        expect(find.byType(HorusErrorState), findsOneWidget);
        await tester.tap(find.text(t.shared.retry));
        await tester.pumpAndSettle();
        expect(semesterReads, 2);
        expect(repository.registrationReads, 1);
        expect(find.byType(HorusErrorState), findsNothing);
        expect(find.byType(HorusLoadingState), findsNothing);
      } finally {
        await tester.pumpWidget(const SizedBox());
        container.dispose();
      }
    },
  );
}
