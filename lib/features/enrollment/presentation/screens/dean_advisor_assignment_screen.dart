import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:horus/features/enrollment/data/repositories/advisor_repository.dart';
import 'package:horus/features/enrollment/presentation/providers/advisor_provider.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:horus/shared/widgets/horus_status_chip.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class DeanAdvisorAssignmentScreen extends ConsumerStatefulWidget {
  const DeanAdvisorAssignmentScreen({super.key});

  @override
  ConsumerState<DeanAdvisorAssignmentScreen> createState() =>
      _DeanAdvisorAssignmentScreenState();
}

class _DeanAdvisorAssignmentScreenState
    extends ConsumerState<DeanAdvisorAssignmentScreen> {
  String _searchQuery = '';
  bool _onlyUnassigned = false;
  final _pendingAssignments = <(AuthenticatedUiScope, String)>{};

  @override
  Widget build(BuildContext context) {
    ref.watch(authenticatedUiScopeProvider);
    final auth = ref.watch(authControllerProvider);
    final collegeId = auth.profile?.collegeId ?? '';

    final studentsAsync = ref.watch(collegeStudentsProvider(collegeId));
    final advisorsAsync = ref.watch(collegeAdvisorsProvider(collegeId));

    final scaffoldBody = CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverAppBar(
          pinned: true,
          leading: BackButton(onPressed: () => context.backToHorus()),
          title: Text(t.enrollment.advisor_assignment),
          centerTitle: true,
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 0),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: t.enrollment.search_students,
                    prefixIcon: const Icon(LucideIcons.search),
                  ),
                  onChanged: (v) =>
                      setState(() => _searchQuery = v.toLowerCase()),
                ),
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilterChip(
                    avatar: const Icon(LucideIcons.userX, size: 16),
                    label: Text(t.enrollment.unassigned_only),
                    selected: _onlyUnassigned,
                    onSelected: (value) =>
                        setState(() => _onlyUnassigned = value),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 8)),

        advisorsAsync.when(
          loading: () => const SliverFillRemaining(child: HorusLoadingState()),
          error: (e, _) => SliverFillRemaining(
            child: HorusErrorState(
              message: t.enrollment.error_loading,
              onRetry: () => ref.invalidate(collegeAdvisorsProvider(collegeId)),
            ),
          ),
          data: (advisors) {
            return studentsAsync.when(
              loading: () =>
                  const SliverFillRemaining(child: HorusLoadingState()),
              error: (e, _) => SliverFillRemaining(
                child: HorusErrorState(
                  message: t.enrollment.error_loading,
                  onRetry: () =>
                      ref.invalidate(collegeStudentsProvider(collegeId)),
                ),
              ),
              data: (students) {
                var filtered = students.where((s) {
                  final name = s.fullName.toLowerCase();
                  final idNum = (s.studentNumber ?? '').toLowerCase();
                  final matchesSearch =
                      _searchQuery.isEmpty ||
                      name.contains(_searchQuery) ||
                      idNum.contains(_searchQuery);
                  final matchesFilter = !_onlyUnassigned || s.advisorId == null;
                  return matchesSearch && matchesFilter;
                }).toList();

                if (filtered.isEmpty) {
                  return SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          HorusEmptyState(
                            icon: LucideIcons.users,
                            title: t.enrollment.no_students_found,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) =>
                          _buildStudentCard(context, filtered[index], advisors),
                      childCount: filtered.length,
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );

    return HorusPageScaffold(applyPagePadding: false, body: scaffoldBody);
  }

  Widget _buildStudentCard(
    BuildContext context,
    AdvisorStudent student,
    List<AdvisorInfo> advisors,
  ) {
    final scope = ref.read(authenticatedUiScopeProvider);
    final auth = ref.read(authControllerProvider);
    final collegeId = auth.profile?.collegeId ?? '';
    bool ownsAction() =>
        mounted &&
        context.mounted &&
        ref.read(authControllerProvider).isReady &&
        ref.read(authenticatedUiScopeProvider) == scope;
    final studentId = student.id;
    final studentName = student.fullName;
    final studentIdNum = student.studentNumber ?? '';
    final currentAdvisorId = student.advisorId;

    final currentAdvisorIsListed = advisors.any(
      (a) => a.id == currentAdvisorId,
    );
    final assignment = (scope, studentId);
    final saving = _pendingAssignments.contains(assignment);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        variant: AppCardVariant.academic,
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.primaryContainer,
                  child: Text(
                    studentName.isNotEmpty ? studentName[0].toUpperCase() : '?',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        studentName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (studentIdNum.isNotEmpty)
                        Text(
                          t.ui.formats.student_identifier(
                            value: (studentIdNum).toString(),
                          ),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),

                HorusStatusChip(
                  label: currentAdvisorId != null
                      ? t.enrollment.assigned
                      : t.enrollment.unassigned,
                  kind: currentAdvisorId != null
                      ? HorusStatusKind.success
                      : HorusStatusKind.warning,
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),

            DropdownButtonFormField<String?>(
              key: ValueKey((assignment, currentAdvisorId, saving)),
              initialValue: currentAdvisorId,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: t.enrollment.academic_advisor,
              ),
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text(t.enrollment.no_advisor),
                ),
                if (currentAdvisorId != null && !currentAdvisorIsListed)
                  DropdownMenuItem<String?>(
                    value: currentAdvisorId,
                    enabled: false,
                    child: Text(t.course_workspace.not_available),
                  ),
                ...advisors.map(
                  (a) => DropdownMenuItem<String?>(
                    value: a.id,
                    child: Text(a.fullName),
                  ),
                ),
              ],
              onChanged: !auth.isReady || saving
                  ? null
                  : (newAdvisorId) async {
                      if (!ownsAction() ||
                          newAdvisorId == currentAdvisorId ||
                          !_pendingAssignments.add(assignment)) {
                        return;
                      }
                      setState(() {});
                      final repo = ref.read(advisorRepositoryProvider);
                      try {
                        if (newAdvisorId == null) {
                          await repo.removeAdvisorFromStudent(studentId);
                        } else {
                          await repo.assignAdvisorToStudent(
                            studentId: studentId,
                            advisorId: newAdvisorId,
                          );
                        }
                        if (!context.mounted || !ownsAction()) return;
                        ref.invalidate(collegeStudentsProvider(collegeId));
                        ref.invalidate(
                          unassignedStudentsCountProvider(collegeId),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              t.enrollment.advisor_updated_successfully,
                            ),
                          ),
                        );
                      } catch (_) {
                        if (!context.mounted || !ownsAction()) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(t.academic.error)),
                        );
                      } finally {
                        if (mounted) {
                          setState(
                            () => _pendingAssignments.remove(assignment),
                          );
                        }
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }
}
