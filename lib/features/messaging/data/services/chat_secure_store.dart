import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final chatSecureStoreProvider = Provider<ChatSecureStore>(
  (ref) => ChatSecureStore(),
);

/// Serial native encrypted writes. Callers retain write failures; there is no
/// plaintext fallback. The namespace preserves existing device-local drafts.
class ChatSecureStore {
  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(storageNamespace: 'horus_chat_drafts'),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
    ),
  );
  final _writes = <String, Future<void>>{};
  Future<String?> read(String key) async {
    await _writes[key];
    return _storage.read(key: key);
  }

  Future<void> write(String key, String? value) {
    final previous = _writes[key] ?? Future<void>.value();
    final next = previous
        .then((_) {}, onError: (Object error, StackTrace stack) {})
        .then(
          (_) => value == null
              ? _storage.delete(key: key)
              : _storage.write(key: key, value: value),
        );
    _writes[key] = next;
    next.then(
      (_) {
        if (identical(_writes[key], next)) _writes.remove(key);
      },
      onError: (Object error, StackTrace stack) {
        if (identical(_writes[key], next)) _writes.remove(key);
      },
    );
    return next;
  }
}
