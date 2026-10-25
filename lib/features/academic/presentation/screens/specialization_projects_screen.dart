import 'package:horus/core/theme/horus_theme_extensions.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/style_provider.dart';
import 'package:horus/features/shared/presentation/widgets/glass_app_bar.dart';
import 'package:horus/features/shared/presentation/widgets/glass_container.dart';
import 'package:horus/features/shared/presentation/widgets/glass_scaffold.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';
import 'package:horus/features/institutional/data/models/institutional_models.dart';

final departmentProjectsProvider = FutureProvider.autoDispose
    .family<
      List<DepartmentProjectModel>,
      ({String userId, String departmentId})
    >((ref, identity) async {
      final auth = ref.watch(authControllerProvider);
      if (!canAccessRouteForState('/specialization-projects', auth) ||
          auth.user?.id != identity.userId ||
          auth.profile?.departmentId != identity.departmentId) {
        return [];
      }
      return await ref
          .read(academicRepositoryProvider)
          .getDepartmentProjects(identity.departmentId);
    });

class SpecializationProjectsScreen extends ConsumerWidget {
  const SpecializationProjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appStyle = ref.watch(styleControllerProvider);
    final isGlass = appStyle.value == AppStyle.glass;
    final isArabic = t.$meta.locale.languageCode == 'ar';

    final auth = ref.watch(authControllerProvider);
    final departmentId =
        canAccessRouteForState('/specialization-projects', auth)
        ? auth.profile?.departmentId
        : null;

    if (departmentId == null || departmentId.isEmpty) {
      final noDepBody = CustomScrollView(
        slivers: [
          GlassSliverAppBar(
            expandedHeight: 120,
            floating: true,
            pinned: true,
            backgroundColor: AppColors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(
                LucideIcons.arrowLeft,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              onPressed: () => context.backToHorus(),
            ),
            title: Text(
              t.academic.specialization_projects,
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            centerTitle: true,
          ),
          SliverFillRemaining(
            child: HorusEmptyState(
              icon: LucideIcons.folderX,
              title: t.extracted.no_projects_available_yet,
            ),
          ),
        ],
      );
      return isGlass
          ? GlassScaffold(body: noDepBody)
          : Scaffold(body: noDepBody);
    }

    final projectIdentity = (userId: auth.user!.id, departmentId: departmentId);
    final projectsAsync = ref.watch(
      departmentProjectsProvider(projectIdentity),
    );

    final body = CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        GlassSliverAppBar(
          expandedHeight: 120,
          floating: true,
          pinned: true,
          backgroundColor: AppColors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              LucideIcons.arrowLeft,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            onPressed: () => context.backToHorus(),
          ),
          title: Text(
            t.academic.specialization_projects,
            style: GoogleFonts.outfit(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          centerTitle: true,
        ),
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: projectsAsync.when(
            data: (projects) {
              if (projects.isEmpty) {
                return SliverFillRemaining(
                  child: HorusEmptyState(
                    icon: LucideIcons.folderX,
                    title: t.extracted.no_projects_available_yet,
                  ),
                );
              }
              return SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final project = projects[index];
                  return _buildProjectCard(
                    context,
                    project,
                    isGlass,
                    isArabic,
                    index,
                  );
                }, childCount: projects.length),
              );
            },
            loading: () =>
                const SliverFillRemaining(child: HorusLoadingState()),
            error: (_, _) => SliverFillRemaining(
              child: HorusErrorState(
                message: t.enrollment.error_loading,
                onRetry: () =>
                    ref.invalidate(departmentProjectsProvider(projectIdentity)),
              ),
            ),
          ),
        ),
      ],
    );

    return isGlass ? GlassScaffold(body: body) : Scaffold(body: body);
  }

  Widget _buildProjectCard(
    BuildContext context,
    DepartmentProjectModel project,
    bool isGlass,
    bool isArabic,
    int index,
  ) {
    final title = isArabic ? project.titleAr : project.titleEn;
    final description = isArabic
        ? (project.descriptionAr ?? project.descriptionEn)
        : project.descriptionEn;
    final status = project.status.name;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child:
          GlassContainer(
                padding: const EdgeInsets.all(20),
                borderRadius: BorderRadius.circular(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: GoogleFonts.outfit(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                        _buildStatusBadge(context, status, isArabic),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      description ?? '',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Icon(
                          LucideIcons.calendar,
                          size: 16,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          DateTime.parse(
                            project.createdAt.toIso8601String(),
                          ).toLocal().toString().split(' ')[0],
                          style: GoogleFonts.shareTechMono(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: null,
                          child: Row(
                            children: [
                              Text(
                                t.extracted.details,
                                style: TextStyle(
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                LucideIcons.chevronRight,
                                size: 16,
                                color: Theme.of(context).primaryColor,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
              .animate(delay: (index * 100).ms)
              .fadeIn(duration: 500.ms)
              .slideX(begin: 0.1, end: 0),
    );
  }

  Widget _buildStatusBadge(BuildContext context, String status, bool isArabic) {
    Color color = HorusSemanticColors.of(context).info;
    String text = status;

    switch (status) {
      case 'active':
        color = HorusSemanticColors.of(context).success;
        text = t.extracted.active;
        break;
      case 'completed':
        color = HorusSemanticColors.of(context).info;
        text = t.extracted.completed;
        break;
      case 'paused':
        color = HorusSemanticColors.of(context).warning;
        text = t.extracted.paused;
        break;
      case 'cancelled':
        color = HorusSemanticColors.of(context).danger;
        text = t.extracted.cancelled;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
