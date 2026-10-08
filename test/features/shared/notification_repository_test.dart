import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/shared/data/repositories/shared_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test(
    'notification pages filter owner and order before a bounded range',
    () async {
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-public-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) async {
          expect(request.url.queryParameters['user_id'], 'eq.actor');
          expect(
            request.url.queryParameters['order'],
            'created_at.desc.nullslast,id.desc.nullslast',
          );
          expect(request.url.queryParameters['offset'], '30');
          expect(request.url.queryParameters['limit'], '30');
          return http.Response(
            '[]',
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      addTearDown(client.dispose);
      expect(
        await SharedRepository(
          client,
        ).getNotifications('actor', offset: 30, limit: 30),
        isEmpty,
      );
    },
  );

  for (final all in [false, true]) {
    test(
      'acknowledgement writes only allowed columns and returns confirmed IDs: all=$all',
      () async {
        final client = SupabaseClient(
          'http://localhost:54321',
          'test-public-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
          httpClient: MockClient((request) async {
            expect(request.method, 'PATCH');
            expect(request.url.queryParameters['user_id'], 'eq.actor');
            expect(request.url.queryParameters['select'], 'id');
            if (all) {
              expect(request.url.queryParameters['is_read'], 'eq.false');
            } else {
              expect(request.url.queryParameters['id'], 'eq.notice');
            }
            final data = jsonDecode(request.body) as Map<String, dynamic>;
            expect(data.keys.toSet(), {'is_read', 'read_at'});
            expect(data['is_read'], isTrue);
            return http.Response(
              '[{"id":"notice"}]',
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }),
        );
        addTearDown(client.dispose);
        final repository = SharedRepository(client);
        final result = all
            ? await repository.markAllAsRead('actor')
            : await repository.markAsRead('notice', 'actor');
        expect(result, {'notice'});
      },
    );
  }

  test('forbidden backend acknowledgement remains failure', () async {
    final client = SupabaseClient(
      'http://localhost:54321',
      'test-public-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient(
        (request) async => http.Response(
          '{"code":"42501","message":"private policy details"}',
          403,
          request: request,
          headers: {'content-type': 'application/json'},
        ),
      ),
    );
    addTearDown(client.dispose);
    await expectLater(
      SharedRepository(client).markAsRead('notice', 'actor'),
      throwsA(isA<PostgrestException>()),
    );
  });
}
