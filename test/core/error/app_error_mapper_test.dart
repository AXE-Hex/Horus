import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/error/app_error_mapper.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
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
