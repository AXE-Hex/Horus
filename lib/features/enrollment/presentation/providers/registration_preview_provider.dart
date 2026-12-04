import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/features/academic/presentation/providers/semester_provider.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:horus/features/enrollment/data/repositories/registration_repository.dart';

typedef RegistrationPreviewScope = ({
  AuthenticatedUiScope identity,
  String semesterId,
});

typedef RegistrationPreviewSelection = ({
  String semesterId,
  String? groupId,
  String? sectionId,
  String courseIdsKey,
});

class RegistrationPreviewState {
  const RegistrationPreviewState({
    this.status,
    this.timetable = const [],
    this.refreshing = false,
    this.backgroundRefresh = false,
    this.error,
  });

  final RegistrationWindowStatus? status;
  final List<Map<String, dynamic>> timetable;
  final bool refreshing;
  final bool backgroundRefresh;
  final Object? error;
}

final registrationPreviewProvider = NotifierProvider.autoDispose
    .family<
      RegistrationPreviewController,
      RegistrationPreviewState,
      RegistrationPreviewScope
    >(RegistrationPreviewController.new);

class RegistrationPreviewController extends Notifier<RegistrationPreviewState> {
  RegistrationPreviewController(this._scope);

  static const selectionDebounce = Duration(milliseconds: 220);
  static const _timetableCacheLifetime = Duration(seconds: 30);
  static const _timetableCacheLimit = 12;

  final RegistrationPreviewScope _scope;
  final _statusElapsed = Stopwatch();
  final _cacheAge = Stopwatch();
  final _statusRequests =
      <(String, String), Future<RegistrationWindowStatus>>{};
  final _timetableCache =
      <
        RegistrationPreviewSelection,
        ({Duration savedAt, List<Map<String, dynamic>> rows})
      >{};
  Timer? _debounce;
  int _revision = 0;
  RegistrationPreviewSelection? _timetableSelection;

  @override
  RegistrationPreviewState build() {
    _cacheAge.start();
    ref.onDispose(() {
      _debounce?.cancel();
      _timetableCache.clear();
      _statusRequests.clear();
    });
    return const RegistrationPreviewState();
  }

  DateTime? get estimatedServerNow =>
      state.status?.serverNow.add(_statusElapsed.elapsed);

  void initialize(
    RegistrationPreviewSelection selection,
    RegistrationWindowStatus status,
  ) {
    _debounce?.cancel();
    _revision++;
    _timetableCache.clear();
    _timetableSelection = selection;
    _setStatusClock();
    state = RegistrationPreviewState(status: status);
  }

  void schedule(RegistrationPreviewSelection selection) {
    final revision = _begin(selection);
    _debounce = Timer(selectionDebounce, () {
      unawaited(_load(selection, revision));
    });
  }

  Future<void> revalidate(
    RegistrationPreviewSelection selection, {
    bool forceTimetable = false,
  }) => _load(selection, _begin(selection), forceTimetable: forceTimetable);

  Future<void> revalidateWindow(
    RegistrationPreviewSelection selection, {
    bool reconcileTimetable = false,
  }) {
    // A previously failed preview needs a full retry; a window event must
    // never clear a timetable error without verifying that timetable.
    final statusOnly =
        !reconcileTimetable &&
        _timetableSelection == selection &&
        state.error == null &&
        !state.refreshing;
    return _load(
      selection,
      _begin(selection, background: true),
      statusOnly: statusOnly,
    );
  }

  int _begin(
    RegistrationPreviewSelection selection, {
    bool background = false,
  }) {
    _debounce?.cancel();
    final timetable = _timetableSelection == selection
        ? state.timetable
        : _cachedTimetable(selection) ?? const <Map<String, dynamic>>[];
    _timetableSelection = selection;
    state = RegistrationPreviewState(
      status: state.status,
      timetable: timetable,
      refreshing: true,
      backgroundRefresh: background,
    );
    return ++_revision;
  }

  bool _isCurrent(int revision) =>
      ref.mounted &&
      _revision == revision &&
      ref.read(authenticatedUiScopeProvider) == _scope.identity &&
      ref.read(currentSemesterProvider).value?.id == _scope.semesterId;

  Future<void> _load(
    RegistrationPreviewSelection selection,
    int revision, {
    bool forceTimetable = false,
    bool statusOnly = false,
  }) async {
    if (!_isCurrent(revision) || selection.semesterId != _scope.semesterId) {
      return;
    }
    final repository = ref.read(registrationRepositoryProvider);
    final ids = selection.courseIdsKey.isEmpty
        ? const <String>[]
        : selection.courseIdsKey.split(',');
    try {
      final status = await _readStatus(repository, selection, ids);
      if (!_isCurrent(revision)) return;
      _setStatusClock();
      if (statusOnly) {
        state = RegistrationPreviewState(
          status: status,
          timetable: state.timetable,
        );
        return;
      }
      state = RegistrationPreviewState(
        status: status,
        timetable: state.timetable,
        refreshing: true,
        backgroundRefresh: state.backgroundRefresh,
      );
      final group = selection.groupId;
      final section = selection.sectionId;
      var timetable = forceTimetable ? null : _cachedTimetable(selection);
      if (group == null || section == null || ids.isEmpty) {
        timetable = const [];
      } else if (timetable == null) {
        final rows = status.courseFirstRegistration
            ? await repository.fetchPaidRegistrationTimetable(
                semesterId: selection.semesterId,
                groupId: group,
                sectionId: section,
              )
            : await repository.fetchSelectedTimetable(
                semesterId: selection.semesterId,
                groupId: group,
                sectionId: section,
                courseIds: ids,
              );
        if (!_isCurrent(revision)) return;
        timetable = List.unmodifiable(
          rows.map(Map<String, dynamic>.unmodifiable),
        );
        _cacheTimetable(selection, timetable);
      }
      if (!_isCurrent(revision)) return;
      state = RegistrationPreviewState(status: status, timetable: timetable);
    } catch (error) {
      if (!_isCurrent(revision)) return;
      final denied =
          error is AppException &&
          (error.kind == AppErrorKind.unauthorized ||
              error.kind == AppErrorKind.forbidden);
      if (denied) _timetableCache.clear();
      state = RegistrationPreviewState(
        status: denied ? null : state.status,
        timetable: denied ? const [] : state.timetable,
        error: error,
      );
    }
  }

  Future<RegistrationWindowStatus> _readStatus(
    RegistrationRepository repository,
    RegistrationPreviewSelection selection,
    List<String> ids,
  ) async {
    final key = (selection.semesterId, selection.courseIdsKey);
    final request = _statusRequests.putIfAbsent(
      key,
      () => repository.fetchMyRegistrationStatus(
        selection.semesterId,
        courseIds: ids,
      ),
    );
    try {
      return await request;
    } finally {
      if (identical(_statusRequests[key], request)) _statusRequests.remove(key);
    }
  }

  List<Map<String, dynamic>>? _cachedTimetable(
    RegistrationPreviewSelection selection,
  ) {
    final entry = _timetableCache.remove(selection);
    if (entry == null ||
        _cacheAge.elapsed - entry.savedAt >= _timetableCacheLifetime) {
      return null;
    }
    _timetableCache[selection] = entry;
    return entry.rows;
  }

  void _cacheTimetable(
    RegistrationPreviewSelection selection,
    List<Map<String, dynamic>> rows,
  ) {
    _timetableCache.remove(selection);
    if (_timetableCache.length >= _timetableCacheLimit) {
      _timetableCache.remove(_timetableCache.keys.first);
    }
    _timetableCache[selection] = (savedAt: _cacheAge.elapsed, rows: rows);
  }

  void _setStatusClock() => _statusElapsed
    ..reset()
    ..start();
}
