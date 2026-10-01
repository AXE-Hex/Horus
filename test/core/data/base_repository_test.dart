import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/data/base_repository.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test(
    'authorization denial stays forbidden and hides Postgres details',
    () async {
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-public-key',
        httpClient: MockClient((request) async {
          return http.Response(
            jsonEncode({
              'code': '42501',
              'message': 'secret internal policy diagnostic',
              'details': 'private database detail',
            }),
            403,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      addTearDown(client.dispose);

      await expectLater(
        BaseRepository(client).fetchAll('profiles'),
        throwsA(
          isA<AppException>()
              .having((error) => error.kind, 'kind', AppErrorKind.forbidden)
              .having(
                (error) => error.message,
                'safe message',
                isNot(contains('secret internal')),
              ),
        ),
      );
    },
  );

  test('identifier validation prevents query construction', () async {
    final client = SupabaseClient(
      'http://localhost:54321',
      'test-public-key',
      httpClient: MockClient((request) async {
        fail('No network request should be created for an invalid identifier.');
      }),
    );
    addTearDown(client.dispose);

    await expectLater(
      BaseRepository(client).fetchAll('profiles;drop table profiles'),
      throwsA(isA<ValidationException>()),
    );
  });
}
