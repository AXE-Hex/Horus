import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/features/shared/data/notification_action.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/shared/presentation/providers/notification_provider.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_app_bar.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_icon_button.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:horus/shared/widgets/horus_status_chip.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationControllerProvider);
    final controller = ref.read(notificationControllerProvider.notifier);
    final content = notificationsAsync.when(
      skipLoadingOnRefresh: false,
      skipLoadingOnReload: false,
      loading: () => const HorusLoadingState(),
      error: (_, _) => HorusErrorState(
        message: t.shared.error,
        onRetry: () => ref.invalidate(notificationControllerProvider),
      ),
      data: (page) => Column(
        children: [
          if (page.updateFailed)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Semantics(
                liveRegion: true,
                child: Text(t.shared.notifications_update_failed),
              ),
            ),
          Expanded(
            child: page.items.isEmpty
                ? HorusEmptyState(
                    icon: Icons.notifications_off_outlined,
                    title: t.shared.no_notifications_yet,
                  )
                : ListView.separated(
                    itemCount: page.items.length + (page.hasMore ? 1 : 0),
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      if (index == page.items.length) {
                        return page.isLoadingMore
                            ? const Center(child: CircularProgressIndicator())
                            : TextButton(
                                onPressed: page.isUpdating
                                    ? null
                                    : controller.loadMore,
                                child: Text(
                                  page.loadMoreFailed
                                      ? t.shared.notifications_retry
                                      : t.shared.notifications_load_more,
                                ),
                              );
                      }
                      final note = page.items[index];
                      return _notificationCard(
                        context,
                        note,
                        onTap: page.isUpdating || page.isLoadingMore
                            ? null
                            : () async {
                                HapticFeedback.selectionClick();
                                final auth = ref.read(authControllerProvider);
                                final sourceRoute = ModalRoute.of(context);
                                final acknowledged = await controller
                                    .markAsRead(note.id);
                                if (!acknowledged ||
                                    !context.mounted ||
                                    sourceRoute?.isCurrent != true) {
                                  return;
                                }
                                final current = ref.read(
                                  authControllerProvider,
                                );
                                if (current.user?.id != auth.user?.id) return;
                                final path = permittedNotificationAction(
                                  note.actionUrl,
                                  current,
                                );
                                if (path != null) context.push(path);
                              },
                      );
                    },
                  ),
          ),
        ],
      ),
    );

    return HorusPageScaffold(
      appBar: HorusAppBar(
        title: Text(t.shared.notifications),
        leading: IconButton(
          tooltip: t.common.back,
          icon: const BackButtonIcon(),
          onPressed: () => context.backToHorus(),
        ),
        actions: [
          HorusIconButton(
            icon: Icons.done_all,
            label: t.extracted.mark_all_as_read,
            onPressed:
                notificationsAsync.value == null ||
                    notificationsAsync.isLoading ||
                    notificationsAsync.value!.isUpdating ||
                    notificationsAsync.value!.isLoadingMore ||
                    !notificationsAsync.value!.items.any((note) => !note.isRead)
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    controller.markAllAsRead();
                  },
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: content,
    );
  }

  Widget _notificationCard(
    BuildContext context,
    AppNotification note, {
    required VoidCallback? onTap,
  }) {
    final icon = switch (note.category) {
      NotificationCategory.academic => Icons.menu_book_outlined,
      NotificationCategory.finance => Icons.payments_outlined,
      NotificationCategory.security => Icons.shield_outlined,
      NotificationCategory.social => Icons.people_outline,
      NotificationCategory.general => Icons.notifications_outlined,
    };

    final arabic = t.$meta.locale.languageCode == 'ar';
    final title = arabic && note.titleAr?.trim().isNotEmpty == true
        ? note.titleAr!
        : note.title;
    final message = arabic && note.messageAr?.trim().isNotEmpty == true
        ? note.messageAr!
        : note.message;
    return Semantics(
      button: onTap != null,
      label: '$title. ${note.isRead ? t.extracted.read : t.extracted.unread}',
      child: HorusCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
              child: Icon(
                icon,
                size: 19,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(message, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    MaterialLocalizations.of(
                      context,
                    ).formatMediumDate(note.timestamp),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (!note.isRead) ...[
              const SizedBox(width: AppSpacing.sm),
              HorusStatusChip(
                label: t.extracted.unread,
                kind: HorusStatusKind.info,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
