import 'package:horus/core/i18n/strings.g.dart';
import 'package:intl/intl.dart';

String formatInvoiceAmount(double amount) => t.ui.formats.invoice_amount(
  value: NumberFormat.decimalPatternDigits(
    locale: t.$meta.locale.languageCode,
    decimalDigits: 2,
  ).format(amount),
);
