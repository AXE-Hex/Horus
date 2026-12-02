import 'package:horus/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_app_bar.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class StaffRatingDetailScreen extends ConsumerWidget {
  const StaffRatingDetailScreen({super.key, required this.staffMember});

  final Map<String, dynamic> staffMember;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = staffMember['name']?.toString() ?? '—';
    final role = staffMember['role']?.toString() ?? '—';
    final generalRating = staffMember['generalRating'] as double?;
    final curriculumRating = staffMember['curriculumRating'] as double?;
    final theme = Theme.of(context);

    return HorusPageScaffold(
      applyPagePadding: false,
      appBar: HorusAppBar(
        title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
        leading: IconButton(
          tooltip: t.shared.back,
          onPressed: () => context.backToHorus(),
          icon: const Icon(LucideIcons.arrowLeft),
        ),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 24, 24, 32),
        children: [
          AppCard(
            variant: AppCardVariant.academic,
            child: Row(
              children: [
                const CircleAvatar(child: Icon(LucideIcons.userRound)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: theme.textTheme.titleLarge),
                      Text(
                        role,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.fieldSpacing),
          Wrap(
            spacing: AppSpacing.gridSpacing,
            runSpacing: AppSpacing.gridSpacing,
            children: [
              _RatingValue(
                title: t.academic.rating,
                value: generalRating,
                icon: LucideIcons.userRound,
              ),
              _RatingValue(
                title: t.colleges.details.academic_statistics,
                value: curriculumRating,
                icon: LucideIcons.bookOpen,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.fieldSpacing),
          AppCard(
            variant: AppCardVariant.standard,
            child: Row(
              children: [
                const Icon(LucideIcons.messageSquareText),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.academic.reviews_unavailable),
                      Text(
                        t.academic.reviews_unavailable_description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.fieldSpacing),
          AppCard(
            variant: AppCardVariant.standard,
            padding: EdgeInsets.zero,
            onTap: () {
              HapticFeedback.selectionClick();
              final id = staffMember['id'];
              context.push(
                Uri(
                  path: '/submit-rating',
                  queryParameters: id is String ? {'staffId': id} : null,
                ).toString(),
                extra: staffMember,
              );
            },
            child: ListTile(
              minTileHeight: 56,
              leading: const Icon(LucideIcons.pencil),
              title: Text(t.academic.feedback),
              trailing: Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? LucideIcons.chevronLeft
                    : LucideIcons.chevronRight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingValue extends StatelessWidget {
  const _RatingValue({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final double? value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 220,
      child: AppCard(
        variant: AppCardVariant.academic,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(height: 8),
            Text(
              value?.toString() ?? '—',
              style: theme.textTheme.headlineSmall,
            ),
            Text(
              title,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
