import 'package:horus/features/messaging/domain/chat_message_limits.dart';
import '../services/chat_local_media_file.dart';
import 'dart:async';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/config/env_config.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/chat_attachment.dart';

final chatMediaRepositoryProvider = Provider<ChatMediaRepository>((ref) {
  final repository = ChatMediaRepository(ref.watch(supabaseClientProvider));
  ref.onDispose(repository.dispose);
  return repository;
});

class ChatMediaReselectionRequired implements Exception {
  const ChatMediaReselectionRequired();
}

class ChatMediaRepository {
  ChatMediaRepository(
    this._client, {
    String baseUrl = EnvConfig.supabaseUrl,
    String publicKey = EnvConfig.supabasePublishableKey,
    http.Client? transport,
  }) : _baseUrl = baseUrl,
       _publicKey = publicKey,
       _http = transport ?? http.Client() {
    _identity = _client.auth.currentUser?.id;
    _authSubscription = _client.auth.onAuthStateChange.listen((_) {
      if (_identity != _client.auth.currentUser?.id) {
        _sources.clear();
        _identity = _client.auth.currentUser?.id;
      }
    });
  }
  final SupabaseClient _client;
  final String _baseUrl;
  final String _publicKey;
  final http.Client _http;
  final _sources = <String, XFile>{};
  late final StreamSubscription<AuthState> _authSubscription;
  String? _identity;
  static const maxBytes = ChatMessageLimits.attachmentBytes;
  static const _types = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
    'mp4': 'video/mp4',
    'webm': 'video/webm',
    'mp3': 'audio/mpeg',
    'ogg': 'audio/ogg',
    'wav': 'audio/wav',
    'pdf': 'application/pdf',
    'txt': 'text/plain',
    'docx':
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'pptx':
        'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  };
  void _actor(String expected) {
    if (_client.auth.currentUser?.id != expected ||
        _client.auth.currentSession == null) {
      throw StateError('Media identity changed');
    }
  }

  Map<String, String> _headers(String expected) {
    _actor(expected);
    return {
      'apikey': _publicKey,
      'authorization': 'Bearer ${_client.auth.currentSession!.accessToken}',
      'tus-resumable': '1.0.0',
    };
  }

  Future<bool> supported() async {
    try {
      return await _client.rpc<bool>('chat_attachments_supported');
    } on PostgrestException catch (error) {
      if (error.code == 'PGRST202' || error.code == '42883') return false;
      rethrow;
    }
  }

  Future<ChatPendingAttachment> prepare(
    String owner,
    XFile file, {
    bool ownedSource = false,
  }) async {
    _actor(owner);
    final length = await file.length();
    if (length < 1 || length > maxBytes) {
      throw ArgumentError('Attachment exceeds size limit');
    }
    final mime = _types.values.contains(file.mimeType)
        ? file.mimeType
        : _types[file.name.split('.').last.toLowerCase()];
    if (mime == null) throw ArgumentError('Attachment media type unsupported');
    final filename = String.fromCharCodes(
      file.name.runes
          .where(
            (r) =>
                r >= 32 &&
                r != 127 &&
                r != 47 &&
                r != 92 &&
                !(r >= 0x202A && r <= 0x202E) &&
                !(r >= 0x2066 && r <= 0x2069),
          )
          .take(150),
    );
    if (filename.isEmpty) {
      throw ArgumentError('Attachment filename unavailable');
    }
    final bytes = await file.readAsBytes();
    _actor(owner);
    if (bytes.length != length) {
      throw StateError('Attachment changed while selecting');
    }
    final attachment = ChatPendingAttachment(
      id: const Uuid().v4(),
      filename: filename,
      mimeType: mime,
      byteCount: bytes.length,
      sourceDigest: sha256.convert(bytes).toString(),
      sourcePath: file.path,
      ownedSource: ownedSource,
    );
    _sources['$owner:${attachment.id}'] = file;
    return attachment;
  }

  Future<ChatPendingAttachment> reselect(
    String owner,
    ChatPendingAttachment attachment,
    XFile file,
  ) async {
    _actor(owner);
    if (await file.length() != attachment.byteCount ||
        sha256.convert(await file.readAsBytes()).toString() !=
            attachment.sourceDigest) {
      throw ArgumentError('Selected attachment does not match pending intent');
    }
    _actor(owner);
    _sources['$owner:${attachment.id}'] = file;
    return attachment.withSource(file.path);
  }

  Future<Uint8List> selectedBytes(
    String owner,
    ChatPendingAttachment attachment,
  ) => _source(owner, attachment);

  Future<Uint8List> _source(
    String owner,
    ChatPendingAttachment attachment,
  ) async {
    _actor(owner);
    final file =
        _sources['$owner:${attachment.id}'] ??
        (!kIsWeb && attachment.sourcePath.isNotEmpty
            ? XFile(attachment.sourcePath)
            : null);
    if (file == null) throw const ChatMediaReselectionRequired();
    Uint8List bytes;
    try {
      bytes = await file.readAsBytes();
    } catch (_) {
      throw const ChatMediaReselectionRequired();
    }
    _actor(owner);
    if (bytes.length != attachment.byteCount ||
        sha256.convert(bytes).toString() != attachment.sourceDigest) {
      throw const ChatMediaReselectionRequired();
    }
    return bytes;
  }

  Uri _uploadLocation(String value) {
    final base = Uri.parse(_baseUrl);
    final location = base.resolve(value);
    if (location.origin != base.origin ||
        !location.path.startsWith('/storage/v1/upload/resumable/')) {
      throw StateError('Unexpected upload destination');
    }
    return location;
  }

  Future<http.Response> _request(
    String method,
    Uri url,
    String owner,
    Future<void> abort, {
    Map<String, String> headers = const {},
    Uint8List? bytes,
  }) async {
    final request = http.AbortableRequest(method, url, abortTrigger: abort)
      ..headers.addAll({..._headers(owner), ...headers});
    if (bytes != null) request.bodyBytes = bytes;
    final response = await http.Response.fromStream(
      await _http.send(request),
    ).timeout(const Duration(seconds: 30));
    _actor(owner);
    if (![200, 201, 204].contains(response.statusCode)) {
      if (response.statusCode == 401 || response.statusCode == 403) {
        throw StateError('Media access denied');
      }
      throw http.ClientException(
        'Media transport failed: ${response.statusCode}',
      );
    }
    return response;
  }

  Future<ChatPendingAttachment> upload({
    required String owner,
    required String conversationId,
    required ChatPendingAttachment attachment,
    required Future<void> abort,
    required Future<void> Function(ChatPendingAttachment) onCheckpoint,
    required void Function(double) onProgress,
  }) async {
    _actor(owner);
    if (attachment.ready) {
      await releaseSources(owner, [attachment]);
      return attachment;
    }
    final row = await _client.rpc(
      'begin_chat_attachment',
      params: {
        'p_id': attachment.id,
        'p_conversation_id': conversationId,
        'p_filename': attachment.filename,
        'p_mime_type': attachment.mimeType,
        'p_byte_count': attachment.byteCount,
        'p_expected_actor': owner,
      },
    );
    _actor(owner);
    if ((row as Map)['state'] == 'ready') {
      final ready = attachment.uploaded(verified: true);
      await onCheckpoint(ready);
      await releaseSources(owner, [attachment]);
      return ready;
    }
    if (row['state'] != 'uploading') {
      throw StateError('Upload reservation no longer active');
    }
    final bytes = await _source(owner, attachment);
    var pending = attachment;
    Uri location;
    if (pending.uploadUrl == null) {
      final metadata = {
        'bucketName': 'chat_uploads',
        'objectName': row['object_path'] as String,
        'contentType': attachment.mimeType,
        'cacheControl': '0',
      };
      final response = await _request(
        'POST',
        Uri.parse('$_baseUrl/storage/v1/upload/resumable'),
        owner,
        abort,
        headers: {
          'upload-length': '${bytes.length}',
          'upload-metadata': metadata.entries
              .map((e) => '${e.key} ${base64.encode(utf8.encode(e.value))}')
              .join(','),
        },
      );
      final issued = response.headers['location'];
      if (issued == null) throw StateError('Upload destination missing');
      location = _uploadLocation(issued);
      pending = pending.uploaded(location: location.toString());
      await onCheckpoint(pending);
    } else {
      location = _uploadLocation(pending.uploadUrl!);
    }
    var offset = int.parse(
      (await _request(
        'HEAD',
        location,
        owner,
        abort,
      )).headers['upload-offset']!,
    );
    if (offset < 0 || offset > bytes.length) {
      throw StateError('Invalid upload offset');
    }
    onProgress(offset / bytes.length);
    while (offset < bytes.length) {
      final end = (offset + 6 * 1024 * 1024).clamp(0, bytes.length);
      final response = await _request(
        'PATCH',
        location,
        owner,
        abort,
        headers: {
          'upload-offset': '$offset',
          'content-type': 'application/offset+octet-stream',
        },
        bytes: Uint8List.sublistView(bytes, offset, end),
      );
      final acknowledged = int.parse(response.headers['upload-offset']!);
      if (acknowledged != end) {
        throw StateError('Upload acknowledgement mismatch');
      }
      offset = acknowledged;
      onProgress(offset / bytes.length);
    }
    await _client.functions.invoke(
      'chat-media',
      body: {'action': 'finalize', 'attachmentId': attachment.id},
    );
    _actor(owner);
    pending = pending.uploaded(verified: true);
    await onCheckpoint(pending);
    await releaseSources(owner, [attachment]);
    return pending;
  }

  Future<Uint8List> download(String owner, String attachmentId) async {
    _actor(owner);
    final response = await _client.functions.invoke(
      'chat-media',
      body: {'action': 'download', 'attachmentId': attachmentId},
    );
    _actor(owner);
    final payload = response.data;
    if (payload is Uint8List) return payload;
    if (payload is List<int>) return Uint8List.fromList(payload);
    throw StateError('Invalid private media response');
  }

  Future<List<ChatAttachment>> messageAttachments(
    String messageId,
    DateTime createdAt,
  ) async {
    final rows = await _client.rpc(
      'get_chat_message_attachments',
      params: {
        'p_message_id': messageId,
        'p_created_at': createdAt.toUtc().toIso8601String(),
      },
    );
    return [
      for (final row in rows as List)
        ChatAttachment.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }

  Future<Map<String, List<ChatAttachment>>> attachmentBatch(
    List<String> ids,
  ) async {
    final rows = await _client.rpc(
      'get_chat_attachment_batch',
      params: {'p_message_ids': ids},
    );
    final grouped = {for (final id in ids) id: <ChatAttachment>[]};
    for (final raw in rows as List) {
      final row = Map<String, dynamic>.from(raw as Map);
      grouped[row['message_id']]?.add(ChatAttachment.fromJson(row));
    }
    return grouped;
  }

  Future<void> releaseSources(
    String owner,
    List<ChatPendingAttachment> attachments,
  ) async {
    for (final asset in attachments) {
      _sources.remove('$owner:${asset.id}');
      if (asset.ownedSource) {
        try {
          await deleteOwnedChatMedia(asset.sourcePath, owner);
        } catch (_) {
          // Cache eviction must not turn a committed message into a failed send.
          debugPrint('Owned chat media cache cleanup deferred to OS eviction.');
        }
      }
    }
  }

  void dispose() {
    _sources.clear();
    unawaited(_authSubscription.cancel());
    _http.close();
  }
}
