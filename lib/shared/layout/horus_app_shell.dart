import 'horus_navigation.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/utils/responsive_helper.dart';
import 'package:horus/core/navigation/horus_primary_destination.dart';
import 'package:horus/shared/layout/horus_destination.dart';
import 'package:horus/shared/layout/horus_sidebar.dart';

/// Adaptive navigation and workspace frame; compact routes have their own projection.
class HorusAppShell extends StatelessWidget {
  const HorusAppShell({
    super.key,
    required this.workspace,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.navigationLabel,
    this.appBar,
    this.detailPane,
    this.floatingActionButton,
    this.utilityDestinations = const [],
    this.dashboardDestinations = const [],
    this.onDashboardSelected,
    this.currentRoute,
    this.profileBuilder,
    this.onUtilitySelected,
    this.utilitySelectedRoute,
    this.compactDestinations,
    this.visiblePrimaryDestinations = primaryNavigationOrder,
    this.compactSelectedRoute,
    this.onCompactDestinationSelected,
  }) : primarySelectedDestination = null,
       onPrimaryDestinationSelected = null,
       assert(destinations.length <= 5);

  /// Canonical five-domain constructor used by the application router.
  const HorusAppShell.primary({
    super.key,
    required this.workspace,
    required HorusPrimaryDestination selectedDestination,
    required this.onPrimaryDestinationSelected,
    required this.navigationLabel,
    this.appBar,
    this.detailPane,
    this.floatingActionButton,
    this.utilityDestinations = const [],
    this.dashboardDestinations = const [],
    this.onDashboardSelected,
    this.currentRoute,
    this.profileBuilder,
    this.onUtilitySelected,
    this.utilitySelectedRoute,
    this.compactDestinations,
    this.visiblePrimaryDestinations = primaryNavigationOrder,
    this.compactSelectedRoute,
    this.onCompactDestinationSelected,
  }) : destinations = const [],
       selectedIndex = 0,
       onDestinationSelected = null,
       primarySelectedDestination = selectedDestination;

  final List<HorusPrimaryDestination> visiblePrimaryDestinations;
  final Widget workspace;
  final List<HorusDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int>? onDestinationSelected;
  final HorusPrimaryDestination? primarySelectedDestination;
  final ValueChanged<HorusPrimaryDestination>? onPrimaryDestinationSelected;
  final String navigationLabel;
  final PreferredSizeWidget? appBar;
  final Widget? detailPane;
  final Widget? floatingActionButton;
  final List<HorusDestination> utilityDestinations;
  final List<HorusDestination> dashboardDestinations;
  final ValueChanged<String>? onDashboardSelected;
  final String? currentRoute;
  final Widget Function(bool expanded)? profileBuilder;
  final ValueChanged<String>? onUtilitySelected;
  final String? utilitySelectedRoute;
  final List<HorusDestination>? compactDestinations;
  final String? compactSelectedRoute;
  final ValueChanged<String>? onCompactDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final destinations = primarySelectedDestination == null
        ? this.destinations
        : visiblePrimaryDestinations
              .map(
                (destination) => HorusDestination(
                  route: destination.location,
                  label: destination.label(context),
                  semanticLabel: destination.semanticLabel(context),
                  icon: destination.icon,
                  selectedIcon: destination.selectedIcon,
                ),
              )
              .toList(growable: false);
    final selectedIndex = (primarySelectedDestination == null
        ? this.selectedIndex
        : visiblePrimaryDestinations.indexOf(primarySelectedDestination!));
    void onSelected(int index) {
      if (index < 0 || index >= destinations.length) return;
      if (primarySelectedDestination != null) {
        onPrimaryDestinationSelected?.call(visiblePrimaryDestinations[index]);
      } else {
        onDestinationSelected?.call(index);
      }
    }

    final adaptiveDestinations = [...destinations, ...utilityDestinations];
    final utilityIndex = utilityDestinations.indexWhere(
      (item) => item.route == utilitySelectedRoute,
    );
    final adaptiveSelectedIndex = utilityIndex < 0
        ? selectedIndex
        : destinations.length + utilityIndex;
    void onAdaptiveSelected(int index) {
      if (index < destinations.length) {
        onSelected(index);
      } else if (index < adaptiveDestinations.length) {
        onUtilitySelected?.call(adaptiveDestinations[index].route);
      }
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final windowClass = ResponsiveHelper.windowClassForWidth(
          constraints.maxWidth,
        );
        final compactItems = compactDestinations ?? adaptiveDestinations;
        final compactIndex = compactDestinations == null
            ? adaptiveSelectedIndex
            : compactItems.indexWhere(
                (item) => item.route == compactSelectedRoute,
              );
        void onCompactSelected(int index) {
          if (compactDestinations == null) {
            onAdaptiveSelected(index);
          } else {
            onCompactDestinationSelected?.call(compactItems[index].route);
          }
        }

        if (constraints.maxWidth < 900 && constraints.maxHeight < 500) {
          return _buildCompact(
            context,
            compactItems,
            compactIndex,
            onCompactSelected,
          );
        }
        return switch (windowClass) {
          HorusWindowClass.compact => _buildCompact(
            context,
            compactItems,
            compactIndex,
            onCompactSelected,
          ),
          HorusWindowClass.medium => _buildRail(
            context,
            constraints.maxWidth,
            adaptiveDestinations,
            adaptiveSelectedIndex,
            onAdaptiveSelected,
          ),
          HorusWindowClass.expanded => _buildExpanded(
            context,
            destinations,
            selectedIndex,
            onSelected,
            showDetail: false,
          ),
          HorusWindowClass.large => _buildExpanded(
            context,
            destinations,
            selectedIndex,
            onSelected,
            showDetail: detailPane != null,
          ),
        };
      },
    );
  }

  Widget _buildCompact(
    BuildContext context,
    List<HorusDestination> destinations,
    int selectedIndex,
    ValueChanged<int> onSelected,
  ) => Scaffold(
    appBar: appBar,
    body: workspace,
    floatingActionButton: floatingActionButton,
    bottomNavigationBar:
        destinations.isEmpty || MediaQuery.viewInsetsOf(context).bottom > 0
        ? null
        : DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: destinations.length == 1
                  ? Material(
                      color: Theme.of(context).colorScheme.surface,
                      child: InkWell(
                        onTap: () => onSelected(0),
                        child: Semantics(
                          button: true,
                          selected: selectedIndex == 0,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 64),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(destinations.single.icon),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(destinations.single.label),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                  : NavigationBar(
                      key: const ValueKey('horus-mobile-navigation'),
                      animationDuration: Duration.zero,
                      selectedIndex: _safeSelectedIndex(
                        destinations,
                        selectedIndex,
                      ),
                      indicatorColor: AppColors.gold500,
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      height: MediaQuery.textScalerOf(context).scale(12) > 18
                          ? 96
                          : 72,
                      onDestinationSelected: onSelected,
                      labelBehavior:
                          NavigationDestinationLabelBehavior.alwaysShow,
                      destinations: [
                        for (final destination in destinations)
                          NavigationDestination(
                            key: ValueKey('mobile-nav-${destination.route}'),
                            icon: Icon(destination.icon, size: 24),
                            selectedIcon: Icon(
                              destination.selectedIcon ?? destination.icon,
                              size: 24,
                              color: AppColors.navy900,
                            ),
                            label: destination.label,
                          ),
                      ],
                    ),
            ),
          ),
  );

  Widget _buildRail(
    BuildContext context,
    double width,
    List<HorusDestination> destinations,
    int selectedIndex,
    ValueChanged<int> onSelected,
  ) {
    final profileIndex = destinations.indexWhere(
      (item) => item.route == '/profile',
    );
    final railDestinations = destinations
        .where((item) => item.route != '/profile')
        .toList();
    final selectedProfile = profileIndex >= 0 && selectedIndex == profileIndex;
    final railIndex = selectedIndex > profileIndex && profileIndex >= 0
        ? selectedIndex - 1
        : selectedIndex;
    return Scaffold(
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      body: Row(
        children: [
          if (destinations.isNotEmpty) ...[
            Material(
              color: Theme.of(context).colorScheme.surface,
              child: SafeArea(
                child: NavigationRail(
                  scrollable: true,
                  leading: appBar == null
                      ? const _HorusShellBrand(compact: true)
                      : null,
                  trailingAtBottom: true,
                  trailing: profileIndex < 0
                      ? null
                      : profileBuilder != null
                      ? profileBuilder!(false)
                      : Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Semantics(
                            selected: selectedProfile,
                            child: IconButton(
                              tooltip: destinations[profileIndex].label,
                              style: IconButton.styleFrom(
                                minimumSize: const Size.square(48),
                                backgroundColor: selectedProfile
                                    ? AppColors.gold500
                                    : AppColors.transparent,
                                foregroundColor: selectedProfile
                                    ? AppColors.navy900
                                    : Theme.of(context).colorScheme.onSurface,
                              ),
                              onPressed: () => onSelected(profileIndex),
                              icon: Icon(destinations[profileIndex].icon),
                            ),
                          ),
                        ),
                  minWidth: 72,
                  labelType: NavigationRailLabelType.none,
                  selectedIndex: selectedIndex < 0 || selectedProfile
                      ? null
                      : _safeSelectedIndex(railDestinations, railIndex),
                  onDestinationSelected: (index) => onSelected(
                    profileIndex >= 0 && index >= profileIndex
                        ? index + 1
                        : index,
                  ),
                  destinations: [
                    for (final destination in railDestinations)
                      NavigationRailDestination(
                        icon: Icon(destination.icon),
                        selectedIcon: Icon(
                          destination.selectedIcon ?? destination.icon,
                        ),
                        label: Text(destination.label),
                      ),
                  ],
                ),
              ),
            ),
            const VerticalDivider(width: 1),
          ],
          Expanded(child: workspace),
          if (detailPane != null && width >= 900)
            SizedBox(
              width: AppLayout.detailPanelWidth * .72,
              child: detailPane,
            ),
        ],
      ),
    );
  }

  Widget _buildExpanded(
    BuildContext context,
    List<HorusDestination> destinations,
    int selectedIndex,
    ValueChanged<int> onSelected, {
    required bool showDetail,
  }) => Scaffold(
    appBar: appBar,
    floatingActionButton: floatingActionButton,
    body: Row(
      children: [
        if (destinations.isNotEmpty) ...[
          HorusSidebar(
            destinations: [...destinations, ...utilityDestinations],
            selectedIndex:
                utilityDestinations.any(
                  (item) => item.route == utilitySelectedRoute,
                )
                ? destinations.length +
                      utilityDestinations.indexWhere(
                        (item) => item.route == utilitySelectedRoute,
                      )
                : selectedIndex,
            onSelected: (index) {
              if (index < destinations.length) {
                onSelected(index);
              } else {
                onUtilitySelected?.call(
                  utilityDestinations[index - destinations.length].route,
                );
              }
            },
            navigationLabel: navigationLabel,
            initiallyExpanded: true,
            dashboardDestinations: dashboardDestinations,
            onDashboardSelected: onDashboardSelected,
            currentRoute: currentRoute,
            profileBuilder: profileBuilder,
            showBrand: primarySelectedDestination == null || appBar == null,
          ),
          const VerticalDivider(width: 1),
        ],
        Expanded(
          child: DashboardNavigationScope(
            inSidebar: dashboardDestinations.isNotEmpty,
            child: workspace,
          ),
        ),
        if (showDetail && detailPane != null)
          SizedBox(width: AppLayout.detailPanelWidth, child: detailPane),
      ],
    ),
  );

  int _safeSelectedIndex(
    List<HorusDestination> destinations,
    int selectedIndex,
  ) =>
      destinations.isEmpty ||
          selectedIndex < 0 ||
          selectedIndex >= destinations.length
      ? 0
      : selectedIndex;
}

class _HorusShellBrand extends StatelessWidget {
  const _HorusShellBrand({this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) => Image.asset(
    Theme.of(context).brightness == Brightness.dark
        ? 'assets/images/Logo_dark.png'
        : 'assets/images/Logo_light.png',
    width: compact ? 64 : 148,
    height: compact ? 52 : 76,
    fit: BoxFit.contain,
    semanticLabel: t.ui.welcome.horus_university_egypt,
  );
}
