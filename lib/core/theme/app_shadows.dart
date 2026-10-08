import 'package:flutter/material.dart';

/// Concrete elevation recipes for surfaces that need separation.
abstract final class AppShadows {
  static const none = <BoxShadow>[];

  static const level1 = <BoxShadow>[
    BoxShadow(color: Color(0x120A1730), blurRadius: 8, offset: Offset(0, 2)),
  ];

  static const level2 = <BoxShadow>[
    BoxShadow(color: Color(0x1A0A1730), blurRadius: 16, offset: Offset(0, 6)),
  ];

  static const level3 = <BoxShadow>[
    BoxShadow(color: Color(0x240A1730), blurRadius: 28, offset: Offset(0, 12)),
  ];

  static const premium = <BoxShadow>[
    BoxShadow(color: Color(0x331B3A6B), blurRadius: 36, offset: Offset(0, 16)),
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
