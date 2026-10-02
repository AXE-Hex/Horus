import 'package:flutter/material.dart';
import 'package:horus/core/utils/responsive_helper.dart';

/// Selects a domain layout using the shared Horus window-size contract.
class HorusResponsiveLayout extends StatelessWidget {
  const HorusResponsiveLayout({
    super.key,
    required this.compact,
    this.medium,
    this.expanded,
    this.large,
  });

  final Widget compact;
  final Widget? medium;
  final Widget? expanded;
  final Widget? large;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final windowClass = ResponsiveHelper.windowClassForWidth(
        constraints.maxWidth,
      );
      return switch (windowClass) {
        HorusWindowClass.compact => compact,
        HorusWindowClass.medium => medium ?? compact,
        HorusWindowClass.expanded => expanded ?? medium ?? compact,
        HorusWindowClass.large => large ?? expanded ?? medium ?? compact,
      };
    },
  );
}
