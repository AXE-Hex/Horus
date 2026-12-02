import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/profiles/profiles.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, User;

AuthState _member(String id) => AuthState(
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
  permissionCodes: const {'profiles.read'},
);

class _DirectoryAuth extends AuthController {
  @override
  AuthState build() => _member('first');
  void change(AuthState next) => state = next;
}

void main() {
  test(
    'directory refreshes across accounts and clears after permission loss',
    () async {
      var actor = 'first';
      var reads = 0;
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-key',
        httpClient: MockClient((request) async {
          reads++;
          return http.Response(
            jsonEncode([
              {
                'id': 'staff-$actor',
                'full_name': 'Staff $actor',
                'created_at': '2026-01-01T00:00:00Z',
                'role_codes': ['professor'],
              },
            ]),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      addTearDown(client.dispose);
      final auth = _DirectoryAuth();
      final container = ProviderContainer(
        overrides: [
          supabaseClientProvider.overrideWithValue(client),
          authControllerProvider.overrideWith(() => auth),
        ],
      );
      addTearDown(container.dispose);
      final query = profileDirectoryProvider(ProfileDirectoryFilter());
      final subscription = container.listen(query, (_, _) {});
      addTearDown(subscription.close);
      expect(
        (await container.read(query.future)).single.fullName,
        'Staff first',
      );
      actor = 'second';
      auth.change(_member('second'));
      expect(
        (await container.read(query.future)).single.fullName,
        'Staff second',
      );
      expect(reads, 2);
      auth.change(_member('second').copyWith(permissionCodes: {}));
      expect(await container.read(query.future), isEmpty);
      expect(reads, 2);
    },
  );
  test(
    'mutating caller role selection cannot change or duplicate a cached directory query',
    () async {
      var reads = 0;
      final requestedRoles = <String?>[];
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-key',
        httpClient: MockClient((request) async {
          reads++;
          requestedRoles.add(request.url.queryParameters['role_codes']);
          return http.Response(
            '[]',
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      addTearDown(client.dispose);
      final container = ProviderContainer(
        overrides: [
          supabaseClientProvider.overrideWithValue(client),
          authControllerProvider.overrideWith(_DirectoryAuth.new),
        ],
      );
      addTearDown(container.dispose);
      final selectedRoles = {UserRole.professor};
      final originalFilter = ProfileDirectoryFilter(roles: selectedRoles);
      await container.read(profileDirectoryProvider(originalFilter).future);
      selectedRoles.add(UserRole.student);
      await container.read(
        profileDirectoryProvider(
          ProfileDirectoryFilter(roles: {UserRole.professor}),
        ).future,
      );
      expect(
        reads,
        1,
        reason: 'The original family key must retain its identity.',
      );
      await container.read(profileDirectoryProvider(originalFilter).future);
      expect(requestedRoles, ['ov.{"professor"}']);
      expect(
        () => originalFilter.roles!.add(UserRole.student),
        throwsUnsupportedError,
      );
    },
  );
}
