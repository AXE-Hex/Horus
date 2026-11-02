import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/academic/presentation/providers/course_workspace_provider.dart';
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
);

class _WorkspaceAuth extends AuthController {
  @override
  AuthState build() => _member('first');
  void change(AuthState next) => state = next;
}

void main() {
  test(
    'course materials discard a previous account response and clear on logout',
    () async {
      final firstResponse = Completer<http.Response>();
      final firstStarted = Completer<void>();
      var requests = 0;
      late http.Request initialRequest;
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-key',
        httpClient: MockClient((request) async {
          requests++;
          if (requests == 1) {
            initialRequest = request;
            firstStarted.complete();
            return firstResponse.future;
          }
          return http.Response(
            jsonEncode([
              {
                'id': 'second-file',
                'uploader_id': 'second',
                'title': 'Second account file',
                'file_path': 'course/second/file.pdf',
                'file_type': 'pdf',
                'created_at': '2026-01-01T00:00:00Z',
              },
            ]),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      addTearDown(client.dispose);
      final auth = _WorkspaceAuth();
      final container = ProviderContainer(
        overrides: [
          supabaseClientProvider.overrideWithValue(client),
          authControllerProvider.overrideWith(() => auth),
        ],
      );
      addTearDown(container.dispose);
      final query = courseWorkspaceMaterialsProvider('course');
      final subscription = container.listen(query, (_, _) {});
      addTearDown(subscription.close);
      await firstStarted.future;
      auth.change(_member('second'));
      expect((await container.read(query.future)).single.id, 'second-file');
      firstResponse.complete(
        http.Response(
          jsonEncode([
            {
              'id': 'first-file',
              'uploader_id': 'first',
              'title': 'Previous account file',
              'file_path': 'course/first/file.pdf',
              'file_type': 'pdf',
              'created_at': '2026-01-01T00:00:00Z',
            },
          ]),
          200,
          request: initialRequest,
          headers: {'content-type': 'application/json'},
        ),
      );
      await container.pump();
      expect(container.read(query).requireValue.single.id, 'second-file');
      auth.change(const AuthState());
      expect(await container.read(query.future), isEmpty);
      expect(requests, 2);
    },
  );
}
