import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/data/db_row.dart';
import 'package:horus/features/authorization/domain/authorization_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final authorizationRepositoryProvider = Provider<AuthorizationRepository>(
  (ref) => SupabaseAuthorizationRepository(ref.watch(supabaseClientProvider)),
);

final class SupabaseAuthorizationRepository implements AuthorizationRepository {
  const SupabaseAuthorizationRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<AuthorizationDecision>?> checkOwn(
    String userId,
    List<AuthorizationOperation> operations,
  ) async {
    final requested = List<AuthorizationOperation>.unmodifiable(operations);
    final session = _requireSession(userId);
    List<dynamic> rows;
    try {
      rows = await _client.rpc<List<dynamic>>(
        'check_my_authorization',
        params: {
          'p_operations': requested.map((operation) => operation.code).toList(),
        },
      );
    } on PostgrestException catch (error) {
      _requireCurrentSession(session);
      if (error.code == 'PGRST202') return null;
      rethrow;
    }
    _requireCurrentSession(session);
    if (rows.length != requested.length) {
      throw const FormatException(
        'Unexpected number of authorization decisions',
      );
    }
    return List<AuthorizationDecision>.unmodifiable([
      for (var index = 0; index < requested.length; index++)
        _decode(rows[index], requested[index]),
    ]);
  }

  @override
  Future<String> createRoleDefinition(
    String userId, {
    required AuthorityDomain domain,
    required String code,
  }) => _perform<String>(userId, 'create_authorization_role', {
    'p_domain': domain.name,
    'p_code': code,
  });

  @override
  Future<List<AuthorizationRoleSummary>> listRoleCatalog(
    String userId, {
    required AuthorityDomain domain,
    required int limit,
    String? afterCode,
  }) async {
    final rows = await _perform<List<dynamic>>(
      userId,
      'list_authorization_role_catalog',
      {'p_domain': domain.name, 'p_after_code': afterCode, 'p_limit': limit},
    );
    return List<AuthorizationRoleSummary>.unmodifiable(
      rows.map(
        (role) => _decodeRole(
          DbRow(role, context: 'list_authorization_role_catalog'),
        ),
      ),
    );
  }

  @override
  Future<List<AuthorizationRoleParentOption>> listRoleParentOptions(
    String userId, {
    required String childId,
    required int limit,
    String? afterCode,
  }) async {
    final rows = await _perform<List<dynamic>>(
      userId,
      'list_authorization_role_parent_options',
      {'p_child_role_id': childId, 'p_after_code': afterCode, 'p_limit': limit},
    );
    return List<AuthorizationRoleParentOption>.unmodifiable(
      rows.map((raw) {
        final row = DbRow(
          raw,
          context: 'list_authorization_role_parent_options',
        );
        return (
          role: _decodeRole(row),
          inherited: _requiredBoolean(row, 'is_inherited'),
          changeAllowed: _requiredBoolean(row, 'change_allowed'),
        );
      }),
    );
  }

  @override
  Future<bool> setRoleParent(
    String userId, {
    required String childId,
    required String parentId,
    required bool inherited,
  }) => _perform<bool>(userId, 'set_authorization_role_parent', {
    'p_child_role_id': childId,
    'p_parent_role_id': parentId,
    'p_inherited': inherited,
  });

  AuthorizationRoleSummary _decodeRole(DbRow row) => (
    id: row.requiredString('role_id'),
    code: row.requiredString('role_code'),
    active: _requiredBoolean(row, 'is_active'),
  );

  bool _requiredBoolean(DbRow row, String key) {
    final value = row[key];
    if (value is! bool) {
      throw const FormatException('Invalid role definition response');
    }
    return value;
  }

  @override
  Future<PlatformTransferWorkspace?> platformTransfers(String userId) async {
    Object? reply;
    try {
      reply = await _perform<Object?>(
        userId,
        'get_my_platform_transfer_workspace',
        {},
      );
    } on PostgrestException catch (error) {
      if (error.code == 'PGRST202') return null;
      rethrow;
    }
    final row = DbRow(reply, context: 'get_my_platform_transfer_workspace');
    return (
      canRequest: row.boolOr('request_allowed', false),
      requestStepUp: row.boolOr('request_step_up_required', false),
      requestAccessUntil: row.optionalDateTime('request_access_until'),
      transfers: List<PlatformTransfer>.unmodifiable([
        for (final transfer in row.rowsOrEmpty('transfers'))
          (
            id: transfer.requiredString('id'),
            incoming: switch (transfer.requiredString('direction')) {
              'incoming' => true,
              'outgoing' => false,
              _ => throw const FormatException('Invalid transfer direction'),
            },
            state: PlatformTransferState.values.byName(
              transfer.requiredString('state'),
            ),
            expiresAt: transfer.requiredDateTime('expires_at'),
            allowed: transfer.boolOr('allowed', false),
            stepUp: transfer.boolOr('step_up_required', false),
            accessUntil: transfer.optionalDateTime('access_until'),
          ),
      ]),
    );
  }

  @override
  Future<List<OwnPermissionRequest>?> listOwnPermissionRequests(
    String userId, {
    required int limit,
    String? afterId,
  }) async {
    final List<dynamic> rows;
    try {
      rows = await _perform<List<dynamic>>(
        userId,
        'h13_list_my_permission_requests',
        {'p_after_request_id': afterId, 'p_limit': limit},
      );
    } on PostgrestException catch (error) {
      if (error.code == 'PGRST202') return null;
      rethrow;
    }
    return List<OwnPermissionRequest>.unmodifiable(
      rows.map((raw) {
        final row = DbRow(raw, context: 'h13_list_my_permission_requests');
        return (
          id: row.requiredString('request_id'),
          permissionKey: row.requiredString('permission_key'),
          state: PermissionRequestState.values.byName(
            row.requiredString('state'),
          ),
          createdAt: row.requiredDateTime('created_at'),
        );
      }),
    );
  }

  @override
  Future<void> requestPlatformTransfer(String userId, String targetId) async {
    await _perform<String>(userId, 'request_platform_ownership_transfer', {
      'p_target_user_id': targetId,
    });
  }

  @override
  Future<void> decidePlatformTransfer(
    String userId,
    String transferId, {
    required bool accept,
  }) async {
    await _perform<Object?>(
      userId,
      accept
          ? 'accept_platform_ownership_transfer'
          : 'cancel_platform_ownership_transfer',
      {'p_transfer_id': transferId},
    );
  }

  Future<T> _perform<T>(
    String userId,
    String operation,
    Map<String, Object?> args,
  ) async {
    final session = _requireSession(userId);
    try {
      return await _client.rpc<T>(operation, params: args);
    } finally {
      _requireCurrentSession(session);
    }
  }

  Session _requireSession(String userId) {
    final session = _client.auth.currentSession;
    if (session == null || session.user.id != userId) {
      throw StateError('Authorization session unavailable');
    }
    return session;
  }

  void _requireCurrentSession(Session original) {
    final current = _client.auth.currentSession;
    if (current?.accessToken != original.accessToken ||
        current?.user.id != original.user.id) {
      throw StateError('Authorization session changed');
    }
  }

  AuthorizationDecision _decode(Object? raw, AuthorizationOperation expected) {
    final row = DbRow(raw, context: 'check_my_authorization');
    final allowed = row['allowed'];
    if (row.requiredString('operation_code') != expected.code ||
        allowed is! bool) {
      throw const FormatException('Unexpected authorization decision');
    }
    final version = row.optionalInt('policy_version');
    final scope = row.optionalString('scope_type');
    if (allowed && (version == null || version < 1 || scope != 'platform')) {
      throw const FormatException(
        'Allowed decision missing its policy or scope',
      );
    }
    return AuthorizationDecision(
      id: row.requiredString('decision_id'),
      operation: expected,
      allowed: allowed,
      reasonCode: row.requiredString('reason_code'),
      scopeType: scope,
      policyVersion: version,
      expiresAt: row.optionalDateTime('expires_at'),
    );
  }
}
