import 'package:file_selector/file_selector.dart';

class ChatLocalMediaHandle {
  const ChatLocalMediaHandle({required this.file, required this.release});
  final XFile file;
  final Future<void> Function() release;
}

/// File extensions are transport metadata, not translated UI copy.
String chatLocalMediaExtension(String mime) => switch (mime) {
  'image/png' => 'png',
  'audio/wav' => 'wav',
  'video/mp4' => 'mp4',
  'audio/webm' || 'video/webm' => 'webm',
  _ => 'bin',
};
