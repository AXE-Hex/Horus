enum AuthorizationOperation {
  readOwnPlatformOwnership('platform.ownership.read_self'),
  createPlatformRole('platform.roles.create'),
  readPlatformRoleCatalog('platform.roles.read_catalog');

  const AuthorizationOperation(this.code);
  final String code;
}

final class AuthorizationDecision {
  const AuthorizationDecision({
    required this.id,
    required this.operation,
    required this.allowed,
    required this.reasonCode,
    this.scopeType,
    this.policyVersion,
    this.expiresAt,
  });

  final String id;
  final AuthorizationOperation operation;
  final bool allowed;
  final String reasonCode;
  final String? scopeType;
  final int? policyVersion;
  final DateTime? expiresAt;
}

typedef AuthenticatorFactor = ({String id, String? displayName});

enum AuthorityDomain { platform, technical, academic }

typedef AuthorizationRoleSummary = ({String id, String code, bool active});

typedef AuthorizationRoleParentOption = ({
  AuthorizationRoleSummary role,
  bool inherited,
  bool changeAllowed,
});

enum PlatformTransferState { requested, accepted, cancelled, expired }

typedef PlatformTransfer = ({
  String id,
  bool incoming,
  PlatformTransferState state,
  DateTime expiresAt,
  bool allowed,
  bool stepUp,
  DateTime? accessUntil,
});

typedef PlatformTransferWorkspace = ({
  bool canRequest,
  bool requestStepUp,
  DateTime? requestAccessUntil,
  List<PlatformTransfer> transfers,
});

enum PermissionRequestState { draft, submitted, withdrawn, expired }

typedef OwnPermissionRequest = ({
  String id,
  String permissionKey,
  PermissionRequestState state,
  DateTime createdAt,
});

abstract interface class AuthorizationRepository {
  /// Returns null when the server has not deployed the decision endpoint.
  Future<List<AuthorizationDecision>?> checkOwn(
    String userId,
    List<AuthorizationOperation> operations,
  );

  Future<String> createRoleDefinition(
    String userId, {
    required AuthorityDomain domain,
    required String code,
  });
  Future<List<AuthorizationRoleSummary>> listRoleCatalog(
    String userId, {
    required AuthorityDomain domain,
    required int limit,
    String? afterCode,
  });

  Future<List<AuthorizationRoleParentOption>> listRoleParentOptions(
    String userId, {
    required String childId,
    required int limit,
    String? afterCode,
  });

  Future<bool> setRoleParent(
    String userId, {
    required String childId,
    required String parentId,
    required bool inherited,
  });

  Future<PlatformTransferWorkspace?> platformTransfers(String userId);

  Future<List<OwnPermissionRequest>?> listOwnPermissionRequests(
    String userId, {
    required int limit,
    String? afterId,
  });

  Future<void> requestPlatformTransfer(String userId, String targetId);

  Future<void> decidePlatformTransfer(
    String userId,
    String transferId, {
    required bool accept,
  });
}
