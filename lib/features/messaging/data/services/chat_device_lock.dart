import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

final chatDeviceLockProvider = Provider<ChatDeviceLock>(
  (ref) => ChatDeviceLock(),
);

/// A local presentation lock; this does not claim end-to-end encryption.
class ChatDeviceLock {
  final _authentication = LocalAuthentication();
  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(storageNamespace: 'horus_chat_locks'),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
    ),
  );

  bool get supported =>
      !kIsWeb &&
      const {
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
        TargetPlatform.windows,
      }.contains(defaultTargetPlatform);

  String _key(String userId, String conversationId) =>
      'horus.chat.lock.$userId.$conversationId';

  Future<bool> isEnabled(String userId, String conversationId) async {
    if (!supported) return false;
    return await _storage.read(key: _key(userId, conversationId)) == 'enabled';
  }

  Future<bool> authenticate(String reason) async {
    if (!supported || !await _authentication.isDeviceSupported()) return false;
    return _authentication.authenticate(
      localizedReason: reason,
      biometricOnly: false,
      persistAcrossBackgrounding: true,
    );
  }

  Future<bool> setEnabled(
    String userId,
    String conversationId, {
    required bool enabled,
    required String reason,
  }) async {
    if (!await authenticate(reason)) return false;
    if (enabled) {
      await _storage.write(key: _key(userId, conversationId), value: 'enabled');
    } else {
      await _storage.delete(key: _key(userId, conversationId));
    }
    return true;
  }
}
