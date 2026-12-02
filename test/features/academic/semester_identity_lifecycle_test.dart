import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/academic/presentation/providers/semester_provider.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, User, AuthClientOptions;

class _Identity extends AuthController {
  @override
  AuthState build() => AuthState();

  void activate(String id) => state = AuthState(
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
      roles: const [UserRole.student],
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
  );

  void clearIdentity() => state = AuthState();
  void refresh() => state = state.copyWith(isLoading: true);
}

http.Response _term(String id, http.Request request) => http.Response(
  jsonEncode({'id': id, 'code': id, 'name_en': id}),
  200,
  headers: {'content-type': 'application/json'},
  request: request,
);

void main() {
  test(
    'term cache follows sign-in, account switch and logout without anonymous reads',
    () async {
      var requests = 0;
      final client = SupabaseClient(
        'http://localhost:56321',
        'test-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) async {
          expect(request.url.path, '/rest/v1/semesters');
          expect(request.url.queryParameters['is_current'], 'eq.true');
          expect(request.url.queryParameters['is_active'], 'eq.true');
          requests++;
          return _term('term-$requests', request);
        }),
      );
      addTearDown(client.dispose);
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(_Identity.new),
          supabaseClientProvider.overrideWithValue(client),
        ],
      );
      addTearDown(container.dispose);
      final identity =
          container.read(authControllerProvider.notifier) as _Identity;
      expect(await container.read(currentSemesterProvider.future), isNull);
      expect(requests, 0);
      identity.activate('first');
      expect(
        (await container.read(currentSemesterProvider.future))?.id,
        'term-1',
      );
      identity.activate('first');
      expect(
        (await container.read(currentSemesterProvider.future))?.id,
        'term-1',
      );
      identity.refresh();
      expect(
        (await container.read(currentSemesterProvider.future))?.id,
        'term-1',
      );
      identity.activate('first');
      expect(requests, 1);
      identity.activate('second');
      expect(
        (await container.read(currentSemesterProvider.future))?.id,
        'term-2',
      );
      identity.clearIdentity();
      expect(await container.read(currentSemesterProvider.future), isNull);
      expect(requests, 2);
      identity.activate('first');
      expect(
        (await container.read(currentSemesterProvider.future))?.id,
        'term-3',
      );
    },
  );

  test(
    'late response from the previous identity cannot replace the current term',
    () async {
      final firstRequest = Completer<void>();
      late http.Request pendingRequest;
      final staleResponse = Completer<http.Response>();
      var requests = 0;
      final client = SupabaseClient(
        'http://localhost:56321',
        'test-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) {
          requests++;
          if (requests == 1) {
            pendingRequest = request;
            firstRequest.complete();
            return staleResponse.future;
          }
          return Future.value(_term('current', request));
        }),
      );
      addTearDown(client.dispose);
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(_Identity.new),
          supabaseClientProvider.overrideWithValue(client),
        ],
      );
      addTearDown(container.dispose);
      final identity =
          container.read(authControllerProvider.notifier) as _Identity;
      identity.activate('first');
      final subscription = container.listen(currentSemesterProvider, (_, _) {});
      addTearDown(subscription.close);
      await firstRequest.future;
      identity.activate('second');
      final latest = container.read(currentSemesterProvider.future);
      // Resolve the old request only after the second identity started its load.
      await Future<void>.delayed(Duration.zero);
      staleResponse.complete(_term('stale', pendingRequest));
      expect((await latest)?.id, 'current');
      await Future<void>.delayed(Duration.zero);
      expect(
        container.read(currentSemesterProvider).requireValue?.id,
        'current',
      );
      expect(requests, 2);
    },
  );
}
