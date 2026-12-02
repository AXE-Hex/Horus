import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/data/db_row.dart';
import 'package:horus/features/enrollment/data/models/invoice_models.dart';

void main() {
  test('fractional or non-finite quantities never become integer counts', () {
    for (final quantity in [
      1.5,
      -.5,
      double.nan,
      double.infinity,
      -double.infinity,
      1e30,
    ]) {
      final row = DbRow({'capacity': quantity}, context: 'course_sections');
      for (final read in <int? Function()>[
        () => row.requiredInt('capacity'),
        () => row.intOr('capacity', 50),
        () => row.optionalInt('capacity'),
      ]) {
        expect(
          read,
          throwsA(
            isA<FormatException>().having(
              (error) => error.message,
              'context',
              contains('course_sections.capacity'),
            ),
          ),
          reason: 'Rejected rather than truncated/defaulted: $quantity',
        );
      }
    }
    final integral = DbRow({'capacity': 12.0});
    expect(integral.requiredInt('capacity'), 12);
    expect(DbRow({}).optionalInt('capacity'), isNull);
    expect(DbRow({}).intOr('capacity', 50), 50);
  });

  test(
    'non-finite invoice amounts fail typed mapping rather than reaching the UI',
    () {
      final invoice = {
        'id': 'invoice',
        'student_id': 'student',
        'description': 'Tuition',
        'currency': 'EGP',
        'created_at': '2026-01-01T00:00:00Z',
        'status': 'unpaid',
      };
      for (final amount in [double.nan, double.infinity, -double.infinity]) {
        expect(
          () => Invoice.fromJson({...invoice, 'amount': amount}),
          throwsFormatException,
        );
        final row = DbRow({'amount': amount});
        expect(() => row.doubleOr('amount', 0), throwsFormatException);
        expect(() => row.optionalDouble('amount'), throwsFormatException);
      }
      expect(Invoice.fromJson({...invoice, 'amount': 12.5}).amount, 12.5);
    },
  );
}
