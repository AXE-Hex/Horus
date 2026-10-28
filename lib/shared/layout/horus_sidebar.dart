import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/shared/widgets/horus_glass_surface.dart';
import 'horus_destination.dart';

/// Desktop navigation keeps compact icons until the user expands its labels.
class HorusSidebar extends StatefulWidget {
  const HorusSidebar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.navigationLabel,
    this.initiallyExpanded = false,
    this.showBrand = true,
  });
  final List<HorusDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final String navigationLabel;
  final bool initiallyExpanded;
  final bool showBrand;
  @override
  State<HorusSidebar> createState() => _HorusSidebarState();
}

class _HorusSidebarState extends State<HorusSidebar> {
  late bool _expanded = widget.initiallyExpanded;
  @override
  Widget build(BuildContext context) {
    final motion = HorusVisualEffects.enabledOf(context);
    final profileIndex = widget.destinations.indexWhere(
      (item) => item.route == '/profile',
    );
    return AnimatedContainer(
      duration: motion ? const Duration(milliseconds: 220) : Duration.zero,
      curve: Curves.easeOutCubic,
      width: _expanded ? 180 : 76,
      child: Material(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkBackground
            : AppColors.white,
        child: SafeArea(
          child: Column(
            children: [
              if (widget.showBrand) ...[
                const SizedBox(height: 8),
                Image.asset(
                  Theme.of(context).brightness == Brightness.dark
                      ? 'assets/images/Logo_dark.png'
                      : 'assets/images/Logo_light.png',
                  width: _expanded ? 128 : 64,
                  height: 56,
                  fit: BoxFit.contain,
                  semanticLabel: t.ui.welcome.horus_university_egypt,
                ),
                const SizedBox(height: 4),
                IconButton(
                  tooltip: _expanded
                      ? t.navigation.collapse
                      : t.navigation.expand,
                  color: Theme.of(context).colorScheme.onSurface,
                  onPressed: () => setState(() => _expanded = !_expanded),
                  icon: Icon(
                    _expanded ? Icons.menu_open_rounded : Icons.menu_rounded,
                  ),
                ),
                if (_expanded)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      widget.navigationLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount:
                      widget.destinations.length - (profileIndex < 0 ? 0 : 1),
                  separatorBuilder: (_, _) => const SizedBox(height: 4),
                  itemBuilder: (context, visibleIndex) {
                    final index =
                        profileIndex >= 0 && visibleIndex >= profileIndex
                        ? visibleIndex + 1
                        : visibleIndex;
                    final destination = widget.destinations[index];
                    final selected = index == widget.selectedIndex;
                    return Semantics(
                      label: destination.semanticLabel ?? destination.label,
                      button: true,
                      selected: selected,
                      child: Tooltip(
                        message: destination.label,
                        excludeFromSemantics: true,
                        child: Material(
                          color: selected
                              ? AppColors.gold500
                              : AppColors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => widget.onSelected(index),
                            focusColor: AppColors.gold500.withValues(alpha: .3),
                            hoverColor: AppColors.white.withValues(alpha: .08),
                            child: ExcludeSemantics(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: 48,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  child: LayoutBuilder(
                                    builder: (context, constraints) =>
                                        _expanded && constraints.maxWidth >= 120
                                        ? Row(
                                            children: [
                                              Icon(
                                                selected
                                                    ? destination
                                                              .selectedIcon ??
                                                          destination.icon
                                                    : destination.icon,
                                                color: selected
                                                    ? AppColors.navy900
                                                    : Theme.of(
                                                        context,
                                                      ).colorScheme.onSurface,
                                              ),
                                              const SizedBox(width: 14),
                                              Expanded(
                                                child: Text(
                                                  destination.label,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelLarge
                                                      ?.copyWith(
                                                        color: selected
                                                            ? AppColors.navy900
                                                            : Theme.of(context)
                                                                  .colorScheme
                                                                  .onSurface,
                                                      ),
                                                ),
                                              ),
                                            ],
                                          )
                                        : Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              AnimatedScale(
                                                scale: selected ? 1.08 : 1,
                                                duration: motion
                                                    ? const Duration(
                                                        milliseconds: 180,
                                                      )
                                                    : Duration.zero,
                                                child: Icon(
                                                  selected
                                                      ? destination
                                                                .selectedIcon ??
                                                            destination.icon
                                                      : destination.icon,
                                                  color: selected
                                                      ? AppColors.navy900
                                                      : Theme.of(
                                                          context,
                                                        ).colorScheme.onSurface,
                                                ),
                                              ),
                                              if (selected) ...[
                                                const SizedBox(height: 6),
                                                Text(
                                                  destination.label,
                                                  maxLines: 1,
                                                  softWrap: false,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  textAlign: TextAlign.center,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelSmall
                                                      ?.copyWith(
                                                        color:
                                                            AppColors.navy900,
                                                      ),
                                                ),
                                              ],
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
                  },
                ),
              ),
              if (!widget.showBrand)
                IconButton(
                  tooltip: _expanded
                      ? t.navigation.collapse
                      : t.navigation.expand,
                  onPressed: () => setState(() => _expanded = !_expanded),
                  icon: Icon(
                    _expanded ? Icons.menu_open_rounded : Icons.menu_rounded,
                  ),
                ),
              if (profileIndex >= 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  child: _ProfileNavigationItem(
                    destination: widget.destinations[profileIndex],
                    selected: widget.selectedIndex == profileIndex,
                    expanded: _expanded,
                    onTap: () => widget.onSelected(profileIndex),
                  ),
                ),
              if (widget.showBrand && profileIndex < 0)
                Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    t.ui.welcome.horus,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      letterSpacing: 2,
                      fontSize: 10,
                    ),
                  ),
                ),
            ],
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
