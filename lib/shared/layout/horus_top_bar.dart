import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'horus_destination.dart';
import 'horus_navigation.dart';
import 'package:horus/core/router/route_guard.dart';

class HorusTopBar extends ConsumerWidget {
  const HorusTopBar({
    super.key,
    required this.section,
    required this.onNavigate,
    this.pageLabel,
    this.onSection,
  });
  final String section;
  final String? pageLabel;
  final VoidCallback? onSection;
  final ValueChanged<String> onNavigate;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);

    final theme = Theme.of(context);
    final account = accountDestinations(auth);
    final links = [
      ...primaryDestinations(auth),
      ...serviceDestinations(auth),
      ...account,
    ];
    return Material(
      color: theme.colorScheme.surface,
      child: SafeArea(
        bottom: false,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: SizedBox(
            height: 60,
            child: Row(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: canAccessRouteForState('/feed', auth)
                      ? () => onNavigate('/feed')
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      t.ui.welcome.horus,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, size) => Row(
                      children: [
                        Flexible(
                          child: InkWell(
                            onTap: onSection,
                            borderRadius: BorderRadius.circular(6),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                section,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelLarge,
                              ),
                            ),
                          ),
                        ),
                        if (pageLabel != null && size.maxWidth >= 250) ...[
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Icon(Icons.chevron_right, size: 14),
                          ),
                          Flexible(
                            child: Text(
                              pageLabel!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (links.isNotEmpty)
                  IconButton(
                    tooltip: t.navigation.quickSearch,
                    onPressed: () async {
                      final route = await showSearch<String>(
                        context: context,
                        delegate: _RouteSearch(links),
                      );
                      if (route != null && context.mounted) onNavigate(route);
                    },
                    icon: const Icon(Icons.search, size: 21),
                  ),
                if (canAccessRouteForState('/notifications', auth))
                  IconButton(
                    tooltip: t.students.notifications,
                    onPressed: () => onNavigate('/notifications'),
                    icon: const Icon(Icons.notifications_none, size: 21),
                  ),
                if (auth.isAuthenticated)
                  PopupMenuButton<String>(
                    tooltip: t.navigation.account,
                    onSelected: (route) async {
                      if (route == 'logout') {
                        await ref
                            .read(authControllerProvider.notifier)
                            .signOut();
                      } else {
                        onNavigate(route);
                      }
                    },
                    itemBuilder: (context) => [
                      for (final item in account)
                        PopupMenuItem(
                          value: item.route,
                          child: Row(
                            children: [
                              Icon(item.icon, size: 18),
                              const SizedBox(width: 12),
                              Text(item.label),
                            ],
                          ),
                        ),
                      if (account.isNotEmpty) const PopupMenuDivider(),
                      PopupMenuItem(
                        value: 'logout',
                        child: Row(
                          children: [
                            const Icon(Icons.logout, size: 18),
                            const SizedBox(width: 12),
                            Text(t.extracted.log_out),
                          ],
                        ),
                      ),
                    ],
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: CircleAvatar(
                        radius: 17,
                        backgroundColor: AppColors.gold500,
                        child: Text(
                          _initial(auth.profile?.fullName),
                          style: const TextStyle(
                            color: AppColors.navy900,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _initial(String? name) => name?.trim().isNotEmpty == true
      ? name!.trim().characters.first
      : t.ui.horus_top_bar.h;
}

class _RouteSearch extends SearchDelegate<String> {
  _RouteSearch(this.destinations)
    : super(searchFieldLabel: t.navigation.searchHint);
  final List<HorusDestination> destinations;
  @override
  List<Widget> buildActions(BuildContext context) => [
    IconButton(
      tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
      onPressed: () => query = '',
      icon: const Icon(Icons.close),
    ),
  ];
  @override
  Widget buildLeading(BuildContext context) =>
      BackButton(onPressed: () => close(context, ''));
  @override
  Widget buildResults(BuildContext context) => _results(context);
  @override
  Widget buildSuggestions(BuildContext context) => _results(context);
  Widget _results(BuildContext context) {
    final seen = <String>{};
    final filtered = destinations.where(
      (item) =>
          seen.add(item.route) &&
          item.label.toLowerCase().contains(query.trim().toLowerCase()),
    );
    return ListView(
      children: [
        for (final item in filtered)
          ListTile(
            leading: Icon(item.icon),
            title: Text(item.label),
            onTap: () => close(context, item.route),
          ),
      ],
    );
  }
}
