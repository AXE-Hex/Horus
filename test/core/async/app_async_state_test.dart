import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/async/app_async_state.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('maps loading, success, empty and recoverable errors', () {
    expect(
      AppAsyncState.fromRiverpod<int>(const AsyncLoading()).phase,
      AppAsyncPhase.loading,
    );
    expect(
      AppAsyncState.fromRiverpod<int>(const AsyncData(7)).phase,
      AppAsyncPhase.success,
    );
    expect(
      AppAsyncState.fromRiverpod<List<int>>(
        const AsyncData(<int>[]),
        isEmpty: (value) => value.isEmpty,
      ).phase,
      AppAsyncPhase.empty,
    );
    final error = AppAsyncState.fromRiverpod<int>(
      AsyncError(
        const PostgrestException(message: 'private error', code: '42501'),
        StackTrace.current,
      ),
    );
    expect(error.phase, AppAsyncPhase.forbidden);
    expect(error.failure!.message, isNot(contains('private error')));
  });

  test('direct failure factory preserves semantic validation category', () {
    final state = AppAsyncState<int>.fromError(
      const ValidationException(code: 'FORM', message: 'Check the form.'),
    );
    expect(state.phase, AppAsyncPhase.recoverableError);
    expect(state.failure!.kind, AppErrorKind.validation);
  });
}
