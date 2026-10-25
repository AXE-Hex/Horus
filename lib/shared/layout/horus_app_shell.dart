import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/utils/responsive_helper.dart';
import 'package:horus/core/navigation/horus_primary_destination.dart';
import 'package:horus/shared/layout/horus_destination.dart';
import 'package:horus/shared/layout/horus_sidebar.dart';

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
        : primaryNavigationOrder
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
        : primaryNavigationOrder.indexOf(primarySelectedDestination!));
    void onSelected(int index) {
      if (index < 0 || index >= destinations.length) return;
      if (primarySelectedDestination != null) {
        onPrimaryDestinationSelected?.call(primaryNavigationOrder[index]);
      } else {
        onDestinationSelected?.call(index);
      }
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final windowClass = ResponsiveHelper.windowClassForWidth(
          constraints.maxWidth,
        );
        if (constraints.maxWidth >= 480 &&
            constraints.maxWidth < 600 &&
            constraints.maxHeight < 500) {
          return _buildRail(
            context,
            constraints.maxWidth,
            destinations,
            selectedIndex,
            onSelected,
          );
        }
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
            minimum: const EdgeInsets.fromLTRB(12, 6, 12, 10),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: NavigationBar(
                selectedIndex: _safeSelectedIndex(destinations, selectedIndex),
                indicatorColor: selectedIndex < 0
                    ? AppColors.transparent
                    : null,
                onDestinationSelected: onSelected,
                labelBehavior:
                    NavigationDestinationLabelBehavior.onlyShowSelected,
                destinations: [
                  for (final destination in destinations)
                    NavigationDestination(
                      icon: Icon(destination.icon),
                      selectedIcon: Icon(
                        destination.selectedIcon ?? destination.icon,
                        color: selectedIndex < 0
                            ? Theme.of(context).colorScheme.onSurface
                            : null,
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
  ) => Scaffold(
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
                leading: const _HorusShellBrand(compact: true),
                minWidth: AppLayout.railWidth,
                labelType: NavigationRailLabelType.selected,
                selectedIndex: selectedIndex < 0
                    ? null
                    : _safeSelectedIndex(destinations, selectedIndex),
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
            ),
          ),
          const VerticalDivider(width: 1),
        ],
        Expanded(child: workspace),
        if (detailPane != null && width >= 900)
          SizedBox(width: AppLayout.detailPanelWidth * .72, child: detailPane),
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
        if (destinations.isNotEmpty) ...[
          HorusSidebar(
            destinations: destinations,
            selectedIndex: selectedIndex,
            onSelected: onSelected,
            navigationLabel: navigationLabel,
          ),
          const VerticalDivider(width: 1),
        ],
        Expanded(child: workspace),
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
