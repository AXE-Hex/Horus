# HORUS — Test Strategy, Evidence, and Release Gates

## Core standard

Test **observable behavior and security boundaries**, not simply mocks returning preselected success values. A feature is verified only when authorized acceptance criteria and applicable checks have actually passed. Builds, widget tests, fake data and historical CI logs do not by themselves prove real end-to-end behavior.

## Impact-based minimum tests

| Impact | Examples | Required relevant validation |
|---|---|---|
| 0 — Documentation | Instruction or planning text only | Content, links/paths, Markdown diff, `git diff --check`; applicable syntax checks. |
| 1 — Local UI | Isolated widget/style change | Formatting/analyzer/lints, focused widget tests, theme, RTL, narrow/wide/text scaling. |
| 2 — Feature or navigation | State transitions, routing, shared component | Level 1 plus feature unit tests, route/back/deep-link, regressions, platform builds where needed. |
| 3 — Security/data flow | Auth, repository, private data, roles, storage | Level 2 plus allowed/denied role/tenant/account-switch tests, local RLS/RPC checks. |
| 4 — Regulated DB/invariant | Migration, payment, grades, capacity, policy | Level 3 plus migration replay, pgTAP, invariants, idempotency/concurrency, rollback and data-loss review. |

Apply the **highest** relevant level; actual risk can justify extra tests. Do not claim unavailable checks were run.

## Test categories and their limits

- **Unit**: pure domain rules, validators, GPA arithmetic when policy-approved, scheduling, providers, typed mapping and edge cases.
- **Widget**: user interaction, loading/empty/error states, focus/accessibility, responsive layouts and localization.
- **Integration/E2E**: real connected feature flows through navigation, auth, repository and safe backend; use actual test environment, not a mocked critical policy path.
- **pgTAP/SQL/RLS**: allowed and denied operations, joins, role/tenant/assignment boundaries, RPC invariants, transactions and versioned policy.
- **Performance**: expensive rebuilds, pagination, large lists, image decoding, Realtime lifecycle and backend query behavior where the change warrants it.
- **CI/platform**: verify the exact supported Android/iOS/web/desktop configuration, not merely that directories are present.

## Required positive and negative scenarios

- Valid state; empty; bad input; loading; error; retry; cancellation; network interruption.
- Wrong identity, wrong role, wrong tenant, wrong course/group, expired assignment and revoked membership.
- Repeated clicks, request races, stale state and account switching.
- RTL/LTR, large text, orientation/resizing, light/dark/system, keyboard/focus.
- Data migration backward compatibility and recovery, when impacted.

## How to run checks

Use **only existing applicable commands** verified in the current project. Typical commands **for illustration** (not a claim they ran):

```sh
git diff --check
dart format --output=none --set-exit-if-changed <changed-dart-paths>
flutter analyze
flutter test <focused-test-path>
# project custom lint, local pgTAP, integration and builds only where configured
```

Prefer focused tests first, then expand for shared or high-impact changes. Confirm the `tool/verify.sh`, CI workflow and SQL test entry points exist before invoking them. Never run a production database as an integration test target.

## Evidence logging

Capture the exact commands and exit status, environment limits, modified files, assertions tested, regressions and unrun tests. An unknown or failing check must remain visible. Do not delete failing tests, skip permission assertions, or loosen policy to make the suite green.

Record verification outcomes with the affected change or reporting destination explicitly supplied by the owner; do not introduce any task tracker into this rules package.

## Release gate

No release claim without a supported environment, independent review of affected changes, security/data authorization evidence, actual platform build/run checks appropriate to scope, approved policy, known issue triage, rollback/recovery considerations and explicit owner authorization for publication.

## Anti-false-positive policy

Tests must fail when the relevant behavior is broken. Do not delete failing assertions, overmock the exact boundary under test, disable lint checks, or treat successful compilation as runtime integration proof. Record executed command, environment, result, and what remains unverified; distinguish local pgTAP from any production security guarantee.

## CI, diagnostics and performance contract

- Inspect actual checked-in CI workflow names, SDK pins, generator steps, secrets policies and test scripts before invoking or recommending commands. A configured workflow is not evidence it passed.
- Test failure modes for race conditions, stale cache, access revocation, duplicate side effects, broken retries and low-connectivity conditions when affected.
- For performance-sensitive changes, measure relevant rebuilds, payload sizes, pagination, image decode cost, query plans and Realtime fanout against a stated baseline; avoid invented timings.
- Use privacy-safe structured error reporting with correlation identifiers where supported; distinguish user-facing recoverable failures from internal diagnostics. Do not store raw private payloads.
- Protect feature-critical assertions in CI; don't remove regression/security tests, turn warnings off, or over-mock the exact behavior under test just to obtain a green result.
- Release readiness requires actual supported-platform checks, data/security review, error monitoring, recovery capability and explicit authorization for publishing.

## Contract-test requirements

Use contract tests when data crosses independent boundaries (UI↔repository, repository↔RPC/PostgREST, RPC↔database schema, uploads↔Storage). Do **not** use only canned mocks of both sides.

- **Request/response:** serialized payload shape, enum unknown values, nullable fields, numeric precision, timestamps/time zones, pagination, sort order and validation errors.
- **Failure contract:** expired auth, denied scope, conflict/version mismatch, rate limit, unavailable backend, malformed payload and canceled request.
- **Authorization contract:** direct client calls and negative RLS/grant checks with real scoped test identities in a safe test database.
- **Evolution:** compatibility between supported clients and schema/function versions, feature flags or additive migration transitions where applicable.
- **Realtime/media:** event shape, duplicate/reordered events, missed reconnect backfill, private signed URL expiry and membership revocation.
- **Evidence:** record which endpoint/schema/version was exercised and what was mocked; a fake repository unit test is *not* a deployed backend contract test.

## CI/CD and build pipeline standards

These describe required **principles**, not a claim that particular workflows already exist in the repository:

1. **Checkout and environment:** use supported pinned/action versions from checked-in CI; apply least-privilege workflow permissions and restrict forks/untrusted PR secret access.
2. **Static checks:** formatting, `flutter analyze`/lint/custom_lint where configured, dependency/security checks and source/generated drift checks.
3. **Unit + widget:** focus on affected behavior; execute the existing complete suite at required gates for shared or release-impacting changes.
4. **Backend:** validate SQL syntax/migration replay, pgTAP/grant/RLS, RPC/contract and safe integration tests against isolated seeded environments where configured.
5. **Build matrix:** Android/iOS/web/desktop **only for supported and provisioned targets**; do not equate a scaffolded platform directory with a validated release.
6. **Artifacts:** generate privacy-safe logs/test reports, reproducible build metadata and build artifacts without secrets or private user records.
7. **Release gates:** no success based solely on green mocks; require relevant security, data, privacy, real-device/runtime and rollback evidence plus explicit owner authorization to publish.
8. **Rollout and recovery:** preserve pre-change backups where appropriate, release notes, migration compatibility, monitoring and rollback/runbook procedures.

Do not edit CI to silence a failing check. Record **not configured**, **not executed**, **failed** and **passed** separately. Never claim deployment approval or a green CI run without actual evidence.

## Performance and observability

| Layer | Evaluate based on observed baseline, not guesswork |
|---|---|
| Flutter rendering | Build/rebuild counts, frame times/jank, lazy lists, images, work during build |
| Riverpod state | Provider invalidation scope, family caches, redundant requests/subscriptions |
| API/backend | Response latency distribution, bounded pagination, retry budget, rate limiting |
| PostgreSQL | Query plans, row counts, indexes, locks, transactions, N+1 and connection limits |
| Storage/Realtime | Upload latency/failure, event fanout, reconnects, missed/duplicate event behavior |
| Operations | Structured logs, error categories, alert thresholds, incident triage and recovery |

- Define a **before/after measurement** for performance work; don't fabricate benchmark numbers or claim an optimization without evidence. Choose controlled, comparable data loads and supported devices.
- Instrument user-visible failures with privacy-safe context, minimal correlation IDs and no tokens, signed URLs, identity proofs, private message text, student records or payment details.
- Keep **logs**, **metrics** and **traces** distinct: structured events describe an occurrence, metrics summarize rates/latencies, traces connect operations across boundaries where the stack supports them.
- Use cardinality-safe labels; avoid personally identifying data, full resource IDs or unbounded event attributes in metrics. Follow verified retention and access policies.
- Monitor error rates, timeout/retry rates, sensitive authorization failures, offline recovery, crash/ANR where supported and schema/SQL health; alert on actionable conditions with owned response paths.
- Provide incident response guidance: triage → impact/authorization assessment → containment → evidence preservation → remediation → validation → rollback/recovery → retrospective, proportionate to the event.
- Distinguish monitoring support already configured in the checkout from **proposed** integrations; do not add vendors or telemetry tools without approved need.

## Definition of verified completion (for any authorized change)

The scope is satisfied with relevant current-source evidence; backend security, role and tenant boundaries are preserved; appropriate format/analyzer/tests and device/build checks passed; actual commands and outcomes are recorded; no unrelated diff or secret exposure remains; and skipped/blocked work is clearly disclosed. Do not mark a feature verified based only on a documentation update, compilation, or a historical test count.

## Additional quality gates for security, reliability and visual correctness

Apply the *relevant* additional policies, not every tool to every trivial change:

- Security-sensitive flows: `../security/SECURE_DEVELOPMENT.md` (STRIDE threat modeling, OWASP ASVS/MASVS mapping, SAST/secrets/dependency/license gates, privacy and negative access tests).
- Messaging/offline/background flows: `../reliability/OFFLINE_SYNC_NOTIFICATIONS.md` (durable outbox, idempotency, account isolation, reconnect and push delivery tests).
- Operational and release-impacting flows: `../operations/RELIABILITY_OBSERVABILITY_RECOVERY.md` (crash/telemetry, explicit SLO and budget decisions, safe backup restore, compatibility and rollback).
- Shared UI, accessibility or responsive changes: `VISUAL_REGRESSION_ACCESSIBILITY.md` (approved screenshot baselines, visual regression, WCAG 2.2 AA-oriented checks and actual assistive-technology limits).

Security or recovery policy gaps must be reported as `PENDING_DECISION`, `NOT_CONFIGURED`, `NOT_RUN`, or `BLOCKED` as appropriate. A new documentation rule is not proof the corresponding control, integration, CI job or real-device test is operating.
