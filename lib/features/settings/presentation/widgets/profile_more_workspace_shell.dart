import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/core/theme/app_spacing.dart';

/// Provides Profile / More context beside its existing destination screens on
/// medium and wider layouts. Compact layouts keep the destination full width.
class ProfileMoreWorkspaceShell extends ConsumerWidget {
  const ProfileMoreWorkspaceShell({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final t = context.t;
    final entries = <_MoreEntryGroup>[
      _MoreEntryGroup(t.navigation.profile_identity, [
        _MoreEntry(t.access.title, '/my-access', Icons.verified_user_outlined),
        _MoreEntry(t.navigation.view_profile, '/profile', Icons.person_outline),
        _MoreEntry(
          t.navigation.digital_id,
          '/digital-id',
          Icons.badge_outlined,
        ),
      ]),
      _MoreEntryGroup(t.navigation.profile_settings, [
        _MoreEntry(t.settings.title, '/settings', Icons.tune_outlined),
        _MoreEntry(
          t.notifications.title,
          '/notifications',
          Icons.notifications_outlined,
        ),
      ]),
      _MoreEntryGroup(t.security.title, [
        _MoreEntry(t.security.title, '/biometrics', Icons.security_outlined),
        _MoreEntry(t.security.sessions, '/sessions', Icons.devices_outlined),
        _MoreEntry(
          t.settings.change_password,
          '/change-password',
          Icons.key_outlined,
        ),
      ]),
      _MoreEntryGroup(t.navigation.profile_help, [
        _MoreEntry(t.support.title, '/support', Icons.support_agent_outlined),
        _MoreEntry(t.tutorials.title, '/tutorials', Icons.menu_book_outlined),
        _MoreEntry(t.settings.about_app, '/about', Icons.info_outline),
        _MoreEntry(
          t.settings.tiles.privacy_policy,
          '/privacy-policy',
          Icons.privacy_tip_outlined,
        ),
      ]),
    ];
    final visibleGroups = [
      for (final group in entries)
        _MoreEntryGroup(
          group.title,
          group.entries
              .where((entry) => canAccessRouteForState(entry.path, auth))
              .toList(growable: false),
        ),
    ].where((group) => group.entries.isNotEmpty).toList(growable: false);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 960 ||
            MediaQuery.textScalerOf(context).scale(16) > 24) {
          return child;
        }
        final width = (constraints.maxWidth * .22).clamp(240.0, 300.0);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: width,
              child: _ProfileMoreContextPane(
                location: location,
                auth: auth,
                groups: visibleGroups,
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        );
      },
    );
  }
}

class _ProfileMoreContextPane extends StatelessWidget {
  const _ProfileMoreContextPane({
    required this.location,
    required this.auth,
    required this.groups,
  });

  final String location;
  final AuthState auth;
  final List<_MoreEntryGroup> groups;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final profile = auth.profile;
    final name = profile?.fullName.trim().isNotEmpty == true
        ? profile!.fullName
        : t.extracted.user;
    final avatarUrl = profile?.avatarUrl;

    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xxxl,
        ),
        children: [
          Semantics(
            header: true,
            child: Text(
              t.navigation.more,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: AppSpacing.fieldSpacing),
          InkWell(
            onTap: canAccessRouteForState('/profile', auth)
                ? () => context.go('/profile')
                : null,
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    foregroundImage: avatarUrl == null || avatarUrl.isEmpty
                        ? null
                        : NetworkImage(avatarUrl),
                    child: avatarUrl == null || avatarUrl.isEmpty
                        ? const Icon(Icons.person_outline)
                        : null,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          auth.role.displayName(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final group in groups) ...[
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: AppSpacing.sm,
                top: AppSpacing.md,
                bottom: AppSpacing.xs,
              ),
              child: Text(
                group.title,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            for (final entry in group.entries)
              Semantics(
                selected: _matches(location, entry.path),
                button: true,
                label: entry.label,
                child: ListTile(
                  minLeadingWidth: AppSpacing.xl,
                  minVerticalPadding: AppSpacing.sm,
                  selected: _matches(location, entry.path),
                  leading: Icon(entry.icon, size: 20),
                  title: Text(
                    entry.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => context.go(entry.path),
                ),
              ),
          ],
          const SizedBox(height: AppSpacing.fieldSpacing),
          TextButton.icon(
            onPressed: () => context.go('/more'),
            icon: const BackButtonIcon(),
            label: Text(t.navigation.more),
          ),
        ],
      ),
    );
  }

  bool _matches(String location, String path) =>
      location == path || location.startsWith('$path/');
}

class _MoreEntryGroup {
  const _MoreEntryGroup(this.title, this.entries);
  final String title;
  final List<_MoreEntry> entries;
}

class _MoreEntry {
  const _MoreEntry(this.label, this.path, this.icon);
  final String label;
  final String path;
  final IconData icon;
}
