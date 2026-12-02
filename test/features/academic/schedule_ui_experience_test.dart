import 'package:horus/core/auth/auth_provider.dart';
import 'dart:io';
import 'dart:async';
import 'package:horus/features/academic/presentation/screens/schedule_builder_screen.dart';
import 'package:horus/features/academic/presentation/widgets/schedule_presentation.dart';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/presentation/providers/exam_schedule_provider.dart';
import 'package:horus/features/academic/presentation/providers/semester_provider.dart';
import 'package:horus/features/academic/presentation/providers/student_schedule_provider.dart';
import 'package:horus/features/academic/presentation/screens/daily_schedule_screen.dart';
import 'package:horus/features/academic/presentation/screens/exam_schedule_screen.dart';

class _LoadingAuth extends AuthController {
  @override
  AuthState build() => AuthState(isLoading: true);
}

const _semester = AcademicSemester(
  id: 'fixture',
  code: 'TEST',
  nameEn: 'Test semester',
);
final _today = DateUtils.dateOnly(DateTime.now());
final _tomorrow = DateTime(_today.year, _today.month, _today.day + 1);
StudentScheduleRecord _meeting(int day) => StudentScheduleRecord(
  id: 'fixture-$day',
  courseId: 'course-$day',
  day: ScheduleDay.values[day],
  startTime: '09:00:00',
  endTime: '10:30:00',
  scheduleType: day.isEven ? ScheduleType.lecture : ScheduleType.lab,
  professorName: 'Instructor · أستاذ',
  teachingAssistantName: 'Teaching assistant',
  room: 'Room 204',
  sectionName: 'I',
  subSectionName: 'I2',
  course: const CourseScheduleSummary(
    nameEn: 'Computing · حوسبة',
    nameAr: 'حوسبة · Computing',
  ),
);
ExamScheduleRecord _exam(String id, DateTime date, String start) =>
    ExamScheduleRecord(
      id: id,
      courseId: id,
      examType: ExamType.finalExam,
      examDate: date,
      startTime: start,
      endTime: '14:00:00',
      semester: 'TEST',
      createdAt: _today,
      courseName: 'Computing $id · حوسبة',
      courseCode: 'CS-$id',
      room: 'Room 204',
    );

Future<void> _capture(WidgetTester tester, String name) async {
  const output = String.fromEnvironment('HORUS_SCHEDULE_UI_OUTPUT');
  if (output.isEmpty) return;
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('capture')),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('$output/$name.png');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes!.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  });
}

void main() {
  setUpAll(() async {
    for (final font in [
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
      ('Cairo', 'assets/fonts/Cairo-Regular.ttf'),
      ('Inter', 'assets/fonts/Inter-Regular.ttf'),
      (
        'packages/lucide_icons_flutter/Lucide',
        'packages/lucide_icons_flutter/assets/lucide.ttf',
      ),
    ]) {
      await (FontLoader(font.$1)..addFont(rootBundle.load(font.$2))).load();
    }
  });
  for (final width in [320.0, 390.0, 768.0, 1440.0]) {
    for (final rtl in [false, true]) {
      for (final exams in [false, true]) {
        for (final dark in [false, true]) {
          testWidgets(
            'schedule interactions $width RTL $rtl exams $exams dark $dark',
            (tester) async {
              tester.view.physicalSize = Size(width, 1100);
              tester.view.devicePixelRatio = 1;
              addTearDown(tester.view.resetPhysicalSize);
              addTearDown(tester.view.resetDevicePixelRatio);
              await tester.runAsync(
                () =>
                    LocaleSettings.setLocale(rtl ? AppLocale.ar : AppLocale.en),
              );
              final locale = Locale(rtl ? 'ar' : 'en');
              final router = GoRouter(
                initialLocation: '/feed',
                routes: [
                  GoRoute(
                    path: '/feed',
                    builder: (_, _) =>
                        const Scaffold(body: Text('Home destination')),
                  ),
                  GoRoute(
                    path: '/courses',
                    builder: (_, _) =>
                        const Scaffold(body: Text('Courses destination')),
                  ),
                  GoRoute(
                    path: '/university',
                    builder: (_, _) =>
                        const Scaffold(body: Text('University destination')),
                  ),
                  GoRoute(
                    path: '/schedule',
                    builder: (_, _) => const DailyScheduleScreen(),
                  ),
                  GoRoute(
                    path: '/exam-schedule',
                    builder: (_, _) => const ExamScheduleScreen(),
                  ),
                ],
              );
              try {
                await tester.pumpWidget(
                  TranslationProvider(
                    child: ProviderScope(
                      overrides: [
                        studentScheduleProvider.overrideWith(
                          (ref) async => [
                            for (var day = 0; day < 7; day++) _meeting(day),
                          ],
                        ),
                        currentSemesterProvider.overrideWith(
                          (ref) async => _semester,
                        ),
                        examScheduleProvider('TEST').overrideWith(
                          (ref) async => [
                            _exam(
                              'past',
                              DateTime(
                                _today.year,
                                _today.month,
                                _today.day - 1,
                              ),
                              '09:00:00',
                            ),
                            _exam('first', _tomorrow, '09:00:00'),
                            _exam('second', _tomorrow, '12:00:00'),
                          ],
                        ),
                      ],
                      child: MaterialApp.router(
                        routerConfig: router,
                        locale: locale,
                        theme: dark
                            ? AppTheme.darkThemeFor(locale)
                            : AppTheme.lightThemeFor(locale),
                        localizationsDelegates:
                            GlobalMaterialLocalizations.delegates,
                        supportedLocales: AppLocaleUtils.supportedLocales,
                        builder: (context, child) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(
                            textScaler: TextScaler.linear(width == 320 ? 2 : 1),
                          ),
                          child: RepaintBoundary(
                            key: const ValueKey('capture'),
                            child: child!,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
                await tester.pumpAndSettle();
                unawaited(router.push(exams ? '/exam-schedule' : '/schedule'));
                await tester.pumpAndSettle();
                expect(
                  find.byType(BackButton),
                  exams ? findsOneWidget : findsNothing,
                );
                if (exams) {
                  final dateChip = find.byKey(
                    ValueKey('exam-date-${_tomorrow.toIso8601String()}'),
                  );
                  await tester.ensureVisible(dateChip);
                  await tester.tap(dateChip);
                  await tester.pumpAndSettle();
                  expect(find.byKey(const ValueKey('exam-past')), findsNothing);
                  final first = find.byKey(const ValueKey('exam-first'));
                  await tester.scrollUntilVisible(
                    first,
                    200,
                    scrollable: find.byType(Scrollable).first,
                  );
                  expect(find.text(t.schedule.upcoming_exam), findsOneWidget);
                  expect(
                    find.byKey(
                      ValueKey('exam-group-${_tomorrow.toIso8601String()}'),
                    ),
                    findsOneWidget,
                  );
                  final second = find.byKey(const ValueKey('exam-second'));
                  expect(second, findsOneWidget);
                  if (width >= 1440) {
                    expect(
                      tester.getTopLeft(first).dy,
                      closeTo(tester.getTopLeft(second).dy, 1),
                    );
                  } else if (width < 720) {
                    expect(
                      tester.getTopLeft(second).dy,
                      greaterThan(tester.getTopLeft(first).dy),
                    );
                  }
                  expect(tester.takeException(), isNull);
                  await _capture(tester, 'exams-${width.toInt()}-$rtl-$dark');
                } else {
                  for (final key in [
                    'schedule-period-label',
                    'schedule-period-next',
                    'schedule-period-previous',
                    'schedule-scope',
                    'schedule-today',
                  ]) {
                    expect(find.byKey(ValueKey(key)), findsNothing);
                  }
                  expect(find.byType(ChoiceChip), findsNWidgets(2));
                  for (var day = 1; day <= 7; day++) {
                    expect(
                      find.byKey(ValueKey('schedule-day-$day')),
                      findsOneWidget,
                    );
                  }
                  await tester.tap(
                    find.byKey(const ValueKey('schedule-week-cards-true')),
                  );
                  await tester.pumpAndSettle();
                  expect(
                    tester
                        .widget<ChoiceChip>(
                          find.byKey(
                            const ValueKey('schedule-week-cards-true'),
                          ),
                        )
                        .selected,
                    isTrue,
                  );
                  for (var day = 1; day <= 7; day++) {
                    expect(
                      find.byKey(ValueKey('schedule-day-$day')),
                      findsOneWidget,
                    );
                  }
                  expect(find.text('I2'), findsWidgets);
                  expect(tester.takeException(), isNull);
                  await _capture(tester, 'cards-${width.toInt()}-$rtl-$dark');
                }
                if (exams) {
                  await tester.tap(find.byType(BackButton));
                } else {
                  expect(find.byType(AppBar), findsNothing);
                  await tester.binding.handlePopRoute();
                }
                await tester.pumpAndSettle();
                expect(
                  router.routeInformationProvider.value.uri.path,
                  isNot(exams ? '/exam-schedule' : '/schedule'),
                );
                expect(tester.takeException(), isNull);
              } finally {
                await tester.pumpWidget(const SizedBox());
                router.dispose();
              }
            },
          );
        }
      }
    }
  }

  test('time presentation preserves nonzero seconds and unknown values', () {
    for (final example in {
      '09:00:00': '09:00',
      '9:00': '09:00',
      '09:00:00.000': '09:00',
      '09:00:30': '09:00:30',
      'unavailable': 'unavailable',
      '': '',
    }.entries) {
      expect(scheduleTimeLabel(example.key), example.value);
    }
  });

  for (final path in ['/schedule', '/exam-schedule', '/schedule-builder']) {
    testWidgets('Back remains functional while $path is loading', (
      tester,
    ) async {
      final semesterGate = Completer<AcademicSemester?>();
      final scheduleGate = Completer<List<StudentScheduleRecord>>();
      final router = GoRouter(
        initialLocation: '/feed',
        routes: [
          for (final destination in ['/feed', '/courses', '/university'])
            GoRoute(
              path: destination,
              builder: (_, _) =>
                  const Scaffold(body: Text('Return destination')),
            ),
          GoRoute(
            path: '/schedule',
            builder: (_, _) => const DailyScheduleScreen(),
          ),
          GoRoute(
            path: '/exam-schedule',
            builder: (_, _) => const ExamScheduleScreen(),
          ),
          GoRoute(
            path: '/schedule-builder',
            builder: (_, _) => const ScheduleBuilderScreen(),
          ),
        ],
      );
      try {
        await tester.pumpWidget(
          TranslationProvider(
            child: ProviderScope(
              overrides: [
                authControllerProvider.overrideWith(_LoadingAuth.new),
                currentSemesterProvider.overrideWith(
                  (ref) => semesterGate.future,
                ),
                studentScheduleProvider.overrideWith(
                  (ref) => scheduleGate.future,
                ),
              ],
              child: MaterialApp.router(
                routerConfig: router,
                theme: AppTheme.lightTheme,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        unawaited(router.push(path));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        if (path == '/schedule') {
          expect(find.byType(AppBar), findsNothing);
          await tester.binding.handlePopRoute();
        } else {
          expect(find.byType(BackButton), findsOneWidget);
          await tester.tap(find.byType(BackButton));
        }
        await tester.pumpAndSettle();
        expect(find.text('Return destination'), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox());
        semesterGate.complete(null);
        scheduleGate.complete([]);
        router.dispose();
        await tester.pump();
      }
    });
  }

  testWidgets('unknown exam time is displayed without a fabricated countdown', (
    tester,
  ) async {
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            currentSemesterProvider.overrideWith((ref) async => _semester),
            examScheduleProvider('TEST').overrideWith(
              (ref) async => [_exam('unconfirmed', _tomorrow, 'unavailable')],
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ExamScheduleScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(t.academic.next_exam_in), findsNothing);
    expect(find.text(t.schedule.upcoming_exam), findsNothing);
    expect(
      find.textContaining('unavailable', findRichText: true),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
