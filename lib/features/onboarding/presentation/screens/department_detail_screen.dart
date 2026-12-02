import 'package:horus/features/academic/academic.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/features/institutional/institutional.dart';
import 'package:horus/features/profiles/profiles.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/features/colleges/presentation/catalog/academic_catalog_widgets.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class DepartmentDetailScreen extends ConsumerWidget {
  const DepartmentDetailScreen({
    super.key,
    required this.department,
    required this.color,
  });

  final DepartmentModel department;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = t.$meta.locale.languageCode == 'ar';
    final name = isArabic ? department.nameAr : department.nameEn;
    final description = isArabic
        ? department.descriptionAr ?? department.descriptionEn
        : department.descriptionEn ?? department.descriptionAr;
    final theme = Theme.of(context);
    final hasBuilding = department.building?.trim().isNotEmpty == true;
    final overview = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (description?.trim().isNotEmpty == true) ...[
          Text(t.extracted.description, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          HorusCard(
            child: Text(description!, style: theme.textTheme.bodyLarge),
          ),
        ],
        if (hasBuilding || department.floor != null) ...[
          const SizedBox(height: AppSpacing.md),
          HorusCard(
            child: Wrap(
              spacing: AppSpacing.xl,
              runSpacing: AppSpacing.md,
              children: [
                if (hasBuilding)
                  _DetailValue(
                    label: t.extracted.building,
                    value: department.building!,
                  ),
                if (department.floor != null)
                  _DetailValue(
                    label: t.schedule.floor,
                    value: department.floor.toString(),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
    final leadership = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          t.colleges.details.head_of_dept,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.sm),
        _DepartmentHeadCard(
          headId: department.headId,
          color: theme.colorScheme.primary,
        ),
      ],
    );
    return HorusPageScaffold(
      appBar: AppBar(
        title: Text(t.extracted.scientific_departments),
        leading: BackButton(onPressed: () => context.backToHorus()),
      ),
      body: ListView(
        children: [
          AcademicCatalogHero(
            facultyId: department.collegeId,
            entityId: department.id,
            preview: true,
            fallbackIcon: Icons.account_tree_outlined,
            title: name,
            subtitle: department.code?.trim().isNotEmpty == true
                ? department.code!
                : t.colleges.details.departments,
          ),
          const SizedBox(height: AppSpacing.fieldSpacing),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 1000 &&
                  MediaQuery.textScalerOf(context).scale(16) <= 24) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: overview),
                    const SizedBox(width: AppSpacing.gridSpacing),
                    if (department.headId != null) Expanded(child: leadership),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  overview,
                  const SizedBox(height: AppSpacing.fieldSpacing),
                  if (department.headId != null) leadership,
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.fieldSpacing),
        ],
      ),
    );
  }
}

class _DetailValue extends StatelessWidget {
  const _DetailValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(value, style: theme.textTheme.titleMedium),
      ],
    );
  }
}

class _DepartmentHeadCard extends ConsumerWidget {
  const _DepartmentHeadCard({required this.headId, required this.color});

  final String? headId;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    if (headId == null) {
      return AppCard(
        variant: AppCardVariant.standard,
        child: Row(
          children: [
            Icon(
              LucideIcons.userRound,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(t.academic.no_data)),
          ],
        ),
      );
    }

    final profileAsync = ref.watch(
      profileDirectoryProvider(ProfileDirectoryFilter(profileId: headId)),
    );
    return profileAsync.when(
      loading: () => const AppCard(child: HorusLoadingState(inline: true)),
      error: (error, stackTrace) => HorusErrorState(
        message: t.academic.error,
        onRetry: () => ref.invalidate(
          profileDirectoryProvider(ProfileDirectoryFilter(profileId: headId)),
        ),
      ),
      data: (profiles) {
        final profile = profiles
            .where((candidate) => candidate.id == headId)
            .firstOrNull;
        if (profile == null) {
          return HorusEmptyState(
            icon: LucideIcons.userRound,
            title: t.academic.no_data,
          );
        }
        return _HeadIdentity(profile: profile, color: color);
      },
    );
  }
}

class _HeadIdentity extends ConsumerWidget {
  const _HeadIdentity({required this.profile, required this.color});

  final DirectoryProfileModel profile;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = t.$meta.locale.languageCode == 'ar';
    final name = isArabic
        ? profile.fullNameAr ?? profile.fullName
        : profile.fullName;
    final ratingAsync = ref.watch(professorAverageRatingProvider(profile.id));
    final theme = Theme.of(context);

    return AppCard(
      variant: AppCardVariant.academic,
      child: Wrap(
        spacing: 20,
        runSpacing: 20,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 280,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  foregroundImage: profile.avatarUrl == null
                      ? null
                      : NetworkImage(profile.avatarUrl!),
                  child: profile.avatarUrl == null
                      ? const Icon(LucideIcons.userRound)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(name, style: theme.textTheme.titleMedium)),
              ],
            ),
          ),
          ratingAsync.when(
            loading: () => const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            error: (error, stackTrace) => const SizedBox.shrink(),
            data: (rating) => Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(LucideIcons.star, size: 18, color: color),
                Text('$rating / 5', style: theme.textTheme.bodyMedium),
                Text(
                  t.academic.rating,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
