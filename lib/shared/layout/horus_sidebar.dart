import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/widgets/horus_brand_logo.dart';
import 'package:horus/shared/widgets/horus_reference_surface.dart';
import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/shared/widgets/horus_glass_surface.dart';
import 'horus_destination.dart';

class HorusSidebar extends StatefulWidget {
  const HorusSidebar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.navigationLabel,
    this.initiallyExpanded = false,
    this.showBrand = true,
    this.dashboardDestinations = const [],
    this.onDashboardSelected,
    this.currentRoute,
    this.profileBuilder,
  });
  final List<HorusDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final String navigationLabel;
  final bool initiallyExpanded;
  final bool showBrand;
  final List<HorusDestination> dashboardDestinations;
  final ValueChanged<String>? onDashboardSelected;
  final String? currentRoute;
  final Widget Function(bool expanded)? profileBuilder;
  @override
  State<HorusSidebar> createState() => _HorusSidebarState();
}

class _HorusSidebarState extends State<HorusSidebar> {
  late bool _expanded = widget.initiallyExpanded;
  bool _dashboardExpanded = false;
  final _scroll = ScrollController();
  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    setState(() => _expanded = !_expanded);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
    });
  }

  bool get _nestedSelected => widget.dashboardDestinations.any(
    (entry) => entry.route == widget.currentRoute,
  );
  @override
  void initState() {
    super.initState();
    _dashboardExpanded = _nestedSelected;
  }

  @override
  void didUpdateWidget(HorusSidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentRoute != widget.currentRoute && _nestedSelected) {
      _dashboardExpanded = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final motion = HorusVisualEffects.enabledOf(context);
    final duration = motion ? const Duration(milliseconds: 200) : Duration.zero;
    final profileIndex = widget.destinations.indexWhere(
      (item) => item.route == '/profile',
    );
    final rootRoutes = widget.destinations.map((item) => item.route).toSet();
    final seen = <String>{};
    final children = widget.dashboardDestinations
        .where(
          (item) => !rootRoutes.contains(item.route) && seen.add(item.route),
        )
        .toList();
    return AnimatedContainer(
      duration: duration,
      curve: Curves.easeOutCubic,
      width: _expanded ? 208 : 76,
      child: HorusReferenceSurface(
        child: Material(
          color: AppColors.transparent,
          child: SafeArea(
            child: Column(
              children: [
                if (widget.showBrand)
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: HorusBrandLogo(
                      width: _expanded ? 144 : 60,
                      height: 56,
                    ),
                  ),
                if (widget.showBrand)
                  IconButton(
                    tooltip: _expanded
                        ? t.navigation.collapse
                        : t.navigation.expand,
                    onPressed: _toggleExpanded,
                    icon: Icon(
                      _expanded ? Icons.menu_open_rounded : Icons.menu_rounded,
                    ),
                  ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView(
                    controller: _scroll,
                    primary: false,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      for (
                        var index = 0;
                        index < widget.destinations.length;
                        index++
                      )
                        if (index != profileIndex) ...[
                          if (widget.destinations[index].route ==
                                  '/university' &&
                              children.isNotEmpty)
                            Flex(
                              direction: _expanded
                                  ? Axis.horizontal
                                  : Axis.vertical,
                              children: [
                                if (_expanded)
                                  Expanded(
                                    child: _tile(
                                      widget.destinations[index],
                                      index == widget.selectedIndex &&
                                          !_nestedSelected,
                                      () => widget.onSelected(index),
                                    ),
                                  )
                                else
                                  _tile(
                                    widget.destinations[index],
                                    index == widget.selectedIndex &&
                                        !_nestedSelected,
                                    () => widget.onSelected(index),
                                  ),
                                IconButton(
                                  key: const ValueKey('dashboard-disclosure'),
                                  tooltip: _dashboardExpanded
                                      ? t.navigation.collapseDashboard
                                      : t.navigation.expandDashboard,
                                  constraints: const BoxConstraints(
                                    minWidth: 32,
                                    minHeight: 48,
                                  ),
                                  padding: EdgeInsets.zero,
                                  onPressed: () => setState(() {
                                    if (!_expanded) {
                                      _expanded = true;
                                      _dashboardExpanded = true;
                                    } else {
                                      _dashboardExpanded = !_dashboardExpanded;
                                    }
                                  }),
                                  icon: Icon(
                                    _dashboardExpanded && _expanded
                                        ? Icons.expand_less
                                        : Icons.expand_more,
                                    size: 18,
                                  ),
                                ),
                              ],
                            )
                          else
                            _tile(
                              widget.destinations[index],
                              index == widget.selectedIndex && !_nestedSelected,
                              () => widget.onSelected(index),
                            ),
                          if (widget.destinations[index].route == '/university')
                            AnimatedSize(
                              duration: duration,
                              alignment: AlignmentDirectional.topStart,
                              child: !_dashboardExpanded || !_expanded
                                  ? const SizedBox.shrink()
                                  : Padding(
                                      padding: const EdgeInsetsDirectional.only(
                                        start: 12,
                                      ),
                                      child: Column(
                                        children: [
                                          for (final entry in children)
                                            _tile(
                                              entry,
                                              widget.currentRoute ==
                                                  entry.route,
                                              () => widget.onDashboardSelected
                                                  ?.call(entry.route),
                                              nested: true,
                                            ),
                                        ],
                                      ),
                                    ),
                            ),
                          const SizedBox(height: 4),
                        ],
                    ],
                  ),
                ),
                if (!widget.showBrand)
                  IconButton(
                    tooltip: _expanded
                        ? t.navigation.collapse
                        : t.navigation.expand,
                    onPressed: _toggleExpanded,
                    icon: Icon(
                      _expanded ? Icons.menu_open_rounded : Icons.menu_rounded,
                    ),
                  ),
                if (profileIndex >= 0)
                  HorusReferenceSurface(
                    waves: _expanded,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        12,
                        _expanded ? 48 : 8,
                        12,
                        12,
                      ),
                      child:
                          widget.profileBuilder?.call(_expanded) ??
                          _ProfileNavigationItem(
                            destination: widget.destinations[profileIndex],
                            selected: widget.selectedIndex == profileIndex,
                            expanded: _expanded,
                            onTap: () => widget.onSelected(profileIndex),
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

  Widget _tile(
    HorusDestination destination,
    bool selected,
    VoidCallback onTap, {
    bool nested = false,
  }) {
    final color = selected
        ? AppColors.navy900
        : Theme.of(context).colorScheme.onSurface;
    return Semantics(
      label: destination.semanticLabel ?? destination.label,
      button: true,
      selected: selected,
      child: Tooltip(
        message: destination.label,
        excludeFromSemantics: true,
        child: Material(
          color: selected ? AppColors.gold500 : AppColors.transparent,
          borderRadius: BorderRadius.circular(10),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('sidebar-${destination.route}'),
            onTap: onTap,
            child: ExcludeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) =>
                        _expanded && constraints.maxWidth >= 80
                        ? Row(
                            children: [
                              Icon(
                                selected
                                    ? destination.selectedIcon ??
                                          destination.icon
                                    : destination.icon,
                                size: nested ? 18 : 22,
                                color: color,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  destination.label,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.labelLarge
                                      ?.copyWith(color: color),
                                ),
                              ),
                            ],
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                selected
                                    ? destination.selectedIcon ??
                                          destination.icon
                                    : destination.icon,
                                color: color,
                              ),
                              if (selected)
                                Text(
                                  destination.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(color: color),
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
    );
  }
}

class _ProfileNavigationItem extends StatelessWidget {
  const _ProfileNavigationItem({
    required this.destination,
    required this.selected,
    required this.expanded,
    required this.onTap,
  });

  final HorusDestination destination;
  final bool selected;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? AppColors.navy900
        : Theme.of(context).colorScheme.onSurface;
    return Semantics(
      label: destination.semanticLabel ?? destination.label,
      button: true,
      selected: selected,
      onTap: onTap,
      child: Tooltip(
        message: destination.label,
        excludeFromSemantics: true,
        child: Material(
          color: selected ? AppColors.gold500 : AppColors.transparent,
          borderRadius: BorderRadius.circular(8),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ExcludeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) =>
                        expanded && constraints.maxWidth >= 120
                        ? Row(
                            children: [
                              Icon(
                                selected
                                    ? destination.selectedIcon ??
                                          destination.icon
                                    : destination.icon,
                                color: color,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  destination.label,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.labelLarge
                                      ?.copyWith(color: color),
                                ),
                              ),
                            ],
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                selected
                                    ? destination.selectedIcon ??
                                          destination.icon
                                    : destination.icon,
                                color: color,
                              ),
                              if (selected)
                                Text(
                                  destination.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(color: color),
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
    );
  }
}
