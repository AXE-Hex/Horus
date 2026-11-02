import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/data/supabase_providers.dart' as legacy;
import 'package:horus/features/institutional/institutional.dart';
import 'package:horus/features/profiles/data/repositories/profile_directory_repository.dart';
import 'package:horus/features/shared/data/repositories/shared_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('legacy shared override reaches the canonical feature repository', () {
    final client = SupabaseClient('http://localhost:54321', 'test-key');
    addTearDown(client.dispose);
    final repository = SharedRepository(client);
    final container = ProviderContainer(
      overrides: [
        legacy.sharedRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    expect(container.read(sharedRepositoryProvider), same(repository));
  });

  test(
    'institutional and directory repositories use the injected client',
    () async {
      final paths = <String>[];
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-key',
        httpClient: MockClient((request) async {
          paths.add(request.url.path);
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
        overrides: [supabaseClientProvider.overrideWithValue(client)],
      );
      addTearDown(container.dispose);
      await container.read(institutionalRepositoryProvider).getDepartments();
      await container.read(profileDirectoryRepositoryProvider).watchProfiles();
      expect(paths, ['/rest/v1/departments', '/rest/v1/profile_directory']);
    },
  );
}
