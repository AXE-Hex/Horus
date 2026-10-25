import 'package:horus/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Concrete elevation recipes for surfaces that need separation.
abstract final class AppShadows {
  static const none = <BoxShadow>[];

  static const level1 = <BoxShadow>[
    BoxShadow(
      color: AppColors.navy900Alpha0A,
      blurRadius: 4,
      offset: Offset(0, 1),
    ),
  ];

  static const level2 = <BoxShadow>[
    BoxShadow(
      color: AppColors.navy900Alpha10,
      blurRadius: 10,
      offset: Offset(0, 3),
    ),
  ];

  static const level3 = <BoxShadow>[
    BoxShadow(
      color: AppColors.navy900Alpha14,
      blurRadius: 18,
      offset: Offset(0, 6),
    ),
  ];

  static const premium = <BoxShadow>[
    BoxShadow(
      color: AppColors.navy900Alpha1A,
      blurRadius: 28,
      offset: Offset(0, 10),
    ),
  ];

  static List<BoxShadow> forBrightness(Brightness brightness, {int level = 1}) {
    if (brightness == Brightness.dark) return none;
    return switch (level) {
      <= 0 => none,
      1 => level1,
      2 => level2,
      3 => level3,
      _ => premium,
    };
  }
}
