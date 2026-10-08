import 'dart:convert';

/// Client guidance for the policy in supabase/config.toml; Auth remains authoritative.
abstract final class PasswordPolicy {
  static const minimumLength = 12;
  static const _symbols = r'''!@#$%^&*()_+-=[]{};'\:"|<>?,./`~''';

  static bool accepts(String password) =>
      utf8.encode(password).length >= minimumLength &&
      RegExp(r'[a-z]').hasMatch(password) &&
      RegExp(r'[A-Z]').hasMatch(password) &&
      RegExp(r'[0-9]').hasMatch(password) &&
      password.runes.any(
        (rune) => _symbols.contains(String.fromCharCode(rune)),
      );
}
