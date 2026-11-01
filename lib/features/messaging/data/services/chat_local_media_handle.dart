import 'package:file_selector/file_selector.dart';

class ChatLocalMediaHandle {
  const ChatLocalMediaHandle({required this.file, required this.release});
  final XFile file;
  final Future<void> Function() release;
}
