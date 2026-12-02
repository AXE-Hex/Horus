import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_presentation.dart';

enum _AccountAction { profile, signOut }

/// The account's only sidebar entry; controls are rechecked after menu dismissal.
class HorusSidebarAccount extends ConsumerWidget {
  const HorusSidebarAccount({
    super.key,
    required this.expanded,
    required this.selected,
    required this.onNavigate,
  });
  final bool expanded;
  final bool selected;
  final ValueChanged<String> onNavigate;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final name = auth.profile?.fullName ?? t.extracted.user;
    final identity = Tooltip(
      message: t.navigation.view_profile,
      child: Semantics(
        button: true,
        selected: selected,
        label: t.navigation.view_profile,
        child: InkWell(
          key: const ValueKey('sidebar-profile'),
          borderRadius: BorderRadius.circular(12),

          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
              children: [
                ChatAvatar(name: name, url: auth.profile?.avatarUrl, size: 36),
                if (expanded) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        Text(
                          auth.profile?.primaryRole.displayName() ??
                              t.navigation.view_profile,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    return PopupMenuButton<_AccountAction>(
      tooltip: t.navigation.account,
      position: PopupMenuPosition.over,
      offset: const Offset(0, -112),
      onSelected: (action) async {
        if (!identical(ref.read(authControllerProvider), auth)) return;
        if (action == _AccountAction.signOut) {
          await ref.read(authControllerProvider.notifier).signOut();
        } else if (canAccessRouteForState('/profile', auth)) {
          onNavigate('/profile');
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _AccountAction.profile,
          child: Text(t.navigation.view_profile),
        ),
        PopupMenuItem(
          value: _AccountAction.signOut,
          child: Text(t.extracted.log_out),
        ),
      ],
      child: identity,
    );
  }
}
