# HORUS — Authorization, RBAC/ABAC, RLS, and Privacy

**Default posture:** deny by default, least privilege and scoped, revocable authorization. A role display name alone never grants access. The server/database decides protected operations.

## Permission decision dimensions

Evaluate as applicable:

- **Principal:** verified authenticated user, activation status and actual assigned roles.
- **Tenant:** university/institution, college, department and permitted cross-unit boundaries.
- **Resource:** course, section/group, project, conversation, academic record, invoice, post, media object or support request.
- **Action:** read, create, update, delete, approve, publish, delegate, export or moderate.
- **Context:** enrollment/assignment, record ownership, delegation, effective term, expiration, revocation and policy version.

A user with two roles receives only their authorized **union of independently valid scopes**, not carte blanche to every record in either role's institution.

## General role and delegated-scope invariants

- A role proves only the actions and resource scopes explicitly assigned to the principal; it does not imply global access to a tenant, faculty, course, conversation, student or storage object.
- Public read, institutional publishing, academic editing, approval, moderation and administration are distinct capabilities; do not borrow authority from one context for another.
- Require current membership/appointment/ownership, effective dates, permitted operation, revocation checks and audit trail for privileged decisions.
- Multi-role users have the union of **independently valid assigned scopes**, never automatically universal access. Do not invent elevated administrator privileges from historical reference text.
- Anonymous users may read only data explicitly made public by server-side policy.

## PostgreSQL security contracts

- Audit `GRANT`/`REVOKE`, column exposure, views, RPC execution rights and RLS together. RLS alone may not resolve every privilege path.
- Prefer explicit narrow `SELECT`, `INSERT`, `UPDATE`, `DELETE` policies; check `USING` and `WITH CHECK` conditions where relevant.
- Use server-trusted caller identity and active membership; do not accept a client-supplied role/tenant ID as authority.
- Review function ownership and `SECURITY DEFINER` hardening (restricted search path, minimized grants, internal authorization).
- Consider joined table leaks, public profile columns, aggregation, storage object names, signed URL scope, realtime payloads and inferred identities.
- Enforce revocation and tenant/role switch behavior, including old cached reads and subscriptions.

## Evidence-based security cases

For each sensitive action, test at least:

| Case | Expected behavior |
|---|---|
| Legitimate member + operation + scope | Allowed, correct filtered fields only |
| Same role, wrong course/section/college | Denied or properly scoped empty result |
| Wrong university/tenant | Denied without existence leakage |
| Revoked/expired role or group assignment | Denied; stale caches/subscriptions cleared |
| Anonymous visitor to protected data | Denied |
| Direct RPC/table/storage/realtime access bypassing Flutter | Still denied |
| Attempt to self-assign a privileged role | Denied and audited as appropriate |

Check `profiles` and related profile-column visibility carefully: historical reviews identified potential overexposure, but only a current-source/current-environment check can establish today's status. Never weaken GRANT/RLS as a shortcut to fix a screen.

## Confidentiality and audit

- Limit responses to fields the recipient may actually access. Avoid collecting, logging, indexing or exporting unnecessary personal data.
- Guard financial, academic results, identity, private communication and sensitive support data particularly carefully.
- Record material approvals/delegations/permission changes in privacy-safe audit trails, with valid retention/access policy.
- Never place `service_role`, personal secrets, passwords, private signed URLs or message bodies in analytics/debug logs.

## Blockers

Stop the dependent change if the authoritative membership source, RLS conditions, approved academic/delegation rule, scoped operation or safe test environment is missing. Keep safe read-only investigation separate from prohibited remote changes.

## Negative access tests to retain

For affected access paths test: anonymous vs authenticated; wrong user; wrong course/section; wrong department/college/institution; expired delegation; revoked membership; direct RPC/view/table access; Storage object reads; Realtime event disclosure; cached sensitive data after account switch/logout. Exercise allow **and** deny behavior through the actual backend boundary, not only widget visibility.

## Defense in depth and privacy-sensitive observations

- A storage bucket, signed URL, Realtime channel, RPC, view, materialized view or search endpoint can expose data separately from a base-table RLS policy. Review each affected surface.
- Favor positive allow/deny tests that exercise actual client roles and negative attempts to cross tenant, ownership, time-limited delegation and record boundaries.
- Treat privileged service keys as server-only and restrict RPC privileges and definer search paths. Do not trust tenant identifiers merely because they are passed by the client.
- Audit privacy-safe security events (access/approval/role change) without exposing raw personal data or secrets; enforce applicable retention and purpose limits.

## Policy design and permission evaluation template

Before adding or changing privileged behavior, document in the owning backend contract:

```text
Principal (verified identity) + role/appointment + effective dates
+ requested action + target resource + institution/department context
+ ownership/assignment/delegation + policy version
=> ALLOW only when all required predicates hold; otherwise DENY.
```

- Role names alone are never sufficient. Policies must evaluate server-trusted identity and verified relationships rather than trusting a client-provided `role`, `tenant_id` or `isAdmin` flag.
- Distinguish role *eligibility* from the valid resource scope of each appointment. Multiple roles yield the union of **independently valid permissions**, never a global bypass.
- Use secure operational audit trails for approvals, delegation changes, publication, sensitive exports and access anomalies according to approved retention policy.
- Verify table policies with direct/select/update/insert/delete tests, including negative `WITH CHECK` cases, search/view/RPC and Storage/Realtime exfiltration paths.
- Keep tests for direct API invocation, revoked role/membership, cross-tenant requests, expired delegation, anonymous users and account-switch cache leakage. Passing Flutter route tests is not enough.

## Academic materials and faculty timetables

### Course materials

- Authorize an assigned professor or Teaching Assistant against the course and the intended course, group, section, or named-student audience before creating a folder. Nested folders and files inherit the authorized scope unless the server validates an explicit narrower scope.
- Make committed folders and validated uploads available directly to eligible students. Use one materials workflow. Temporary upload reservations and recovery checkpoints stay internal.
- Recheck current enrollment, membership, term, and audience for metadata, previews, downloads, and changes. Keep storage private and preserve immutable audit history.
- Preserve existing files and migration history. Keep unscoped legacy content restricted until the authorized owner selects an audience. Retire old contracts after verifying active client, upload, and Storage dependencies.

### Faculty timetables

- Scope each timetable to the authorized institution, faculty, department, specialization, academic year and level, term, group or section, and course offering. Derive the faculty from authoritative resource relationships and validate every dependent selection.
- Enforce timetable writes for a verified current Dean appointment within its faculty, or a current explicit grant bounded by that appointment and the exact allowed operations. Academic rank alone carries zero timetable write authority.
- Resolve creation, modification, removal, and room management as distinct permissions. Validate the parent grant, matching resource scope, validity, and revocation at every write. Audit grants, revocations, and schedule changes.
- Let students read only their relevant timetable. Check shared physical resources and simultaneous instructor or group commitments across timetable boundaries. Activate only capabilities supported by verified appointment and scope evidence.
