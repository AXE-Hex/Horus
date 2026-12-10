import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

T? routeExtra<T>(GoRouterState state) =>
    state.extra is T ? state.extra as T : null;

Map<String, Object?>? routeExtraMap(GoRouterState state) {
  final extra = state.extra;
  if (extra is! Map) return null;
  final result = <String, Object?>{};
  for (final entry in extra.entries) {
    if (entry.key is! String) return null;
    result[entry.key as String] = entry.value;
  }
  return result;
}

Map<String, dynamic>? routeExtraDynamicMap(GoRouterState state) {
  final values = routeExtraMap(state);
  return values == null ? null : <String, dynamic>{...values};
}

String? routeUuidQueryParameter(GoRouterState state, String key) =>
    routeUuid(state.uri.queryParameters[key]);

String? routeUuid(String? id) {
  return id != null &&
          RegExp(
            r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
          ).hasMatch(id)
      ? id
      : null;
}

T? routeExtraValue<T>(Map<String, Object?>? values, String key) {
  final value = values?[key];
  return value is T ? value : null;
}

class RouteArgumentRecoveryScreen extends StatelessWidget {
  const RouteArgumentRecoveryScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(t.ui.route_recovery.message),
            const SizedBox(height: AppSpacing.fieldSpacing),
            FilledButton(
              onPressed: () => context.go('/splash'),
              child: Text(t.ui.route_recovery.return_to_horus),
            ),
          ],
        ),
      ),
    ),
  );
}
