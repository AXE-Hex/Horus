import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';

final conversationsProvider =
    FutureProvider.autoDispose<List<ConversationRecord>>((ref) {
      final auth = ref.watch(authControllerProvider);
      if (!auth.isReady || !auth.hasPermission(RolePermission.accessForums)) {
        return const [];
      }
      return ref.watch(conversationRepositoryProvider).getConversations();
    });

/// Compatibility lookup for the legacy professor TA-team route. The route
/// keeps its existing profile payload and resolves to the shared conversation
/// record/thread implementation.
final professorTeamConversationProvider = FutureProvider.autoDispose
    .family<ConversationRecord?, String>((ref, professorId) async {
      final auth = ref.watch(authControllerProvider);
      if (!auth.isReady || !auth.hasPermission(RolePermission.accessForums)) {
        return null;
      }
      final conversations = await ref
          .watch(conversationRepositoryProvider)
          .getConversations();
      for (final conversation in conversations) {
        if (conversation.isGroup &&
            conversation.members.any(
              (member) => member.userId == professorId,
            )) {
          return conversation;
        }
      }
      return null;
    });

final conversationProvider = FutureProvider.autoDispose
    .family<ConversationRecord?, String>((ref, id) {
      final auth = ref.watch(authControllerProvider);
      if (!auth.isReady || !auth.hasPermission(RolePermission.accessForums)) {
        return null;
      }
      return ref.watch(conversationRepositoryProvider).getConversation(id);
    });

final messagesProvider = FutureProvider.autoDispose
    .family<List<MessageRecord>, String>((ref, id) {
      final auth = ref.watch(authControllerProvider);
      if (!auth.isReady || !auth.hasPermission(RolePermission.accessForums)) {
        return const [];
      }
      return ref.watch(conversationRepositoryProvider).getMessages(id);
    });
