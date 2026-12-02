import 'package:horus/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/shared/widgets/horus_coming_soon.dart';
import 'chat_participant_picker.dart';
export 'chat_participant_picker.dart';
import '../providers/conversation_provider.dart';
import 'chat_group_details.dart';
export 'chat_group_details.dart';

Future<void> showChatFeature(BuildContext context, Widget page) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => _ChatFeatureBoundary(child: page)),
    );

class _ChatFeatureBoundary extends ConsumerStatefulWidget {
  const _ChatFeatureBoundary({required this.child});
  final Widget child;
  @override
  ConsumerState<_ChatFeatureBoundary> createState() =>
      _ChatFeatureBoundaryState();
}

class _ChatFeatureBoundaryState extends ConsumerState<_ChatFeatureBoundary> {
  late final AuthState _actor = ref.read(authControllerProvider);
  @override
  Widget build(BuildContext context) {
    final actor = ref.watch(authControllerProvider);
    if (!identical(actor, _actor) ||
        !actor.isReady ||
        !actor.hasPermission(RolePermission.accessMessaging)) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(t.messaging.unavailable)),
      );
    }
    return widget.child;
  }
}

Future<void> showChatCallFlow(
  BuildContext context,
  String title, {
  bool group = false,
  bool link = false,
}) async {
  if (link) {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(t.messaging.workspace.call_link_help),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.shared.cancel),
          ),
          FilledButton(
            onPressed: () => showHorusComingSoon(context, feature: title),
            child: Text(t.messaging.workspace.call_link),
          ),
        ],
      ),
    );
    return;
  }
  final selected = await Navigator.of(context).push<Set<String>>(
    MaterialPageRoute(
      builder: (_) => ChatParticipantPicker(title: title, multiple: group),
    ),
  );
  if (context.mounted && selected != null) {
    await showHorusComingSoon(context, feature: title);
  }
}

class ChatCallsWorkspace extends StatelessWidget {
  const ChatCallsWorkspace({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(AppSpacing.lg),
    children: [
      Text(
        t.messaging.workspace.calls,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: AppSpacing.fieldSpacing),
      for (final (icon, label, group, link) in [
        (Icons.add_call, t.messaging.workspace.new_call, false, false),
        (Icons.group_outlined, t.messaging.workspace.group_call, true, false),
        (Icons.link, t.messaging.workspace.call_link, false, true),
      ])
        Card(
          child: ListTile(
            leading: Icon(icon),
            title: Text(label),
            trailing: const Icon(Icons.chevron_right),
            onTap: () =>
                showChatCallFlow(context, label, group: group, link: link),
          ),
        ),
      const SizedBox(height: AppSpacing.sectionSpacing),
      Text(
        t.messaging.workspace.favorites,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(t.shared.coming_soon),
      ),
      ExpansionTile(
        title: Text(t.messaging.workspace.preview),
        children: [
          for (final (icon, label) in [
            (Icons.call_received, t.messaging.workspace.call_incoming),
            (Icons.call_made, t.messaging.workspace.call_outgoing),
            (Icons.call_missed, t.messaging.workspace.call_missed),
          ])
            ListTile(
              leading: Icon(icon),
              title: Text(label),
              subtitle: Text(t.messaging.workspace.preview),
            ),
        ],
      ),
      const Divider(),
      const Padding(
        padding: EdgeInsets.all(AppSpacing.xxl),
        child: Icon(Icons.call_outlined, size: 56),
      ),
      Text(t.messaging.workspace.no_calls, textAlign: TextAlign.center),
      Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Text(
          t.messaging.workspace.calls_help,
          textAlign: TextAlign.center,
        ),
      ),
    ],
  );
}

class ChatCommunitiesWorkspace extends StatelessWidget {
  const ChatCommunitiesWorkspace({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(AppSpacing.lg),
    children: [
      Text(
        t.messaging.workspace.my_communities,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const Padding(
        padding: EdgeInsets.all(AppSpacing.xxxl),
        child: Icon(Icons.diversity_3_outlined, size: 72),
      ),
      Text(t.messaging.workspace.no_communities, textAlign: TextAlign.center),
      const SizedBox(height: AppSpacing.fieldSpacing),
      Text(t.messaging.workspace.community_help, textAlign: TextAlign.center),
      const SizedBox(height: AppSpacing.sectionSpacing),
      FilledButton.icon(
        onPressed: () =>
            showChatFeature(context, const ChatCollectiveForm(community: true)),
        icon: const Icon(Icons.add),
        label: Text(t.messaging.workspace.new_community),
      ),
    ],
  );
}

class ChatCollectiveForm extends ConsumerStatefulWidget {
  const ChatCollectiveForm({super.key, this.community = false});
  final bool community;
  @override
  ConsumerState<ChatCollectiveForm> createState() => _ChatCollectiveFormState();
}

class _ChatCollectiveFormState extends ConsumerState<ChatCollectiveForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  Set<String> _people = {};
  final Set<String> _groups = {};
  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = t.messaging.workspace;
    final conversations = ref.watch(conversationsProvider);
    final title = widget.community ? labels.new_community : labels.new_group;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              children: [
                Text(
                  labels.preview,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: AppSpacing.sectionSpacing),
                TextFormField(
                  controller: _name,
                  maxLength: 80,
                  decoration: InputDecoration(labelText: labels.name),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? labels.name_required
                      : null,
                ),
                TextFormField(
                  controller: _description,
                  maxLength: 500,
                  minLines: 2,
                  maxLines: 4,
                  decoration: InputDecoration(labelText: labels.description),
                ),
                const SizedBox(height: AppSpacing.fieldSpacing),
                ListTile(
                  title: Text(labels.members),
                  subtitle: Text('${_people.length}'),
                  leading: const Icon(Icons.people_outline),
                  onTap: () async {
                    final people = await Navigator.of(context)
                        .push<Set<String>>(
                          MaterialPageRoute(
                            builder: (_) => ChatParticipantPicker(
                              title: labels.choose_people,
                              multiple: true,
                            ),
                          ),
                        );
                    if (mounted && people != null) {
                      setState(() => _people = people);
                    }
                  },
                ),
                if (widget.community) ...[
                  Text(
                    labels.manage_groups,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  conversations.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (_, _) => TextButton(
                      onPressed: () => ref.invalidate(conversationsProvider),
                      child: Text(t.shared.retry),
                    ),
                    data: (rows) {
                      final groups = rows.where((row) => row.isGroup).toList();
                      if (groups.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Text(t.messaging.no_conversations),
                        );
                      }
                      return Column(
                        children: [
                          for (final group in groups)
                            CheckboxListTile(
                              title: Text(group.title ?? labels.groups),
                              value: _groups.contains(group.id),
                              onChanged: (_) => setState(() {
                                if (!_groups.remove(group.id)) {
                                  _groups.add(group.id);
                                }
                              }),
                            ),
                        ],
                      );
                    },
                  ),
                ],
                const SizedBox(height: AppSpacing.sectionSpacing),
                OutlinedButton(
                  onPressed: () {
                    if (_form.currentState!.validate()) {
                      showChatFeature(
                        context,
                        ChatCollectivePreview(
                          name: _name.text.trim(),
                          description: _description.text.trim(),
                          groupIds: Set.of(_groups),
                          people: _people.length,
                          community: widget.community,
                        ),
                      );
                    }
                  },
                  child: Text(t.messaging.media.preview),
                ),
                FilledButton(
                  onPressed: () {
                    if (_form.currentState!.validate()) {
                      showHorusComingSoon(context, feature: title);
                    }
                  },
                  child: Text(title),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ChatCollectivePreview extends ConsumerWidget {
  const ChatCollectivePreview({
    super.key,
    required this.name,
    required this.description,
    required this.groupIds,
    required this.people,
    required this.community,
  });
  final String name, description;
  final Set<String> groupIds;
  final int people;
  final bool community;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = t.messaging.workspace;
    final groups =
        ref
            .watch(conversationsProvider)
            .asData
            ?.value
            .where((g) => groupIds.contains(g.id))
            .toList() ??
        [];
    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        children: [
          Text(labels.preview, style: Theme.of(context).textTheme.labelLarge),
          const Padding(
            padding: EdgeInsets.all(AppSpacing.xxl),
            child: Icon(Icons.diversity_3_outlined, size: 64),
          ),
          Text(name, style: Theme.of(context).textTheme.headlineMedium),
          Text(description),
          const SizedBox(height: AppSpacing.fieldSpacing),
          ListTile(
            leading: const Icon(Icons.people_outline),
            title: Text(labels.members),
            subtitle: Text('$people'),
            onTap: () =>
                showChatMemberManagement(context, labels.manage_members),
          ),
          if (community) ...[
            Text(labels.groups, style: Theme.of(context).textTheme.titleLarge),
            for (final group in groups)
              Card(
                child: ListTile(
                  title: Text(group.title ?? labels.groups),
                  subtitle: Text(
                    t.messaging.participant_count(count: group.members.length),
                  ),
                  onTap: () => showChatFeature(
                    context,
                    ChatGroupDetails(conversation: group),
                  ),
                ),
              ),
            OutlinedButton(
              onPressed: () =>
                  showHorusComingSoon(context, feature: labels.manage_groups),
              child: Text(labels.manage_groups),
            ),
          ],
          FilledButton(
            onPressed: () =>
                showHorusComingSoon(context, feature: labels.publish),
            child: Text(labels.publish),
          ),
        ],
      ),
    );
  }
}
