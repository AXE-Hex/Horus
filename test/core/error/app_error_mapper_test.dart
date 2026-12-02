import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:horus/core/error/app_error_mapper.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test(
    'mapped errors use the selected locale without exposing details',
    () async {
      addTearDown(() => LocaleSettings.setLocale(AppLocale.en));
      const error = PostgrestException(
        message: 'private SQL details',
        code: '42501',
      );

      await LocaleSettings.setLocale(AppLocale.en);
      final english = AppErrorMapper.map(error);
      expect(
        english.message,
        'You do not have permission to complete this action.',
      );

      await LocaleSettings.setLocale(AppLocale.ar);
      final arabic = AppErrorMapper.map(error);
      expect(arabic.message, isNot(english.message));
      expect(arabic.message, isNot(contains('private SQL details')));
      expect(arabic.kind, english.kind);
      expect(arabic.code, english.code);
      expect(arabic.cause, same(error));
    },
  );

  test(
    'normalizes authorization and missing-row errors without raw details',
    () {
      final forbidden = AppErrorMapper.map(
        const PostgrestException(
          message: 'raw internal policy details',
          code: '42501',
          details: 'secret SQL data',
        ),
      );
      expect(forbidden.kind, AppErrorKind.forbidden);
      expect(forbidden.message, isNot(contains('raw internal')));
      expect(forbidden.toString(), isNot(contains('secret SQL')));

      expect(
        AppErrorMapper.map(
          const PostgrestException(message: 'missing', code: 'PGRST116'),
        ).kind,
        AppErrorKind.notFound,
      );
    },
  );

  test(
    'constant exceptions localize defaults and preserve custom messages',
    () async {
      addTearDown(() => LocaleSettings.setLocale(AppLocale.en));
      const network = NetworkException(code: 'TEST');
      const system = SystemException(code: 'TEST');
      const custom = SystemException(code: 'CUSTOM', message: 'Custom message');
      await LocaleSettings.setLocale(AppLocale.en);
      final englishNetwork = network.message;
      final englishSystem = system.message;
      expect(
        englishNetwork,
        'A network error occurred. Check your connection and try again.',
      );
      expect(englishSystem, 'Something went wrong. Please try again.');
      await LocaleSettings.setLocale(AppLocale.ar);
      expect(network.message, isNot(englishNetwork));
      expect(system.message, isNot(englishSystem));
      expect(custom.message, 'Custom message');
    },
  );

  test('normalizes Supabase Auth, Storage and network failures', () {
    expect(
      AppErrorMapper.map(
        const AuthException('private auth response', statusCode: '401'),
      ).kind,
      AppErrorKind.unauthorized,
    );
    expect(
      AppErrorMapper.map(
        const AuthException('rate response', statusCode: '429'),
      ).kind,
      AppErrorKind.rateLimited,
    );
    expect(
      AppErrorMapper.map(
        const StorageException('storage internals', statusCode: '403'),
      ).kind,
      AppErrorKind.forbidden,
    );
    expect(
      AppErrorMapper.map(const SocketException('private endpoint')).kind,
      AppErrorKind.network,
    );
  });

  test(
    'HTTP transport failures remain actionable without exposing private URLs',
    () {
      final failure = http.ClientException(
        'private transport diagnostics',
        Uri.parse('https://private.invalid/secret-path'),
      );
      final mapped = AppErrorMapper.map(failure);
      expect(mapped.kind, AppErrorKind.network);
      expect(mapped.cause, same(failure));
      expect(mapped.message, t.resource_errors.network);
      expect(mapped.message, isNot(contains('private')));
      expect(mapped.toString(), isNot(contains('secret-path')));
    },
  );

  for (final scenario in [
    ('401', AppErrorKind.unauthorized),
    ('403', AppErrorKind.forbidden),
    ('429', AppErrorKind.rateLimited),
    ('500', AppErrorKind.server),
  ]) {
    test(
      'SDK HTTP fallback ${scenario.$1} retains its safe error category',
      () {
        final sdkError = PostgrestException(
          code: scenario.$1,
          message: 'private response body',
        );
        final failure = AppErrorMapper.map(sdkError);
        expect(failure.kind, scenario.$2);
        expect(failure.cause, same(sdkError));
        expect(failure.message, isNot(contains('private response')));
      },
    );
  }

  test('validation and conflict SQLSTATEs are semantic', () {
    expect(
      AppErrorMapper.map(
        const PostgrestException(message: 'raw', code: '23514'),
      ).kind,
      AppErrorKind.validation,
    );
    expect(
      AppErrorMapper.map(
        const PostgrestException(message: 'raw', code: '23505'),
      ).kind,
      AppErrorKind.conflict,
    );
  });
}
