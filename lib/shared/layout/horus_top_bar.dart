import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/widgets/horus_brand_logo.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_reference_surface.dart';
import 'package:horus/features/shared/presentation/providers/notification_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'horus_destination.dart';
import 'horus_navigation.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/shared/utils/directional_icons.dart';

class HorusTopBar extends ConsumerWidget {
  const HorusTopBar({
    super.key,
    required this.section,
    required this.onNavigate,
    this.pageLabel,
    this.onSection,
    this.showCreateAction = true,
  });
  final String section;
  final String? pageLabel;
  final VoidCallback? onSection;
  final ValueChanged<String> onNavigate;
  final bool showCreateAction;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);

    final theme = Theme.of(context);
    final actionStyle = IconButton.styleFrom(
      fixedSize: const Size.square(44),
      minimumSize: const Size.square(44),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    final compact = MediaQuery.sizeOf(context).width < 600;
    final desktop = MediaQuery.sizeOf(context).width >= 900;
    final account = accountDestinations(auth);
    final links = [
      ...primaryDestinations(auth),
      ...serviceDestinations(auth),
      ...dashboardDestinations(auth),
      ...account,
    ];
    void navigate(String route) {
      if (canAccessRouteForState(route, ref.read(authControllerProvider))) {
        onNavigate(route);
      }
    }

    Future<void> search() async {
      final route = await showSearch<String>(
        context: context,
        delegate: _RouteSearch(links),
      );
      if (context.mounted &&
          identical(ref.read(authControllerProvider), auth) &&
          route != null &&
          route.isNotEmpty) {
        navigate(route);
      }
    }

    return HorusReferenceSurface(
      waves: true,
      child: Material(
        color: AppColors.transparent,
        child: SafeArea(
          bottom: false,
          child: Container(
            height: desktop ? 88 : 56,
            padding: EdgeInsets.symmetric(
              horizontal: compact ? AppSpacing.sm : AppSpacing.lg,
            ),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            ),
            child: SizedBox(
              height: desktop ? 88 : 56,
              child: Row(
                children: [
                  InkWell(
                    key: const ValueKey('horus-topbar-brand'),
                    borderRadius: BorderRadius.circular(6),
                    onTap: !compact && canAccessRouteForState('/feed', auth)
                        ? () => navigate('/feed')
                        : null,
                    child: SizedBox(
                      width: compact
                          ? (onSection == null ? 72 : 48)
                          : (desktop ? 188 : 120),
                      height: desktop ? 72 : 44,
                      child: const HorusBrandLogo(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (compact && onSection != null)
                    IconButton(
                      style: actionStyle,
                      tooltip: t.navigation.backToSection,
                      constraints: const BoxConstraints.tightFor(
                        width: 44,
                        height: 44,
                      ),
                      onPressed: onSection,
                      icon: const BackButtonIcon(),
                    ),
                  Expanded(
                    child: Row(
                      children: [
                        if (!compact &&
                            (onSection != null || pageLabel != null))
                          Flexible(
                            child: InkWell(
                              onTap: onSection,
                              borderRadius: BorderRadius.circular(6),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Text(
                                  section,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelLarge,
                                ),
                              ),
                            ),
                          ),
                        if (!compact && pageLabel != null) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Icon(
                              directionalChevron(context, forward: true),
                              size: 14,
                            ),
                          ),
                          Flexible(
                            child: Text(
                              pageLabel!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                        if (desktop && links.isNotEmpty)
                          Expanded(
                            flex: 4,
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 648,
                                ),
                                child: Semantics(
                                  button: true,
                                  label: t.navigation.quickSearch,
                                  child: InkWell(
                                    key: const ValueKey('horus-topbar-search'),
                                    onTap: search,
                                    borderRadius: BorderRadius.circular(24),
                                    child: SizedBox(
                                      height: 44,
                                      child: Center(
                                        child: Container(
                                          height: 48,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                theme.brightness ==
                                                    Brightness.dark
                                                ? AppColors.darkSurface
                                                : AppColors.lightBackground,
                                            borderRadius: BorderRadius.circular(
                                              24,
                                            ),
                                            border: Border.all(
                                              color: theme
                                                  .colorScheme
                                                  .outlineVariant,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.search,
                                                size: 18,
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text(
                                                  t.navigation.searchHint,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: theme
                                                      .textTheme
                                                      .bodyMedium,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (!desktop && links.isNotEmpty)
                    IconButton(
                      style: actionStyle,
                      tooltip: t.navigation.quickSearch,
                      constraints: const BoxConstraints.tightFor(
                        width: 44,
                        height: 44,
                      ),
                      onPressed: search,
                      icon: const Icon(Icons.search, size: 20),
                    ),
                  if (showCreateAction &&
                      canAccessRouteForState('/create-post', auth))
                    IconButton(
                      style: actionStyle,
                      key: const ValueKey('horus-topbar-create'),
                      tooltip: t.feed.createPost,
                      constraints: const BoxConstraints.tightFor(
                        width: 44,
                        height: 44,
                      ),
                      onPressed: () => navigate('/create-post'),
                      icon: const CircleAvatar(
                        radius: 15,
                        backgroundColor: AppColors.gold500,
                        child: Icon(
                          Icons.add,
                          size: 20,
                          color: AppColors.navy900,
                        ),
                      ),
                    ),
                  if (canAccessRouteForState('/notifications', auth))
                    IconButton(
                      style: actionStyle,
                      tooltip: t.students.notifications,
                      onPressed: () => navigate('/notifications'),
                      constraints: const BoxConstraints.tightFor(
                        width: 44,
                        height: 44,
                      ),
                      icon: const _NotificationIcon(),
                    ),
                  IconButton(
                    key: const ValueKey('header-support'),
                    tooltip: t.students.support,
                    onPressed: () => navigate('/support'),
                    icon: const Icon(Icons.help_outline, size: 21),
                  ),
                  if (auth.isAuthenticated &&
                      !canAccessRouteForState('/settings', auth))
                    IconButton(
                      style: actionStyle,
                      tooltip: t.extracted.log_out,
                      onPressed: () async {
                        if (identical(ref.read(authControllerProvider), auth)) {
                          await ref
                              .read(authControllerProvider.notifier)
                              .signOut();
                        }
                      },
                      icon: const Icon(Icons.logout, size: 20),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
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
    final search = query.trim().toLowerCase();
    final filtered = [
      for (final item in destinations)
        if (seen.add(item.route) && item.label.toLowerCase().contains(search))
          item,
    ];
    if (filtered.isEmpty) {
      return HorusEmptyState(
        icon: Icons.search_off,
        title: t.extracted.no_results,
      );
    }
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

class _NotificationIcon extends ConsumerWidget {
  const _NotificationIcon();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread =
        ref
            .watch(notificationControllerProvider)
            .asData
            ?.value
            .items
            .where((item) => !item.isRead)
            .length ??
        0;
    return Badge(
      isLabelVisible: unread > 0,
      label: Text('$unread'),
      child: const Icon(Icons.notifications_none, size: 21),
    );
  }
}
