import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/authorization/data/platform_step_up_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _factor = '10000000-0000-4000-8000-000000000001';
const _challenge = '10000000-0000-4000-8000-000000000002';
const _first = '10000000-0000-4000-8000-000000000003';
const _second = '10000000-0000-4000-8000-000000000004';

Map<String, dynamic> _session(String userId, String token) => {
  'access_token': token,
  'token_type': 'bearer',
  'expires_in': 3600,
  'refresh_token': 'synthetic-refresh',
  'user': {
    'id': userId,
    'app_metadata': {},
    'user_metadata': {},
    'aud': 'authenticated',
    'created_at': '2026-01-01T00:00:00Z',
  },
};

http.Response _json(Object data) => http.Response(
  jsonEncode(data),
  200,
  headers: {'content-type': 'application/json'},
);

void main() {
  for (final switchAccount in [false, true]) {
    test(
      'verification is applied only to the initiating session ($switchAccount)',
      () async {
        final auth = MockClient((request) async {
          expect(request.url.path, '/auth/v1/factors/$_factor/challenge');
          expect(request.headers['authorization'], 'Bearer first-token');
          return _json({'id': _challenge, 'expires_at': 2000000000});
        });
        final origin = Uri.parse('http://127.0.0.1:54321');
        final client = SupabaseClient(
          origin.toString(),
          'test-anon-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
          httpClient: auth,
        );
        addTearDown(client.dispose);
        await client.auth.setInitialSession(
          jsonEncode(_session(_first, 'first-token')),
        );
        final sent = Completer<void>();
        final reply = Completer<http.Response>();
        final transport = MockClient((request) async {
          expect(request.url.path, '/auth/v1/factors/$_factor/verify');
          expect(request.headers['authorization'], 'Bearer first-token');
          expect(jsonDecode(request.body), {
            'challenge_id': _challenge,
            'code': '000001',
          });
          sent.complete();
          return reply.future;
        });
        addTearDown(transport.close);
        final repo = PlatformStepUpRepository(client, transport, origin);

        final verification = repo.verify(
          _first,
          factorId: _factor,
          code: '000001',
          isCurrent: () => client.auth.currentUser?.id == _first,
        );
        await sent.future;
        if (switchAccount) {
          await client.auth.setInitialSession(
            jsonEncode(_session(_second, 'second-token')),
          );
        }
        final finished = expectLater(
          verification,
          switchAccount ? throwsStateError : completes,
        );
        reply.complete(_json(_session(_first, 'verified-first-token')));
        await finished;
        expect(client.auth.currentUser?.id, switchAccount ? _second : _first);
        expect(
          client.auth.currentSession?.accessToken,
          switchAccount ? 'second-token' : 'verified-first-token',
        );
      },
    );
  }
}
