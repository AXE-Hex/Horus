import 'dart:async';
import '../widgets/chat_presentation.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';
import 'package:horus/features/messaging/presentation/providers/college_people_provider.dart';
import 'package:horus/features/profiles/profiles.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

/// Returns the server-authorized conversation ID; never creates memberships in UI.
class CollegePeoplePicker extends ConsumerStatefulWidget {
  const CollegePeoplePicker({super.key});

  @override
  ConsumerState<CollegePeoplePicker> createState() =>
      _CollegePeoplePickerState();
}

class _CollegePeoplePickerState extends ConsumerState<CollegePeoplePicker> {
  final _search = TextEditingController();
  Timer? _debounce;
  String _query = '';
  UserRole? _role;
  int _page = 0;
  String? _opening;
  bool _failed = false;
  AuthState? _identity;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _open(DirectoryProfileModel person) async {
    if (_opening != null) return;
    final identity = ref.read(authControllerProvider);
    setState(() {
      _opening = person.id;
      _failed = false;
    });
    bool current() =>
        mounted && identical(ref.read(authControllerProvider), identity);
    try {
      final id = await ref
          .read(conversationRepositoryProvider)
          .openCollegeConversation(person.id);
      if (mounted && current()) Navigator.of(context).pop(id);
    } catch (_) {
      if (current()) setState(() => _failed = true);
    } finally {
      if (current()) setState(() => _opening = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    if (!identical(_identity, auth)) {
      _identity = auth;
      _debounce?.cancel();
      _search.clear();
      _query = '';
      _role = null;
      _page = 0;
      _opening = null;
      _failed = false;
    }
    if (!auth.isReady || !auth.hasPermission(RolePermission.accessMessaging)) {
      return Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: BackButton(
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          Expanded(
            child: HorusEmptyState(
              icon: Icons.lock_outline,
              title: t.messaging.unavailable,
            ),
          ),
        ],
      );
    }
    final query = (search: _query, role: _role, page: _page);
    final people = ref.watch(collegePeopleProvider(query));
    final material = MaterialLocalizations.of(context);
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                BackButton(onPressed: () => Navigator.of(context).maybePop()),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    t.messaging.new_message,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: TextField(
              controller: _search,
              style: chatTextStyle(Theme.of(context).textTheme.bodyLarge),
              maxLength: 120,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: t.messaging.people_search,
                prefixIcon: const Icon(Icons.search),
                counterText: '',
              ),
              onChanged: (value) {
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 300), () {
                  if (mounted) {
                    setState(() {
                      _query = value.trim();
                      _page = 0;
                    });
                  }
                });
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: DropdownButtonFormField<UserRole?>(
              initialValue: _role,
              isExpanded: true,
              decoration: InputDecoration(labelText: t.messaging.people_role),
              items: [
                DropdownMenuItem(
                  value: null,
                  child: Text(t.messaging.people_all_roles),
                ),
                for (final role in UserRole.values)
                  DropdownMenuItem(
                    value: role,
                    child: Text(role.displayName()),
                  ),
              ],
              onChanged: (role) => setState(() {
                _role = role;
                _page = 0;
              }),
            ),
          ),
          if (_failed)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text(
                t.messaging.start_failed,
                semanticsLabel: t.messaging.start_failed,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          Expanded(
            child: people.when(
              loading: () => const HorusLoadingState(),
              error: (_, _) => HorusErrorState(
                message: t.shared.error,
                onRetry: () => ref.invalidate(collegePeopleProvider(query)),
              ),
              data: (records) => records.isEmpty
                  ? HorusEmptyState(
                      icon: Icons.person_search_outlined,
                      title: auth.profile?.collegeId == null
                          ? t.messaging.affiliation_required
                          : t.messaging.people_empty,
                    )
                  : ListView.separated(
                      itemCount: records.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final person = records[index];
                        final name =
                            Directionality.of(context) == TextDirection.rtl
                            ? person.fullNameAr ?? person.fullName
                            : person.fullName;
                        return ListTile(
                          contentPadding: const EdgeInsets.all(AppSpacing.md),
                          leading: CircleAvatar(
                            child: Text(
                              name.isEmpty ? '' : name.characters.first,
                            ),
                          ),
                          title: Text(
                            name,
                            style: chatTextStyle(
                              Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                          subtitle: Text(
                            person.roles
                                .map((r) => r.displayName())
                                .join(' · '),
                          ),
                          trailing: _opening == person.id
                              ? const SizedBox.square(
                                  dimension: 24,
                                  child: CircularProgressIndicator(),
                                )
                              : const Icon(Icons.chat_bubble_outline),
                          enabled: _opening == null,
                          onTap: () => _open(person),
                        );
                      },
                    ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: material.previousPageTooltip,
                onPressed: _page > 0 && _opening == null
                    ? () => setState(() => _page--)
                    : null,
                icon: const BackButtonIcon(),
              ),
              Text('${_page + 1}'),
              IconButton(
                tooltip: material.nextPageTooltip,
                onPressed: people.asData?.value.length == 30 && _opening == null
                    ? () => setState(() => _page++)
                    : null,
                icon: Transform.flip(
                  flipX: true,
                  child: const BackButtonIcon(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
