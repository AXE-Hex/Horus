import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import '../../data/services/chat_device_lock.dart';

final chatLockEnabledProvider = FutureProvider.autoDispose.family<bool, String>(
  (ref, conversationId) {
    final auth = ref.watch(authControllerProvider);
    if (!auth.isReady || !auth.hasPermission(RolePermission.accessMessaging)) {
      return false;
    }
    return ref
        .watch(chatDeviceLockProvider)
        .isEnabled(auth.user!.id, conversationId);
  },
);

/// Stable authorization namespace; retain the exact legacy draft-key encoding.
String chatAuthorizationStorageOwner(AuthState actor) {
  final permissions = actor.permissionCodes.toList()..sort();
  final roles = actor.profile!.roles.map((role) => role.name).toList()..sort();
  final scope = base64Url.encode(
    utf8.encode(
      jsonEncode([
        permissions,
        roles,
        actor.profile!.collegeId,
        actor.profile!.departmentId,
      ]),
    ),
  );
  return '${actor.user!.id}:$scope';
}

/// A native picker may resume while grants are being revalidated. Keep private
/// content masked until the same principal's complete authorization scope returns.
bool chatAuthorizationMatches(AuthState current, AuthState expected) =>
    current.isReady &&
    expected.isReady &&
    current.hasPermission(RolePermission.accessMessaging) &&
    chatAuthorizationStorageOwner(current) ==
        chatAuthorizationStorageOwner(expected);

Future<bool> awaitChatAuthorization(WidgetRef ref, AuthState expected) async {
  final current = ref.read(authControllerProvider);
  if (chatAuthorizationMatches(current, expected)) return true;
  if (current.user?.id != expected.user?.id || !current.isLoading) return false;
  final completion = Completer<bool>();
  final subscription = ref.listenManual(authControllerProvider, (_, next) {
    if (completion.isCompleted) return;
    if (next.user?.id != expected.user?.id || !next.isLoading) {
      completion.complete(chatAuthorizationMatches(next, expected));
    }
  }, fireImmediately: true);
  try {
    return await completion.future.timeout(
      const Duration(seconds: 10),
      onTimeout: () => false,
    );
  } finally {
    subscription.close();
  }
}
