# HORUS authorization database design

| Entity | Implemented contract |
| --- | --- |
| `academic_authz.authority_domains` | Canonical platform, technical, and academic domains |
| `academic_authz.role_definitions` | UUID-backed definitions unique by domain and text identifier. New definitions are inactive. The reserved owner identifier is confined to its platform definition. |
| `academic_authz.platform_ownership` | Singleton designation tied to the existing Auth user. Operator initialization is serialized and idempotent for the exact approval. A trigger protects the last owner row. |
| `academic_authz.platform_ownership_events` | Append-only initialization event with the designated subject, revision, timestamp, and opaque approval reference |
| `academic_authz.authorization_policy_versions` | Append-only policy revisions per operation. The newest version governs, including when it is disabled. |
| `academic_authz.platform_permission_denials` | Subject and operation restrictions with effective dates and revocation. Denial is effective across policy revisions. |
| `academic_authz.role_definition_events` | Append-only role creation event tied to the actor, decision identifier, and policy revision |

Each authorization table has forced RLS. API roles have no direct grants. The authenticated API can inspect the caller's own designation, check a bounded list of operations, and request inactive role creation. Bootstrap accepts an exact verified subject and approval reference through a private database-operator function.

Tenant-resource bindings, effective assignments, role graph edges, and delegations need trusted canonical resource relationships before they can convey authority. The H13 evidence tables continue to represent provenance. See the [architecture contract](HORUS_AUTHORIZATION_ARCHITECTURE.md).

The domain-owned `role_graph_revision` fences writes to `academic_authz.role_inheritance`. Composite foreign keys keep both endpoints in the same domain. Role inheritance add and remove commands are independently authorized and audited. The role graph is recorded independently of effective role assignments. The `system_owner` designation cannot participate in inheritance.

Ownership transfer uses `platform_ownership_transfers` and append-only `platform_ownership_transfer_events`. One pending request is allowed per ownership revision. The current owner and intended recipient step up independently. Acceptance moves the singleton owner and appends the next immutable ownership event in one transaction.

The private `tenants` and `tenant_college_versions` tables record an explicit, versioned tenant association for a college. The resolver joins the latest binding to the current subject's existing college and the database-owned H13 course and term ancestry. Missing, disabled, future, expired or cross-tenant associations resolve to no trusted scope. Tenant association has no capability of its own.
