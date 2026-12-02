import 'package:horus/features/academic/presentation/providers/student_schedule_provider.dart';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/presentation/widgets/horus_schedule_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/features/academic/presentation/screens/daily_schedule_screen.dart';

final _meetings = [
  StudentScheduleRecord(
    id: 'lecture-fixture',
    courseId: 'lecture-course',
    day: ScheduleDay.saturday,
    startTime: '09:00:00',
    endTime: '10:30:00',
    scheduleType: ScheduleType.lecture,
    room: 'Fixture room',
    professorName: 'Fixture instructor',
    sectionName: 'Fixture group',
    course: const CourseScheduleSummary(
      nameEn: 'Fixture lecture',
      nameAr: 'Fixture lecture',
    ),
  ),
  StudentScheduleRecord(
    id: 'section-fixture',
    courseId: 'section-course',
    day: ScheduleDay.saturday,
    startTime: '12:00:00',
    endTime: '13:30:00',
    scheduleType: ScheduleType.lab,
    room: 'Fixture lab',
    teachingAssistantName: 'Fixture assistant',
    course: const CourseScheduleSummary(
      nameEn: 'Fixture section',
      nameAr: 'Fixture section',
    ),
  ),
];

Future<void> _capture(WidgetTester tester, String name) async {
  const output = String.fromEnvironment('HORUS_VISUAL_OUTPUT');
  if (output.isEmpty) return;
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('timetable-capture')),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('$output/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  setUpAll(() async {
    for (final (family, asset) in [
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
      ('Cairo', 'assets/fonts/Cairo-Regular.ttf'),
      ('Inter', 'assets/fonts/Inter-Regular.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });
  for (final (width, locale, scale, dark) in [
    (320.0, AppLocale.ar, 2.0, true),
    (390.0, AppLocale.en, 1.0, false),
    (768.0, AppLocale.ar, 1.0, true),
    (1366.0, AppLocale.ar, 1.0, true),
    (1440.0, AppLocale.en, 1.0, true),
  ]) {
    testWidgets('weekly presentations preserve sessions at $width and $scale', (
      tester,
    ) async {
      await tester.runAsync(
        () => LocaleSettings.setLocale(locale, listenToDeviceLocale: false),
      );
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      String? opened;
      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            locale: Locale(locale.languageCode),
            supportedLocales: AppLocaleUtils.supportedLocales,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: RepaintBoundary(
                key: const ValueKey('timetable-capture'),
                child: child!,
              ),
            ),
            home: Scaffold(
              body: HorusScheduleView(
                meetings: _meetings,
                onOpenCourse: (id) => opened = id,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (var day = 1; day <= 7; day++) {
        expect(find.byKey(ValueKey('schedule-day-$day')), findsOneWidget);
      }
      final today = find.byKey(
        ValueKey('schedule-day-${DateTime.now().weekday}'),
      );
      expect(
        find.descendant(of: today, matching: find.text(t.glass_ui.today)),
        findsOneWidget,
      );
      final saturday = find.byKey(const ValueKey('schedule-day-6'));
      await tester.scrollUntilVisible(
        saturday,
        150,
        scrollable: find
            .descendant(
              of: find.byType(ListView).first,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('Fixture lecture'), findsOneWidget);
      expect(find.text('Fixture section'), findsOneWidget);
      expect(find.text('09:00 – 10:30'), findsOneWidget);
      expect(find.text('Fixture room'), findsOneWidget);
      expect(find.text('Fixture group'), findsOneWidget);
      expect(find.text(t.schedule.empty_day), findsWidgets);
      expect(tester.takeException(), isNull);
      await _capture(tester, 'week-${width.toInt()}');
      final switcher = find.byKey(const ValueKey('schedule-week-cards-true'));
      await tester.scrollUntilVisible(
        switcher,
        -150,
        scrollable: find
            .descendant(
              of: find.byType(ListView).first,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(switcher);
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(switcher).selected, isTrue);
      expect(
        find.descendant(of: today, matching: find.text(t.glass_ui.today)),
        findsOneWidget,
      );
      final semantics = tester.ensureSemantics();
      expect(
        tester
            .getSemantics(switcher)
            .getSemanticsData()
            .hasAction(ui.SemanticsAction.tap),
        isTrue,
      );
      semantics.dispose();
      final firstTop = tester
          .getTopLeft(find.byKey(const ValueKey('schedule-day-6')))
          .dy;
      final secondTop = tester
          .getTopLeft(find.byKey(const ValueKey('schedule-day-7')))
          .dy;
      final thirdTop = tester
          .getTopLeft(find.byKey(const ValueKey('schedule-day-1')))
          .dy;
      if (width >= 1000) {
        expect(secondTop, closeTo(firstTop, 1));
        expect(thirdTop, closeTo(firstTop, 1));
      } else if (width >= 640 && scale == 1) {
        expect(secondTop, closeTo(firstTop, 1));
        expect(thirdTop, greaterThan(firstTop));
      } else {
        expect(secondTop, greaterThan(firstTop));
      }
      expect(find.text('Fixture lecture'), findsOneWidget);
      expect(find.text('Fixture section'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _capture(tester, 'cards-${width.toInt()}');
      await tester.scrollUntilVisible(
        find.text('Fixture lecture'),
        150,
        scrollable: find
            .descendant(
              of: find.byType(ListView).first,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(find.text('Fixture lecture'));
      expect(opened, 'lecture-course');
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
  testWidgets(
    'timetable stays header-free with only the approved display modes',
    (tester) async {
      await tester.runAsync(
        () =>
            LocaleSettings.setLocale(AppLocale.en, listenToDeviceLocale: false),
      );
      await tester.pumpWidget(
        TranslationProvider(
          child: ProviderScope(
            overrides: [
              studentScheduleProvider.overrideWith((ref) async => _meetings),
            ],
            child: MaterialApp(
              locale: const Locale('en'),
              supportedLocales: AppLocaleUtils.supportedLocales,
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              home: const DailyScheduleScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppBar), findsNothing);
      expect(find.byType(BackButton), findsNothing);
      expect(find.text(t.schedule.title), findsNothing);
      expect(find.byTooltip(t.navigation.university_scheduling), findsNothing);
      expect(find.byKey(const ValueKey('schedule-mode-true')), findsNothing);
      expect(find.byKey(const ValueKey('schedule-mode-false')), findsNothing);
      expect(find.byTooltip(t.glass_ui.previous_week), findsNothing);
      expect(find.byTooltip(t.glass_ui.next_week), findsNothing);
      expect(find.widgetWithText(TextButton, t.glass_ui.today), findsNothing);
      expect(find.byType(CalendarDatePicker), findsNothing);
      expect(find.byType(ChoiceChip), findsNWidgets(2));
      final fullWeek = find.byKey(const ValueKey('schedule-week-cards-false'));
      final cards = find.byKey(const ValueKey('schedule-week-cards-true'));
      final firstDay = find.byKey(const ValueKey('schedule-day-6'));
      expect(
        tester.getTopLeft(fullWeek).dy -
            tester.getTopLeft(find.byType(HorusScheduleView)).dy,
        lessThanOrEqualTo(32),
      );
      expect(
        tester.getTopLeft(firstDay).dy - tester.getBottomLeft(fullWeek).dy,
        lessThanOrEqualTo(32),
      );
      expect(find.byKey(const ValueKey('schedule-period-label')), findsNothing);
      await tester.tap(cards);
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(cards).selected, isTrue);
      await tester.tap(fullWeek);
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(fullWeek).selected, isTrue);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
