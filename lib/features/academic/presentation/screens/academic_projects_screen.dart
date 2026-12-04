import 'package:horus/core/theme/app_spacing.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/features/academic/data/repositories/academic_project_repository.dart';
import 'package:horus/features/academic/domain/academic_project.dart';
import 'package:horus/features/academic/presentation/providers/academic_project_provider.dart';
import 'package:horus/features/academic/presentation/providers/semester_provider.dart';
import 'package:horus/features/academic/presentation/widgets/projects/project_detail_dialog.dart';
import 'package:horus/features/academic/presentation/widgets/projects/project_editor_dialog.dart';
import 'package:horus/features/academic/presentation/widgets/projects/project_ui.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

enum _ProjectView { available, myTeams, invitations, manage }

class AcademicProjectsScreen extends ConsumerWidget {
  const AcademicProjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actor = ref.watch(authControllerProvider);
    final identity = ref.watch(authenticatedUiScopeProvider);
    if (!canAccessRouteForState('/specialization-projects', actor) ||
        identity.context == null) {
      return HorusPageScaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: context.backToHorus),
          title: Text(t.academic.specialization_projects),
        ),
        body: const SizedBox.shrink(),
      );
    }
    final semester = ref.watch(currentSemesterProvider);
    return semester.when(
      data: (term) => term == null
          ? HorusPageScaffold(
              appBar: AppBar(
                leading: BackButton(onPressed: context.backToHorus),
                title: Text(t.academic.specialization_projects),
              ),
              body: HorusEmptyState(
                icon: Icons.calendar_today_outlined,
                title: apText('no_term'),
              ),
            )
          : _ProjectWorkspace(
              key: ValueKey((identity, term.id)),
              scope: (identity: identity, semesterId: term.id),
              semesterName: apArabic ? term.nameAr ?? term.nameEn : term.nameEn,
            ),
      loading: () => const HorusLoadingState(),
      error: (error, _) => HorusErrorState(
        message: apError(error),
        onRetry: () => ref.invalidate(currentSemesterProvider),
      ),
    );
  }
}

class _ProjectWorkspace extends ConsumerStatefulWidget {
  const _ProjectWorkspace({
    super.key,
    required this.scope,
    required this.semesterName,
  });
  final AcademicProjectScope scope;
  final String semesterName;

  @override
  ConsumerState<_ProjectWorkspace> createState() => _ProjectWorkspaceState();
}

class _ProjectWorkspaceState extends ConsumerState<_ProjectWorkspace> {
  _ProjectView _view = _ProjectView.available;
  AcademicProjectKind? _kind;
  String _search = '';
  String? _busyInvite;
  Timer? _refreshDelay;

  AcademicProjectScope get _scope => widget.scope;
  bool get _current => mounted && apScopeReady(ref, _scope.identity);

  @override
  void dispose() {
    _refreshDelay?.cancel();
    super.dispose();
  }

  void _refresh() {
    if (!_current) return;
    ref.invalidate(academicProjectsProvider(_scope));
    ref.invalidate(academicProjectInvitationsProvider(_scope.identity));
  }

  Future<void> _respond(ProjectInvitation invitation, bool accept) async {
    if (!_current || _busyInvite != null) return;
    setState(() => _busyInvite = invitation.id);
    try {
      final status = await ref
          .read(academicProjectRepositoryProvider)
          .respond(invitation.id, accept);
      if (!mounted || !_current) return;
      apMessage(context, apText('status_$status'));
      _refresh();
      if (status == 'accepted' && invitation.projectId != null) {
        ref.invalidate(
          academicProjectTeamsProvider((
            identity: _scope.identity,
            projectId: invitation.projectId!,
          )),
        );
        setState(() => _view = _ProjectView.myTeams);
      }
    } catch (error) {
      if (mounted && _current) apMessage(context, apError(error));
    } finally {
      if (mounted) setState(() => _busyInvite = null);
    }
  }

  Future<void> _create(ProjectCreationOptions options) async {
    if (!_current) return;
    final saved = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (_) => ProjectEditorDialog(scope: _scope, options: options),
    );
    if (_current && saved == true) {
      _refresh();
      setState(() => _view = _ProjectView.manage);
    }
  }

  Future<void> _open(
    AcademicProject project,
    ProjectCreationOptions? options,
  ) async {
    if (!_current) return;
    await showDialog<void>(
      context: context,
      useRootNavigator: false,
      builder: (_) => ProjectDetailDialog(
        scope: _scope,
        projectId: project.id,
        options: options,
      ),
    );
    if (_current) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final actor = ref.watch(authControllerProvider);
    final possibleManager =
        actor.hasPermission(RolePermission.manageCourses) ||
        actor.hasPermission(RolePermission.manageSchedules);
    final options = possibleManager
        ? ref.watch(academicProjectOptionsProvider(_scope)).value
        : null;
    final canCreate = options?.canCreate ?? false;
    final projects = ref.watch(academicProjectsProvider(_scope));
    final invitations = ref.watch(
      academicProjectInvitationsProvider(_scope.identity),
    );
    ref.listen(academicProjectEventsProvider(_scope.identity), (_, next) {
      if (!next.hasValue || !_current) return;
      _refreshDelay?.cancel();
      _refreshDelay = Timer(const Duration(milliseconds: 180), () {
        if (!_current) return;
        _refresh();
        final project = next.value;
        if (project != null) {
          ref.invalidate(
            academicProjectTeamsProvider((
              identity: _scope.identity,
              projectId: project,
            )),
          );
        }
      });
    });

    final all = projects.value ?? const <AcademicProject>[];
    final incoming = invitations.value ?? const <ProjectInvitation>[];
    final pending = incoming.where((item) => item.status == 'pending').length;
    final manageAvailable =
        canCreate || all.any((project) => project.canManage);
    final selected = _view == _ProjectView.manage && !manageAvailable
        ? _ProjectView.available
        : _view;
    final search = _search.trim().toLowerCase();
    final filtered = all.where((project) {
      if (selected == _ProjectView.manage && !project.canManage) return false;
      if (selected == _ProjectView.myTeams && project.myTeamId == null) {
        return false;
      }
      if (selected == _ProjectView.available && project.lifecycle == 'draft') {
        return false;
      }
      if (_kind != null && project.kind != _kind) return false;
      final haystack =
          '${project.titleEn} ${project.titleAr} '
                  '${project.courseCode ?? ''} ${project.courseNameEn ?? ''} '
                  '${project.courseNameAr ?? ''}'
              .toLowerCase();
      return search.isEmpty || haystack.contains(search);
    }).toList();

    Widget empty(String title) =>
        HorusEmptyState(icon: Icons.folder_open_outlined, title: title);

    return HorusPageScaffold(
      maxContentWidth: 1320,
      appBar: AppBar(
        leading: BackButton(onPressed: context.backToHorus),
        title: Text(t.academic.specialization_projects),
        actions: [
          IconButton(
            tooltip: apText('refresh'),
            icon: const Icon(Icons.refresh),
            onPressed: _refresh,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.gridSpacing,
            runSpacing: AppSpacing.gridSpacing,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    apText('workspace'),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text(
                    widget.semesterName,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              if (canCreate)
                FilledButton.icon(
                  onPressed: () => _create(options!),
                  icon: const Icon(Icons.add),
                  label: Text(apText('new_project')),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.fieldSpacing),
          Wrap(
            spacing: AppSpacing.itemSpacing,
            runSpacing: 4,
            children: [
              for (final view in _ProjectView.values)
                if (view != _ProjectView.manage || manageAvailable)
                  ChoiceChip(
                    selected: selected == view,
                    label: Text(
                      view == _ProjectView.invitations
                          ? '${apText('invitations')} ($pending)'
                          : apText(view.name),
                    ),
                    onSelected: (_) => setState(() => _view = view),
                  ),
            ],
          ),
          const SizedBox(height: 12),
          if (selected != _ProjectView.invitations)
            LayoutBuilder(
              builder: (context, constraints) {
                final searchField = TextField(
                  key: const ValueKey('project-search'),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: apText('search'),
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (value) => setState(() => _search = value),
                );
                final type = DropdownButtonFormField<AcademicProjectKind?>(
                  initialValue: _kind,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: apText('project_kind'),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(apText('all_types')),
                    ),
                    for (final kind in AcademicProjectKind.values)
                      DropdownMenuItem(
                        value: kind,
                        child: Text(apText('kind_${kind.name}')),
                      ),
                  ],
                  onChanged: (value) => setState(() => _kind = value),
                );
                return constraints.maxWidth < 600
                    ? Column(
                        children: [
                          searchField,
                          const SizedBox(height: 8),
                          type,
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(child: searchField),
                          const SizedBox(width: 12),
                          SizedBox(width: 240, child: type),
                        ],
                      );
              },
            ),
          const SizedBox(height: 12),
          Expanded(
            child: selected == _ProjectView.invitations
                ? invitations.when(
                    skipLoadingOnRefresh: true,
                    data: (items) => items.isEmpty
                        ? empty(apText('no_invitations'))
                        : ListView.builder(
                            itemCount: items.length,
                            itemBuilder: (context, index) {
                              final item = items[index];
                              return Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(
                                    AppSpacing.cardPadding,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        apArabic
                                            ? item.projectTitleAr ??
                                                  item.projectTitleEn ??
                                                  ''
                                            : item.projectTitleEn ?? '',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleMedium,
                                      ),
                                      Text(item.teamName ?? ''),
                                      if (item.inviterName != null)
                                        Text(item.inviterName!),
                                      const SizedBox(height: 8),
                                      ProjectTag(
                                        apText('status_${item.status}'),
                                      ),
                                      Text(
                                        '${apText('expires')}: ${apDate(context, item.expiresAt)}',
                                      ),
                                      if (item.status == 'pending')
                                        Wrap(
                                          spacing: AppSpacing.itemSpacing,
                                          children: [
                                            FilledButton(
                                              onPressed: _busyInvite == null
                                                  ? () => _respond(item, true)
                                                  : null,
                                              child: Text(apText('accept')),
                                            ),
                                            OutlinedButton(
                                              onPressed: _busyInvite == null
                                                  ? () => _respond(item, false)
                                                  : null,
                                              child: Text(apText('decline')),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                    loading: () => const HorusLoadingState(),
                    error: (error, _) => HorusErrorState(
                      message: apError(error),
                      onRetry: _refresh,
                    ),
                  )
                : projects.when(
                    skipLoadingOnRefresh: true,
                    data: (_) => filtered.isEmpty
                        ? empty(apText('no_projects'))
                        : LayoutBuilder(
                            builder: (context, constraints) {
                              final columns = constraints.maxWidth >= 1000
                                  ? 3
                                  : constraints.maxWidth >= 650
                                  ? 2
                                  : 1;
                              final width =
                                  (constraints.maxWidth -
                                      (columns - 1) * AppSpacing.gridSpacing) /
                                  columns;
                              return RefreshIndicator(
                                onRefresh: () async {
                                  _refresh();
                                  await ref.read(
                                    academicProjectsProvider(_scope).future,
                                  );
                                },
                                child: SingleChildScrollView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  child: Wrap(
                                    spacing: AppSpacing.gridSpacing,
                                    runSpacing: AppSpacing.gridSpacing,
                                    children: [
                                      for (final project in filtered)
                                        SizedBox(
                                          width: width,
                                          child: _ProjectCard(
                                            project: project,
                                            onOpen: () =>
                                                _open(project, options),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                    loading: () => const HorusLoadingState(),
                    error: (error, _) => HorusErrorState(
                      message: apError(error),
                      onRetry: _refresh,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project, required this.onOpen});
  final AcademicProject project;
  final VoidCallback onOpen;
  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                ProjectTag(apText('kind_${project.kind.name}')),
                ProjectTag(apText('status_${project.lifecycle}')),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              project.title(apArabic),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (project.courseLabel(apArabic) case final course?) Text(course),
            const SizedBox(height: 8),
            Text(
              project.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Text('${apText('study_level')}: ${project.studyLevel}'),
            Text(
              '${apText('team_size')}: ${project.minMembers}–${project.maxMembers}',
            ),
            Text(apText(project.scope.wire)),
            const SizedBox(height: 12),
            Text(
              '${apText('team_deadline')}: ${apDate(context, project.teamDeadline)}',
            ),
            const SizedBox(height: 4),
            Text(
              '${apText('submission_deadline')}: ${apDate(context, project.submissionDeadline)}',
            ),
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                onPressed: onOpen,
                label: Text(t.extracted.details),
                icon: const Icon(Icons.arrow_forward),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
