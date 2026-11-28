import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart' hide AuthState;
import 'package:horus/core/config/supabase_client.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

/// Gate a genuine server response; no Auth/API response is mocked.
class _LocalAuthTransport extends http.BaseClient {
  final _inner = http.Client();
  final serverReplied = Completer<void>();
  final release = Completer<void>();
  bool holdPasswordReply = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (request.url.scheme != 'http' ||
        request.url.host != '127.0.0.1' ||
        request.url.port != 57321) {
      throw StateError(
        'Auth contract permits only the disposable loopback stack.',
      );
    }
    request.followRedirects = false;
    final response = await _inner.send(request);
    if (!holdPasswordReply ||
        request.method != 'PUT' ||
        request.url.path != '/auth/v1/user') {
      return response;
    }
    final bytes = await response.stream.toBytes();
    if (!serverReplied.isCompleted) serverReplied.complete();
    await release.future;
    return http.StreamedResponse(
      Stream.value(bytes),
      response.statusCode,
      headers: response.headers,
      request: request,
      reasonPhrase: response.reasonPhrase,
    );
  }

  @override
  void close() => _inner.close();
}

Future<void> _identity(ProviderContainer container, String userId) async {
  for (var attempt = 0; attempt < 100; attempt++) {
    if (container.read(authControllerProvider).user?.id == userId) return;
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
  fail('Auth identity did not reach the expected synthetic account.');
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  test(
    'real local Auth update preserves switched identity and server credential ownership',
    () async {
      const statusPath = String.fromEnvironment('HORUS_LOCAL_STATUS_FILE');
      if (statusPath.isEmpty) {
        fail('Provide the private disposable local status file.');
      }
      final settings =
          jsonDecode(File(statusPath).readAsStringSync())
              as Map<String, dynamic>;
      expect(settings['API_URL'], 'http://127.0.0.1:57321');
      final clients = <SupabaseClient>[];
      final transports = <_LocalAuthTransport>[];
      SupabaseClient client(String key) {
        final transport = _LocalAuthTransport();
        transports.add(transport);
        final sdk = SupabaseClient(
          settings['API_URL'] as String,
          key,
          httpClient: transport,
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        );
        clients.add(sdk);
        return sdk;
      }

      final admin = client(settings['SERVICE_ROLE_KEY'] as String);
      final first = client(settings['ANON_KEY'] as String);
      final second = client(settings['ANON_KEY'] as String);
      final verifier = client(settings['ANON_KEY'] as String);
      final ownedFixtures = <String>[];
      ProviderContainer? container;
      ProviderSubscription<dynamic>? identityWatch;
      final run = const Uuid().v4();
      final oldPassword = 'SyntheticH13!A-$run';
      final newPassword = 'SyntheticH13!B-$run';
      final firstEmail = 'h13-sdk-a-$run@example.invalid';
      final secondEmail = 'h13-sdk-b-$run@example.invalid';
      try {
        for (final email in [firstEmail, secondEmail]) {
          final created = await admin.auth.admin.createUser(
            AdminUserAttributes(
              email: email,
              password: oldPassword,
              emailConfirm: true,
              userMetadata: {'full_name': 'Synthetic H13 Auth compatibility'},
              appMetadata: {'h13_fixture_run': run},
            ),
          );
          ownedFixtures.add(created.user!.id);
        }
        await first.auth.signInWithPassword(
          email: firstEmail,
          password: oldPassword,
        );
        final secondSession = (await second.auth.signInWithPassword(
          email: secondEmail,
          password: oldPassword,
        )).session!;
        container = ProviderContainer(
          overrides: [supabaseClientProvider.overrideWithValue(first)],
        );
        identityWatch = container.listen(authControllerProvider, (_, _) {});
        await _identity(container, ownedFixtures.first);
        final transport = transports[1]..holdPasswordReply = true;
        final update = container
            .read(authControllerProvider.notifier)
            .updatePassword(newPassword);
        await transport.serverReplied.future.timeout(
          const Duration(seconds: 20),
        );
        await first.auth.setInitialSession(jsonEncode(secondSession.toJson()));
        await _identity(container, ownedFixtures.last);
        final tokenBeforeReply = first.auth.currentSession!.accessToken;
        transport.release.complete();
        await update.timeout(const Duration(seconds: 20));
        await Future<void>.delayed(const Duration(milliseconds: 30));
        expect(first.auth.currentUser!.id, ownedFixtures.last);
        expect(
          first.auth.currentSession!.accessToken == tokenBeforeReply,
          isTrue,
          reason: 'Account B token must remain unchanged.',
        );
        expect(
          container.read(authControllerProvider).user!.id,
          ownedFixtures.last,
        );
        expect((await first.auth.getUser()).user!.id, ownedFixtures.last);
        final changed = await verifier.auth.signInWithPassword(
          email: firstEmail,
          password: newPassword,
        );
        expect(changed.user!.id, ownedFixtures.first);
        await verifier.auth.signOut(scope: SignOutScope.local);
        await expectLater(
          verifier.auth.signInWithPassword(
            email: firstEmail,
            password: oldPassword,
          ),
          throwsA(
            isA<AuthApiException>().having(
              (error) => error.statusCode,
              'status',
              '400',
            ),
          ),
        );
        final untouched = await verifier.auth.signInWithPassword(
          email: secondEmail,
          password: oldPassword,
        );
        expect(untouched.user!.id, ownedFixtures.last);
      } finally {
        for (final transport in transports) {
          if (!transport.release.isCompleted) transport.release.complete();
        }
        identityWatch?.close();
        container?.dispose();
        // Delete only UUIDs returned by this run's local fixture creation.
        for (final userId in ownedFixtures) {
          await admin.auth.admin.deleteUser(userId);
        }
        for (final sdk in clients) {
          await sdk.removeAllChannels();
          await sdk.dispose();
        }
        for (final transport in transports) {
          transport.close();
        }
      }
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
