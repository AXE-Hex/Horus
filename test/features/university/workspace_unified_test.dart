import 'package:horus/features/academic/presentation/providers/student_schedule_provider.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/university/presentation/screens/university_home_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

class _Identity extends AuthController {
  _Identity(this.identity);
  final AuthState identity;
  @override
  AuthState build() => identity;
}

AuthState _identity(
  List<UserRole> roles,
  Set<String> permissions, {
  String id = 'workspace-fixture',
}) {
  final user = User(
    id: id,
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  );
  return AuthState(
    user: user,
    profile: ProfileModel(
      id: user.id,
      email: 'fixture@example.invalid',
      fullName: 'Fixture',
      roles: roles,
      isActive: true,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: permissions,
  );
}

StudentScheduleRecord _meeting(DateTime now, {String name = 'Scoped course'}) =>
    StudentScheduleRecord(
      id: 'meeting',
      courseId: 'course',
      day: ScheduleDay.values[now.weekday - 1],
      startTime: '00:00:00',
      endTime: '23:59:00',
      scheduleType: ScheduleType.lecture,
      room: 'A101',
      course: CourseScheduleSummary(nameEn: name, nameAr: null),
    );

class _SwitchingIdentity extends AuthController {
  @override
  AuthState build() => _identity(
    [UserRole.student],
    {'profiles.read', 'schedule.read', 'courses.enroll'},
    id: 'first-user',
  );

  void switchTo(AuthState identity) => state = identity;
}

void main() {
  for (final scenario in [
    (320.0, AppLocale.ar, true, 2.0),
    (390.0, AppLocale.en, false, 1.0),
    (768.0, AppLocale.en, true, 1.0),
    (1366.0, AppLocale.en, false, 1.0),
  ]) {
    testWidgets('combined student and staff workspace fits $scenario', (
      tester,
    ) async {
      tester.view.physicalSize = Size(scenario.$1, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(() => LocaleSettings.setLocale(scenario.$2));
      addTearDown(
        () => tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en)),
      );
      final now = DateTime.now();
      final identity = _identity(
        [UserRole.student, UserRole.professor],
        {
          'profiles.read',
          'schedule.read',
          'courses.enroll',
          'grades.read',
          'schedules.manage',
        },
      );
      await tester.pumpWidget(
        TranslationProvider(
          child: ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(() => _Identity(identity)),
              studentScheduleProvider.overrideWith(
                (ref) async => [_meeting(now)],
              ),
            ],
            child: MaterialApp(
              theme: scenario.$3 ? AppTheme.darkTheme : AppTheme.lightTheme,
              locale: Locale(scenario.$2.languageCode),
              supportedLocales: AppLocaleUtils.supportedLocales,
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scenario.$4)),
                child: child!,
              ),
              home: const UniversityHomeScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TabBar), findsNothing);
      expect(
        find.byKey(const ValueKey('university-workspace')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('university-operations')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('/schedule-builder')), findsOneWidget);
      expect(find.byKey(const ValueKey('/schedule')), findsOneWidget);
      expect(find.byKey(const ValueKey('/dean-assignment')), findsNothing);
      if (now.hour != 23 || now.minute != 59) {
        expect(
          find.byKey(const ValueKey('workspace-today-summary')),
          findsOneWidget,
        );
        expect(find.text('Scoped course'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'schedule summary and administrative actions require their permissions',
    (tester) async {
      final identity = _identity(
        [UserRole.student],
        {'profiles.read', 'grades.read'},
      );
      await tester.pumpWidget(
        TranslationProvider(
          child: ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(() => _Identity(identity)),
              studentScheduleProvider.overrideWith(
                (ref) async => [_meeting(DateTime.now())],
              ),
            ],
            child: const MaterialApp(home: UniversityHomeScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('workspace-today-summary')),
        findsNothing,
      );
      expect(find.text('Scoped course'), findsNothing);
      expect(find.byKey(const ValueKey('/schedule')), findsNothing);
      expect(find.byKey(const ValueKey('/schedule-builder')), findsNothing);
      expect(find.byKey(const ValueKey('/grades')), findsOneWidget);
    },
  );
  testWidgets('changing accounts hides the prior schedule during reload', (
    tester,
  ) async {
    final pending = Completer<List<StudentScheduleRecord>>();
    final now = DateTime.now();
    final container = ProviderContainer(
      overrides: [
        authControllerProvider.overrideWith(_SwitchingIdentity.new),
        studentScheduleProvider.overrideWith((ref) {
          final user = ref.watch(authControllerProvider).user;
          return user?.id == 'first-user'
              ? Future.value([_meeting(now, name: 'First user course')])
              : pending.future;
        }),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      TranslationProvider(
        child: UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: UniversityHomeScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('First user course'), findsOneWidget);
    (container.read(authControllerProvider.notifier) as _SwitchingIdentity)
        .switchTo(
          _identity(
            [UserRole.student],
            {'profiles.read', 'schedule.read', 'courses.enroll'},
            id: 'second-user',
          ),
        );
    await tester.pump();
    expect(find.text('First user course'), findsNothing);
    pending.complete([_meeting(now, name: 'Second user course')]);
    await tester.pumpAndSettle();
    expect(find.text('First user course'), findsNothing);
    expect(find.text('Second user course'), findsOneWidget);
  });
}
