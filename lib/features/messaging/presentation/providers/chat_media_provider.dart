import 'conversation_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import '../../data/models/chat_attachment.dart';
import '../../data/repositories/chat_media_repository.dart';

final chatMediaSupportedProvider = FutureProvider<bool>((ref) {
  final actor = ref.watch(authControllerProvider);
  if (!actor.isReady || !actor.hasPermission(RolePermission.accessMessaging)) {
    return false;
  }
  return ref.watch(chatMediaRepositoryProvider).supported();
}, retry: (_, _) => null);
final chatAttachmentBytesProvider = FutureProvider.autoDispose
    .family<List<int>, String>((ref, id) async {
      final actor = ref.watch(authControllerProvider);
      if (!actor.isReady ||
          !actor.hasPermission(RolePermission.accessMessaging)) {
        throw StateError('Media unavailable');
      }
      final bytes = await ref
          .watch(chatMediaRepositoryProvider)
          .download(actor.user!.id, id)
          .timeout(const Duration(seconds: 35));
      if (!ref.mounted || !identical(ref.read(authControllerProvider), actor)) {
        throw StateError('Media identity changed');
      }
      return bytes;
    }, retry: (_, _) => null);
final chatMessageAttachmentsProvider = FutureProvider.autoDispose
    .family<List<ChatAttachment>, (String, DateTime)>((ref, key) {
      final actor = ref.watch(authControllerProvider);
      if (!actor.isReady ||
          ref.watch(chatMediaSupportedProvider).asData?.value != true) {
        return const [];
      }
      return ref
          .watch(chatMediaRepositoryProvider)
          .messageAttachments(key.$1, key.$2);
    }, retry: (_, _) => null);

final chatAttachmentIndexProvider = FutureProvider.autoDispose
    .family<Map<String, List<ChatAttachment>>, String>((ref, conversationId) {
      final actor = ref.watch(authControllerProvider);
      final messages = ref
          .watch(messagesProvider(conversationId))
          .asData
          ?.value;
      if (!actor.isReady ||
          ref.watch(chatMediaSupportedProvider).asData?.value != true ||
          messages == null) {
        return const {};
      }
      return ref
          .watch(chatMediaRepositoryProvider)
          .attachmentBatch(messages.take(100).map((m) => m.id).toList());
    }, retry: (_, _) => null);
