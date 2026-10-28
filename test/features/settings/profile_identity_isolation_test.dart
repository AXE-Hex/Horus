import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/settings/presentation/screens/profile_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, AuthClientOptions, User;

class _MutableAuth extends AuthController {
  _MutableAuth(this.initial);
  final AuthState initial;

  @override
  AuthState build() => initial;

  void change(AuthState next) => state = next;
}

AuthState _identity(String id, String name) => AuthState(
  user: User(
    id: id,
    email: '$id@example.invalid',
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  ),
  profile: ProfileModel(
    id: id,
    email: '$id@example.invalid',
    fullName: name,
    phone: '$id-phone',
    bio: '$id-bio',
    nationalId: '$id-private-id',
    roles: const [UserRole.student],
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
  ),
  permissionCodes: const {'profiles.self_edit'},
);

void main() {
  testWidgets('mounted profile clears old private fields on account switch', (
    tester,
  ) async {
    LocaleSettings.setLocale(AppLocale.en);
    final auth = _MutableAuth(_identity('first-user', 'First User'));
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [authControllerProvider.overrideWith(() => auth)],
          child: const MaterialApp(home: ProfileScreen()),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('First User'), findsWidgets);
    expect(find.text('first-user-phone'), findsOneWidget);

    auth.change(_identity('second-user', 'Second User'));
    await tester.pump();
    expect(find.text('First User'), findsNothing);
    expect(find.text('first-user-phone'), findsNothing);
    expect(find.text('first-user-private-id'), findsNothing);
    expect(find.text('Second User'), findsWidgets);
    expect(find.text('second-user-phone'), findsOneWidget);

    auth.change(const AuthState());
    await tester.pump();
    expect(find.text('Second User'), findsNothing);
    expect(find.text('second-user-phone'), findsNothing);

    auth.change(
      AuthState(
        user: _identity('second-user', 'Second User').user,
        isLoading: true,
      ),
    );
    await tester.pump();
    expect(find.text('second-user-private-id'), findsNothing);
    expect(find.text(t.extracted.loading_profile), findsOneWidget);

    auth.change(
      AuthState(
        user: _identity('second-user', 'Second User').user,
        error: 'profile_load_failed',
      ),
    );
    await tester.pump();
    expect(find.text('second-user-phone'), findsNothing);
    expect(find.text(t.auth.access_pending.body), findsOneWidget);

    auth.change(
      AuthState(
        user: _identity('second-user', 'Second User').user,
        profile: _identity('second-user', 'Second User').profile,
      ),
    );
    await tester.pump();
    expect(find.text('Second User'), findsNothing);
    expect(find.text('second-user-private-id'), findsNothing);
  });

  testWidgets(
    'old save completion does not report success to the new account',
    (tester) async {
      LocaleSettings.setLocale(AppLocale.en);
      final completion = Completer<http.Response>();
      var writes = 0;
      String? authorizationHeader;
      final client = (await tester.runAsync(
        () async => SupabaseClient(
          'http://localhost:54321',
          'test-public-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
          httpClient: MockClient((request) {
            writes++;
            authorizationHeader =
                request.headers['Authorization'] ??
                request.headers['authorization'];
            return completion.future;
          }),
        ),
      ))!;
      addTearDown(() => tester.runAsync(client.dispose));
      await tester.runAsync(
        () => client.auth.recoverSession(
          jsonEncode({
            'access_token': 'first-user-test-token',
            'refresh_token': 'first-user-test-refresh',
            'token_type': 'bearer',
            'expires_in': 3600,
            'expires_at': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
            'user': {
              'id': 'first-user',
              'aud': 'authenticated',
              'email': 'first-user@example.invalid',
              'app_metadata': <String, Object>{},
              'user_metadata': <String, Object>{},
              'created_at': '2026-01-01T00:00:00Z',
            },
          }),
        ),
      );
      final auth = _MutableAuth(_identity('first-user', 'First User'));
      await tester.pumpWidget(
        TranslationProvider(
          child: ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(() => auth),
              supabaseClientProvider.overrideWithValue(client),
            ],
            child: const MaterialApp(home: ProfileScreen()),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text(t.extracted.save).first);
      await tester.pump();
      expect(writes, 1);
      expect(authorizationHeader, 'Bearer first-user-test-token');

      auth.change(_identity('second-user', 'Second User'));
      await tester.pump();
      completion.complete(
        http.Response('{}', 200, headers: {'content-type': 'application/json'}),
      );
      await tester.pump();
      expect(find.text('First User'), findsNothing);
      expect(find.text(t.extracted.profile_saved_successfully), findsNothing);
    },
  );
}
