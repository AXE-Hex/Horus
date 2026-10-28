import 'package:horus/features/academic/presentation/providers/professor_provider.dart';
import 'package:horus/core/theme/horus_theme_extensions.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:horus/features/academic/data/models/professor_profile_models.dart';
import 'package:horus/features/shared/presentation/widgets/horus_empty_state.dart';
import 'package:horus/features/academic/data/repositories/professor_repository.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ManageTasScreen extends HookConsumerWidget {
  final ProfessorProfile profile;
  final String? courseId;

  const ManageTasScreen({
    super.key,
    required this.profile,
    this.courseId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(professorProfileProvider);
    final color = Theme.of(context).colorScheme.primary;

    return HorusPageScaffold(
      appBar: AppBar(
        title: Text(t.academic.manage_tas),
        leading: BackButton(onPressed: () => context.backToHorus()),
        actions: [
          if (courseId != null)
            profileAsync.when(
              data: (currentProfile) => IconButton(
                tooltip: t.academic.add_new_ta,
                icon: const Icon(LucideIcons.userPlus),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  _showAddTaBottomSheet(
                    context,
                    color,
                    currentProfile?.teachingAssistants ?? [],
                    currentProfile,
                  );
                },
              ),
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
            ),
        ],
      ),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => HorusErrorState(
          message: t.academic.error,
          onRetry: () => ref.invalidate(professorProfileProvider),
        ),
        data: (currentProfile) {
          final tas = currentProfile?.teachingAssistants ?? [];
          if (tas.isEmpty) {
            return HorusEmptyState(
              icon: LucideIcons.users,
              title: t.academic.no_tas_assigned_yet,
              subtitle: t.academic.start_by_adding_the_first_ta_f,
            );
          }
          return ListView.builder(
            itemCount: tas.length,
            itemBuilder: (context, index) {
              final ta = tas[index];
              return _TACard(
                ta: ta,
                color: color,
                onDelete: () => _handleDelete(context, ref, ta, currentProfile),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _handleDelete(
    BuildContext context,
    WidgetRef ref,
    TeachingAssistant ta,
    ProfessorProfile? profile,
  ) async {
    HapticFeedback.heavyImpact();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          t.academic.confirm_removal,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          t.academic.are_you_sure_you_want_to_remov,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              t.academic.cancel,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: HorusSemanticColors.of(context).danger,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              t.academic.remove,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && profile != null) {
      try {
        await ref.read(professorRepositoryProvider).removeTA(ta.id);
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(t.academic.error)));
        }
        return;
      }
      if (!context.mounted) return;
      ref.invalidate(professorProfileProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: HorusSemanticColors.of(context).danger,
          content: Text(t.academic.removed_successfully),
        ),
      );
    }
  }

  void _showAddTaBottomSheet(
    BuildContext context,
    Color color,
    List<TeachingAssistant> currentTAs,
    ProfessorProfile? profile,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Consumer(
        builder: (context, ref, child) {
          final taAsync = ref.watch(availableTAsProvider);
          return SizedBox(
            height: MediaQuery.sizeOf(context).height * .9,
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.academic.add_new_ta,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(t.academic.select_a_ta_from_the_list_to_a),
                      ],
                    ),
                  ),
                ),
                taAsync.when(
                  loading: () => const SliverToBoxAdapter(
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (_, _) => SliverToBoxAdapter(
                    child: HorusErrorState(
                      message: t.academic.error,
                      onRetry: () => ref.invalidate(availableTAsProvider),
                    ),
                  ),
                  data: (tas) {
                    final available = tas
                        .where(
                          (ta) => !currentTAs.any(
                            (assigned) => assigned.id == ta.id,
                          ),
                        )
                        .toList();
                    if (available.isEmpty) {
                      return SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(t.academic.no_available_tas_currently),
                        ),
                      );
                    }
                    return SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final ta = available[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: AppCard(
                              padding: EdgeInsets.zero,
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: color.withValues(alpha: .15),
                                  child: Icon(
                                    LucideIcons.userPlus,
                                    color: color,
                                  ),
                                ),
                                title: Text(ta.name),
                                subtitle: Text(ta.email),
                                trailing: TextButton(
                                  onPressed: profile == null
                                      ? null
                                      : () async {
                                          final messenger =
                                              ScaffoldMessenger.of(context);
                                          try {
                                            await ref
                                                .read(
                                                  professorRepositoryProvider,
                                                )
                                                .addTA({
                                                  'professor_id': profile.id,
                                                  'course_id': courseId,
                                                  'profile_id': ta.id,
                                                  'ta_role': ta.role,
                                                  'is_active': true,
                                                });
                                          } catch (_) {
                                            if (context.mounted) {
                                              messenger.showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    t.academic.error,
                                                  ),
                                                ),
                                              );
                                            }
                                            return;
                                          }
                                          if (!context.mounted) return;
                                          ref.invalidate(
                                            professorProfileProvider,
                                          );
                                          Navigator.pop(context);
                                          messenger.showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                t.academic.added_successfully,
                                              ),
                                            ),
                                          );
                                        },
                                  child: Text(t.academic.add),
                                ),
                              ),
                            ),
                          );
                        }, childCount: available.length),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TACard extends StatelessWidget {
  final TeachingAssistant ta;
  final Color color;
  final VoidCallback onDelete;

  const _TACard({
    required this.ta,
    required this.color,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: color.withValues(alpha: .15),
            child: Icon(LucideIcons.user, color: color),
          ),
          title: Text(ta.name, style: theme.textTheme.titleSmall),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(ta.role), Text(ta.email)],
          ),
          trailing: IconButton(
            tooltip: t.academic.remove,
            icon: Icon(
              LucideIcons.trash2,
              color: HorusSemanticColors.of(context).danger,
            ),
            onPressed: onDelete,
          ),
        ),
      ),
    );
  }
}
