import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/shared/data/shared_data_providers.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_app_bar.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:horus/shared/widgets/horus_status_chip.dart';

class SessionsScreen extends ConsumerWidget {
  const SessionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionsAsync = ref.watch(userSessionsProvider);
    final content = sessionsAsync.when(
      loading: () => const HorusLoadingState(),
      error: (_, _) => HorusErrorState(
        message: t.shared.error,
        onRetry: () => ref.invalidate(userSessionsProvider),
      ),
      data: (sessions) => sessions.isEmpty
          ? HorusEmptyState(
              icon: Icons.devices_outlined,
              title: t.shared.active_sessions,
              subtitle: t.academic.no_data,
            )
          : ListView.separated(
              itemCount: sessions.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final session = sessions[index];
                final active = session.isActive;
                final device = session.deviceName ?? t.shared.device;
                final location = session.location ?? '—';
                final activeLabel = active
                    ? t.academic.active
                    : t.academic.inactive;
                return HorusCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        active
                            ? Icons.smartphone
                            : Icons.desktop_windows_outlined,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              device,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              '$location • ${MaterialLocalizations.of(context).formatMediumDate(session.lastActive)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            HorusStatusChip(
                              label: activeLabel,
                              kind: active
                                  ? HorusStatusKind.success
                                  : HorusStatusKind.disabled,
                            ),
                          ],
                        ),
                      ),
                      if (!active)
                        TextButton(
                          onPressed: null,
                          child: Text(t.shared.logout),
                        ),
                    ],
                  ),
                );
              },
            ),
    );

    return HorusPageScaffold(
      maxContentWidth: AppLayout.readingWidth,
      appBar: HorusAppBar(title: Text(t.shared.active_sessions)),
      body: content,
    );
  }
}
