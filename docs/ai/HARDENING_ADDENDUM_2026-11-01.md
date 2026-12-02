# HORUS — Engineering Documentation Hardening Addendum (2026-11-01)

## Scope

Extended the provided HORUS `docs/` archive with **policy/implementation guidance only**. Does not change Flutter source, database, hosted configuration, installed packages, CI execution or any historical verification evidence. The approved application state manager remains **Riverpod 3 exclusively**; BLoC/Cubit are explicitly excluded.

## New policies

- `docs/ai/security/SECURE_DEVELOPMENT.md` — STRIDE, OWASP ASVS/MASVS, NIST SSDF, secret scanning, SAST, SBOM and license review, privacy lifecycle, abuse prevention and security evidence.
- `docs/ai/operations/RELIABILITY_OBSERVABILITY_RECOVERY.md` — crash telemetry, observability, SLO/SLI, performance/capacity budgets, feature flags, rollout, RPO/RTO, recovery drills and incident response.
- `docs/ai/reliability/OFFLINE_SYNC_NOTIFICATIONS.md` — durable outbox, idempotency, per-account drafts, reconnect/receipt preservation, push notification platform contracts, attachment recovery.
- `docs/ai/quality/VISUAL_REGRESSION_ACCESSIBILITY.md` — golden tests, visual diffs, WCAG 2.2 AA-oriented acceptance and screen-reader QA.

## Updated files

- `docs/ai/core/TECH_STACK.md` — approved/gated capability matrix, no unapproved dependencies or alternative state frameworks.
- `docs/ai/core/CONTEXT_INDEX.md` — just-in-time document routing for new policies.
- `docs/ai/core/AGENT_WORKFLOW.md` — specialists used only when task relevance warrants.
- `docs/ai/backend/SUPABASE.md` — API contract/versioning and safe RPC error handling.
- `docs/ai/backend/STORAGE_REALTIME.md` — offline/private media and push contracts.
- `docs/ai/quality/TESTING.md` — risk-based quality gates and evidence categories.

## Further important gaps now covered

1. **Student-data governance:** classification, retention/archival/deletion approvals, minimizing analytics exposure, cross-account isolation.
2. **Credential and release integrity:** key custody/rotation, least-privilege CI, build provenance, artifact signing where configured.
3. **Backward compatibility:** older supported app versions, PostgREST/RPC signature drift, safe additive DB evolution.
4. **Anti-abuse controls:** backend rate/size limits, enumeration defenses, replay safety, fair failure handling.
5. **Operational ownership:** incident contacts, backups, SLO/RTO/RPO and costs require explicit owner decisions, not fabricated values.

## Unverified or externally dependent

Tool installations, backend migrations, production telemetry, backups/restoration, OS push configuration, accessibility certification and CI behavior have **not** been executed or verified by this documentation edit. Do not label these implemented. Explicit institutional data-retention decisions and operational targets remain pending.

## Safe application order

1. Finish and verify ongoing chat/navigation work without overwriting local changes.
2. Apply Riverpod 3-only, Clean Architecture, SOLID and feature-boundary restructuring in verified batches, with security/quality guardrails as relevant.
3. Close material security, reliability and operational release blockers requiring approved environments and governance decisions.
4. Start academic/admin Authorization v1.3 only after the architecture gate and authorized policy decisions.
