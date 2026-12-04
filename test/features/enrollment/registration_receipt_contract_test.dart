import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/data/db_row.dart';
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
