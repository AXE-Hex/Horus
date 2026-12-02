import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/widgets/horus_coming_soon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import '../providers/college_people_provider.dart';

/// An authorized directory picker only; selection never creates a conversation.
class ChatParticipantPicker extends ConsumerStatefulWidget {
  const ChatParticipantPicker({
    super.key,
    required this.title,
    this.multiple = false,
  });
  final String title;
  final bool multiple;
  @override
  ConsumerState<ChatParticipantPicker> createState() =>
      _ChatParticipantPickerState();
}

class _ChatParticipantPickerState extends ConsumerState<ChatParticipantPicker> {
  String _search = '';
  int _page = 0;
  final Set<String> _selected = {};
  @override
  Widget build(BuildContext context) {
    final actor = ref.watch(authControllerProvider);
    final query = (search: _search, role: null, page: _page);
    final people = ref.watch(collegePeopleProvider(query));
    ref.listen(authControllerProvider, (before, after) {
      if (!identical(before, after) && mounted) {
        Navigator.of(context).maybePop();
      }
    });
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body:
          !actor.isReady || !actor.hasPermission(RolePermission.accessMessaging)
          ? Center(child: Text(t.messaging.unavailable))
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: t.messaging.people_search,
                      prefixIcon: const Icon(Icons.search),
                    ),
                    onChanged: (value) => setState(() {
                      _search = value.trim();
                      _page = 0;
                    }),
                  ),
                ),
                Expanded(
                  child: people.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (_, _) => Center(
                      child: TextButton(
                        onPressed: () =>
                            ref.invalidate(collegePeopleProvider(query)),
                        child: Text(t.shared.retry),
                      ),
                    ),
                    data: (rows) => rows.isEmpty
                        ? Center(child: Text(t.messaging.workspace.no_people))
                        : ListView.builder(
                            itemCount: rows.length,
                            itemBuilder: (context, index) {
                              final person = rows[index];
                              final name =
                                  Directionality.of(context) ==
                                      TextDirection.rtl
                                  ? person.fullNameAr ?? person.fullName
                                  : person.fullName;
                              return CheckboxListTile(
                                title: Text(name),
                                subtitle: Text(
                                  person.roles
                                      .map((role) => role.displayName())
                                      .join(' · '),
                                ),
                                value: _selected.contains(person.id),
                                onChanged: (_) => setState(() {
                                  if (_selected.remove(person.id)) return;
                                  if (!widget.multiple) _selected.clear();
                                  _selected.add(person.id);
                                }),
                              );
                            },
                          ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).previousPageTooltip,
                      onPressed: _page == 0
                          ? null
                          : () => setState(() => _page--),
                      icon: const BackButtonIcon(),
                    ),
                    Text('${_page + 1}'),
                    IconButton(
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).nextPageTooltip,
                      onPressed: people.asData?.value.length == 30
                          ? () => setState(() => _page++)
                          : null,
                      icon: const Icon(Icons.navigate_next),
                    ),
                  ],
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: FilledButton.icon(
                      onPressed: _selected.isEmpty
                          ? null
                          : () => Navigator.pop(
                              context,
                              Set<String>.of(_selected),
                            ),
                      icon: const Icon(Icons.check),
                      label: Text('${t.shared.confirm} (${_selected.length})'),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

Future<void> showChatMemberManagement(
  BuildContext context,
  String title,
) async {
  final people = await Navigator.of(context).push<Set<String>>(
    MaterialPageRoute(
      builder: (_) => ChatParticipantPicker(title: title, multiple: true),
    ),
  );
  if (context.mounted && people != null) {
    await showHorusComingSoon(context, feature: title);
  }
}
