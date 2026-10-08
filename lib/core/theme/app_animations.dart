import 'package:flutter/material.dart';

class AppDurations {
  static const micro = Duration(milliseconds: 120); // hover, press
  static const standard = Duration(milliseconds: 220);
  static const panel = Duration(milliseconds: 300);
  static const hero = Duration(milliseconds: 400);

  // Compatibility aliases retained while legacy motion callsites migrate.
  static const fast = Duration(milliseconds: 150); // toggle, badge
  static const normal = Duration(milliseconds: 250); // card entrance
  static const medium = Duration(milliseconds: 350); // page transition
  static const slow = Duration(milliseconds: 500); // shimmer entrance
  static const shimmer = Duration(milliseconds: 2000); // complete shimmer cycle
  static const pulse = Duration(milliseconds: 1400); // pulsing dot
}

class AppCurves {
  static const standardCurve = Curves.easeInOutCubic;
  static const enterCurve = Curves.easeOutCubic;
  static const exitCurve = Curves.easeInCubic;
  static const emphasizedCurve = Curves.easeInOutCubic;

  // Compatibility aliases.
  static const enter = enterCurve;
  static const exit = exitCurve;
  static const spring = enterCurve;
  static const smooth = standardCurve;
}

/// Motion policy shared by components, including system reduce-motion state.
abstract final class AppMotion {
  static bool reduceMotionOf(
    BuildContext context, {
    bool lowPerformance = false,
  }) =>
      MediaQuery.disableAnimationsOf(context) ||
      MediaQuery.accessibleNavigationOf(context) ||
      lowPerformance;

  static Duration duration(
    BuildContext context,
    Duration duration, {
    bool lowPerformance = false,
  }) => reduceMotionOf(context, lowPerformance: lowPerformance)
      ? Duration.zero
      : duration;

  static Curve curve(
    BuildContext context,
    Curve curve, {
    bool lowPerformance = false,
  }) => reduceMotionOf(context, lowPerformance: lowPerformance)
      ? Curves.linear
      : curve;
}
