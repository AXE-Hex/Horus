import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/app/horus_app.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/app_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// Creates a client only for a loopback or RFC1918 local Supabase endpoint.
/// Automated integration tests must never point at hosted/prod Supabase.
SupabaseClient localSupabaseTestClient({
  String url = const String.fromEnvironment('HORUS_TEST_SUPABASE_URL'),
  String publishableKey = const String.fromEnvironment(
    'HORUS_TEST_SUPABASE_KEY',
  ),
}) {
  final uri = Uri.tryParse(url);
  if (uri == null || uri.scheme != 'http' || !_isPrivateHost(uri.host)) {
    throw StateError('HORUS_TEST_SUPABASE_URL must target local Supabase.');
  }
  if (publishableKey.isEmpty || publishableKey.contains('service_role')) {
    throw StateError('HORUS_TEST_SUPABASE_KEY must be a local client key.');
  }
  return SupabaseClient(url, publishableKey);
}

bool _isPrivateHost(String host) {
  final normalized = host.toLowerCase();
  if (normalized == 'localhost' ||
      normalized == '::1' ||
      normalized == '10.0.2.2' ||
      normalized == '10.0.3.2' ||
      normalized.startsWith('127.')) {
    return true;
  }
  final octets = normalized.split('.');
  if (octets.length != 4) return false;
  final values = octets.map(int.tryParse).toList();
  if (values.any((value) => value == null || value < 0 || value > 255)) {
    return false;
  }
  return values[0] == 10 ||
      (values[0] == 172 && values[1]! >= 16 && values[1]! <= 31) ||
      (values[0] == 192 && values[1] == 168);
}

class HorusIntegrationHarness {
  HorusIntegrationHarness(this.tester);

  final WidgetTester tester;
  ProviderContainer? _container;

  Future<void> boot({
    required SupabaseClient client,
    GlobalKey? snapshotKey,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer(
      overrides: [supabaseClientProvider.overrideWithValue(client)],
    );
    _container = container;
    await tester.pumpWidget(
      TranslationProvider(
        child: UncontrolledProviderScope(
          container: container,
          child: snapshotKey == null
              ? const HorusApp()
              : RepaintBoundary(key: snapshotKey, child: const HorusApp()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<AuthState> signIn(String email, String password) async {
    final container = _requireContainer();
    await container
        .read(authControllerProvider.notifier)
        .signIn(email, password);
    return container.read(authControllerProvider);
  }

  Future<void> logout() async {
    await _requireContainer().read(authControllerProvider.notifier).signOut();
  }

  AuthState get authState => _requireContainer().read(authControllerProvider);

  String get currentRoute => _requireContainer()
      .read(routerProvider)
      .routeInformationProvider
      .value
      .uri
      .path;

  bool hasPermission(RolePermission permission) =>
      authState.hasPermission(permission);

  void expectPermission(RolePermission permission, bool expected) {
    expect(hasPermission(permission), expected);
  }

  void expectRoute(String path) => expect(currentRoute, path);

  void expectErrorState(String expectedCode) {
    expect(authState.error, expectedCode);
    expect(authState.phase, isNot(AuthPhase.ready));
  }

  ProviderContainer _requireContainer() =>
      _container ?? (throw StateError('Call boot before using the harness.'));

  Future<void> dispose() async {
    await tester.pumpWidget(const SizedBox.shrink());
    _container?.dispose();
    _container = null;
  }
}
