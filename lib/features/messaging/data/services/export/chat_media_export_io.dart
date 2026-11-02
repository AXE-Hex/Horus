import 'dart:async';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

const _channel = MethodChannel('horus.chat.media.export');
bool get canShareChatMedia => defaultTargetPlatform == TargetPlatform.android;
Future<bool> exportChatMedia(
  Uint8List bytes,
  String filename,
  String mime, {
  required bool share,
  required Future<void> cancellation,
}) async {
  if (defaultTargetPlatform == TargetPlatform.android) {
    final operation = const Uuid().v4();
    unawaited(
      cancellation.then((_) async {
        await _channel.invokeMethod<void>('cancel', {'operation': operation});
      }),
    );
    return await _channel.invokeMethod<bool>(share ? 'share' : 'save', {
          'operation': operation,
          'bytes': bytes,
          'filename': filename,
          'mime': mime,
        }) ??
        false;
  }
  if (share || defaultTargetPlatform == TargetPlatform.iOS) {
    throw UnsupportedError('Media export unavailable on this platform');
  }
  final target = await getSaveLocation(suggestedName: filename);
  if (target == null) return false;
  await XFile.fromData(
    bytes,
    mimeType: mime,
    name: filename,
    path: filename,
  ).saveTo(target.path);
  return true;
}
