import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/features/academic/presentation/providers/professor_provider.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/core/theme/horus_theme_extensions.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:horus/features/academic/data/models/professor_profile_models.dart';
import 'package:horus/features/shared/presentation/widgets/horus_empty_state.dart';
import 'package:horus/features/academic/data/repositories/professor_repository.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ManageTasScreen extends HookConsumerWidget {
  final ProfessorProfile profile;
  final String? courseId;

  const ManageTasScreen({super.key, required this.profile, this.courseId});

  List<TeachingAssistant> _assignmentsFor(ProfessorProfile? currentProfile) {
    final assignments = currentProfile?.teachingAssistants ?? [];
    final selectedCourseId = courseId;
    if (selectedCourseId == null) return assignments;
    return assignments.where((ta) => ta.courseId == selectedCourseId).toList();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(authenticatedUiScopeProvider);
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
                    ref,
                    _assignmentsFor(currentProfile),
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
          final tas = _assignmentsFor(currentProfile);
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
    final scope = ref.read(authenticatedUiScopeProvider);
    bool ownsAction() =>
        context.mounted &&
        ref.read(authControllerProvider).isReady &&
        ref.read(authenticatedUiScopeProvider) == scope;
    if (!ownsAction()) return;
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

    if (confirmed == true && profile != null && ownsAction()) {
      try {
        await ref.read(professorRepositoryProvider).removeTA(ta.id);
      } catch (_) {
        if (context.mounted && ownsAction()) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(t.academic.error)));
        }
        return;
      }
      if (!context.mounted || !ownsAction()) return;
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
    WidgetRef ownerRef,
    List<TeachingAssistant> currentTAs,
    ProfessorProfile? profile,
  ) {
    if (!ownerRef.read(authControllerProvider).isReady) return;
    final selectedCourseId = courseId;
    if (selectedCourseId == null) return;
    final ownerContext = context;
    final scope = ownerRef.read(authenticatedUiScopeProvider);
    final color = Theme.of(context).colorScheme.primary;
    final assignedProfiles = currentTAs
        .map((assignment) => assignment.profileId ?? assignment.id)
        .toSet();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => HookConsumer(
        builder: (context, ref, child) {
          final isSubmitting = useState(false);
          final activeScope = ref.watch(authenticatedUiScopeProvider);
          final ready = ref.watch(
            authControllerProvider.select((actor) => actor.isReady),
          );
          if (activeScope != scope) {
            final route = ModalRoute.of(context);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              final navigator = route?.navigator;
              if (!context.mounted ||
                  route == null ||
                  !route.isActive ||
                  navigator == null ||
                  !navigator.mounted) {
                return;
              }
              if (route.isCurrent) {
                navigator.pop();
              } else {
                navigator.removeRoute(route);
              }
            });
            return const SizedBox.shrink();
          }
          if (!ready) {
            return SizedBox(
              height: MediaQuery.sizeOf(context).height * .9,
              child: HorusLoadingState(label: t.shared.loading),
            );
          }
          bool ownsAction() =>
              ownerContext.mounted &&
              context.mounted &&
              ref.read(authControllerProvider).isReady &&
              ref.read(authenticatedUiScopeProvider) == scope;
          final taAsync = ref.watch(availableTAsProvider);
          return ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * .9,
            ),
            child: CustomScrollView(
              shrinkWrap: true,
              slivers: [
                SliverPadding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.xl,
                    AppSpacing.xl,
                    AppSpacing.xl,
                    AppSpacing.md,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.academic.add_new_ta,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(t.academic.select_a_ta_from_the_list_to_a),
                        if (isSubmitting.value) ...[
                          const SizedBox(height: AppSpacing.sm),
                          LinearProgressIndicator(
                            semanticsLabel: t.shared.loading,
                          ),
                        ],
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
                        .where((ta) => !assignedProfiles.contains(ta.id))
                        .toList();
                    if (available.isEmpty) {
                      return SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          child: Text(t.academic.no_available_tas_currently),
                        ),
                      );
                    }
                    return SliverPadding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.xl,
                      ),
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
                                  onPressed:
                                      profile == null || isSubmitting.value
                                      ? null
                                      : () async {
                                          if (isSubmitting.value ||
                                              !ownsAction()) {
                                            return;
                                          }
                                          final messenger =
                                              ScaffoldMessenger.of(context);
                                          isSubmitting.value = true;
                                          try {
                                            await ref
                                                .read(
                                                  professorRepositoryProvider,
                                                )
                                                .addTA(
                                                  courseId: selectedCourseId,
                                                  assistantId: ta.id,
                                                );
                                          } catch (_) {
                                            if (context.mounted &&
                                                ownsAction()) {
                                              messenger.showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    t.academic.error,
                                                  ),
                                                ),
                                              );
                                            }
                                            return;
                                          } finally {
                                            if (context.mounted) {
                                              isSubmitting.value = false;
                                            }
                                          }
                                          if (!context.mounted ||
                                              !ownsAction()) {
                                            return;
                                          }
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
    final roleLabel = ta.role == UserRole.teachingAssistant.toDbString()
        ? t.roles.names.teaching_assistant
        : ta.role;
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
            children: [Text(roleLabel), Text(ta.email)],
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
