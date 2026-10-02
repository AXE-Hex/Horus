import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/shared/data/notification_provider.dart';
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
    final content = notificationsAsync.when(
      loading: () => const HorusLoadingState(),
      error: (_, _) => HorusErrorState(
        message: t.shared.error,
        onRetry: () => ref.invalidate(notificationControllerProvider),
      ),
      data: (notifications) => notifications.isEmpty
          ? HorusEmptyState(
              icon: Icons.notifications_off_outlined,
              title: t.shared.no_notifications_yet,
            )
          : ListView.separated(
              itemCount: notifications.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) => _notificationCard(
                context,
                notifications[index],
                onTap: () {
                  HapticFeedback.selectionClick();
                  ref
                      .read(notificationControllerProvider.notifier)
                      .markAsRead(notifications[index].id);
                },
              ),
            ),
    );

    return HorusPageScaffold(
      maxContentWidth: AppLayout.readingWidth,
      appBar: HorusAppBar(
        title: Text(t.shared.notifications),
        leading: IconButton(
          tooltip: t.common.back,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.backToHorus(),
        ),
        actions: [
          HorusIconButton(
            icon: Icons.done_all,
            label: t.extracted.mark_all_as_read,
            onPressed: () {
              HapticFeedback.selectionClick();
              ref.read(notificationControllerProvider.notifier).markAllAsRead();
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
    required VoidCallback onTap,
  }) {
    final icon = switch (note.category) {
      NotificationCategory.academic => Icons.menu_book_outlined,
      NotificationCategory.finance => Icons.payments_outlined,
      NotificationCategory.security => Icons.shield_outlined,
      NotificationCategory.social => Icons.people_outline,
      NotificationCategory.general => Icons.notifications_outlined,
    };

    return Semantics(
      button: true,
      label:
          '${note.title}. ${note.isRead ? t.extracted.read : t.extracted.unread}',
      child: HorusCard(
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note.title,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    note.message,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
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
