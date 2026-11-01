class ChatAttachment {
  const ChatAttachment({
    required this.id,
    required this.filename,
    required this.mimeType,
    required this.byteCount,
    this.durationMs,
  });
  final String id;
  final String filename;
  final String mimeType;
  final int byteCount;
  final int? durationMs;
  factory ChatAttachment.fromJson(Map<String, dynamic> row) => ChatAttachment(
    id: row['id'] as String,
    filename: row['filename'] as String,
    mimeType: row['mime_type'] as String,
    byteCount: (row['byte_count'] as num).toInt(),
    durationMs: (row['duration_ms'] as num?)?.toInt(),
  );
}

class ChatPendingAttachment {
  const ChatPendingAttachment({
    required this.id,
    required this.filename,
    required this.mimeType,
    required this.byteCount,
    required this.sourceDigest,
    required this.sourcePath,
    this.uploadUrl,
    this.ready = false,
    this.ownedSource = false,
  });
  final String id;
  final String filename;
  final String mimeType;
  final int byteCount;
  final String sourceDigest;
  final String sourcePath;
  final String? uploadUrl;
  final bool ready;
  final bool ownedSource;
  ChatPendingAttachment uploaded({String? location, bool? verified}) =>
      ChatPendingAttachment(
        id: id,
        filename: filename,
        mimeType: mimeType,
        byteCount: byteCount,
        sourceDigest: sourceDigest,
        sourcePath: sourcePath,
        uploadUrl: location ?? uploadUrl,
        ready: verified ?? ready,
        ownedSource: ownedSource,
      );
  ChatPendingAttachment withSource(String path) => ChatPendingAttachment(
    id: id,
    filename: filename,
    mimeType: mimeType,
    byteCount: byteCount,
    sourceDigest: sourceDigest,
    sourcePath: path,
    uploadUrl: uploadUrl,
    ready: ready,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'filename': filename,
    'mime_type': mimeType,
    'byte_count': byteCount,
    'source_digest': sourceDigest,
    'source_path': sourcePath,
    'upload_url': uploadUrl,
    'ready': ready,
    'owned_source': ownedSource,
  };
  factory ChatPendingAttachment.fromJson(Map<String, dynamic> row) {
    final size = (row['byte_count'] as num).toInt();
    final digest = row['source_digest'] as String;
    if (size < 1 ||
        size > 26214400 ||
        !RegExp(r'^[0-9a-f]{64}$').hasMatch(digest)) {
      throw const FormatException('Invalid pending attachment');
    }
    return ChatPendingAttachment(
      id: row['id'] as String,
      filename: row['filename'] as String,
      mimeType: row['mime_type'] as String,
      byteCount: size,
      sourceDigest: digest,
      sourcePath: row['source_path'] as String,
      uploadUrl: row['upload_url'] as String?,
      ready: row['ready'] as bool,
      ownedSource: row['owned_source'] as bool? ?? false,
    );
  }
}
