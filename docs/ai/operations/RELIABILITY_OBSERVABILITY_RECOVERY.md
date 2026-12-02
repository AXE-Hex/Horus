# HORUS — Observability, Reliability, Recovery and Progressive Delivery

> **Contract only:** not evidence that production monitoring, backup restoration, push delivery or release controls have been configured. Inspect existing CI, hosting, Supabase, supported platforms and service plans before proposing tools or budgets. Do not connect vendors or mutate hosted resources without authorization.

## Operational observability and crash reporting

Define privacy-safe **structured logs**, application/API metrics, and correlation traces separately. Instrument Flutter startup/route/auth failures, UI unhandled errors, background work and crash/ANR reports where supported; backend RPC and Edge Function errors; PostgreSQL latency and lock contention; Storage/Realtime outages, receipt delivery and reconnect recovery.

Correlation IDs can relate a single user-initiated request across Flutter → repository → Edge/RPC → DB, **without** exposing tokens, signed URLs, student identifiers, message contents, profile details or grades. Keep cardinality bounded. Log collection/storage/export must respect an approved data-retention and access contract.

Evaluate an existing crash tool before proposing **Sentry or equivalent**. Evaluate **OpenTelemetry** only if multi-service trace correlation provides measurable value; it is not mandatory and may be excessive for the current deployment. Document actual supported platform limitations, sampling, consent/legal requirements where applicable, opt-out and privacy redaction.

## Service objectives, capacity and costs

Define owner-approved, measurable **SLIs/SLOs** for critical user journeys such as login, search, message send/receipt, grade reading, enrollment and academic deadlines. Each target needs an observable measurement method, expected cohort/load, error handling and alert ownership. Establish **performance budgets** for frame build/jank, first-use latency, API p95/p99 (where measurable), payload limits, Realtime subscription counts, upload recovery and database query/connection cost. **Do not invent numeric thresholds or claim compliance without measurement.**

Capacity checks should cover large cohorts, scheduled events/exam peaks, pagination, spikes in notifications, concurrent enrollment, row-count growth, RLS query plans, rate limits and backend quotas. Cost-budget monitoring is optional and should track actual deployed providers and approved thresholds rather than guessed charges.

## Backup, recovery, incident response

Define approved restore/runbook evidence for database data and schema, private media, secrets, third-party dependencies, source/build artifacts and tested release rollback. Distinguish backups being *configured* from backups that have been *restored successfully*. Before high-risk migrations identify backup owner, restore path, compatible app/DB versions, cutover rollback, irreversible effects and approval.

Record **RPO** (acceptable data loss) and **RTO** (recovery time) as **pending institutional decisions** until authorized; do not select values arbitrarily. Run **non-production restore drills** periodically only when an approved isolated backup/test environment exists. Never restore production snapshots into an unsecured workstation or test tenant. Reconcile consistency between message metadata, object storage, academic records and versioned migrations.

Incident playbook: detect → triage → impact/privacy assessment → contain → preserve evidence → coordinate rollback/recovery → verify authorization and integrity → communicate to approved stakeholders → retrospective. Escalation routes and contact identities must be supplied by the owner, not fabricated.

## Feature flags, compatibility and release safety

Use **feature flags** only for risky changes, backend-dependent launches, or phased migration where they genuinely reduce risk. Prefer existing configuration/role-gated rollout facilities. Flags are not permissions and must never bypass RLS. Record owner, scope, default/fail-closed state, rollout cohort, rollback action, expiry/removal deadline and test coverage for both flag states. Do not introduce a remote flag vendor without approval.

Before deployment check client ↔ API/DB compatibility for **older supported app versions**, phased releases, function signature changes (`PGRST202` missing RPC risk), additive schema changes, signed URL contracts, and push notification delivery across OS background modes. Use expand → migrate → contract where applicable; do not alter deployed migrations or force clients to update unexpectedly without an agreed plan.

Release integrity includes reviewed changes, generated-code consistency, trusted CI and signing, staged smoke tests, observability confirmation, rollback rehearsals, explicitly named owners and authorization before publishing.

## Operations acceptance checklist

- Actual configured telemetry and crash capture inventoried; unsafe personal-data logging removed or documented as blocked.
- Critical user-journey error and latency signals measured against an owner-approved baseline (or marked pending).
- Recovery, backup coverage and safe restore procedure evidenced or marked `UNVERIFIED`.
- Feature flags and backward compatibility tested if any were introduced.
- SLO, RPO, RTO, incident contacts, on-call/owner and budget **remain `PENDING_DECISION`** until approved.
- Every CI/release gate distinguishes PASSED, FAILED, NOT_RUN, NOT_CONFIGURED, BLOCKED.
