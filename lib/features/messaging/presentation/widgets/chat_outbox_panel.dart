import 'package:horus/core/theme/app_spacing.dart';
import 'package:file_selector/file_selector.dart';
import '../providers/chat_privacy_provider.dart';
import '../../data/models/chat_attachment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import '../../data/models/chat_pending_message.dart';
import '../providers/chat_outbox_provider.dart';

Future<void> showChatOutbox(BuildContext context, {String? conversationId}) =>
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (_) => FractionallySizedBox(
        heightFactor: .8,
        child: _ChatOutboxSheet(conversationId: conversationId),
      ),
    );

class ChatOutboxPanel extends ConsumerWidget {
  const ChatOutboxPanel({super.key, required this.conversationId});
  final String conversationId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actor = ref.watch(authControllerProvider);
    if (!actor.isReady ||
        !actor.hasPermission(RolePermission.accessMessaging)) {
      return const SizedBox.shrink();
    }
    final queue = ref.watch(chatOutboxProvider);
    if (queue.hasError) {
      return TextButton.icon(
        onPressed: () => ref.invalidate(chatOutboxProvider),
        icon: const Icon(Icons.refresh),
        label: Text(t.messaging.outbox_unavailable),
      );
    }
    final entries =
        queue.asData?.value.entries
            .where((entry) => entry.conversationId == conversationId)
            .toList() ??
        [];
    if (entries.isEmpty) return const SizedBox.shrink();
    final value = queue.asData?.value;
    final uploading = value?.phase == ChatOutboxPhase.uploading;
    final active = entries
        .where((entry) => entry.operationId == value?.sendingOperation)
        .firstOrNull;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          if (active != null)
            SizedBox.square(
              dimension: 48,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: uploading ? value!.uploadProgress : null,
                    strokeWidth: 2,
                  ),
                  if (uploading)
                    IconButton(
                      padding: EdgeInsets.zero,
                      tooltip: t.messaging.media.cancel_upload,
                      onPressed: () {
                        try {
                          ref
                              .read(chatOutboxProvider.notifier)
                              .cancelUpload(active);
                        } catch (_) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(t.messaging.outbox_unavailable),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.close, size: 16),
                    ),
                ],
              ),
            ),
          Expanded(
            child: TextButton.icon(
              onPressed: () =>
                  showChatOutbox(context, conversationId: conversationId),
              icon: const Icon(Icons.outbox_outlined),
              label: Text(t.messaging.outbox_count(count: entries.length)),
            ),
          ),
        ],
      ),
    );
  }
}

class ChatOutboxAction extends ConsumerWidget {
  const ChatOutboxAction({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actor = ref.watch(authControllerProvider);
    if (!actor.isReady ||
        !actor.hasPermission(RolePermission.accessMessaging)) {
      return const SizedBox.shrink();
    }
    final entries = ref.watch(chatOutboxProvider).asData?.value.entries ?? [];
    if (entries.isEmpty) return const SizedBox.shrink();
    return IconButton(
      tooltip: t.messaging.outbox_title,
      onPressed: () => showChatOutbox(context),
      icon: Badge(
        label: Text('${entries.length}'),
        child: const Icon(Icons.outbox_outlined),
      ),
    );
  }
}

class _ChatOutboxSheet extends ConsumerWidget {
  const _ChatOutboxSheet({this.conversationId});
  final String? conversationId;
  Future<void> _action(
    BuildContext context,
    WidgetRef ref,
    ChatPendingMessage entry, {
    bool remove = false,
  }) async {
    final actor = ref.read(authControllerProvider);
    if (!actor.isReady || entry.senderId != actor.user?.id) return;
    if (remove && entry.attempts > 0) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(t.messaging.outbox_remove),
          content: Text(t.messaging.outbox_remove_notice),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(t.shared.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(t.messaging.outbox_remove),
            ),
          ],
        ),
      );
      if (!context.mounted ||
          confirmed != true ||
          !identical(ref.read(authControllerProvider), actor)) {
        return;
      }
    }
    try {
      final controller = ref.read(chatOutboxProvider.notifier);
      if (remove) {
        await controller.removeLocal(entry);
      } else {
        await controller.retry(entry);
      }
    } catch (_) {
      if (context.mounted &&
          identical(ref.read(authControllerProvider), actor)) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(t.messaging.outbox_unavailable)));
      }
    }
  }

  Future<void> _reselect(
    BuildContext context,
    WidgetRef ref,
    ChatPendingMessage entry,
    ChatPendingAttachment asset,
  ) async {
    final actor = ref.read(authControllerProvider);
    try {
      final file = await openFile();
      if (file == null ||
          !context.mounted ||
          !await awaitChatAuthorization(ref, actor)) {
        return;
      }
      await ref.read(chatOutboxProvider.future);
      await ref
          .read(chatOutboxProvider.notifier)
          .reselectSource(entry, asset, file);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.messaging.media.missing_source)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actor = ref.watch(authControllerProvider);
    if (!actor.isReady ||
        !actor.hasPermission(RolePermission.accessMessaging)) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  t.messaging.outbox_title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: t.shared.close,
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        Expanded(
          child: ref
              .watch(chatOutboxProvider)
              .when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => Center(
                  child: TextButton(
                    onPressed: () => ref.invalidate(chatOutboxProvider),
                    child: Text(t.shared.retry),
                  ),
                ),
                data: (queue) {
                  final entries = queue.entries
                      .where(
                        (entry) =>
                            conversationId == null ||
                            entry.conversationId == conversationId,
                      )
                      .toList();
                  if (entries.isEmpty) {
                    return Center(child: Text(t.messaging.outbox_empty));
                  }
                  return ListView.builder(
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      final busy = queue.sendingOperation == entry.operationId;
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.content,
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                            ),
                            for (final asset in entry.attachments)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      asset.filename,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (!busy && !asset.ready)
                                      TextButton(
                                        onPressed: () => _reselect(
                                          context,
                                          ref,
                                          entry,
                                          asset,
                                        ),
                                        child: Text(t.messaging.media.reselect),
                                      ),
                                  ],
                                ),
                              ),
                            if (busy &&
                                queue.phase == ChatOutboxPhase.uploading)
                              LinearProgressIndicator(
                                value: queue.uploadProgress,
                              ),
                            const SizedBox(height: 4),
                            Text(
                              busy
                                  ? queue.phase == ChatOutboxPhase.uploading
                                        ? queue.uploadProgress >= 1
                                              ? t.messaging.media.processing
                                              : t.messaging.media.uploading(
                                                  name: entry.attachments
                                                      .map(
                                                        (asset) =>
                                                            asset.filename,
                                                      )
                                                      .join(', '),
                                                )
                                        : t.messaging.outbox_sending
                                  : entry.needsRetry
                                  ? t.messaging.outbox_review
                                  : t.messaging.outbox_waiting,
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                            Wrap(
                              children: [
                                if (busy &&
                                    queue.phase == ChatOutboxPhase.uploading)
                                  TextButton.icon(
                                    onPressed: () {
                                      try {
                                        ref
                                            .read(chatOutboxProvider.notifier)
                                            .cancelUpload(entry);
                                      } catch (_) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              t.messaging.outbox_unavailable,
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                    icon: const Icon(Icons.stop),
                                    label: Text(
                                      t.messaging.media.cancel_upload,
                                    ),
                                  ),
                                TextButton.icon(
                                  onPressed: busy
                                      ? null
                                      : () => _action(context, ref, entry),
                                  icon: const Icon(Icons.refresh),
                                  label: Text(t.shared.retry),
                                ),
                                TextButton.icon(
                                  onPressed: busy
                                      ? null
                                      : () => _action(
                                          context,
                                          ref,
                                          entry,
                                          remove: true,
                                        ),
                                  icon: const Icon(Icons.remove_circle_outline),
                                  label: Text(t.messaging.outbox_remove),
                                ),
                              ],
                            ),
                            const Divider(),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
        ),
      ],
    );
  }
}
