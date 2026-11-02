import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, AuthClientOptions;

const _firstUser = '11111111-1111-1111-1111-111111111111';
const _secondUser = '22222222-2222-2222-2222-222222222222';

Map<String, Object> _user(String id) => {
  'id': id,
  'aud': 'authenticated',
  'email': '$id@horus.edu.eg',
  'app_metadata': <String, Object>{},
  'user_metadata': <String, Object>{},
  'created_at': '2026-01-01T00:00:00Z',
};

Future<void> _session(SupabaseClient client, String id) => client.auth
    .recoverSession(
      jsonEncode({
        'access_token': 'fixture-token-$id',
        'refresh_token': 'fixture-refresh-$id',
        'token_type': 'bearer',
        'expires_in': 3600,
        'expires_at': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
        'user': _user(id),
      }),
    )
    .then((_) {});

class _Backend {
  bool activeRole = true;
  bool grant = true;
  bool fail = false;
  bool missingMessagingRpc = false;
  DateTime? expiresAt;
  Completer<void>? blockRoleRead;
  Completer<void>? blockFirstRoleRead;

  Future<http.Response> respond(http.Request request) async {
    final path = request.url.path;
    final id =
        request.url.queryParameters['id']?.replaceFirst('eq.', '') ??
        _firstUser;
    if (path.endsWith('/token')) {
      return http.Response(
        jsonEncode({
          'access_token': 'refreshed-fixture-token',
          'refresh_token': 'refreshed-fixture-refresh',
          'token_type': 'bearer',
          'expires_in': 3600,
          'user': _user(_firstUser),
        }),
        200,
        headers: {'content-type': 'application/json'},
        request: request,
      );
    }
    if (path.endsWith('/can_access_messaging') && missingMessagingRpc) {
      return http.Response(
        jsonEncode({'code': 'PGRST202', 'message': 'Missing compatible RPC'}),
        404,
        headers: {'content-type': 'application/json'},
        request: request,
      );
    }
    if (path.endsWith('/logout')) {
      return http.Response(
        jsonEncode({'message': 'remote sign-out failed'}),
        500,
        headers: {'content-type': 'application/json'},
        request: request,
      );
    }
    if (path.endsWith('/user_roles')) {
      if (request.url.queryParameters['user_id'] == 'eq.$_firstUser' &&
          blockFirstRoleRead != null) {
        await blockFirstRoleRead!.future;
      }
      if (blockRoleRead != null) await blockRoleRead!.future;
    }
    if (fail) {
      return http.Response(
        jsonEncode({'code': '42501', 'message': 'denied'}),
        403,
        headers: {'content-type': 'application/json'},
        request: request,
      );
    }
    final Object body;
    if (path.endsWith('/profiles')) {
      body = {
        'id': id,
        'full_name': 'Profile $id',
        'created_at': '2026-01-01T00:00:00Z',
        'updated_at': '2026-01-01T00:00:00Z',
      };
    } else if (path.endsWith('/get_my_profile_private')) {
      body = [
        {'email': '$id@horus.edu.eg', 'is_active': true, 'is_banned': false},
      ];
    } else if (path.endsWith('/can_access_messaging')) {
      body =
          activeRole &&
          grant &&
          (expiresAt == null || expiresAt!.isAfter(DateTime.now().toUtc()));
    } else if (path.endsWith('/user_roles')) {
      body =
          activeRole &&
              (expiresAt == null || expiresAt!.isAfter(DateTime.now().toUtc()))
          ? [
              {
                'role_id': 'student-role',
                'expires_at': expiresAt?.toUtc().toIso8601String(),
                'role_definitions': {
                  'id': 'student-role',
                  'code': 'student',
                  'priority': 1,
                },
              },
            ]
          : <Object>[];
    } else if (path.endsWith('/role_permissions')) {
      body = grant
          ? [
              {
                'role_id': 'student-role',
                'permissions': {'id': 'grades-read', 'code': 'grades.read'},
              },
            ]
          : <Object>[];
    } else {
      throw StateError('Unexpected local fixture request: $path');
    }
    return http.Response(
      jsonEncode(body),
      200,
      headers: {'content-type': 'application/json'},
      request: request,
    );
  }
}

Future<AuthState> _waitFor(
  ProviderContainer container,
  bool Function(AuthState) condition,
) async {
  for (var attempt = 0; attempt < 100; attempt++) {
    final state = container.read(authControllerProvider);
    if (condition(state)) return state;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  final last = container.read(authControllerProvider);
  fail(
    'Identity state did not reach expected phase: ${last.phase}, ${last.error}',
  );
}

void _resumeApp() {
  WidgetsBinding.instance.handleAppLifecycleStateChanged(
    AppLifecycleState.inactive,
  );
  WidgetsBinding.instance.handleAppLifecycleStateChanged(
    AppLifecycleState.resumed,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'resume revocation clears grants before a blocked reload completes',
    () async {
      final backend = _Backend();
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-public-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient(backend.respond),
      );
      addTearDown(client.dispose);
      await _session(client, _firstUser);
      final container = ProviderContainer(
        overrides: [supabaseClientProvider.overrideWithValue(client)],
      );
      addTearDown(container.dispose);
      expect(
        (await _waitFor(
          container,
          (state) => state.isReady,
        )).hasPermission(RolePermission.viewGrades),
        isTrue,
      );

      backend.grant = false;
      backend.blockRoleRead = Completer<void>();
      _resumeApp();
      final duringRefresh = container.read(authControllerProvider);
      expect(duringRefresh.phase, AuthPhase.loadingIdentity);
      expect(duringRefresh.hasPermission(RolePermission.viewGrades), isFalse);
      backend.blockRoleRead!.complete();
      final revoked = await _waitFor(container, (state) => state.isReady);
      expect(revoked.hasPermission(RolePermission.viewGrades), isFalse);

      backend.activeRole = false;
      _resumeApp();
      expect(
        (await _waitFor(
          container,
          (state) => state.phase == AuthPhase.noRole,
        )).permissionCodes,
        isEmpty,
      );

      backend.fail = true;
      _resumeApp();
      expect(
        (await _waitFor(
          container,
          (state) => state.phase == AuthPhase.failed,
        )).permissionCodes,
        isEmpty,
      );
    },
  );

  test(
    'missing messaging RPC preserves identity while denying only chat',
    () async {
      final backend = _Backend()..missingMessagingRpc = true;
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-public-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient(backend.respond),
      );
      addTearDown(client.dispose);
      await _session(client, _firstUser);
      final container = ProviderContainer(
        overrides: [supabaseClientProvider.overrideWithValue(client)],
      );
      addTearDown(container.dispose);
      final identity = await _waitFor(container, (state) => state.isReady);
      expect(identity.hasPermission(RolePermission.viewGrades), isTrue);
      expect(identity.hasPermission(RolePermission.accessMessaging), isFalse);
      backend.missingMessagingRpc = false;
      _resumeApp();
      expect(
        container
            .read(authControllerProvider)
            .hasPermission(RolePermission.accessMessaging),
        isFalse,
      );
      final restored = await _waitFor(container, (state) => state.isReady);
      expect(restored.hasPermission(RolePermission.accessMessaging), isTrue);
    },
  );

  test('account switch clears the prior identity before hydration', () async {
    final backend = _Backend();
    final client = SupabaseClient(
      'http://localhost:54321',
      'test-public-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient(backend.respond),
    );
    addTearDown(client.dispose);
    await _session(client, _firstUser);
    final container = ProviderContainer(
      overrides: [supabaseClientProvider.overrideWithValue(client)],
    );
    addTearDown(container.dispose);
    await _waitFor(container, (state) => state.isReady);

    backend.blockRoleRead = Completer<void>();
    await _session(client, _secondUser);
    final switching = container.read(authControllerProvider);
    expect(switching.user?.id, _secondUser);
    expect(switching.profile, isNull);
    expect(switching.permissionCodes, isEmpty);
    backend.blockRoleRead!.complete();
    final switched = await _waitFor(
      container,
      (state) => state.isReady && state.user?.id == _secondUser,
    );
    expect(switched.profile?.id, _secondUser);
  });

  test('token refresh reconciles a removed permission', () async {
    final backend = _Backend();
    final client = SupabaseClient(
      'http://localhost:54321',
      'test-public-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient(backend.respond),
    );
    addTearDown(client.dispose);
    await _session(client, _firstUser);
    final container = ProviderContainer(
      overrides: [supabaseClientProvider.overrideWithValue(client)],
    );
    addTearDown(container.dispose);
    await _waitFor(container, (state) => state.isReady);

    backend.grant = false;
    backend.blockRoleRead = Completer<void>();
    await client.auth.refreshSession();
    expect(
      (await _waitFor(
        container,
        (state) => state.phase == AuthPhase.loadingIdentity,
      )).permissionCodes,
      isEmpty,
    );
    backend.blockRoleRead!.complete();
    final refreshed = await _waitFor(container, (state) => state.isReady);
    expect(refreshed.hasPermission(RolePermission.viewGrades), isFalse);
  });

  test('late prior-account reload cannot overwrite a new identity', () async {
    final backend = _Backend();
    final client = SupabaseClient(
      'http://localhost:54321',
      'test-public-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient(backend.respond),
    );
    addTearDown(client.dispose);
    await _session(client, _firstUser);
    final container = ProviderContainer(
      overrides: [supabaseClientProvider.overrideWithValue(client)],
    );
    addTearDown(container.dispose);
    await _waitFor(container, (state) => state.isReady);

    backend.blockFirstRoleRead = Completer<void>();
    _resumeApp();
    await _waitFor(container, (state) => state.isLoading);
    await _session(client, _secondUser);
    await _waitFor(
      container,
      (state) => state.isReady && state.user?.id == _secondUser,
    );
    backend.blockFirstRoleRead!.complete();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final current = container.read(authControllerProvider);
    expect(current.user?.id, _secondUser);
    expect(current.profile?.id, _secondUser);
  });

  test('role expiry clears grants and reloads canonical assignments', () async {
    final backend = _Backend()
      ..expiresAt = DateTime.now().toUtc().add(
        const Duration(milliseconds: 300),
      );
    final client = SupabaseClient(
      'http://localhost:54321',
      'test-public-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient(backend.respond),
    );
    addTearDown(client.dispose);
    await _session(client, _firstUser);
    final container = ProviderContainer(
      overrides: [supabaseClientProvider.overrideWithValue(client)],
    );
    addTearDown(container.dispose);
    expect(
      (await _waitFor(
        container,
        (state) => state.isReady,
      )).hasPermission(RolePermission.viewGrades),
      isTrue,
    );
    final expired = await _waitFor(
      container,
      (state) => state.phase == AuthPhase.noRole,
    );
    expect(expired.permissionCodes, isEmpty);
  });

  test('local sign-out cannot be reversed by a later resume', () async {
    final backend = _Backend();
    final client = SupabaseClient(
      'http://localhost:54321',
      'test-public-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient(backend.respond),
    );
    addTearDown(client.dispose);
    await _session(client, _firstUser);
    final container = ProviderContainer(
      overrides: [supabaseClientProvider.overrideWithValue(client)],
    );
    addTearDown(container.dispose);
    await _waitFor(container, (state) => state.isReady);

    await container.read(authControllerProvider.notifier).signOut();
    expect(container.read(authControllerProvider).profile, isNull);
    expect(container.read(authControllerProvider).permissionCodes, isEmpty);
    _resumeApp();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(container.read(authControllerProvider).isAuthenticated, isFalse);
  });
}
