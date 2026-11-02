import '../../data/models/chat_message_receipt_info.dart';
import '../../data/models/chat_message_details.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';

final canMessageCollegeMemberProvider = FutureProvider.autoDispose
    .family<bool, String>((ref, peerId) {
      final auth = ref.watch(authControllerProvider);
      if (!auth.isReady ||
          auth.user!.id == peerId ||
          !auth.hasPermission(RolePermission.accessMessaging)) {
        return false;
      }
      return ref
          .watch(conversationRepositoryProvider)
          .canMessageCollegeMember(peerId);
    }, retry: (attempt, error) => null);

final inboxChangesProvider = StreamProvider.autoDispose<int>((ref) {
  final auth = ref.watch(authControllerProvider);
  if (!auth.isReady || !auth.hasPermission(RolePermission.accessMessaging)) {
    return const Stream.empty();
  }
  return ref.watch(conversationRepositoryProvider).watchInboxChanges();
});

final conversationsProvider =
    FutureProvider.autoDispose<List<ConversationRecord>>((ref) {
      final auth = ref.watch(authControllerProvider);
      if (!auth.isReady ||
          !auth.hasPermission(RolePermission.accessMessaging)) {
        return const [];
      }
      ref.listen(inboxChangesProvider, (previous, next) {
        if (next.hasValue && !next.isLoading && !next.hasError) {
          ref.invalidateSelf();
        }
      });
      return ref.watch(conversationRepositoryProvider).getConversations();
    });

/// Compatibility lookup for the legacy professor TA-team route. The route
/// keeps its existing profile payload and resolves to the shared conversation
/// record/thread implementation.
final professorTeamConversationProvider = FutureProvider.autoDispose
    .family<ConversationRecord?, String>((ref, professorId) async {
      final auth = ref.watch(authControllerProvider);
      if (!auth.isReady ||
          !auth.hasPermission(RolePermission.accessMessaging)) {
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
      if (!auth.isReady ||
          !auth.hasPermission(RolePermission.accessMessaging)) {
        return null;
      }
      return ref.watch(conversationRepositoryProvider).getConversation(id);
    });

final messageChangesProvider = StreamProvider.autoDispose.family<int, String>((
  ref,
  id,
) {
  final auth = ref.watch(authControllerProvider);
  if (!auth.isReady || !auth.hasPermission(RolePermission.accessMessaging)) {
    return const Stream.empty();
  }
  return ref.watch(conversationRepositoryProvider).watchMessageChanges(id);
});

final messagesProvider = FutureProvider.autoDispose
    .family<List<MessageRecord>, String>((ref, id) {
      final auth = ref.watch(authControllerProvider);
      if (!auth.isReady ||
          !auth.hasPermission(RolePermission.accessMessaging)) {
        return const [];
      }
      ref.listen(messageChangesProvider(id), (previous, next) {
        if (next.hasValue && !next.isLoading && !next.hasError) {
          ref.invalidateSelf();
        }
      });
      return ref.watch(conversationRepositoryProvider).getMessages(id);
    });

final receiptChangesProvider = StreamProvider.autoDispose.family<int, String>((
  ref,
  id,
) {
  final auth = ref.watch(authControllerProvider);
  if (!auth.isReady || !auth.hasPermission(RolePermission.accessMessaging)) {
    return const Stream.empty();
  }
  return ref.watch(conversationRepositoryProvider).watchReceiptChanges(id);
});

final messageDetailsProvider = FutureProvider.autoDispose
    .family<Map<String, ChatMessageDetails>, String>((ref, id) async {
      final auth = ref.watch(authControllerProvider);
      if (!auth.isReady ||
          !auth.hasPermission(RolePermission.accessMessaging)) {
        return const {};
      }
      ref.listen(receiptChangesProvider(id), (previous, next) {
        if (next.hasValue && !next.isLoading && !next.hasError) {
          ref.invalidateSelf();
        }
      });
      final repository = ref.watch(conversationRepositoryProvider);
      final messages = await ref.watch(messagesProvider(id).future);
      return repository.messageDetailsBatch(id, messages);
    });

final messageReceiptInfoProvider = FutureProvider.autoDispose
    .family<ChatMessageReceiptInfo?, MessageRecord>((ref, message) {
      final auth = ref.watch(authControllerProvider);
      if (!auth.isReady ||
          !auth.hasPermission(RolePermission.accessMessaging) ||
          auth.user!.id != message.senderId) {
        return null;
      }
      ref.listen(messageChangesProvider(message.conversationId), (
        previous,
        next,
      ) {
        if (next.hasValue && !next.isLoading && !next.hasError) {
          ref.invalidateSelf();
        }
      });
      ref.listen(receiptChangesProvider(message.conversationId), (
        previous,
        next,
      ) {
        if (next.hasValue && !next.isLoading && !next.hasError) {
          ref.invalidateSelf();
        }
      });
      return ref
          .watch(conversationRepositoryProvider)
          .messageReceiptInfo(message);
    });
