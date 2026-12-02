import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:horus/core/i18n/strings.g.dart';

import 'app_exception.dart';

abstract final class AppErrorMapper {
  static AppException map(Object error) {
    if (error is AppException) return error;

    if (error is SocketException ||
        error is TimeoutException ||
        error is http.ClientException) {
      return MappedAppException(
        kind: AppErrorKind.network,
        code: 'NET-CONNECTION',
        message: _message(AppErrorKind.network),
        cause: error,
      );
    }

    if (error is AuthException) {
      final code = error.code?.toLowerCase();
      if (code == 'over_request_rate_limit' ||
          code == 'over_email_send_rate_limit' ||
          error.statusCode == '429') {
        return _mapped(AppErrorKind.rateLimited, 'AUTH-RATE-LIMIT', error);
      }
      if (code == 'weak_password') {
        return _mapped(AppErrorKind.validation, 'AUTH-WEAK-PASSWORD', error);
      }
      if (code == 'email_not_confirmed' ||
          code == 'invalid_credentials' ||
          error.statusCode == '401') {
        return _mapped(AppErrorKind.unauthorized, 'AUTH-UNAUTHORIZED', error);
      }
      if (code == 'user_banned' || error.statusCode == '403') {
        return _mapped(AppErrorKind.forbidden, 'AUTH-FORBIDDEN', error);
      }
      return _fromStatus(error.statusCode, 'AUTH', error);
    }

    if (error is PostgrestException) {
      final code = error.code ?? '';
      // maybeSingle failures in the current SDK can carry the HTTP status.
      if (code.length == 3 && int.tryParse(code) != null) {
        return _fromStatus(code, 'DB', error);
      }
      if (code == '42501') {
        return _mapped(AppErrorKind.forbidden, 'DB-DENIED', error);
      }
      if (code == 'PGRST116') {
        return _mapped(AppErrorKind.notFound, 'DB-NOT-FOUND', error);
      }
      if (code == '23505') {
        return _mapped(AppErrorKind.conflict, 'DB-CONFLICT', error);
      }
      if (code == '23503' || code == '23514' || code.startsWith('22')) {
        return _mapped(AppErrorKind.validation, 'DB-INVALID', error);
      }
      if (code == '57014') {
        return _mapped(AppErrorKind.network, 'DB-TIMEOUT', error);
      }
      if (code.startsWith('08')) {
        return _mapped(AppErrorKind.network, 'DB-CONNECTION', error);
      }
      if (code.startsWith('5')) {
        return _mapped(AppErrorKind.server, 'DB-SERVER', error);
      }
      return _mapped(AppErrorKind.unknown, 'DB-UNKNOWN', error);
    }

    if (error is StorageException) {
      return _fromStatus(error.statusCode, 'STORAGE', error);
    }

    return MappedAppException(
      kind: AppErrorKind.unknown,
      code: 'APP-UNKNOWN',
      message: _message(AppErrorKind.unknown),
      cause: error,
    );
  }

  static String safeMessage(Object error) => map(error).message;

  static MappedAppException _fromStatus(
    String? status,
    String prefix,
    Object cause,
  ) {
    final kind = switch (status) {
      '401' => AppErrorKind.unauthorized,
      '403' => AppErrorKind.forbidden,
      '404' => AppErrorKind.notFound,
      '409' => AppErrorKind.conflict,
      '413' || '422' => AppErrorKind.validation,
      '429' => AppErrorKind.rateLimited,
      '408' || '0' => AppErrorKind.network,
      final value when value != null && value.startsWith('5') =>
        AppErrorKind.server,
      _ => AppErrorKind.unknown,
    };
    return _mapped(kind, '$prefix-${status ?? 'UNKNOWN'}', cause);
  }

  static MappedAppException _mapped(
    AppErrorKind kind,
    String code,
    Object cause,
  ) => MappedAppException(
    kind: kind,
    code: code,
    message: _message(kind),
    cause: cause,
  );

  static String _message(AppErrorKind kind) =>
      t['resource_errors.${kind.name}'];
}
