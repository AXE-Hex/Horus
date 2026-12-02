import 'package:timeago/timeago.dart' as timeago;

bool _messagesRegistered = false;

/// Formats dates in the active product language without changing global locale.
String formatRelativeTime(
  DateTime date, {
  required String languageCode,
  DateTime? clock,
}) {
  if (!_messagesRegistered) {
    timeago.setLocaleMessages('ar', timeago.ArMessages());
    timeago.setLocaleMessages('de', timeago.DeMessages());
    timeago.setLocaleMessages('zh', timeago.ZhCnMessages());
    _messagesRegistered = true;
  }
  final locale = const {'en', 'ar', 'de', 'zh'}.contains(languageCode)
      ? languageCode
      : 'en';
  return timeago.format(date, locale: locale, clock: clock);
}
