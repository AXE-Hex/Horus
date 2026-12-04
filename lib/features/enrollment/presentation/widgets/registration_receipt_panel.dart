import 'package:horus/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:horus/features/enrollment/data/models/tuition_registration_receipt.dart';
import 'package:intl/intl.dart';

String registrationReceiptText(String key, String fallback) =>
    (t['registration_receipt.$key'] as String?) ?? fallback;

/// A submitted registration is a read-only receipt, not an editable draft.
/// Payment and final registration remain authoritative on the server.
class RegistrationReceiptPanel extends ConsumerWidget {
  const RegistrationReceiptPanel({
    super.key,
    required this.receipt,
    required this.status,
    required this.registered,
    required this.needsVerification,
    required this.semesterName,
    required this.error,
    required this.onRefresh,
    required this.isArabic,
    this.onChooseTimetable,
  });

  final TuitionRegistrationReceipt? receipt;
  final RegistrationConfirmationStatus? status;
  final bool registered, needsVerification, isArabic;
  final String semesterName;
  final String? error;
  final Future<void> Function() onRefresh;
  final Future<void> Function()? onChooseTimetable;

  String get _statusLabel {
    if (registered) {
      return t
          .ui
          .registration
          .your_registration_is_confirmed_and_locked_for_this_semester;
    }
    return switch (status) {
      RegistrationConfirmationStatus.pendingPayment =>
        t.ui.registration.awaiting_tuition_payment,
      RegistrationConfirmationStatus.paidPendingRegistration =>
        t.ui.registration.paid_registration_pending,
      RegistrationConfirmationStatus.paymentReview =>
        t.ui.registration.tuition_payment_under_review,
      RegistrationConfirmationStatus.holdExpired =>
        t.ui.registration.registration_hold_expired,
      RegistrationConfirmationStatus.registered =>
        t.ui.registration.registration_confirmed_and_locked,
      null => registrationReceiptText(
        'checking_request',
        t.ui.registration.registration_details_could_not_be_refreshed,
      ),
    };
  }

  String get _scheduleLabel {
    if (registered) {
      return registrationReceiptText(
        'schedule_confirmed',
        t.ui.registration.registration_confirmed_and_locked,
      );
    }
    if (needsVerification) {
      return registrationReceiptText(
        'checking_request',
        t.ui.registration.registration_details_could_not_be_refreshed,
      );
    }
    return switch (status) {
      RegistrationConfirmationStatus.pendingPayment => registrationReceiptText(
        'schedule_waiting_payment',
        t.ui.registration.awaiting_tuition_payment,
      ),
      RegistrationConfirmationStatus.paymentReview => registrationReceiptText(
        'schedule_payment_review',
        t.ui.registration.tuition_payment_under_review,
      ),
      RegistrationConfirmationStatus.paidPendingRegistration =>
        registrationReceiptText(
          'schedule_finalization',
          t.ui.registration.paid_registration_pending,
        ),
      RegistrationConfirmationStatus.holdExpired => registrationReceiptText(
        'schedule_hold_expired',
        t.ui.registration.registration_hold_expired,
      ),
      _ => _statusLabel,
    };
  }

  String _money(double value, String currency) =>
      '${NumberFormat.decimalPatternDigits(locale: t.$meta.locale.languageCode, decimalDigits: 2).format(value)} $currency';

  String _date(BuildContext context, DateTime value) {
    final local = value.toLocal();
    return '${MaterialLocalizations.of(context).formatMediumDate(local)} · '
        '${TimeOfDay.fromDateTime(local).format(context)}';
  }

  Widget _value(BuildContext context, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );

  Widget _panel(BuildContext context, String title, List<Widget> children) =>
      Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              ...children,
            ],
          ),
        ),
      );

  Widget _step(
    BuildContext context,
    String label,
    String description,
    IconData icon,
    bool complete,
  ) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: CircleAvatar(
      backgroundColor: complete
          ? Theme.of(context).colorScheme.primaryContainer
          : Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(icon),
    ),
    title: Text(label),
    subtitle: Text(description),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actor = ref.watch(authControllerProvider);
    final canReadInvoice = canAccessRouteForState('/invoices', actor);
    final data = receipt;
    final paymentReceived =
        registered ||
        status == RegistrationConfirmationStatus.paidPendingRegistration;
    final title = registered
        ? t.registration.registration_success
        : registrationReceiptText('request_submitted', t.registration.title);

    final statusPanel = _panel(context, title, [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            registered ? Icons.verified_outlined : Icons.lock_clock_outlined,
            size: 30,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Semantics(liveRegion: true, child: Text(_statusLabel)),
          ),
        ],
      ),
      const Divider(height: 28),
      _step(
        context,
        registrationReceiptText(
          'course_selection',
          t.ui.registration.choose_courses,
        ),
        needsVerification
            ? registrationReceiptText('checking_request', _statusLabel)
            : registrationReceiptText(
                'selection_locked',
                t.ui.registration.registration_confirmed_and_locked,
              ),
        needsVerification ? Icons.sync : Icons.check,
        !needsVerification,
      ),
      _step(
        context,
        t.invoices.title,
        paymentReceived ? t.invoices.paid : _statusLabel,
        paymentReceived ? Icons.check : Icons.receipt_long_outlined,
        paymentReceived,
      ),
      _step(
        context,
        registrationReceiptText(
          'timetable_selection',
          t.ui.registration.weekly_timetable,
        ),
        _scheduleLabel,
        registered ? Icons.check : Icons.lock_outline,
        registered,
      ),
      if (status == RegistrationConfirmationStatus.holdExpired)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            registrationReceiptText(
              'hold_help',
              t.ui.registration.registration_hold_expired,
            ),
          ),
        ),
      if (error != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      Wrap(
        spacing: AppSpacing.itemSpacing,
        runSpacing: AppSpacing.itemSpacing,
        children: [
          if (data?.scheduleSelectionRequired == true &&
              data?.invoiceStatus == 'paid' &&
              !registered &&
              onChooseTimetable != null)
            FilledButton.icon(
              onPressed: () => onChooseTimetable!(),
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text(
                registrationReceiptText(
                  'timetable_selection',
                  t.ui.registration.weekly_timetable,
                ),
              ),
            ),
          if (canReadInvoice && data?.invoiceId != null && !registered)
            FilledButton.icon(
              onPressed: () async {
                await context.push('/invoices');
                if (context.mounted) await onRefresh();
              },
              icon: const Icon(Icons.receipt_long_outlined),
              label: Text(
                registrationReceiptText('view_invoice', t.invoices.title),
              ),
            ),
          OutlinedButton.icon(
            onPressed: () => onRefresh(),
            icon: const Icon(Icons.refresh),
            label: Text(
              registrationReceiptText('check_status', t.shared.retry),
            ),
          ),
        ],
      ),
    ]);

    final detailsPanel = _panel(
      context,
      registrationReceiptText(
        'request_details',
        t.ui.registration.review_before_confirming,
      ),
      [
        _value(context, t.registration.semester, semesterName),
        if (data?.credits case final credits?)
          _value(context, t.registration.enrolled_credits, '$credits'),
        if (data?.groupName case final group?)
          _value(context, t.registration.group, group),
        if (data?.sectionName case final section?)
          _value(context, t.registration.section, section),
        if (data?.pricePerCredit case final price?)
          _value(
            context,
            registrationReceiptText('credit_price', t.invoices.amount),
            _money(price, data?.currency ?? ''),
          ),
        if (data?.amount case final amount?)
          _value(
            context,
            t.invoices.amount,
            _money(amount, data?.currency ?? ''),
          ),
        if (data?.submittedAt case final time?)
          _value(
            context,
            registrationReceiptText('submitted_at', t.invoices.date),
            _date(context, time),
          ),
        if (data?.holdExpiresAt case final expiry?)
          if (!paymentReceived && !registered)
            _value(
              context,
              registrationReceiptText('hold_expires', t.ui.registration.closes),
              _date(context, expiry),
            ),
        if (data?.courses.isNotEmpty == true) ...[
          const Divider(height: 24),
          Text(
            registrationReceiptText(
              'submitted_courses',
              t.ui.registration.choose_courses,
            ),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final course in data!.courses)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.menu_book_outlined),
              title: Text(
                isArabic ? course.nameAr ?? course.nameEn : course.nameEn,
              ),
              subtitle: Text(course.code),
              trailing: Text(
                t.ui.formats.credit_hours(value: course.credits.toString()),
              ),
            ),
        ],
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 780) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [statusPanel, detailsPanel],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: statusPanel),
            const SizedBox(width: AppSpacing.gridSpacing),
            Expanded(child: detailsPanel),
          ],
        );
      },
    );
  }
}
