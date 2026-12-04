import 'package:horus/core/data/db_row.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';

class TuitionRegistrationCourse {
  TuitionRegistrationCourse.fromRow(DbRow row)
    : id = row.requiredString('id'),
      code = row.requiredString('code'),
      nameEn = row.requiredString('name_en'),
      nameAr = row.optionalString('name_ar'),
      credits = row.requiredInt('credit_hours');

  final String id, code, nameEn;
  final String? nameAr;
  final int credits;
}

class TuitionRegistrationReceipt {
  TuitionRegistrationReceipt.fromRow(DbRow row)
    : status = RegistrationConfirmationStatus.fromWire(
        row.requiredString('status'),
      ),
      scheduleSelectionRequired = row.boolOr(
        'schedule_selection_required',
        false,
      ),
      orderId = row.optionalString('order_id'),
      invoiceId = row.optionalString('invoice_id'),
      invoiceStatus = row.optionalString('invoice_status'),
      groupName = row.optionalString('group_name'),
      sectionName = row.optionalString('section_name'),
      credits = row.optionalInt('credits'),
      amount = row.optionalDouble('amount'),
      pricePerCredit = row.optionalDouble('price_per_credit'),
      currency = row.optionalString('currency'),
      submittedAt = row.optionalDateTime('submitted_at'),
      holdExpiresAt = row.optionalDateTime('hold_expires_at'),
      courses = List.unmodifiable(
        row.rowsOrEmpty('courses').map(TuitionRegistrationCourse.fromRow),
      );

  final RegistrationConfirmationStatus status;
  final bool scheduleSelectionRequired;
  final String? orderId,
      invoiceId,
      invoiceStatus,
      groupName,
      sectionName,
      currency;
  final int? credits;
  final double? amount, pricePerCredit;
  final DateTime? submittedAt, holdExpiresAt;
  final List<TuitionRegistrationCourse> courses;

  // Any existing order, including an expired hold, requires reconciliation
  // rather than creating a second registration request.
  bool get registrationConfirmed =>
      status == RegistrationConfirmationStatus.registered;
}
