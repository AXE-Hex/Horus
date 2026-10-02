import 'package:flutter/widgets.dart';
import 'package:horus/core/navigation/horus_primary_destination.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/navigation/route_domain_map.dart';

extension HorusBackNavigation on BuildContext {
  /// Deep links may enter an old screen without a preceding Navigator page.
  /// The fallback still goes through the current authorization redirect.
  void backToHorus() {
    if (canPop()) {
      pop();
    } else {
      final domain = primaryDestinationForLocation(
        GoRouterState.of(this).uri.path,
      );
      go(domain?.location ?? '/feed');
    }
  }
}
