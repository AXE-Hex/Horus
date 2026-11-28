import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_video_repository.dart';

typedef AcademicDraftVideoDestination = ({String courseId, String folderId});
typedef AcademicDraftVideoTransfer = ({
  AcademicDraftVideoUpload upload,
  double? progress,
  bool active,
});

final academicDraftVideoTransfersProvider =
    NotifierProvider.autoDispose<
      AcademicDraftVideoTransfers,
      Map<AcademicDraftVideoDestination, AcademicDraftVideoTransfer>
    >(AcademicDraftVideoTransfers.new);

/// Keeps the picked file and its resumable transfer in memory for this
/// authenticated UI scope. No file handles or upload URLs are persisted.
class AcademicDraftVideoTransfers
    extends
        Notifier<
          Map<AcademicDraftVideoDestination, AcademicDraftVideoTransfer>
        > {
  void Function()? _releaseRetention;
  ProviderSubscription<AuthenticatedUiScope>? _scopeSubscription;

  @override
  Map<AcademicDraftVideoDestination, AcademicDraftVideoTransfer> build() {
    ref.onDispose(_stopRetaining);
    return const {};
  }

  bool begin(AuthenticatedUiScope scope, AcademicDraftVideoUpload upload) {
    if (scope.userId != upload.owner ||
        ref.read(authenticatedUiScopeProvider) != scope) {
      return false;
    }
    final destination = _destination(upload);
    final current = state[destination];
    if (current != null &&
        (current.active || !identical(current.upload, upload))) {
      return false;
    }
    if (_releaseRetention == null) {
      _releaseRetention = ref.keepAlive().close;
      // Container subscription stays active when the last dialog closes.
      _scopeSubscription = ref.container.listen(authenticatedUiScopeProvider, (
        _,
        next,
      ) {
        if (next != scope) {
          state = const {};
          _stopRetaining();
        }
      });
    }
    _store(destination, (
      upload: upload,
      progress: current?.progress,
      active: true,
    ));
    return true;
  }

  void reportProgress(AcademicDraftVideoUpload upload, double? progress) {
    if (!ref.mounted) return;
    final destination = _destination(upload);
    final current = state[destination];
    if (current == null ||
        !current.active ||
        !identical(current.upload, upload)) {
      return;
    }
    _store(destination, (upload: upload, progress: progress, active: true));
  }

  void finish(AcademicDraftVideoUpload upload, {required bool remove}) {
    if (!ref.mounted) return;
    final destination = _destination(upload);
    final current = state[destination];
    if (current == null || !identical(current.upload, upload)) return;
    if (remove) {
      state = Map.unmodifiable({...state}..remove(destination));
      if (state.isEmpty) _stopRetaining();
    } else {
      _store(destination, (
        upload: upload,
        progress: current.progress,
        active: false,
      ));
    }
  }

  AcademicDraftVideoDestination _destination(AcademicDraftVideoUpload upload) =>
      (courseId: upload.target.courseId, folderId: upload.target.folderId);

  void _store(
    AcademicDraftVideoDestination destination,
    AcademicDraftVideoTransfer transfer,
  ) {
    state = Map.unmodifiable({...state, destination: transfer});
  }

  void _stopRetaining() {
    _scopeSubscription?.close();
    _scopeSubscription = null;
    _releaseRetention?.call();
    _releaseRetention = null;
  }
}
