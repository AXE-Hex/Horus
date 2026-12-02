import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/i18n/relative_time.dart';

void main() {
  test(
    'relative dates honor each supported language without global locale leakage',
    () {
      final now = DateTime.utc(2026, 11, 11);
      final before = now.subtract(const Duration(days: 14));
      final values = <String, String>{
        for (final lang in ['en', 'ar', 'de', 'zh'])
          lang: formatRelativeTime(before, languageCode: lang, clock: now),
      };
      expect(values['en'], contains('days'));
      expect(values['ar'], matches(RegExp(r'[\u0600-\u06ff]')));
      expect(values['de'], contains('Tagen'));
      expect(values['zh'], matches(RegExp(r'[\u4e00-\u9fff]')));
      expect(
        formatRelativeTime(before, languageCode: 'en', clock: now),
        values['en'],
      );
    },
  );
}
