import 'package:horus/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/error/app_error_mapper.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/core/theme/horus_theme_extensions.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:horus/features/enrollment/presentation/providers/advisor_provider.dart';
import 'package:horus/features/enrollment/presentation/widgets/advisor_plans_sheet.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_button.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:horus/shared/widgets/horus_bottom_sheet.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AdvisorApprovalScreen extends ConsumerStatefulWidget {
  const AdvisorApprovalScreen({super.key});

  @override
  ConsumerState<AdvisorApprovalScreen> createState() =>
      _AdvisorApprovalScreenState();
}

class _AdvisorApprovalScreenState extends ConsumerState<AdvisorApprovalScreen> {
  String _filterStatus = 'all';

  @override
  Widget build(BuildContext context) {
    final isArabic = t.$meta.locale.languageCode == 'ar';
    final requestsAsync = ref.watch(advisorRequestsProvider);
    final canAdvise = ref.watch(
      authControllerProvider.select(
        (auth) => auth.hasPermission(RolePermission.adviseStudents),
      ),
    );
    final scope = ref.watch(authenticatedUiScopeProvider);

    final scaffoldBody = CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          leading: BackButton(onPressed: () => context.backToHorus()),
          title: Text(t.enrollment.registration_requests),
          centerTitle: true,
          actions: [
            if (canAdvise)
              IconButton(
                tooltip: t.enrollment.assigned_students,
                icon: const Icon(LucideIcons.users),
                onPressed: () => showHorusBottomSheet<void>(
                  context: context,
                  builder: (_) => const AdvisorPlansSheet(),
                ),
              ),
          ],
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: _buildFilterChips(),
          ),
        ),

        requestsAsync.when(
          loading: () => const SliverFillRemaining(child: HorusLoadingState()),
          error: (e, _) => SliverFillRemaining(
            child: HorusErrorState(
              message: t.academic.error,
              onRetry: () => ref.invalidate(advisorRequestsProvider),
            ),
          ),
          data: (requests) {
            final filtered = _filterStatus == 'all'
                ? requests
                : requests
                      .where((r) => r.status.name == _filterStatus)
                      .toList();

            if (filtered.isEmpty) {
              return SliverFillRemaining(child: _buildEmptyState());
            }

            return SliverPadding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _buildRequestCard(
                    context,
                    filtered[index],
                    isArabic,
                    scope,
                  ),
                  childCount: filtered.length,
                ),
              ),
            );
          },
        ),
      ],
    );

    return HorusPageScaffold(applyPagePadding: false, body: scaffoldBody);
  }

  Widget _buildFilterChips() {
    final filters = [
      ('all', t.enrollment.all, LucideIcons.layoutList),
      ('pending', t.enrollment.pending, LucideIcons.clock),
      ('approved', t.enrollment.approved_1, LucideIcons.checkCircle),
      ('rejected', t.enrollment.rejected, LucideIcons.xCircle),
    ];

    return Wrap(
      spacing: AppSpacing.itemSpacing,
      runSpacing: AppSpacing.itemSpacing,
      children: filters.map((f) {
        final isSelected = _filterStatus == f.$1;
        return ChoiceChip(
          avatar: Icon(f.$3, size: 16),
          label: Text(f.$2),
          selected: isSelected,
          onSelected: (_) => setState(() => _filterStatus = f.$1),
        );
      }).toList(),
    );
  }

  Widget _buildRequestCard(
    BuildContext context,
    RegistrationRequest request,
    bool isArabic,
    AuthenticatedUiScope scope,
  ) {
    final statusColor = _statusColor(context, request.status);
    final studentName = request.studentProfile?.fullName ?? '—';
    final studentIdNum = request.studentProfile?.studentNumber ?? '';
    final reviewedAt = request.reviewedAt;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppCard(
        variant: AppCardVariant.academic,
        padding: EdgeInsets.zero,
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: CircleAvatar(
            backgroundColor: statusColor.withValues(alpha: 0.15),
            child: Icon(
              _statusIcon(request.status),
              color: statusColor,
              size: 20,
            ),
          ),
          title: Text(
            studentName,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (studentIdNum.isNotEmpty)
                Text(
                  t.ui.formats.student_identifier(
                    value: (studentIdNum).toString(),
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              Wrap(
                spacing: AppSpacing.itemSpacing,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(request.status.label(isArabic: isArabic)),
                  ),
                  Text(
                    request.semester,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
          children: [
            ...request.courses.map((rc) {
              final course = rc.course;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.bookOpen,
                      size: 14,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        course != null
                            ? (isArabic
                                  ? (course.nameAr ?? course.name)
                                  : course.name)
                            : rc.courseId,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    if (rc.sectionName != null)
                      Text(
                        rc.sectionName!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 12),

            if (!request.isPending && reviewedAt != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  t.enrollment.request_reviewed_at(
                    value: DateFormat.yMMMd(
                      Localizations.localeOf(context).toLanguageTag(),
                    ).add_jm().format(reviewedAt.toLocal()),
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            if (request.advisorNotes != null &&
                request.advisorNotes!.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  '"${request.advisorNotes}"',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
                ),
              ),

            if (request.isPending)
              _ReviewActions(
                key: ValueKey((scope, request.id)),
                requestId: request.id,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return HorusEmptyState(
      icon: LucideIcons.inbox,
      title: t.enrollment.no_requests_found,
    );
  }

  Color _statusColor(BuildContext context, RegistrationStatus status) {
    final semantic = Theme.of(context).extension<HorusSemanticColors>();
    switch (status) {
      case RegistrationStatus.pending:
        return semantic?.warning ?? Theme.of(context).colorScheme.tertiary;
      case RegistrationStatus.approved:
        return semantic?.success ?? Theme.of(context).colorScheme.primary;
      case RegistrationStatus.rejected:
        return semantic?.danger ?? Theme.of(context).colorScheme.error;
      default:
        return Theme.of(context).colorScheme.onSurfaceVariant;
    }
  }

  IconData _statusIcon(RegistrationStatus status) {
    switch (status) {
      case RegistrationStatus.pending:
        return LucideIcons.clock;
      case RegistrationStatus.approved:
        return LucideIcons.checkCircle;
      case RegistrationStatus.rejected:
        return LucideIcons.xCircle;
      default:
        return LucideIcons.info;
    }
  }
}

class _ReviewActions extends ConsumerStatefulWidget {
  const _ReviewActions({required super.key, required this.requestId});

  final String requestId;

  @override
  ConsumerState<_ReviewActions> createState() => _ReviewActionsState();
}

class _ReviewActionsState extends ConsumerState<_ReviewActions> {
  String _notes = '';
  RegistrationStatus? _submitting;

  Future<void> _submit(RegistrationStatus decision) async {
    if (_submitting != null) return;
    final scope = ref.read(authenticatedUiScopeProvider);
    final messenger = ScaffoldMessenger.of(context);
    final notifier = ref.read(advisorRequestsProvider.notifier);
    final approved = decision == RegistrationStatus.approved;
    setState(() => _submitting = decision);
    try {
      final notes = _notes.trim();
      final review = approved ? notifier.approve : notifier.reject;
      await review(widget.requestId, notes: notes.isEmpty ? null : notes);
      if (!mounted || ref.read(authenticatedUiScopeProvider) != scope) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            approved ? t.enrollment.approved_1 : t.enrollment.request_rejected,
          ),
        ),
      );
    } catch (error) {
      if (!mounted || ref.read(authenticatedUiScopeProvider) != scope) return;
      messenger.showSnackBar(
        SnackBar(content: Text(AppErrorMapper.safeMessage(error))),
      );
    } finally {
      if (mounted) setState(() => _submitting = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          enabled: _submitting == null,
          onChanged: (value) => _notes = value,
          decoration: InputDecoration(labelText: t.enrollment.notes_optional),
          maxLines: 2,
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 440;
            final buttons = [
              AppButton(
                expandToFill: compact,
                variant: AppButtonVariant.destructive,
                icon: const Icon(LucideIcons.x, size: 16),
                text: t.enrollment.reject,
                isLoading: _submitting == RegistrationStatus.rejected,
                onPressed: _submitting == null
                    ? () => _submit(RegistrationStatus.rejected)
                    : null,
              ),
              AppButton(
                expandToFill: compact,
                variant: AppButtonVariant.primary,
                icon: const Icon(LucideIcons.check, size: 16),
                text: t.enrollment.approve,
                isLoading: _submitting == RegistrationStatus.approved,
                onPressed: _submitting == null
                    ? () => _submit(RegistrationStatus.approved)
                    : null,
              ),
            ];
            return compact
                ? Column(
                    spacing: AppSpacing.itemSpacing,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: buttons,
                  )
                : Wrap(
                    spacing: AppSpacing.gridSpacing,
                    runSpacing: AppSpacing.itemSpacing,
                    children: buttons,
                  );
          },
        ),
      ],
    );
  }
}
