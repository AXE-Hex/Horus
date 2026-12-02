import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

const _first = '11111111-1111-1111-1111-111111111111';
const _second = '22222222-2222-2222-2222-222222222222';
Map<String, Object?> _user(String id) => {
  'id': id,
  'aud': 'authenticated',
  'email': 'fixture@example.invalid',
  'app_metadata': <String, Object?>{},
  'user_metadata': <String, Object?>{},
  'created_at': '2026-01-01T00:00:00Z',
};
String _session(String id, String nonce) {
  final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
  String encode(Object value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  // Synthetic tokens exercise client state only; no real Auth server accepts them.
  final token =
      '${encode({'alg': 'HS256', 'typ': 'JWT'})}.${encode({'sub': id, 'iat': now, 'exp': now + 3600, 'aud': 'authenticated', 'role': 'authenticated', 'session_id': nonce})}.c3ludGhldGlj';
  return jsonEncode({
    'access_token': token,
    'refresh_token': 'fixture-$nonce',
    'token_type': 'bearer',
    'expires_in': 3600,
    'expires_at': now + 3600,
    'user': _user(id),
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final scenario in [
    'current',
    'sameOwnerRefresh',
    'accountSwitch',
    'logout',
    'deniedAfterSwitch',
  ]) {
    test('password Auth continuation preserves $scenario session', () async {
      final started = Completer<http.Request>();
      final reply = Completer<http.Response>();
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-public-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) async {
          if (request.method == 'PUT' &&
              request.url.path.endsWith('/auth/v1/user')) {
            started.complete(request);
            return reply.future;
          }
          if (request.url.path.endsWith('/logout')) {
            return http.Response('', 204, request: request);
          }
          // Academic profile loading is intentionally absent: changing one's
          // own credential must not depend on a fabricated ready academic role.
          return http.Response(
            jsonEncode({
              'code': 'PGRST116',
              'message': 'Fixture profile missing',
            }),
            404,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      await client.auth.setInitialSession(_session(_first, 'initial'));
      final container = ProviderContainer(
        overrides: [supabaseClientProvider.overrideWithValue(client)],
      );
      final watch = container.listen(authControllerProvider, (_, _) {});
      final updatedUsers = <String?>[];
      final events = client.auth.onAuthStateChange.listen((event) {
        if (event.event == AuthChangeEvent.userUpdated) {
          updatedUsers.add(event.session?.user.id);
        }
      });
      try {
        final operation = container
            .read(authControllerProvider.notifier)
            .updatePassword('SyntheticFixture1!');
        final request = await started.future;
        if (scenario == 'sameOwnerRefresh') {
          await client.auth.setInitialSession(_session(_first, 'refreshed'));
        } else if (scenario == 'accountSwitch' ||
            scenario == 'deniedAfterSwitch') {
          await client.auth.setInitialSession(_session(_second, 'other'));
        } else if (scenario == 'logout') {
          await client.auth.signOut(scope: SignOutScope.local);
        }
        await Future<void>.delayed(Duration.zero);
        final tokenBeforeReply = client.auth.currentSession?.accessToken;
        reply.complete(
          http.Response(
            scenario == 'deniedAfterSwitch'
                ? jsonEncode({'code': 'user_banned', 'msg': 'Fixture denial'})
                : jsonEncode(_user(_first)),
            scenario == 'deniedAfterSwitch' ? 403 : 200,
            request: request,
            headers: {'content-type': 'application/json'},
          ),
        );
        if (scenario == 'deniedAfterSwitch') {
          await expectLater(
            operation,
            throwsA(
              isA<AppException>().having(
                (error) => error.kind,
                'kind',
                AppErrorKind.forbidden,
              ),
            ),
          );
        } else {
          await operation;
        }
        await Future<void>.delayed(Duration.zero);
        await container.pump();
        final expectedId = scenario == 'logout'
            ? null
            : scenario == 'accountSwitch' || scenario == 'deniedAfterSwitch'
            ? _second
            : _first;
        expect(client.auth.currentUser?.id, expectedId);
        expect(container.read(authControllerProvider).user?.id, expectedId);
        expect(
          client.auth.currentSession?.accessToken == tokenBeforeReply,
          isTrue,
          reason:
              'Never mix the old user response with the newer session token',
        );
        if (scenario == 'accountSwitch' || scenario == 'deniedAfterSwitch') {
          expect(updatedUsers, isEmpty);
        }
        if (scenario == 'logout') {
          expect(updatedUsers.whereType<String>(), isEmpty);
        }
        if (scenario == 'current' || scenario == 'sameOwnerRefresh') {
          expect(updatedUsers, [_first]);
        }
      } finally {
        await events.cancel();
        watch.close();
        container.dispose();
        await client.dispose();
      }
    });
  }
}
