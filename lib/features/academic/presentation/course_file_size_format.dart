import 'package:horus/core/i18n/strings.g.dart';
import 'package:intl/intl.dart';

String? formatCourseFileSize(int? bytes) {
  if (bytes == null || bytes < 0) return null;

  const bytesPerKibibyte = 1024;
  final number = NumberFormat.decimalPattern(t.$meta.locale.languageCode);
  if (bytes < bytesPerKibibyte) {
    return t.ui.formats.file_size_bytes(value: number.format(bytes));
  }
  number.maximumFractionDigits = 1;
  return t.ui.formats.file_size_kibibytes(
    value: number.format(bytes / bytesPerKibibyte),
  );
}
