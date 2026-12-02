import 'dart:js_interop';
import 'dart:typed_data';
import 'package:file_selector/file_selector.dart';
import 'package:uuid/uuid.dart';
import 'chat_local_media_handle.dart';

final _owners = <String, String>{};
@JS('URL.revokeObjectURL')
external void _revokeObjectUrl(JSString value);
Future<ChatLocalMediaHandle> createChatLocalMedia(
  Uint8List bytes,
  String mime,
  String owner,
) async {
  final file = XFile.fromData(
    bytes,
    mimeType: mime,
    name: '${const Uuid().v4()}.${chatLocalMediaExtension(mime)}',
  );
  final url = file.path;
  _owners[url] = owner;
  return ChatLocalMediaHandle(
    file: file,
    release: () async {
      await deleteOwnedChatMedia(url, owner);
    },
  );
}

Future<void> deleteOwnedChatMedia(String path, String owner) async {
  if (path.startsWith('blob:') && _owners[path] == owner) {
    _owners.remove(path);
    _revokeObjectUrl(path.toJS);
  }
}
