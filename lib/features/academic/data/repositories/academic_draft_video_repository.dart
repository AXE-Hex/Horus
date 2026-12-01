import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/config/env_config.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'academic_draft_video_checkpoints.dart';

export 'academic_draft_video_checkpoints.dart'
    show
        AcademicDraftVideoTarget,
        DraftVideoCheckpoint,
        DraftVideoCheckpointScope;

final academicDraftVideoRepositoryProvider =
    Provider<AcademicDraftVideoRepository>((ref) {
      final transport = http.Client();
      ref.onDispose(transport.close);
      return AcademicDraftVideoRepository(
        ref.watch(supabaseClientProvider),
        transport,
        origin: Uri.parse(EnvConfig.supabaseUrl),
        publicKey: EnvConfig.supabasePublishableKey,
        checkpoints: AcademicDraftVideoCheckpoints(
          Uri.parse(EnvConfig.supabaseUrl),
        ),
      );
    });

class AcademicDraftVideoUpload {
  AcademicDraftVideoUpload({
    required this.target,
    required this.file,
    required this.byteCount,
    required this.owner,
    this.checkpointScope,
    this.previousFileId,
    this.resume,
  });

  final AcademicDraftVideoTarget target;
  final XFile file;
  final int byteCount;
  final String owner;
  final DraftVideoCheckpointScope? checkpointScope;
  final DraftVideoCheckpoint? resume;
  final String? previousFileId;
  String? _digest;
  Uri? _location;
  bool _transferred = false;
}

class AcademicDraftVideoRepository {
  AcademicDraftVideoRepository(
    this._client,
    this._transport, {
    required Uri origin,
    required String publicKey,
    AcademicDraftVideoCheckpoints? checkpoints,
  }) : _origin = origin,
       _publicKey = publicKey,
       _checkpoints = checkpoints;

  final SupabaseClient _client;
  final http.Client _transport;
  final Uri _origin;
  final String _publicKey;
  final AcademicDraftVideoCheckpoints? _checkpoints;
  static const maxBytes = 50 * 1024 * 1024;
  static const _chunkSize = 6 * 1024 * 1024;
  static const _uploadPath = '/storage/v1/upload/resumable';

  Future<DraftVideoCheckpoint?> pending(DraftVideoCheckpointScope scope) async {
    if (_client.auth.currentUser?.id != scope.owner) return null;
    final checkpoint = await _checkpoints?.read(scope);
    return _client.auth.currentUser?.id == scope.owner &&
            checkpoint != null &&
            _isUploadLocation(checkpoint.location)
        ? checkpoint
        : null;
  }

  Future<void> upload(
    AcademicDraftVideoUpload upload, {
    required Completer<void> pause,
    required bool Function() ownsScope,
    required void Function(double?) onProgress,
    required void Function() onFinalizing,
  }) async {
    void checkScope() {
      if (pause.isCompleted ||
          !ownsScope() ||
          _client.auth.currentUser?.id != upload.owner) {
        throw const DraftVideoPaused();
      }
    }

    checkScope();
    if (upload.byteCount < 1 ||
        upload.byteCount > maxBytes ||
        await upload.file.length() != upload.byteCount) {
      throw _invalidVideo();
    }
    upload._digest ??= (await sha256.bind(_readFile(upload, checkScope)).first)
        .toString();
    if (upload.resume case final checkpoint?) {
      if (checkpoint.target != upload.target ||
          checkpoint.previousFileId != upload.previousFileId ||
          checkpoint.byteCount != upload.byteCount ||
          checkpoint.digest != upload._digest ||
          !_isUploadLocation(checkpoint.location)) {
        throw const DraftVideoSourceChanged();
      }
      upload._location ??= checkpoint.location;
    }
    checkScope();
    final target = upload.target;
    if (upload.previousFileId case final previous?) {
      final replacementComplete = await _client.rpc<bool>(
        'prepare_course_material_replacement',
        params: {
          'p_course_id': target.courseId,
          'p_folder_id': target.folderId,
          'p_previous_file_id': previous,
          'p_upload_id': target.fileId,
        },
      );
      checkScope();
      if (replacementComplete) {
        await _clearCheckpoint(upload);
        return;
      }
    }
    final ready = await _client.rpc<bool>(
      'reserve_academic_draft_upload',
      params: {
        'p_course_id': target.courseId,
        'p_folder_id': target.folderId,
        'p_file_id': target.fileId,
        'p_title': target.title,
        'p_mime_type': 'video/mp4',
        'p_byte_count': upload.byteCount,
        'p_sha256': upload._digest,
      },
    );
    checkScope();
    if (ready) {
      await _clearCheckpoint(upload);
      return;
    }
    if (!upload._transferred) {
      final finalized = await _transfer(
        upload,
        pause.future,
        checkScope,
        onProgress,
      );
      checkScope();
      if (finalized) {
        await _clearCheckpoint(upload);
        return;
      }
      upload._transferred = true;
    }
    checkScope();
    onFinalizing();
    await _complete(target, pause.future, action: 'finish-video');
    checkScope();
    await _clearCheckpoint(upload);
  }

  Stream<Uint8List> _readFile(
    AcademicDraftVideoUpload upload,
    void Function() checkScope,
  ) async* {
    for (var offset = 0; offset < upload.byteCount; offset += _chunkSize) {
      checkScope();
      yield await _chunk(upload, offset);
    }
  }

  Future<Uint8List> _chunk(AcademicDraftVideoUpload upload, int offset) async {
    final end = (offset + _chunkSize).clamp(0, upload.byteCount);
    final bytes = BytesBuilder(copy: false);
    await for (final part in upload.file.openRead(offset, end)) {
      if (part.length > end - offset - bytes.length) throw _invalidVideo();
      bytes.add(part);
    }
    if (bytes.length != end - offset) throw _invalidVideo();
    return bytes.takeBytes();
  }

  // Returns true if Storage already held all bytes and the draft was finalized.
  Future<bool> _transfer(
    AcademicDraftVideoUpload upload,
    Future<void> pause,
    void Function() checkScope,
    void Function(double?) onProgress,
  ) async {
    Future<Uri> begin() async {
      final location = await _begin(upload, pause, checkScope);
      checkScope();
      final expiresAt = DateTime.now().toUtc().add(const Duration(hours: 23));
      await _saveCheckpoint(upload, location, expiresAt);
      upload._location = location;
      return location;
    }

    final existing = upload._location;
    var location = existing ?? await begin();
    var probe = await _request(
      'HEAD',
      location,
      pause,
      checkScope,
      allowMissing: existing != null,
    );
    if (probe.statusCode == 404 || probe.statusCode == 410) {
      // The last chunk may have committed before the previous process stopped.
      // Let the server verify any staged bytes before restarting the transfer.
      try {
        await _complete(upload.target, pause, action: 'finish-video');
        checkScope();
        return true;
      } on FunctionException catch (error) {
        if (error.status != 409 ||
            error.details is! Map ||
            (error.details as Map)['code'] != 'upload_incomplete') {
          rethrow;
        }
      }
      checkScope();
      location = await begin();
      probe = await _request('HEAD', location, pause, checkScope);
    }
    var offset = _offset(probe);
    if (offset < 0 ||
        offset > upload.byteCount ||
        (offset != upload.byteCount && offset % _chunkSize != 0)) {
      throw const FormatException('Invalid academic video offset');
    }
    onProgress(offset / upload.byteCount);
    while (offset < upload.byteCount) {
      checkScope();
      final bytes = await _chunk(upload, offset);
      final response = await _request(
        'PATCH',
        location,
        pause,
        checkScope,
        headers: {
          'upload-offset': '$offset',
          'content-type': 'application/offset+octet-stream',
        },
        bytes: bytes,
      );
      final acknowledged = _offset(response);
      if (acknowledged != offset + bytes.length) {
        throw const FormatException(
          'Academic video chunk was not acknowledged',
        );
      }
      offset = acknowledged;
      onProgress(offset / upload.byteCount);
    }
    return false;
  }

  Future<Uri> _begin(
    AcademicDraftVideoUpload upload,
    Future<void> pause,
    void Function() checkScope,
  ) async {
    final metadata = {
      'bucketName': 'academic_video_staging',
      'objectName': upload.target.fileId,
      'contentType': 'video/mp4',
      'cacheControl': '0',
    };
    final response = await _request(
      'POST',
      _origin.resolve(_uploadPath),
      pause,
      checkScope,
      headers: {
        'upload-length': '${upload.byteCount}',
        'upload-metadata': metadata.entries
            .map(
              (item) => '${item.key} ${base64Encode(utf8.encode(item.value))}',
            )
            .join(','),
      },
    );
    final issued = response.headers['location'];
    if (issued == null) {
      throw const FormatException('Missing academic video location');
    }
    final location = _origin.resolve(issued);
    if (!_isUploadLocation(location)) {
      throw const FormatException('Unexpected academic video location');
    }
    return location;
  }

  bool _isUploadLocation(Uri location) =>
      location.hasAuthority &&
      location.scheme == _origin.scheme &&
      location.origin == _origin.origin &&
      location.userInfo.isEmpty &&
      !location.hasFragment &&
      location.pathSegments.length == 5 &&
      location.path.startsWith('$_uploadPath/') &&
      RegExp(r'^[A-Za-z0-9_=+-]+$').hasMatch(location.pathSegments.last);

  Future<void> _saveCheckpoint(
    AcademicDraftVideoUpload upload,
    Uri location,
    DateTime expiresAt,
  ) async {
    if (upload.checkpointScope case final scope?
        when scope.owner == upload.owner &&
            scope.courseId == upload.target.courseId &&
            scope.folderId == upload.target.folderId) {
      await _checkpoints?.save(
        scope,
        DraftVideoCheckpoint(
          target: upload.target,
          previousFileId: upload.previousFileId,
          byteCount: upload.byteCount,
          digest: upload._digest!,
          location: location,
          expiresAt: expiresAt,
        ),
      );
    }
  }

  Future<void> _clearCheckpoint(AcademicDraftVideoUpload upload) async {
    if (upload.checkpointScope case final scope?
        when scope.owner == upload.owner &&
            scope.courseId == upload.target.courseId &&
            scope.folderId == upload.target.folderId) {
      await _checkpoints?.clear(scope, upload.target.fileId);
    }
  }

  int _offset(http.Response response) =>
      int.tryParse(response.headers['upload-offset'] ?? '') ?? -1;

  Future<http.Response> _request(
    String method,
    Uri url,
    Future<void> pause,
    void Function() checkScope, {
    Map<String, String> headers = const {},
    Uint8List? bytes,
    Duration deadline = const Duration(seconds: 45),
    bool allowMissing = false,
  }) async {
    checkScope();
    final session = _client.auth.currentSession;
    if (session == null) throw const DraftVideoPaused();
    final timeout = Completer<void>();
    final timer = Timer(deadline, timeout.complete);
    final request =
        http.AbortableRequest(
            method,
            url,
            abortTrigger: Future.any([pause, timeout.future]),
          )
          ..followRedirects = false
          ..headers.addAll({
            'apikey': _publicKey,
            'authorization': 'Bearer ${session.accessToken}',
            'tus-resumable': '1.0.0',
            ...headers,
          });
    if (bytes != null) request.bodyBytes = bytes;
    try {
      final response = await http.Response.fromStream(
        await _transport.send(request),
      );
      checkScope();
      if (![200, 201, 204].contains(response.statusCode) &&
          !(allowMissing && [404, 410].contains(response.statusCode))) {
        throw http.ClientException(
          'Academic video transfer failed: ${response.statusCode}',
        );
      }
      return response;
    } finally {
      timer.cancel();
    }
  }

  Future<void> discard(
    AcademicDraftVideoUpload upload, {
    required bool Function() ownsScope,
  }) => _discard(
    upload.target,
    upload.owner,
    upload.checkpointScope,
    location: upload._transferred ? null : upload._location,
    ownsScope: ownsScope,
  );

  Future<void> discardPending(
    DraftVideoCheckpointScope scope,
    DraftVideoCheckpoint checkpoint, {
    required bool Function() ownsScope,
  }) async {
    final current = await pending(scope);
    if (current == null ||
        current.target != checkpoint.target ||
        current.location != checkpoint.location) {
      throw const DraftVideoPaused();
    }
    await _discard(
      current.target,
      scope.owner,
      scope,
      location: current.location,
      ownsScope: ownsScope,
    );
  }

  Future<void> _discard(
    AcademicDraftVideoTarget target,
    String owner,
    DraftVideoCheckpointScope? scope, {
    required Uri? location,
    required bool Function() ownsScope,
  }) async {
    void checkScope() {
      if (!ownsScope() || _client.auth.currentUser?.id != owner) {
        throw const DraftVideoPaused();
      }
    }

    checkScope();
    final idle = Completer<void>().future;
    if (location != null && _isUploadLocation(location)) {
      try {
        // Storage authorizes termination against the still-open reservation.
        await _request(
          'DELETE',
          location,
          idle,
          checkScope,
          deadline: const Duration(seconds: 8),
        );
      } on http.ClientException {
        // A missing, finished, or unavailable transfer may still have a
        // draft reservation. Leave transport expiration to Storage.
      }
    }
    checkScope();
    await _complete(target, idle, action: 'discard-video');
    if (scope != null &&
        scope.owner == owner &&
        scope.courseId == target.courseId &&
        scope.folderId == target.folderId) {
      await _checkpoints?.clear(scope, target.fileId);
    }
  }

  Future<void> _complete(
    AcademicDraftVideoTarget target,
    Future<void> pause, {
    required String action,
  }) async {
    final deadline = Completer<void>();
    final timer = Timer(const Duration(seconds: 90), deadline.complete);
    try {
      final response = await _client.functions.invoke(
        'academic-draft-upload',
        body: const <String, Object?>{},
        headers: {
          'X-Horus-Upload-Action': action,
          'X-Horus-Upload': Uri.encodeComponent(
            jsonEncode({
              'courseId': target.courseId,
              'folderId': target.folderId,
              'fileId': target.fileId,
              'title': target.title,
            }),
          ),
        },
        abortSignal: Future.any([pause, deadline.future]),
      );
      if (response.data case {'id': final id} when id == target.fileId) return;
      throw const FormatException('Unexpected academic video receipt');
    } on FunctionException catch (error) {
      if (error.status == 422) throw _invalidVideo();
      rethrow;
    } finally {
      timer.cancel();
    }
  }

  ValidationException _invalidVideo() => ValidationException(
    code: 'ACADEMIC-DRAFT-VIDEO-INVALID',
    message: t.course_workspace.draft_video_format_error,
  );
}

class DraftVideoPaused implements Exception {
  const DraftVideoPaused();
}

class DraftVideoSourceChanged implements Exception {
  const DraftVideoSourceChanged();
}
