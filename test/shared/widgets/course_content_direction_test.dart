import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/shared/utils/content_direction.dart';

void main() {
  test('course text uses its language direction with a neutral fallback', () {
    expect(
      contentDirection('English course description.', TextDirection.rtl),
      TextDirection.ltr,
    );
    expect(
      contentDirection('وصف المقرر.', TextDirection.ltr),
      TextDirection.rtl,
    );
    expect(contentDirection('...', TextDirection.rtl), TextDirection.rtl);
  });
}
