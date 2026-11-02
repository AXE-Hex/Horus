import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import '../../data/repositories/chat_presence_repository.dart';
import 'chat_presence_provider.dart';
import 'conversation_provider.dart';

/// Owner-only unread tracking; never publishes Invisible activity to peers.
final chatPrivateReadCutoffsProvider = FutureProvider.autoDispose
    .family<Map<String, DateTime>, String>((ref, idsKey) async {
      final actor = ref.watch(authControllerProvider);
      if (!actor.isReady ||
          ref.watch(chatPresenceProvider).asData?.value == null) {
        return const {};
      }
      // A visible-read refresh must also reload private Invisible cutoffs.
      ref.watch(conversationsProvider);
      final ids = idsKey.split(',').where((id) => id.isNotEmpty).toList();
      final repository = ref.watch(chatPresenceRepositoryProvider);
      final result = <String, DateTime>{};
      for (var offset = 0; offset < ids.length; offset += 100) {
        result.addAll(
          await repository.privateReadCutoffs(
            ids.sublist(offset, (offset + 100).clamp(0, ids.length)),
          ),
        );
      }
      if (!ref.mounted || !identical(ref.read(authControllerProvider), actor)) {
        return const {};
      }
      return result;
    }, retry: (_, _) => null);
