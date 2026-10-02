import 'package:flutter/material.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/core/utils/responsive_helper.dart';
import 'package:horus/shared/layout/horus_destination.dart';

/// Adaptive primary-navigation and workspace frame for future domain routes.
///
/// This primitive is not attached to GoRouter in DS1. Current navigation and
/// route ownership remain unchanged until ARCH-1.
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
  }) : assert(destinations.length <= 5);

  final Widget workspace;
  final List<HorusDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final String navigationLabel;
  final PreferredSizeWidget? appBar;
  final Widget? detailPane;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final windowClass = ResponsiveHelper.windowClassForWidth(
        constraints.maxWidth,
      );
      return switch (windowClass) {
        HorusWindowClass.compact => _buildCompact(context),
        HorusWindowClass.medium => _buildRail(context, constraints.maxWidth),
        HorusWindowClass.expanded => _buildExpanded(context, showDetail: false),
        HorusWindowClass.large => _buildExpanded(
          context,
          showDetail: detailPane != null,
        ),
      };
    },
  );

  Widget _buildCompact(BuildContext context) => Scaffold(
    appBar: appBar,
    body: workspace,
    floatingActionButton: floatingActionButton,
    bottomNavigationBar: destinations.isEmpty
        ? null
        : SafeArea(
            top: false,
            child: NavigationBar(
              height: AppLayout.navigationHeight,
              selectedIndex: _safeSelectedIndex,
              onDestinationSelected: onDestinationSelected,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              destinations: [
                for (final destination in destinations)
                  NavigationDestination(
                    icon: Icon(destination.icon),
                    selectedIcon: Icon(destination.icon),
                    label: destination.label,
                  ),
              ],
            ),
          ),
  );

  Widget _buildRail(BuildContext context, double width) => Scaffold(
    appBar: appBar,
    floatingActionButton: floatingActionButton,
    body: Row(
      children: [
        if (destinations.isNotEmpty)
          NavigationRail(
            minWidth: AppLayout.railWidth,
            labelType: NavigationRailLabelType.selected,
            selectedIndex: _safeSelectedIndex,
            onDestinationSelected: onDestinationSelected,
            destinations: [
              for (final destination in destinations)
                NavigationRailDestination(
                  icon: Icon(destination.icon),
                  selectedIcon: Icon(destination.icon),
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

  Widget _buildExpanded(BuildContext context, {required bool showDetail}) =>
      Scaffold(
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
                                    selected: index == _safeSelectedIndex,
                                    selectedTileColor: Theme.of(
                                      context,
                                    ).colorScheme.secondaryContainer,
                                    leading: Icon(destinations[index].icon),
                                    title: Text(destinations[index].label),
                                    onTap: () => onDestinationSelected(index),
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

  int get _safeSelectedIndex =>
      destinations.isEmpty ||
          selectedIndex < 0 ||
          selectedIndex >= destinations.length
      ? 0
      : selectedIndex;
}
