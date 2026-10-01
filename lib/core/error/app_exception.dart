enum AppErrorKind {
  unauthorized,
  forbidden,
  notFound,
  validation,
  conflict,
  network,
  rateLimited,
  server,
  unknown,
}

abstract class AppException implements Exception {
  final AppErrorKind kind;
  final String code;
  final String message;

  /// Technical cause is retained for diagnostics only and must not be rendered.
  final Object? cause;

  const AppException({
    required this.kind,
    required this.code,
    required this.message,
    this.cause,
  });

  @override
  String toString() => 'AppException(${kind.name}, $code)';
}

class SecurityException extends AppException {
  const SecurityException({
    required String code,
    required super.message,
    super.cause,
  }) : super(kind: AppErrorKind.forbidden, code: 'SEC-$code');
}

class NetworkException extends AppException {
  const NetworkException({
    required String code,
    super.message =
        'A network error occurred. Check your connection and try again.',
    super.cause,
  }) : super(kind: AppErrorKind.network, code: 'NET-$code');
}

class ValidationException extends AppException {
  const ValidationException({
    required String code,
    required super.message,
    super.cause,
  }) : super(kind: AppErrorKind.validation, code: 'DAT-$code');
}

class SystemException extends AppException {
  const SystemException({
    required String code,
    super.message = 'Something went wrong. Please try again.',
    super.cause,
  }) : super(kind: AppErrorKind.unknown, code: 'SYS-$code');
}

class MappedAppException extends AppException {
  const MappedAppException({
    required super.kind,
    required super.code,
    required super.message,
    super.cause,
  });
}
