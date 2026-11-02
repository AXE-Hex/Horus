import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final chatSecureStorageFixture = <String, String>{};
bool chatAuthenticationAllowed = true;
int chatAuthenticationRequests = 0;

void installChatPlatformFixture() {
  chatSecureStorageFixture.clear();
  chatAuthenticationAllowed = true;
  chatAuthenticationRequests = 0;
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
        (call) async {
          final args = call.arguments as Map;
          final key = args['key'] as String?;
          switch (call.method) {
            case 'read':
              return chatSecureStorageFixture[key];
            case 'write':
              chatSecureStorageFixture[key!] = args['value'] as String;
              return null;
            case 'delete':
              chatSecureStorageFixture.remove(key);
              return null;
            case 'readAll':
              return Map<String, String>.from(chatSecureStorageFixture);
            case 'containsKey':
              return chatSecureStorageFixture.containsKey(key);
            default:
              throw PlatformException(code: 'unexpected_test_storage_call');
          }
        },
      );
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/local_auth'),
        (call) async {
          if (call.method == 'isDeviceSupported') return true;
          if (call.method == 'authenticate') {
            chatAuthenticationRequests++;
            return chatAuthenticationAllowed;
          }
          if (call.method == 'stopAuthentication') return true;
          throw PlatformException(code: 'unexpected_test_auth_call');
        },
      );
}
