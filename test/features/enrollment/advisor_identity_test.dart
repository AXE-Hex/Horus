import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/enrollment/data/repositories/advisor_repository.dart';
import 'package:horus/features/enrollment/presentation/providers/advisor_provider.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, AuthClientOptions, User;

import '../../support/supabase_session.dart';

AuthState _identity(String id) => AuthState(
  user: User(
    id: id,
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  ),
  profile: ProfileModel(
    id: id,
    email: '$id@example.invalid',
    fullName: id,
    roles: const [UserRole.academicAdvisor],
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
  ),
  permissionCodes: const {'registration.review', 'profiles.read'},
);

class _Auth extends AuthController {
  @override
  AuthState build() => _identity('first');
  void change(AuthState identity) => state = identity;
}

SupabaseClient _client(Future<http.Response> Function(http.Request) handler) {
  final client = SupabaseClient(
    'http://localhost:54321',
    'test-key',
    authOptions: const AuthClientOptions(autoRefreshToken: false),
    httpClient: MockClient(handler),
  );
  addTearDown(client.dispose);
  return client;
}

http.Response _response(http.Request request, Object rows) => http.Response(
  jsonEncode(rows),
  200,
  request: request,
  headers: {'content-type': 'application/json'},
);

void main() {
  test(
    'adviser count reloads on identity change and clears on logout',
    () async {
      final client = _client(
        (request) async => _response(
          request,
          request.url.queryParameters['advisor_id'] == 'eq.first'
              ? [
                  {'id': 'one'},
                ]
              : [
                  {'id': 'two'},
                  {'id': 'three'},
                ],
        ),
      );
      await restoreTestSession(client, 'first');
      final auth = _Auth();
      final container = ProviderContainer(
        overrides: [
          supabaseClientProvider.overrideWithValue(client),
          authControllerProvider.overrideWith(() => auth),
        ],
      );
      addTearDown(container.dispose);
      container.read(authControllerProvider);
      final listener = container.listen(pendingRequestCountProvider, (_, _) {});
      addTearDown(listener.close);
      expect(await container.read(pendingRequestCountProvider.future), 1);
      await restoreTestSession(client, 'second');
      auth.change(_identity('second'));
      expect(await container.read(pendingRequestCountProvider.future), 2);
      auth.change(const AuthState());
      expect(await container.read(pendingRequestCountProvider.future), 0);
    },
  );

  test(
    'adviser backend failure stays an error rather than a zero count',
    () async {
      final client = _client(
        (request) async => http.Response(
          '{"message":"forbidden","code":"42501"}',
          403,
          request: request,
          headers: {'content-type': 'application/json'},
        ),
      );
      await restoreTestSession(client, 'first');
      await expectLater(
        AdvisorRepository(client).getPendingRequestCount(),
        throwsA(
          isA<AppException>().having(
            (e) => e.kind,
            'kind',
            AppErrorKind.forbidden,
          ),
        ),
      );
    },
  );

  test('late refresh never restores another adviser requests', () async {
    final pending = Completer<http.Response>();
    http.Request? waiting;
    var firstReads = 0;
    final client = _client((request) async {
      final first = request.url.queryParameters['advisor_id'] == 'eq.first';
      if (first && ++firstReads == 2) {
        waiting = request;
        return pending.future;
      }
      return _response(request, [
        {
          'id': first ? 'first-request' : 'second-request',
          'student_id': 'student',
          'semester': 'test',
          'submitted_at': '2026-01-01T00:00:00Z',
        },
      ]);
    });
    await restoreTestSession(client, 'first');
    final auth = _Auth();
    final container = ProviderContainer(
      overrides: [
        supabaseClientProvider.overrideWithValue(client),
        authControllerProvider.overrideWith(() => auth),
      ],
    );
    addTearDown(container.dispose);
    container.read(authControllerProvider);
    final listener = container.listen(advisorRequestsProvider, (_, _) {});
    addTearDown(listener.close);
    expect(
      (await container.read(advisorRequestsProvider.future)).single.id,
      'first-request',
    );
    final refresh = container.read(advisorRequestsProvider.notifier).refresh();
    await Future<void>.delayed(Duration.zero);
    await restoreTestSession(client, 'second');
    auth.change(_identity('second'));
    await container.pump();
    expect(waiting, isNotNull);
    pending.complete(
      _response(waiting!, [
        {
          'id': 'stale-request',
          'student_id': 'student',
          'semester': 'test',
          'submitted_at': '2026-01-01T00:00:00Z',
        },
      ]),
    );
    await refresh;
    expect(
      (await container.read(advisorRequestsProvider.future)).single.id,
      'second-request',
    );
  });
}
