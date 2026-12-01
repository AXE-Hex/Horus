import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

typedef AcademicDraftVideoTarget = ({
  String courseId,
  String folderId,
  String fileId,
  String title,
});

typedef DraftVideoCheckpointScope = ({
  String owner,
  String authority,
  String courseId,
  String folderId,
});

class DraftVideoCheckpoint {
  const DraftVideoCheckpoint({
    required this.target,
    required this.byteCount,
    required this.digest,
    required this.location,
    required this.expiresAt,
    this.previousFileId,
  });

  final AcademicDraftVideoTarget target;
  final int byteCount;
  final String digest;
  final Uri location;
  final DateTime expiresAt;
  final String? previousFileId;

  String encode() => jsonEncode({
    'id': target.fileId,
    'title': target.title,
    'size': byteCount,
    'digest': digest,
    'location': location.toString(),
    'expires': expiresAt.millisecondsSinceEpoch,
    if (previousFileId != null) 'previousFileId': previousFileId,
  });

  static DraftVideoCheckpoint? decode(
    String source,
    DraftVideoCheckpointScope scope,
  ) {
    try {
      final decoded = jsonDecode(source);
      if (decoded case {
        'id': final String id,
        'title': final String title,
        'size': final int size,
        'digest': final String digest,
        'location': final String location,
        'expires': final int expires,
      }) {
        final uri = Uri.tryParse(location);
        final previous = decoded['previousFileId'];
        if (previous != null &&
            (previous is! String ||
                !_uuid.hasMatch(previous) ||
                previous == id)) {
          return null;
        }
        if (size <= 0 ||
            size > 50 * 1024 * 1024 ||
            title.isEmpty ||
            title.runes.length > 120 ||
            !_uuid.hasMatch(id) ||
            !_digest.hasMatch(digest) ||
            uri == null) {
          return null;
        }
        return DraftVideoCheckpoint(
          target: (
            courseId: scope.courseId,
            folderId: scope.folderId,
            fileId: id,
            title: title,
          ),
          byteCount: size,
          digest: digest,
          location: uri,
          expiresAt: DateTime.fromMillisecondsSinceEpoch(expires, isUtc: true),
          previousFileId: previous as String?,
        );
      }
    } on FormatException {
      return null;
    } on ArgumentError {
      return null;
    }
    return null;
  }

  static final _uuid = RegExp(r'^[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}$');
  static final _digest = RegExp(r'^[a-f0-9]{64}$');
}

/// Stores resumable coordinates only. The source file and credentials are
/// never persisted; the user must reselect the original bytes after a restart.
class AcademicDraftVideoCheckpoints {
  AcademicDraftVideoCheckpoints(
    this._origin, {
    FlutterSecureStorage storage = const FlutterSecureStorage(
      aOptions: AndroidOptions(storageNamespace: 'horus_academic_draft_video'),
      iOptions: IOSOptions(
        accessibility: KeychainAccessibility.unlocked_this_device,
      ),
    ),
  }) : _storage = storage;

  final Uri _origin;
  final FlutterSecureStorage _storage;

  Future<DraftVideoCheckpoint?> read(DraftVideoCheckpointScope scope) async {
    final source = await _withStorage(() => _storage.read(key: _key(scope)));
    if (source == null) return null;
    final checkpoint = DraftVideoCheckpoint.decode(source, scope);
    if (checkpoint != null &&
        checkpoint.expiresAt.isAfter(DateTime.now().toUtc())) {
      return checkpoint;
    }
    return null;
  }

  Future<void> save(
    DraftVideoCheckpointScope scope,
    DraftVideoCheckpoint checkpoint,
  ) async {
    await _withStorage(() async {
      await _storage.write(key: _key(scope), value: checkpoint.encode());
      return true;
    });
  }

  Future<void> clear(DraftVideoCheckpointScope scope, String fileId) async {
    if ((await read(scope))?.target.fileId != fileId) return;
    await _withStorage(() async {
      await _storage.delete(key: _key(scope));
      return true;
    });
  }

  Future<T?> _withStorage<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    } on UnsupportedError {
      return null;
    }
  }

  String _key(DraftVideoCheckpointScope scope) {
    final namespace = jsonEncode([
      _origin.origin,
      scope.owner,
      scope.authority,
      scope.courseId,
      scope.folderId,
    ]);
    return 'horus_academic_video_v1_${sha256.convert(utf8.encode(namespace))}';
  }
}
