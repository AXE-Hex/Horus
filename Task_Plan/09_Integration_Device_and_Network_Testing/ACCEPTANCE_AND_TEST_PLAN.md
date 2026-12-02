# Track 09 — Acceptance, evidence and cross-track gates

**Track focus:** Integration, devices, security, weak networks and resilience.

## Minimum acceptance
1. Each selected implementation task has validated dependencies, baseline version and explicit owner/approval boundaries.
2. Relevant positive user scenario, permission-denied/cross-tenant negative case and failure/retry behavior pass in the correct environment.
3. Server-controlled operations rely on authoritative acknowledgments; local completion is never presented as official success.
4. User-facing components pass role-aware navigation, accessibility, internationalization and available-width layout checks.
5. Observable evidence links to code revision, exact command output and—where claimed—real devices/hosted contracts.
6. Any uncovered feature and blocked policy are recorded rather than silently declared finished.

## Evidence checklist
- Tested functional path, affected roles, source file and backend policy.
- Unit/widget/integration/SQL tests and output.
- Offline/network-interruption/device-specific evidence when relevant.
- Negative authorization, stale session, token revocation and account-switch checks.
- Migration/rollback documentation and privacy retention approval if applicable.
- Reviewer decision and *canonical* task-ID reconciliation.

## Exit requirement
This planning pack is not evidence that the track has been implemented. A track becomes implementation-ready only after a read-only live checkout audit and owner approval of confirmed task deltas.
