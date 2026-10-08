import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/password_policy.dart';

void main() {
  // Boundary cases: empty, 11/12 bytes, missing character class, Unicode,
  // whitespace/unsupported symbol, and every symbol accepted by Supabase Auth.
  test('new passwords require the local Auth length and character classes', () {
    for (final password in [
      '',
      'Abcdefghi1!',
      'abcdefghij1!',
      'ABCDEFGHIJ1!',
      'Abcdefghijk!',
      'Abcdefghijk1',
      'Abcdefghi12 ',
      'Abcdefghi12😀',
    ]) {
      expect(PasswordPolicy.accepts(password), isFalse, reason: password);
    }
    for (final password in ['Abcdefghij1!', ' Abcdefghij1!', 'Aa1!عععع']) {
      expect(PasswordPolicy.accepts(password), isTrue, reason: password);
    }
    const symbols = r'''!@#$%^&*()_+-=[]{};'\:"|<>?,./`~''';
    for (final symbol in symbols.split('')) {
      expect(PasswordPolicy.accepts('Abcdefghij1$symbol'), isTrue);
    }
  });

  test('client guidance stays aligned with the checked-in Auth policy', () {
    final config = File('supabase/config.toml').readAsStringSync();
    final minimum = RegExp(
      r'^minimum_password_length\s*=\s*(\d+)',
      multiLine: true,
    ).firstMatch(config);
    expect(minimum, isNotNull);
    expect(PasswordPolicy.minimumLength, int.parse(minimum!.group(1)!));
    expect(
      config,
      contains('password_requirements = "lower_upper_letters_digits_symbols"'),
    );
  });
}
