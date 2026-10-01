import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/error/app_error_mapper.dart';
import 'package:horus/core/error/app_exception.dart';

enum AppAsyncPhase { loading, success, empty, recoverableError, forbidden }

class AppAsyncState<T> {
  const AppAsyncState._({required this.phase, this.value, this.failure});

  final AppAsyncPhase phase;
  final T? value;
  final AppException? failure;

  const AppAsyncState.loading() : this._(phase: AppAsyncPhase.loading);

  factory AppAsyncState.success(T value) =>
      AppAsyncState._(phase: AppAsyncPhase.success, value: value);

  factory AppAsyncState.empty(T value) =>
      AppAsyncState._(phase: AppAsyncPhase.empty, value: value);

  factory AppAsyncState.fromError(Object error) {
    final failure = AppErrorMapper.map(error);
    return AppAsyncState._(
      phase: failure.kind == AppErrorKind.forbidden
          ? AppAsyncPhase.forbidden
          : AppAsyncPhase.recoverableError,
      failure: failure,
    );
  }

  static AppAsyncState<T> fromRiverpod<T>(
    AsyncValue<T> state, {
    bool Function(T value)? isEmpty,
  }) {
    if (state.isLoading) return AppAsyncState<T>.loading();
    if (state.hasError) return AppAsyncState<T>.fromError(state.error!);
    final value = state.value;
    if (value == null) {
      return AppAsyncState<T>.fromError(
        const FormatException('Async data was unexpectedly null.'),
      );
    }
    return isEmpty?.call(value) == true
        ? AppAsyncState<T>.empty(value)
        : AppAsyncState<T>.success(value);
  }
}
