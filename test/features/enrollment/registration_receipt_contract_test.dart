import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/data/db_row.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/academic/academic.dart'
    show ScheduleSupervisionBadge;
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:horus/features/enrollment/data/models/tuition_registration_receipt.dart';
import 'package:horus/features/enrollment/presentation/widgets/registration_weekly_preview.dart';

void main() {
  test(
    'receipt preserves authoritative totals, course identities and status',
    () {
      final receipt = TuitionRegistrationReceipt.fromRow(
        DbRow({
          'status': 'pending_payment',
          'invoice_id': 'invoice',
          'credits': 12,
          'amount': 36000,
          'price_per_credit': 3000,
          'currency': 'EGP',
          'group_name': 'B',
          'section_name': 'B3',
          'courses': [
            {
              'id': 'course',
              'code': 'CS101',
              'name_en': 'Course',
              'credit_hours': 3,
            },
          ],
        }),
      );
      expect(receipt.status, RegistrationConfirmationStatus.pendingPayment);
      expect(receipt.registrationConfirmed, isFalse);
      expect(receipt.amount, 36000);
      expect(receipt.credits, 12);
      expect(receipt.sectionName, 'B3');
      expect(receipt.courses.single.code, 'CS101');
    },
  );

  test('paid course-first receipt awaits explicit schedule choice', () {
    final receipt = TuitionRegistrationReceipt.fromRow(
      DbRow({
        'status': 'paid_pending_registration',
        'invoice_status': 'paid',
        'schedule_selection_required': true,
        'credits': 12,
        'amount': 36000,
        'courses': [
          {
            'id': 'course',
            'code': 'CS101',
            'name_en': 'Course',
            'credit_hours': 3,
          },
        ],
      }),
    );
    expect(receipt.scheduleSelectionRequired, isTrue);
    expect(receipt.registrationConfirmed, isFalse);
    expect(receipt.groupName, isNull);
    expect(receipt.sectionName, isNull);
    expect(receipt.courses.single.id, 'course');
  });

  test('older receipts do not advertise manual schedule selection', () {
    final receipt = TuitionRegistrationReceipt.fromRow(
      DbRow({
        'status': 'registered',
        'invoice_status': 'paid',
        'group_name': 'B',
        'section_name': 'B3',
      }),
    );
    expect(receipt.scheduleSelectionRequired, isFalse);
    expect(receipt.registrationConfirmed, isTrue);
  });

  test('course-first workflow requires explicit server capability', () {
    final json = <String, dynamic>{
      'semester_id': 'term',
      'server_now': '2026-12-02T00:00:00Z',
      'status': 'open',
    };
    expect(
      RegistrationWindowStatus.fromJson(json).courseFirstRegistration,
      isFalse,
    );
    expect(
      RegistrationWindowStatus.fromJson({
        ...json,
        'course_first_registration': true,
      }).courseFirstRegistration,
      isTrue,
    );
  });

  testWidgets('paid student preview ignores raw supervision designation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 950);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            child: RegistrationWeeklyPreview(
              isArabic: false,
              rows: [
                {
                  'day': 'sunday',
                  'start_time': '09:30',
                  'end_time': '10:00',
                  'schedule_type': 'lecture',
                  'is_supervision': true,
                  'assigned_professor': {'full_name': 'Actual lecturer'},
                  'teaching_assistant': {'full_name': 'Wrong assistant'},
                  'course': {
                    'name_en': 'Lecture',
                    'professor': {'full_name': 'Course owner'},
                  },
                },
                {
                  'day': 'sunday',
                  'start_time': '10:00',
                  'end_time': '10:30',
                  'schedule_type': 'lab',
                  'is_supervision': false,
                  'assigned_professor': {'full_name': 'Wrong supervisor'},
                  'teaching_assistant': {'full_name': 'Actual assistant'},
                },
                {
                  'day': 'sunday',
                  'start_time': '10:30',
                  'end_time': '11:00',
                  'schedule_type': 'tutorial',
                  'assigned_professor': {'full_name': 'Wrong fallback'},
                },
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ScheduleSupervisionBadge), findsNothing);
    expect(find.text(t.schedule.supervision), findsNothing);
    expect(find.text(t.schedule.type_lecture), findsOneWidget);
    expect(find.textContaining('Actual lecturer'), findsOneWidget);
    expect(find.textContaining('Actual assistant'), findsOneWidget);
    for (final name in [
      'Wrong assistant',
      'Course owner',
      'Wrong supervisor',
      'Wrong fallback',
    ]) {
      expect(find.textContaining(name), findsNothing);
    }
    expect(tester.takeException(), isNull);
  });

  test('weekly preview uses academic day order and chronological slots', () {
    final groups = RegistrationWeeklyPreview.groupByDay([
      {'day': 'tuesday', 'start_time': '11:00'},
      {'day': 'sunday', 'start_time': '11:00'},
      {'day': 'sunday', 'start_time': '09:30'},
    ]);
    expect(groups.keys.toList(), ['sunday', 'tuesday']);
    expect(groups['sunday']!.first['start_time'], '09:30');
  });
}
