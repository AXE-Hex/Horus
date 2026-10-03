import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/features/academic/data/repositories/professor_repository.dart';
import 'package:horus/features/institutional/data/models/institutional_models.dart';
import 'package:horus/features/profiles/data/models/directory_profile_model.dart';
import 'package:horus/features/profiles/data/repositories/profile_directory_repository.dart';
import 'package:horus/shared/widgets/app_card.dart';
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
        ? department.descriptionAr
        : department.descriptionEn;
    final theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                leading: IconButton(
                  tooltip: t.shared.back,
                  onPressed: () => context.backToHorus(),
                  icon: const Icon(LucideIcons.arrowLeft),
                ),
                title: Text(name),
              ),
              SliverPadding(
                padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 32),
                sliver: SliverList.list(
                  children: [
                    Text(
                      t.extracted.description,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    AppCard(
                      variant: AppCardVariant.academic,
                      child: Text(
                        description?.trim().isNotEmpty == true
                            ? description!
                            : t.academic.no_data,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: description?.trim().isNotEmpty == true
                              ? theme.colorScheme.onSurface
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    if (department.building != null ||
                        department.floor != null) ...[
                      const SizedBox(height: 24),
                      AppCard(
                        variant: AppCardVariant.standard,
                        child: Wrap(
                          spacing: 28,
                          runSpacing: 12,
                          children: [
                            if (department.building != null)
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
                    const SizedBox(height: 24),
                    Text(
                      t.colleges.details.head_of_dept,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    _DepartmentHeadCard(
                      headId: department.headId,
                      color: color,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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
            data: (rating) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.star, size: 18, color: color),
                const SizedBox(width: 6),
                Text('$rating / 5', style: theme.textTheme.bodyMedium),
                const SizedBox(width: 6),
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
