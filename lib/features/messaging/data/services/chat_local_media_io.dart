import 'dart:io';
import 'dart:typed_data';
import 'package:file_selector/file_selector.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'chat_local_media_handle.dart';

Future<ChatLocalMediaHandle> createChatLocalMedia(
  Uint8List bytes,
  String mime,
  String owner,
) async {
  if (!RegExp(r'^[0-9a-f-]{36}$').hasMatch(owner)) {
    throw ArgumentError('Invalid cache owner');
  }
  final root = await getTemporaryDirectory();
  final directory = Directory('${root.path}/horus-chat-media/$owner');
  await directory.create(recursive: true);
  final suffix = mime == 'audio/wav'
      ? 'wav'
      : mime == 'video/mp4'
      ? 'mp4'
      : mime.endsWith('webm')
      ? 'webm'
      : 'bin';
  final file = File('${directory.path}/${const Uuid().v4()}.$suffix');
  await file.writeAsBytes(bytes, flush: true);
  return ChatLocalMediaHandle(
    file: XFile(file.path, mimeType: mime),
    release: () async {
      if (await file.exists()) await file.delete();
    },
  );
}

Future<void> deleteOwnedChatMedia(String path, String owner) async {
  if (!RegExp(r'^[0-9a-f-]{36}$').hasMatch(owner)) return;
  final root = await getTemporaryDirectory();
  final prefix = '${root.path}/horus-chat-media/$owner/';
  if (!path.startsWith(prefix) ||
      path.substring(prefix.length).contains('/') ||
      path.contains('..')) {
    return;
  }
  final file = File(path);
  if (await file.exists()) await file.delete();
}
