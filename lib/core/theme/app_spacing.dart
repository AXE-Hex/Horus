import 'package:flutter/material.dart';
import 'app_colors.dart';
import '../utils/responsive_helper.dart';

class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double xxxl = 32.0;
  static const double huge = 40.0;

  // Semantic spacing: reserve the larger scale values for intentional
  // illustration, reading and onboarding compositions, not routine UI gaps.
  static const double micro = 2.0;
  static const double compact = 6.0;
  static const double snug = 10.0;
  static const double relaxed = 14.0;
  static const double cardPadding = md;
  static const double panelPadding = lg;
  static const double fieldSpacing = md;
  static const double gridSpacing = md;
  static const double sectionSpacing = lg;
  static const double itemSpacing = sm;

  static const double narrowHorizontalPadding = sm;
  static const double screenHorizontalPadding = md;
  static const double screenTopPadding = md;
  static const double tabletHorizontalPadding = lg;
  static const double desktopHorizontalPadding = xxl;

  /// Use the workspace width, not the monitor width: sidebars and detail
  /// panes already consume part of the available horizontal space.
  static double pageGutterFor(double availableWidth) {
    if (availableWidth < 360) return narrowHorizontalPadding;
    if (availableWidth < ResponsiveHelper.compactBreakpoint) {
      return screenHorizontalPadding;
    }
    if (availableWidth < ResponsiveHelper.mediumBreakpoint) {
      return tabletHorizontalPadding;
    }
    return desktopHorizontalPadding;
  }

  static EdgeInsetsGeometry pagePaddingFor(double availableWidth) =>
      EdgeInsets.symmetric(
        horizontal: pageGutterFor(availableWidth),
        vertical: screenTopPadding,
      );
}

class AppRadius {
  static const double xs = 8.0; // Small chips, badges
  static const double sm = 10.0; // Tabs, small buttons
  static const double md = 12.0; // Input fields, standard buttons
  static const double lg = 14.0; // Small cards
  static const double xl = 16.0; // Medium cards (most common)
  static const double xxl = 18.0; // Large cards
  static const double card = 20.0; // University card
  static const double progress = 3.0;
  static const double full = 999.0; // Circular (avatars, dots)
}

class AppBorders {
  static const standard = BorderSide(color: AppColors.neutral200, width: 1.0);

  static const navy = BorderSide(color: AppColors.navy200, width: 1.0);

  static const gold = BorderSide(color: AppColors.gold500, width: 1.0);

  static const goldSubtle = BorderSide(
    color: AppColors.navy900Alpha40,
    width: 1.0,
  );
}
