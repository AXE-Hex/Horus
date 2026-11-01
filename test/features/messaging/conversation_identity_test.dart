import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';
import 'package:horus/features/messaging/presentation/providers/conversation_provider.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

class _Identity extends AuthController {
  @override
  AuthState build() => _state('first');
  void change(AuthState next) => state = next;
}

AuthState _state(String id, {bool allowed = true}) => AuthState(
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
  permissionCodes: allowed ? const {'messaging.access'} : const {},
);

class _Repository extends ConversationRepository {
  _Repository(super.client);
  // This identity test holds repository I/O; the separate WebSocket contract
  // verifies real SDK subscription, refresh and cancellation behavior.
  @override
  Stream<int> watchInboxChanges() => const Stream.empty();

  @override
  Stream<int> watchMessageChanges(String id) => const Stream.empty();

  int reads = 0;
  final pending = Completer<List<ConversationRecord>>();
  @override
  Future<List<ConversationRecord>> getConversations({
    int limit = 30,
    int offset = 0,
  }) {
    reads++;
    return reads == 1 ? pending.future : Future.value(const []);
  }

  @override
  Future<ConversationRecord?> getConversation(String id) async {
    reads++;
    return null;
  }

  @override
  Future<List<MessageRecord>> getMessages(
    String id, {
    int limit = 50,
    DateTime? before,
    String? beforeId,
  }) async {
    reads++;
    return const [];
  }
}

void main() {
  test(
    'an old account response cannot populate the new account inbox',
    () async {
      final client = SupabaseClient(
        'http://localhost:54321',
        'fixture',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      final repository = _Repository(client);
      final identity = _Identity();
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => identity),
          conversationRepositoryProvider.overrideWithValue(repository),
        ],
      );
      final sub = container.listen(conversationsProvider, (_, _) {});
      addTearDown(() async {
        sub.close();
        container.dispose();
        await client.dispose();
      });
      expect(container.read(conversationsProvider).isLoading, isTrue);
      identity.change(_state('second'));
      expect(await container.read(conversationsProvider.future), isEmpty);
      repository.pending.complete([
        ConversationRecord(
          id: 'old-account-thread',
          isGroup: true,
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
          members: const [],
        ),
      ]);
      await Future<void>.delayed(Duration.zero);
      expect(container.read(conversationsProvider).requireValue, isEmpty);
      expect(repository.reads, 2);
    },
  );

  test(
    'revoked messaging capability clears all thread providers without reads',
    () async {
      final client = SupabaseClient(
        'http://localhost:54321',
        'fixture',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      final repository = _Repository(client);
      final identity = _Identity();
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => identity),
          conversationRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await client.dispose();
      });
      container.read(authControllerProvider);
      identity.change(_state('first', allowed: false));
      expect(await container.read(conversationsProvider.future), isEmpty);
      expect(
        await container.read(conversationProvider('thread').future),
        isNull,
      );
      expect(await container.read(messagesProvider('thread').future), isEmpty);
      expect(repository.reads, 0);
    },
  );
}
