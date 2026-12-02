# H13 institutional evidence and operation boundaries

Owner confirmation: official university authority documents and reviewer designations are unavailable. The implementation specifications and proposed catalogs are not university approvals. Every source decision below remains **UNVERIFIED**; source status remains `OPEN_REQUIRES_EXTERNAL_VERIFICATION`. Suggested review offices are not designated people or verified authorities.

Only the affected activation/approval operations are held. Independent schemas, secure evaluation, RPC/RLS enforcement, request/review workflows, audit, revocation, expiry, UI and synthetic local testing continue. Existing secured legacy behavior is preserved. This is evidence mapping, not a task-status tracker; task status remains in `planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md`.

| ID | Source subject | Required evidence (source) | Affected functionality / safe development boundary | Verification |
|---|---|---|---|---|
| DEC-001 | Academic authority bootstrap | University verified competent authority | Effective authority bootstrap, official reviewer designation and high-risk grant issuance. | UNVERIFIED |
| DEC-002 | Dean delegation pool | Faculty-specific approved authority registry | Effective Dean delegation and faculty grant issuance; no universe-wide scope. | UNVERIFIED |
| DEC-003 | Department Head grants | Bounded prior authority from valid grant chain | Effective Department Head grant issuance without independently verified delegation. | UNVERIFIED |
| DEC-004 | Final-grade approval | Independent verified academic decision body | New reserved final-grade approval/publication authority; preserve existing secured legacy workflows. | UNVERIFIED |
| DEC-005 | Council decisions | Valid membership, agenda, quorum and voting | Effective collective resolutions or voting authority without verified membership/quorum. | UNVERIFIED |
| DEC-006 | Question bank release | Named verified exam authority | New confidential question-bank release and secret assessment access. | UNVERIFIED |
| DEC-007 | Scholarships/refunds | Qualified finance authority + limits | Effective scholarship/refund adjustment approval and conflicted financial decisions. | UNVERIFIED |
| DEC-008 | Cross-faculty staff | Separate verified assignments | New cross-faculty entitlements; independent college scope records and isolation tests proceed. | UNVERIFIED |
| DEC-009 | Student self-service | Authenticated ownership and enrollment | New H13 relationship-based allow policies require verified ownership/membership; existing protected self-service remains. | UNVERIFIED |
| DEC-010 | Announcement signing | Verified faculty publishing mandate | New official announcement signing/publishing and audience approval. | UNVERIFIED |
| DEC-011 | Social post audience | Named membership, allowed publication scope | Audience widening and elevated publication powers; existing scoped social-post functionality remains. | UNVERIFIED |
| DEC-012 | Grant expiration | UTC server-time validity and grant ancestry | Effective temporary grants without verified duration/source bounds; expiry/revocation framework and synthetic tests proceed. | UNVERIFIED |
| DEC-013 | Exceptional conflict overrides | Independent formal documented legal path | Actual hard-conflict overrides; deny-first conflict detection and request workflows proceed. | UNVERIFIED |
| DEC-014 | Acting appointments | Documented competent authority | Activation of acting-office authority and transfer of reserved duties; personal grants are not inherited. | UNVERIFIED |
| DEC-015 | Private drafts | Account-bound encrypted local storage | Sensitive persistence if secure storage is unavailable; secure interfaces, encryption and isolation tests proceed independently. | UNVERIFIED |
| DEC-016 | Draft retention | Per-domain consent/retention policy | Unverified institutional retention exceptions; implement owner-approved safe logout behavior without claiming institutional approval. | UNVERIFIED |
| DEC-017 | Technical administration boundary | Dedicated separate application | Technical administration remains excluded; no platform/security/system administrator powers are added. | UNVERIFIED |
| DEC-018 | Unknown title / label | Verified institutional chart + official glossary | Official activation of unverified labels/appointments; display candidates remain explicitly unapproved. | UNVERIFIED |
| DEC-019 | Risk P1/P2 provisional cases | Review resource classification and view scope | Activation of unresolved P1/P2 policies; per-key normalization and negative tests proceed. | UNVERIFIED |
| DEC-020 | Client state management | Existing Riverpod with planned BLoC migration | No stack migration is inferred: preserve Riverpod 3, the current canonical projection and working behavior. | UNVERIFIED |
| DEC-021 | Release and production migration | Explicit user/institution release sign-off | Hosted changes, release and production rollout require separate owner authorization; local implementation and tests proceed. | UNVERIFIED |

Source: `docs/registers/AUTHORITY_DECISION_REGISTER.csv`; original file unchanged. Actual approval must later validate document provenance, competent body/reviewer, exact operation/scope, source revision and effective dates. A product development approval or a local fixture cannot satisfy institutional authority requirements.

Reviewer applications implemented locally are pending-only, self-owned records. They are not actual reviewer designations, grantable capability projections, chat moderation appointments or university-issued approvals.
