import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/presentation/widgets/horus_schedule_view.dart';
import 'package:horus/features/academic/presentation/widgets/schedule_presentation.dart';

void main() {
  test(
    'personal reference entries require the verified owner and cannot open a course',
    () {
      final row = <String, dynamic>{
        'id': 'reference-1',
        'display_kind': 'printed_lecture',
        'actual_instructor_id': 'owner',
        'actual_instructor_name': 'Assigned professor',
        'day': 'saturday',
        'start_time': '12:45:00',
        'end_time': '14:15:00',
        'course_name_en': 'Cryptography (Printed timetable)',
        'course_name_ar': 'التشفير (الجدول الورقي)',
        'section_name': 'GA Cyber',
        'building': 'A',
        'room': '201',
      };
      expect(
        StudentScheduleRecord.fromPersonalReference(
          row,
          verifiedStaffViewerId: 'different-user',
        ),
        isNull,
      );
      final lecture = StudentScheduleRecord.fromPersonalReference(
        row,
        verifiedStaffViewerId: 'owner',
      )!;
      expect(lecture.isPersonalReference, isTrue);
      expect(lecture.canOpenCourse, isFalse);
      expect(lecture.courseId, isEmpty);
      expect(lecture.isSupervision, isFalse);
      expect(lecture.actualInstructorName, 'Assigned professor');
      final hours = StudentScheduleRecord.fromPersonalReference({
        ...row,
        'display_kind': 'office_hours',
      }, verifiedStaffViewerId: 'owner')!;
      expect(hours.isOfficeHours, isTrue);
      expect(hours.canOpenCourse, isFalse);
      expect(hours.isSupervision, isFalse);
    },
  );

  test('session instructor never falls back to course owner or supervisor', () {
    final row = <String, dynamic>{
      'id': 'session',
      'course_id': 'course',
      'day': 'sunday',
      'start_time': '09:30:00',
      'end_time': '11:00:00',
      'courses': {
        'name_en': 'Course',
        'professor': {'full_name': 'Course owner'},
      },
      'assigned_professor': {'full_name': 'Assigned professor'},
      'teaching_assistant': {'full_name': 'Assigned assistant'},
    };
    for (final type in ['lab', 'tutorial']) {
      expect(
        StudentScheduleRecord.fromJson({
          ...row,
          'schedule_type': type,
        }).actualInstructorName,
        'Assigned assistant',
      );
      expect(
        StudentScheduleRecord.fromJson({
          ...row,
          'schedule_type': type,
          'teaching_assistant': null,
        }).actualInstructorName,
        isNull,
      );
    }
    for (final type in ['lecture', 'online']) {
      expect(
        StudentScheduleRecord.fromJson({
          ...row,
          'schedule_type': type,
        }).actualInstructorName,
        'Assigned professor',
      );
      expect(
        StudentScheduleRecord.fromJson({
          ...row,
          'schedule_type': type,
          'assigned_professor': null,
        }).actualInstructorName,
        isNull,
      );
    }
  });

  test('raw designation is never a viewer authorization', () {
    final row = {
      'id': 'practical',
      'course_id': 'course-1',
      'day': 'sunday',
      'start_time': '09:30:00',
      'end_time': '11:00:00',
      'schedule_type': 'lab',
      'is_supervision': true,
      'relation': 'supervision',
      'supervisor_id': 'assigned-professor',
    };
    expect(StudentScheduleRecord.fromJson(row).isSupervision, isFalse);
    for (final viewer in ['student', 'assistant', 'other-professor', 'dean']) {
      expect(
        StudentScheduleRecord.fromJson(
          row,
          verifiedStaffViewerId: viewer,
        ).isSupervision,
        isFalse,
      );
    }
    expect(
      StudentScheduleRecord.fromJson(
        row,
        verifiedStaffViewerId: 'assigned-professor',
      ).isSupervision,
      isTrue,
    );
    expect(
      StudentScheduleRecord.fromJson({
        ...row,
        'relation': 'teaching',
      }, verifiedStaffViewerId: 'assigned-professor').isSupervision,
      isFalse,
    );
  });

  const sessionTypes = {
    ScheduleType.lecture: 'محاضرة',
    ScheduleType.lab: 'معمل',
    ScheduleType.tutorial: 'سكشن',
  };

  for (final type in sessionTypes.entries) {
    testWidgets(
      '${type.key.name} keeps its Arabic type in both timetable modes',
      (tester) async {
        await tester.runAsync(
          () => LocaleSettings.setLocale(
            AppLocale.ar,
            listenToDeviceLocale: false,
          ),
        );
        final semantics = tester.ensureSemantics();
        tester.view.physicalSize = const Size(320, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: AppLocaleUtils.supportedLocales,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: AppTheme.darkTheme,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(2)),
              child: child!,
            ),
            home: Scaffold(
              body: HorusScheduleView(
                meetings: [
                  _meeting(type.key, isSupervision: false),
                  _meeting(type.key, isSupervision: true),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        void verify() {
          expect(find.text(type.value), findsOneWidget);
          expect(find.text('إشراف'), findsOneWidget);
          expect(find.bySemanticsLabel('إشراف'), findsOneWidget);
          final badge = find.byType(ScheduleSupervisionBadge);
          expect(Directionality.of(tester.element(badge)), TextDirection.rtl);
          expect(Theme.of(tester.element(badge)).brightness, Brightness.dark);
          final surface = tester.widget<Container>(
            find.descendant(of: badge, matching: find.byType(Container)).first,
          );
          final background = (surface.decoration! as BoxDecoration).color!;
          final foreground = tester
              .widget<Text>(find.text('إشراف'))
              .style!
              .color!;
          final luminances = [
            background.computeLuminance(),
            foreground.computeLuminance(),
          ]..sort();
          expect(
            (luminances.last + .05) / (luminances.first + .05),
            greaterThan(4.5),
          );
          expect(tester.takeException(), isNull);
        }

        expect(find.text(type.value), findsOneWidget);
        expect(find.byType(ScheduleSupervisionBadge), findsNothing);
        await tester.tap(
          find.byKey(const ValueKey('schedule-personal-supervision')),
        );
        await tester.pumpAndSettle();
        verify();
        await tester.tap(
          find.byKey(const ValueKey('schedule-week-cards-true')),
        );
        await tester.pumpAndSettle();
        verify();
        await tester.tap(
          find.byKey(const ValueKey('schedule-personal-teaching')),
        );
        await tester.pumpAndSettle();
        expect(find.text(type.value), findsOneWidget);
        expect(find.byType(ScheduleSupervisionBadge), findsNothing);
        semantics.dispose();
      },
    );
  }
}

StudentScheduleRecord _meeting(
  ScheduleType type, {
  required bool isSupervision,
}) => StudentScheduleRecord.fromJson({
  'id': 'session-$isSupervision',
  'course_id': 'course-1',
  'day': 'saturday',
  'start_time': isSupervision ? '10:00:00' : '08:00:00',
  'end_time': isSupervision ? '11:00:00' : '09:00:00',
  'schedule_type': type.name,
  'is_supervision': isSupervision,
  'relation': isSupervision ? 'supervision' : 'teaching',
  'supervisor_id': 'assigned-professor',
  'courses': {
    'name_en': 'Data integrity and authentication',
    'name_ar': 'سلامة البيانات والمصادقة',
  },
}, verifiedStaffViewerId: 'assigned-professor');
