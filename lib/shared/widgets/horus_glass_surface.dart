import 'package:flutter/material.dart';
import 'package:horus/core/theme/app_spacing.dart';

class HorusVisualEffects extends InheritedWidget {
  const HorusVisualEffects({
    super.key,
    required this.enabled,
    required super.child,
  });

  final bool enabled;

  static bool enabledOf(BuildContext context) =>
      (context
              .dependOnInheritedWidgetOfExactType<HorusVisualEffects>()
              ?.enabled ??
          true) &&
      !MediaQuery.disableAnimationsOf(context) &&
      !MediaQuery.highContrastOf(context);

  @override
  bool updateShouldNotify(HorusVisualEffects oldWidget) =>
      enabled != oldWidget.enabled;
}

/// Compatibility wrapper with the solid background of the selected reference.
class HorusBackdrop extends StatelessWidget {
  const HorusBackdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: child,
  );
}

/// Existing callers retain their API while chrome uses opaque Material paint.
class HorusGlassSurface extends StatelessWidget {
  const HorusGlassSurface({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.radius = AppRadius.xl,
    this.frosted = false,
    this.strong = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool frosted;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}
