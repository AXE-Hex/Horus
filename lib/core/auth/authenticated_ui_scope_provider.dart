import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';

typedef AuthenticatedUiScope = ({
  int revision,
  String? userId,
  String? context,
});

/// Cache identity only; existing backend authorization remains authoritative.
final authenticatedUiScopeProvider =
    NotifierProvider.autoDispose<
      AuthenticatedUiScopeNotifier,
      AuthenticatedUiScope
    >(AuthenticatedUiScopeNotifier.new);

class AuthenticatedUiScopeNotifier extends Notifier<AuthenticatedUiScope> {
  @override
  AuthenticatedUiScope build() {
    ref.listen(authControllerProvider, (_, actor) {
      final userId = actor.user?.id;
      // A same-account refresh hides the editor without discarding its draft.
      if (actor.isLoading && userId != null && userId == state.userId) return;
      final context = _context(actor);
      if (userId == state.userId && context == state.context) return;
      state = (revision: state.revision + 1, userId: userId, context: context);
    });
    final actor = ref.read(authControllerProvider);
    return (revision: 0, userId: actor.user?.id, context: _context(actor));
  }

  String? _context(AuthState actor) {
    if (!actor.isReady) return null;
    final permissions = actor.permissionCodes.toList()..sort();
    return jsonEncode([
      actor.user!.id,
      actor.profile!.collegeId,
      actor.profile!.departmentId,
      actor.profile!.roles.map((role) => role.name).toList(),
      permissions,
    ]);
  }
}
