import 'package:flutter/material.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/core/utils/responsive_helper.dart';
import 'package:horus/core/navigation/horus_primary_destination.dart';
import 'package:horus/shared/layout/horus_destination.dart';

/// Adaptive five-domain navigation and workspace frame for Horus.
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
  }) : destinations = const [],
       selectedIndex = 0,
       onDestinationSelected = null,
       primarySelectedDestination = selectedDestination;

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

  @override
  Widget build(BuildContext context) {
    final destinations = primarySelectedDestination == null
        ? this.destinations
        : HorusPrimaryDestination.values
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
    final selectedIndex =
        primarySelectedDestination?.index ?? this.selectedIndex;
    void onSelected(int index) {
      if (index < 0 || index >= destinations.length) return;
      if (primarySelectedDestination != null) {
        onPrimaryDestinationSelected?.call(
          HorusPrimaryDestination.values[index],
        );
      } else {
        onDestinationSelected?.call(index);
      }
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final windowClass = ResponsiveHelper.windowClassForWidth(
          constraints.maxWidth,
        );
        return switch (windowClass) {
          HorusWindowClass.compact => _buildCompact(
            context,
            destinations,
            selectedIndex,
            onSelected,
          ),
          HorusWindowClass.medium => _buildRail(
            context,
            constraints.maxWidth,
            destinations,
            selectedIndex,
            onSelected,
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
    bottomNavigationBar: destinations.isEmpty
        ? null
        : SafeArea(
            top: false,
            child: NavigationBar(
              height: AppLayout.navigationHeight,
              selectedIndex: _safeSelectedIndex(destinations, selectedIndex),
              onDestinationSelected: onSelected,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              destinations: [
                for (final destination in destinations)
                  NavigationDestination(
                    icon: Icon(destination.icon),
                    selectedIcon: Icon(
                      destination.selectedIcon ?? destination.icon,
                    ),
                    label: destination.label,
                  ),
              ],
            ),
          ),
  );

  Widget _buildRail(
    BuildContext context,
    double width,
    List<HorusDestination> destinations,
    int selectedIndex,
    ValueChanged<int> onSelected,
  ) => Scaffold(
    appBar: appBar,
    floatingActionButton: floatingActionButton,
    body: Row(
      children: [
        if (destinations.isNotEmpty)
          NavigationRail(
            minWidth: AppLayout.railWidth,
            labelType: NavigationRailLabelType.selected,
            selectedIndex: _safeSelectedIndex(destinations, selectedIndex),
            onDestinationSelected: onSelected,
            destinations: [
              for (final destination in destinations)
                NavigationRailDestination(
                  icon: Icon(destination.icon),
                  selectedIcon: Icon(
                    destination.selectedIcon ?? destination.icon,
                  ),
                  label: Text(destination.label),
                ),
            ],
          ),
        const VerticalDivider(width: 1),
        Expanded(child: workspace),
        if (detailPane != null && width >= 900) ...[
          const VerticalDivider(width: 1),
          SizedBox(width: AppLayout.detailPanelWidth * 0.72, child: detailPane),
        ],
      ],
    ),
  );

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
        if (destinations.isNotEmpty)
          SizedBox(
            width: AppLayout.sidebarWidth,
            child: Material(
              color: Theme.of(context).colorScheme.surface,
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.lg,
                        AppSpacing.lg,
                        AppSpacing.lg,
                        AppSpacing.md,
                      ),
                      child: Semantics(
                        header: true,
                        child: Text(
                          navigationLabel,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        children: [
                          for (
                            var index = 0;
                            index < destinations.length;
                            index++
                          )
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.xs,
                              ),
                              child: ListTile(
                                selected:
                                    index ==
                                    _safeSelectedIndex(
                                      destinations,
                                      selectedIndex,
                                    ),
                                selectedTileColor: Theme.of(
                                  context,
                                ).colorScheme.secondaryContainer,
                                leading: Icon(destinations[index].icon),
                                title: Text(destinations[index].label),
                                onTap: () => onSelected(index),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const VerticalDivider(width: 1),
        Expanded(child: workspace),
        if (showDetail && detailPane != null) ...[
          const VerticalDivider(width: 1),
          SizedBox(width: AppLayout.detailPanelWidth, child: detailPane),
        ],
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
