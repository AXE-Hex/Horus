import 'package:horus/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/academic/data/repositories/academic_project_repository.dart';
import 'package:horus/features/academic/domain/academic_project.dart';
import 'package:horus/features/academic/presentation/providers/academic_project_provider.dart';
import 'package:horus/features/academic/presentation/widgets/projects/project_editor_dialog.dart';
import 'package:horus/features/academic/presentation/widgets/projects/project_submission_panel.dart';
import 'package:horus/features/academic/presentation/widgets/projects/project_ui.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

class ProjectDetailDialog extends ConsumerStatefulWidget {
  const ProjectDetailDialog({
    super.key,
    required this.scope,
    required this.projectId,
    this.options,
  });
  final AcademicProjectScope scope;
  final String projectId;
  final ProjectCreationOptions? options;

  @override
  ConsumerState<ProjectDetailDialog> createState() =>
      _ProjectDetailDialogState();
}

class _ProjectDetailDialogState extends ConsumerState<ProjectDetailDialog> {
  final _teamName = TextEditingController();
  final _numbers = TextEditingController();
  bool _busy = false;
  String? _error;
  final List<String> _inviteResults = [];

  AcademicProjectDetailScope get _detail =>
      (identity: widget.scope.identity, projectId: widget.projectId);
  AcademicProjectRepository get _repository =>
      ref.read(academicProjectRepositoryProvider);
  bool get _current => mounted && apScopeReady(ref, widget.scope.identity);

  @override
  void dispose() {
    _teamName.dispose();
    _numbers.dispose();
    super.dispose();
  }

  void _refresh() {
    if (!_current) return;
    ref.invalidate(academicProjectsProvider(widget.scope));
    ref.invalidate(academicProjectTeamsProvider(_detail));
    ref.invalidate(academicProjectInvitationsProvider(widget.scope.identity));
  }

  Future<void> _run(Future<void> Function() action, {String? confirm}) async {
    if (!_current || _busy) return;
    if (confirm != null && !await apConfirm(context, confirm)) return;
    if (!_current || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      if (_current) _refresh();
    } catch (error) {
      if (_current) setState(() => _error = apError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit(AcademicProject project) async {
    final options = widget.options;
    if (options == null || !_current) return;
    await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (_) => ProjectEditorDialog(
        scope: widget.scope,
        options: options,
        project: project,
      ),
    );
    if (_current) _refresh();
  }

  Future<void> _invite(ProjectTeam team) async {
    final numbers = _numbers.text
        .split(RegExp(r'[\n,،;]+'))
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList();
    if (numbers.isEmpty || numbers.length > 20) {
      setState(() => _error = apText('invalid_student_numbers'));
      return;
    }
    setState(_inviteResults.clear);
    await _run(() async {
      for (final number in numbers) {
        if (!_current) break;
        final status = await _repository.invite(team.id, number);
        if (!_current) break;
        setState(
          () => _inviteResults.add('$number · ${apText('status_$status')}'),
        );
        if (status == 'rate_limited') break;
      }
      if (_current) _numbers.clear();
    });
  }

  void _teamAction(ProjectTeam team, String action, {String? target}) {
    _run(() async {
      await _repository.manageTeam(team.id, action, targetId: target);
    }, confirm: apText(action));
  }

  Widget _sectionInfo(AcademicProject project) => ProjectPanel(
    title: apText('project_details'),
    children: [
      Wrap(
        spacing: 6,
        runSpacing: 4,
        children: [
          ProjectTag(apText('kind_${project.kind.name}')),
          ProjectTag(apText('status_${project.lifecycle}')),
          ProjectTag('${apText('study_level')}: ${project.studyLevel}'),
          ProjectTag(
            '${apText('team_size')}: ${project.minMembers}–${project.maxMembers}',
          ),
        ],
      ),
      if (project.courseLabel(apArabic) case final course?)
        Padding(padding: const EdgeInsets.only(top: 8), child: Text(course)),
      if (project.description.isNotEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(project.description),
        ),
      Text('${apText('team_scope')}: ${apText(project.scope.wire)}'),
      const SizedBox(height: 8),
      Text('${apText('opens_at')}: ${apDate(context, project.opensAt)}'),
      Text(
        '${apText('team_deadline')}: ${apDate(context, project.teamDeadline)}',
      ),
      Text(
        '${apText('submission_deadline')}: ${apDate(context, project.submissionDeadline)}',
      ),
      if (project.canManage) ...[
        const SizedBox(height: 12),
        Wrap(
          spacing: AppSpacing.itemSpacing,
          runSpacing: AppSpacing.itemSpacing,
          children: [
            if (project.lifecycle == 'draft') ...[
              if (widget.options != null)
                OutlinedButton(
                  onPressed: _busy ? null : () => _edit(project),
                  child: Text(apText('edit_project')),
                ),
              FilledButton(
                onPressed: _busy
                    ? null
                    : () => _run(() async {
                        await _repository.lifecycle(project.id, 'publish');
                      }, confirm: apText('publish')),
                child: Text(apText('publish')),
              ),
            ],
            if (project.lifecycle == 'published')
              OutlinedButton(
                onPressed: _busy
                    ? null
                    : () => _run(() async {
                        await _repository.lifecycle(project.id, 'close');
                      }, confirm: apText('close_project')),
                child: Text(apText('close_project')),
              ),
            if (project.lifecycle == 'draft' ||
                project.lifecycle == 'published')
              OutlinedButton(
                onPressed: _busy
                    ? null
                    : () => _run(() async {
                        await _repository.lifecycle(project.id, 'cancel');
                      }, confirm: apText('cancel_project')),
                child: Text(apText('cancel_project')),
              ),
          ],
        ),
      ],
    ],
  );

  Widget _requirements(AcademicProject project) => ProjectPanel(
    title: apText('requirements'),
    children: [
      if (project.requirements.isNotEmpty) Text(project.requirements),
      const SizedBox(height: 12),
      Text(
        apText('deliverables'),
        style: Theme.of(context).textTheme.titleSmall,
      ),
      if (project.deliverables.isEmpty) Text(apText('none')),
      for (final item in project.deliverables)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            item.required
                ? Icons.assignment_outlined
                : Icons.description_outlined,
          ),
          title: Text(item.title),
          subtitle: Text(
            '${apText('type_${item.kind}')} · '
            '${apText(item.required ? 'required_field' : 'optional')}',
          ),
        ),
      const Divider(),
      Text(apText('rubric'), style: Theme.of(context).textTheme.titleSmall),
      if (project.rubric.isEmpty) Text(apText('none')),
      for (final item in project.rubric)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(item.title),
          trailing: Text('${item.points}'),
        ),
    ],
  );

  Widget _createTeam(AcademicProject project) => ProjectPanel(
    title: apText('create_team'),
    children: [
      Text(
        apText(
          project.teamRegistrationOpen
              ? 'create_team_help'
              : 'team_registration_closed',
        ),
      ),
      if (project.teamRegistrationOpen) ...[
        const SizedBox(height: 12),
        TextField(
          controller: _teamName,
          maxLength: 100,
          decoration: InputDecoration(
            labelText: apText('team_name'),
            border: const OutlineInputBorder(),
          ),
        ),
        FilledButton.icon(
          onPressed: _busy
              ? null
              : () {
                  if (_teamName.text.trim().isEmpty) {
                    setState(() => _error = apText('required_field'));
                    return;
                  }
                  _run(() async {
                    await _repository.createTeam(project.id, _teamName.text);
                    if (_current) _teamName.clear();
                  });
                },
          icon: const Icon(Icons.group_add_outlined),
          label: Text(apText('create_team')),
        ),
      ],
    ],
  );

  Widget _teamCard(AcademicProject project, ProjectTeam team) {
    final actor = widget.scope.identity.userId;
    final leader = team.leaderId == actor;
    final member = team.members.any((item) => item.id == actor);
    final forming = team.status == 'forming' && project.teamRegistrationOpen;
    final full = team.members.length >= project.maxMembers;
    final enough = team.members.length >= project.minMembers;
    return ProjectPanel(
      title: team.name,
      children: [
        Wrap(
          spacing: AppSpacing.itemSpacing,
          runSpacing: 4,
          children: [
            ProjectTag(apText('status_${team.status}')),
            ProjectTag(
              '${team.members.length}/${project.maxMembers}',
              icon: Icons.groups_outlined,
            ),
          ],
        ),
        const SizedBox(height: 12),
        LinearProgressIndicator(
          value: (team.members.length / project.maxMembers)
              .clamp(0.0, 1.0)
              .toDouble(),
          semanticsLabel: apText('team_size'),
        ),
        const SizedBox(height: 8),
        Text(apText(enough ? 'minimum_met' : 'minimum_not_met')),
        for (final item in team.members)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              child: Icon(
                item.isLeader ? Icons.star_outline : Icons.person_outline,
              ),
            ),
            title: Text(apArabic ? item.nameAr ?? item.name : item.name),
            subtitle: Text(
              [
                if (item.isLeader) apText('leader'),
                if (item.studentNumber != null) item.studentNumber!,
              ].join(' · '),
            ),
            trailing: leader && forming && !item.isLeader
                ? PopupMenuButton<String>(
                    enabled: !_busy,
                    onSelected: (action) =>
                        _teamAction(team, action, target: item.id),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'transfer_leader',
                        child: Text(apText('transfer_leader')),
                      ),
                      PopupMenuItem(
                        value: 'remove_member',
                        child: Text(apText('remove_member')),
                      ),
                    ],
                  )
                : null,
          ),
        if (leader && forming) ...[
          const Divider(),
          if (!full) ...[
            Text(apText('invite_help')),
            const SizedBox(height: 8),
            TextField(
              controller: _numbers,
              maxLines: 3,
              maxLength: 1400,
              decoration: InputDecoration(
                labelText: apText('student_numbers'),
                border: const OutlineInputBorder(),
              ),
            ),
            FilledButton.icon(
              onPressed: _busy ? null : () => _invite(team),
              icon: const Icon(Icons.person_add_alt_1),
              label: Text(apText('send_invites')),
            ),
            for (final result in _inviteResults) Text(result),
          ] else
            Text(apText('team_full')),
          const SizedBox(height: 8),
          Wrap(
            spacing: AppSpacing.itemSpacing,
            runSpacing: AppSpacing.itemSpacing,
            children: [
              FilledButton(
                onPressed: _busy || !enough
                    ? null
                    : () => _teamAction(team, 'lock'),
                child: Text(apText('lock')),
              ),
              OutlinedButton(
                onPressed: _busy ? null : () => _teamAction(team, 'disband'),
                child: Text(apText('disband')),
              ),
            ],
          ),
        ],
        if (member && !leader && forming)
          OutlinedButton(
            onPressed: _busy ? null : () => _teamAction(team, 'leave'),
            child: Text(apText('leave')),
          ),
        if ((leader || project.canManage) && team.invitations.isNotEmpty) ...[
          const Divider(),
          Text(
            apText('invitations'),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          for (final invite in team.invitations)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(invite.inviteeName ?? ''),
              subtitle: Text(
                '${apText('status_${invite.status}')} · ${apDate(context, invite.expiresAt)}',
              ),
              trailing: leader && forming && invite.status == 'pending'
                  ? IconButton(
                      tooltip: apText('revoke_invite'),
                      onPressed: _busy
                          ? null
                          : () => _teamAction(
                              team,
                              'revoke_invite',
                              target: invite.id,
                            ),
                      icon: const Icon(Icons.close),
                    )
                  : null,
            ),
        ],
        if (team.status == 'locked' || team.status == 'submitted')
          ProjectSubmissionPanel(
            key: ValueKey(team.id),
            identity: widget.scope.identity,
            project: project,
            team: team,
            onChanged: _refresh,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final identity = ref.watch(authenticatedUiScopeProvider);
    final ready = ref.watch(
      authControllerProvider.select((actor) => actor.isReady),
    );
    if (identity != widget.scope.identity || !ready) {
      return const SizedBox.shrink();
    }
    final projects = ref.watch(academicProjectsProvider(widget.scope));
    final project = projects.value
        ?.where((item) => item.id == widget.projectId)
        .firstOrNull;
    if (project == null) {
      return AlertDialog(
        content: Text(apText('no_projects')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.common.close),
          ),
        ],
      );
    }
    final teams = ref.watch(academicProjectTeamsProvider(_detail));
    ref.listen(academicProjectEventsProvider(identity), (_, next) {
      if (next.hasValue &&
          (next.value == null || next.value == project.id) &&
          _current) {
        _refresh();
        for (final team in teams.value ?? const <ProjectTeam>[]) {
          ref.invalidate(
            academicProjectSubmissionsProvider((
              identity: identity,
              teamId: team.id,
            )),
          );
        }
      }
    });
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 880),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      project.title(apArabic),
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  IconButton(
                    tooltip: apText('refresh'),
                    onPressed: _refresh,
                    icon: const Icon(Icons.refresh),
                  ),
                  IconButton(
                    tooltip: t.common.close,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              if (_error != null)
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    _sectionInfo(project),
                    _requirements(project),
                    teams.when(
                      skipLoadingOnRefresh: true,
                      data: (items) {
                        if (items.isEmpty &&
                            !project.canManage &&
                            project.myTeamId == null) {
                          return _createTeam(project);
                        }
                        if (items.isEmpty) {
                          return ProjectPanel(
                            title: apText('teams'),
                            children: [Text(apText('no_teams'))],
                          );
                        }
                        return Column(
                          children: [
                            for (final team in items) _teamCard(project, team),
                          ],
                        );
                      },
                      loading: () => const Padding(
                        padding: EdgeInsets.all(AppSpacing.cardPadding),
                        child: HorusLoadingState(),
                      ),
                      error: (error, _) => HorusErrorState(
                        message: apError(error),
                        onRetry: _refresh,
                      ),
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
