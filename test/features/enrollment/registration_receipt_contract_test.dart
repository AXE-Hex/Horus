import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/data/db_row.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:horus/features/enrollment/data/models/tuition_registration_receipt.dart';
import 'package:horus/features/enrollment/presentation/widgets/registration_weekly_preview.dart';

void main() {
  test('receipt preserves authoritative totals, course identities and status', () {
    final receipt = TuitionRegistrationReceipt.fromRow(DbRow({
      'status': 'pending_payment',
      'invoice_id': 'invoice',
      'credits': 12,
      'amount': 36000,
      'price_per_credit': 3000,
      'currency': 'EGP',
      'group_name': 'B',
      'section_name': 'B3',
      'courses': [
        {'id': 'course', 'code': 'CS101', 'name_en': 'Course', 'credit_hours': 3},
      ],
    }));
    expect(receipt.status, RegistrationConfirmationStatus.pendingPayment);
    expect(receipt.registrationConfirmed, isFalse);
    expect(receipt.amount, 36000);
    expect(receipt.credits, 12);
    expect(receipt.sectionName, 'B3');
    expect(receipt.courses.single.code, 'CS101');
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
