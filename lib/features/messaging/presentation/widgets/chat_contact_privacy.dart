import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';

final _contactBlockProvider = FutureProvider.autoDispose.family<bool?, String>((
  ref,
  peerId,
) {
  final actor = ref.watch(authControllerProvider);
  if (!actor.isReady || !actor.hasPermission(RolePermission.accessMessaging)) {
    return null;
  }
  return ref.watch(conversationRepositoryProvider).isContactBlocked(peerId);
});

class ChatContactPrivacy extends ConsumerWidget {
  const ChatContactPrivacy({super.key, required this.peerId});
  final String peerId;

  Future<void> _change(BuildContext context, WidgetRef ref) async {
    final actor = ref.read(authControllerProvider);
    if (!actor.isReady ||
        !actor.hasPermission(RolePermission.accessMessaging)) {
      return;
    }
    final repository = ref.read(conversationRepositoryProvider);
    try {
      final blocked = await repository.isContactBlocked(peerId);
      if (!context.mounted ||
          !identical(ref.read(authControllerProvider), actor)) {
        return;
      }
      if (blocked == null) {
        ref.invalidate(_contactBlockProvider(peerId));
        return;
      }
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(blocked ? t.messaging.unblock : t.messaging.block),
          content: Text(t.messaging.block_explanation),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(t.shared.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(blocked ? t.messaging.unblock : t.messaging.block),
            ),
          ],
        ),
      );
      if (!context.mounted ||
          confirmed != true ||
          !identical(ref.read(authControllerProvider), actor)) {
        return;
      }
      await repository.blockContact(peerId, blocked: !blocked);
      if (context.mounted &&
          identical(ref.read(authControllerProvider), actor)) {
        ref.invalidate(_contactBlockProvider(peerId));
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(t.messaging.contact_updated)));
      }
    } catch (_) {
      if (context.mounted &&
          identical(ref.read(authControllerProvider), actor)) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(t.messaging.action_failed)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(_contactBlockProvider(peerId))
      .when(
        loading: () => const SizedBox.shrink(),
        error: (_, _) => IconButton(
          tooltip: t.shared.retry,
          icon: const Icon(Icons.cloud_off_outlined),
          onPressed: () => ref.invalidate(_contactBlockProvider(peerId)),
        ),
        data: (blocked) => blocked == null
            ? const SizedBox.shrink()
            : IconButton(
                tooltip: t.messaging.contact_privacy,
                icon: Icon(blocked ? Icons.shield : Icons.shield_outlined),
                onPressed: () => _change(context, ref),
              ),
      );
}
