# Horus — Phase 2 Identity & Security Remediation Plan

**Plan date:** 2026-10-09<br>
**Audit branch / baseline:** `audit/phase2-identity-security` / `f11cb0e`<br>
**Status:** Proposed implementation plan; **no fixes, migration, production operations, commits, or merges have been performed by this plan**.<br>
**Primary evidence:** `PHASE2_IDENTITY_SECURITY_MASTER_AUDIT.md`, `PHASE2_IDENTITY_SECURITY_FINDINGS.md`, and `PHASE2_IDENTITY_SECURITY_TEST_MATRIX.md` (2026-10-09). The findings and matrix are the authoritative scope for this plan; targeted confirmation of the password-reset form and profile RPC was also performed against GitHub `main` at this baseline.

## 1. Executive decision

The audit contains **14 findings: 0 Critical, 3 High, 8 Medium, 3 Low**. Severity is carried forward from the audit, not a claim that each finding constitutes an exploitable vulnerability. In particular:

- **P2-01:** The online password-reset UI is demonstrably blocked by a required upload flag that never becomes true; the provider can call Supabase Auth, but the completion/callback flow is not evidenced.
- **P2-02:** A Digital ID visual field can be edited by the user. This is an **identity-assurance/product-integrity risk**, not evidence of a forged signed credential; the current card is explicitly not verifiable.
- **P2-03:** `public.user_sessions` is **not proof of actual GoTrue/Supabase Auth sessions**. Updating a custom database row does not revoke an Auth session. Avoid presenting it as a trusted device-security function.
- **P2-04:** Direct profile UPDATE and `update_my_profile` RPC have different gates. **No cross-account update is established.** Existing pgTAP intentionally expects guest self-edit; authorization changes are blocked pending a product decision.
- **P2-05/P2-10:** The checked-in **local** Auth configuration is insufficient to establish verified university email ownership or recent-auth requirements. **Production configuration is unknown**; do not infer a production bypass.
- **P2-06:** Missed Realtime events may leave Flutter authorization UI stale; canonical RLS/RPC remains the authority. No server-side privilege escalation was demonstrated.
- **P2-09:** Profile controllers retain state across a hypothetical mounted account switch; **visible cross-account leakage has not been reproduced**. Reproduce before treating this as a confirmed data leak.
- **P2-14:** Institutional activation/promotion is a missing trusted product workflow, **not a currently proven privilege escalation**.

**Scope boundary:** Improve existing identity/account flows without adding unapproved academic products. Preserve the 21 roles, 30 canonical permission codes, PR #17 `department_projects` read-only RLS, S1 registration, S2 grading, ARCH7 migration contracts, route guards, and the existing two Git stashes. Do not restore unfinished shell/localization work as part of security repairs.

## 2. Findings triage and implementation assignment

| Finding | Audit severity | Evidence confidence / caveat | Remediation priority | Phase | Can proceed without new product decision? |
|---|---|---|---|---|---|
| **P2-01** — Reset flow cannot complete | High | Source-confirmed blocked UI; real Auth flow not tested | P1 | R3 | Only reproduce, design and tests; callback/email contract needs approval |
| **P2-02** — Editable Digital ID name | High | Source-confirmed field; misuse hypothetical | P0 assurance | R2 / R4 | Tests and honest labeling yes; official field/Alumni policy needs approval |
| **P2-03** — Custom session rows ≠ Auth sessions | High | Source and local-grant confirmed | P0 misleading security UI | R2 / R6 | Hide/clarify false security claims; trusted remote revocation needs decision/design |
| **P2-04** — RPC/direct UPDATE policy mismatch | Medium | Source and local DB confirmed; guest edit deliberately tested | P1 backend contract | R1 | Test/document now; **do not revoke guest self-edit without approval** |
| **P2-05** — University email ownership unproven | Medium | Local config/source only; production unknown | P1 Auth policy | R3 | Inventory/test local now; activation policy requires approval |
| **P2-06** — Stale client role snapshot | Medium | Mechanism confirmed; delivery rate unknown | P0 client revocation | R1 | Yes: deterministic refresh and fail-closed UI, subject to regression checks |
| **P2-07** — Notification preference is device-global | Medium | Source-confirmed; delivery effects absent | P2 settings | R5 | Isolation/false-label tests; delivery semantics need approval |
| **P2-08** — Avatar delete/URL trust incomplete | Medium | Source-confirmed cleanup problem; tracking risk not reproduced | P1 privacy | R4 | Tests/retention analysis; bucket/privacy and RPC contract need approval |
| **P2-09** — Profile state may persist across identities | Medium | Source mechanism; user-visible leak unverified | P0 investigation | R1 | **Yes**: reproduce and guard/reinitialize controllers if confirmed |
| **P2-10** — Credential lifecycle/session policy unverified | Medium | Source/local config; production unknown | P1 Auth policy | R3 / R6 | Test/design now; recent-auth and session semantics need approval |
| **P2-11** — False feedback/test-notification success | Low | Source-confirmed no delivery | P0 truth-in-UI | R2 / R5 | Yes: remove false success pending real backend, no fake submissions |
| **P2-12** — German/Chinese exposed beyond approved scope | Low | Source/product mismatch | P3 localization | R5 | Only after policy check and stash reconciliation |
| **P2-13** — Sign-out failure not surfaced | Low | Source confirmed, remote side effect unknown | P1 reliability | R2 / R6 | Yes: report errors accurately and test; do not promise global revocation |
| **P2-14** — Guest promotion workflow unspecified | Medium | Product gap, not exploit | P3 separate approval | R7 | Audit/specification only until university identity governance approves |

**Priority versus severity:** "P0" means fix misleading security behavior or stale identity exposure before feature work. It does **not** mean a Critical vulnerability has been proven.

## 3. Blocking decisions — decision packet

Record the owner, date, decision and source in an approved product/security decision file. **Do not silently choose defaults that change authorization, identity credibility, or data retention.**

| Decision | Required answer | Blocks |
|---|---|---|
| **D-01: Recovery** | Is self-service **email-link recovery** approved? What are the allowed `redirectTo` origins, mobile deep-link hosts, expiration/consumption behavior, and fallback if email is unavailable? Is uploading a student ID explicitly prohibited unless a verified workflow exists? | R3 P2-01/P2-10 |
| **D-02: Digital ID trust** | Is the card informational only or an official credential? Which fields must be university-controlled? Should **Alumni with a retained student ID** have access? Who verifies identity changes? | R2/R4 P2-02 |
| **D-03: Session semantics** | Is a **read-only informational display** acceptable until real Auth-backed device management exists, or must sessions/revocation be implemented via an authorized server-side provider integration? What does "sign out other devices" mean? | R2/R6 P2-03/P2-10 |
| **D-04: Profile editing** | May guest/parent/recruiter and other roles lacking `profiles.self_edit` update their own name/phone/bio/avatar? Should that permission apply to RPC and direct UPDATE identically? | R1 P2-04 |
| **D-05: Signup / email** | Are non-university emails allowed for **guest-only** accounts? When is an institutional account activated? Must university email be confirmed and backed by university-controlled role approval? | R3/R7 P2-05/P2-14 |
| **D-06: Notifications** | Does the toggle mean in-app display, push/email delivery consent, or both? Which `notification_preferences` fields are authoritative and what is the offline conflict policy? | R5 P2-07 |
| **D-07: Official contacts** | What is the authoritative Support email/phone? No email should be presented as verified until confirmed; currently `support@horus.edu.eg` and `support@hue.edu.eg` conflict. | R2/R5 P2-11 |
| **D-08: Language scope** | Confirm Arabic/English as only publicly supported languages, or approve German/Chinese with complete localization QA. | R5 P2-12 |
| **D-09: University activation** | Who approves identity linking and grants/revokes canonical roles? What evidence, segregation of duties, logging and appeals are mandatory? | R7 P2-14 |
| **D-10: Directory privacy** | Should the currently projected internal staff/student directory be department/college-limited, or is the existing approved read scope correct? **No vulnerability asserted pending this decision.** | Any later directory-scope change |
| **D-11: Password security** | Require recent authentication/MFA challenge for password change? What should happen to existing sessions and security notifications afterward? | R3/R6 P2-10 |

Decisions D-01, D-04, D-05, D-06, D-09 and D-11 must be resolved **before** schema/auth behavior changes. D-02 must precede claims of official Digital ID verification. Temporary read-only/honest UI changes can proceed without inventing an administrative API.

## 4. Execution plan — independent, reviewable repair batches

### R0 — Freeze the baseline and formalize security contracts (audit docs only)

**Inputs:** Current `audit/phase2-identity-security` branch; all three audit reports; `AGENTS.md`; `PROJECT_GOALS.md`; PR #17 audits.<br>
**Scope:** Confirm clean branch and preserved `stash@{0}`/`stash@{1}` without applying either; compare final effective SQL policies, not original migration alone; classify 14 findings, record pending decisions and guardrails; inventory affected screens/routes/RPCs/tests; record exact baseline and current tool versions. Keep unknown production Auth settings **unknown**.

**Acceptance:** A reviewable security contract document; no code/database changes; each item has owner, status, dependency and evidence; no broad auth/role policy claim derived solely from local config.

**Quality gate:** `git status --short`, static scan for secrets, review of 21-role/30-permission invariants; no production network calls.

### R1 — Authorization freshness and profile identity isolation (P0/P1; P2-04, P2-06, P2-09)

**A. Confirm and stabilize stale-role behavior**

1. Test `AuthController` and GoRouter with a mounted protected screen through: role revocation, permission removal, `role_definitions.is_active` flip, account switch, token refresh, lost Realtime connection, reconnection and foreground resume.
2. Define a bounded refresh trigger for reconnect/resume/identity-sensitive actions; avoid unbounded polling and repeated refresh loops. Treat stale, inconsistent or failed identity loads as **unavailable**, not as authorization approval.
3. If subscribing to `role_definitions` cannot be supported safely under its existing RLS/Realtime publication, use an explicit trusted reconciliation strategy. **Do not grant global table reads or extend publication merely to make tests green.**
4. Assert previous-account data is removed from mounted widgets and identity-specific caches immediately on transition; backend RLS/RPC must deny even if UI state is stale.

**B. Reproduce profile-form lifecycle issue before editing**

1. Mount `ProfileScreen`; enter unsaved private fields; change AuthState without unmounting; inspect controllers, `_selectedImage`, pending save payload and permission checks.
2. If stale state is observable, dispose/reinitialize controllers by account ID or use a keyed view; cancel/ignore prior identity's in-flight saves and responses. A save initiated under one account must never be submitted under a different account.
3. Add regression for logout/login, error/retry and stale async completion. Mark P2-09 as **reproduced** only if tests show an observable path.

**C. Reconcile `update_my_profile` policy after D-04**

1. Compare RPC and direct UPDATE under real `authenticated` caller roles. Preserve owner-bound `auth.uid()` and existing private-field projections.
2. If policy requires `profiles.self_edit`, update the RPC with a **forward-only migration** and explicit guest/non-guest pgTAP cases. If some roles intentionally have limited self-edit, specify a narrowly scoped contract; do not accidentally give broad profile fields or cross-account updates.
3. Verify EXECUTE grants, fixed `search_path`, form validation bounds, null versus empty semantics, and no privilege escalation.

**Acceptance:** No protected UI exposes a prior user's data after auth changes; revoked users lose UI eligibility after reconciliation and lose backend access immediately; caller cannot edit someone else's profile; guest outcome matches D-04; no S1/S2 or project RLS regression.

**Quality gate:** Unit/widget tests for all state transitions; authenticated pgTAP for owner/guest/parent/role-revocation/cross-account, full **existing** 555-test local DB baseline plus newly added tests, `flutter test`, analyze, custom lint, route verifier. Any backend change uses isolated Supabase only, never production.

### R2 — Stop misleading security claims and fix logout feedback (P2-02, P2-03, P2-11, P2-13)

1. Label Digital ID as a **non-verifiable display** unless D-02 approves a credible authoritative credential path. Do not fabricate signed identity, QR verification, anti-fraud proof, or backend validation. Preserve Alumni behavior pending D-02.
2. Do **not** call `public.user_sessions` rows “active Auth devices” or offer a misleading revoke action. Temporarily hide/disclaim the misleading list if approved, preserving raw data and database schema. Any eventual remote revocation is R6, not this quick safety patch.
3. Remove fake “notification sent” / “feedback submitted” success messages unless an actual backend call succeeds. If approved, clearly label unavailable actions, rather than replacing them with no-op callbacks.
4. Surface failed remote sign-out accurately while keeping local data cleared; provide an appropriate retry/help message without claiming every token or device has been revoked.
5. Display no disputed Support address as official until D-07; preserve `/support` as an informational authenticated route and do not invent a ticket API.

**Acceptance:** Every visible success state corresponds to a completed action; no security UI claims session revocation that never occurred; Digital ID never claims cryptographic university verification; logout failure is distinguishable from success without exposing signed-out private data.

**Quality gate:** Widget tests for fake actions, guest/account-switch behavior, Digital ID field trust and Alumni current policy, logout failure; full Flutter suite/analyze/lint; no database migration necessary for presentation-only changes.

### R3 — Functional account recovery, email ownership and credential lifecycle (P2-01, P2-05, P2-10)

**Blocked until D-01, D-05 and D-11 are approved.**

1. Remove the unreachable placeholder identity-card upload requirement from an **approved** email reset experience. Do not collect phone or photo/ID unless an independently approved secure verification backend handles them. Preserve a separate Student Affairs fallback if product-approved.
2. Implement the actual `resetPasswordForEmail` request, allowed web/mobile redirect/callback route, `passwordRecovery` event handling, password-confirmation UI, expiration/error/replay paths and post-reset safe routing.
3. Avoid user enumeration: errors and notices must not disclose whether an email exists. Rate limits, generic success, localization and link expiration should be tested without showing secret tokens.
4. Separate guest signup permissions from institutional membership: non-university guest signup policy and university-domain/email ownership verification must be decided server-side and enforced at the correct activation boundary. Do **not** promote a new signup based only on client email suffix, metadata or `is_verified` flag.
5. Reconcile password change, recent-auth challenge and session invalidation against supported Supabase Auth behavior in a dedicated non-production Auth service, not just pgTAP/mock HTTP.

**Acceptance:** Approved recovery flow works from request to new-password authentication with an isolated Auth service; invalid/expired/replayed links fail safely; disabled/banned identities do not gain access; no guest-to-institutional escalation; callback destinations are explicitly allowlisted; password-change/session behavior matches D-11.

**Quality gate:** Real isolated GoTrue/Supabase Auth integration across web and at least the platform-specific callback path, widget/state tests, failure and wrong-account cases, QA of email templates/provider in authorized staging, full Flutter + DB suites. **Do not claim real email delivery from local PostgreSQL tests.**

### R4 — Profile privacy and avatar lifecycle (P2-02, P2-08, P2-09)

**Dependencies:** R1 profile-isolation behavior; D-02 and avatar retention/visibility approval.

1. Separate official student identity fields from self-editable profile preferences; if the card remains informational, render with truthful language and current authorization checks. Do not add an unapproved signed credential or silently revoke Alumni access.
2. Define avatar provenance: trusted Supabase Storage owner path versus arbitrary external URL, approved image URLs, size/type and retention period. Reject invalid or unauthorized avatar paths **server-side**, including direct RPC calls; consider historical values and migration impact.
3. Implement persisted avatar removal with explicit null/clear intent distinct from “leave unchanged”; stop leaking orphaned public images after replacement; use safe lifecycle/order/rollback handling if object upload succeeds but profile update fails, or vice versa.
4. Distinguish user-controlled display name from verified identity; if a verified name source is introduced, make it university-controlled and preserve the old-user-data migration contract.

**Acceptance:** Removing an avatar actually updates the persisted profile and handles old Storage object according to retention policy; replacements and failures leave no unintended public orphan; direct RPC cannot point to unapproved external content if prohibited; cross-account files remain inaccessible for writes; identity card uses only approved fields.

**Quality gate:** Storage RLS pgTAP plus Storage HTTP integration, mocked widget tests and real non-production file lifecycle, malformed/oversize/MIME cases, no-production object operations, full DB/Flutter regressions.

### R5 — Settings truthfulness and per-user persistence (P2-07, P2-11, P2-12)

**Dependencies:** D-06, D-07, D-08; explicitly inspect, but **do not apply**, the saved shell/localization stash before overlapping work.

1. Specify whether notification toggle changes a per-user in-app preference or actual push/email delivery. Align the UI with existing `notification_preferences` **only if the chosen backend contract actually enforces it**. Otherwise accurately label the local-only effect.
2. Isolate preference state by authenticated user, or clear device-local preference on account switch as appropriate. Handle offline change/retry/conflicts without silently persisting an inaccurate state.
3. Remove the fake test-notification and feedback submission messages; require an actual persisted/send operation and success response before reporting delivery. No Support ticket or feedback backend should be invented without approval.
4. Confirm official Support contact details; reconcile differences between Settings and Support. Preserve current privacy constraints.
5. Constrain exposed language choices to approved coverage only after checking completeness of the local translations and respecting the independent WIP stash.

**Acceptance:** Two users on the same device cannot inherit each other's consent; preference survives the expected restart/cross-device scenario or is accurately labeled local-only; test/feedback success cannot be generated without a real action; no unsupported language is advertised as finished.

**Quality gate:** Account-switch/restart/offline/widget tests, approved delivery-channel integration tests, localization generation checks, `dart format`, `flutter analyze`, custom lint, full tests; isolate any stash merge to a separate reviewed change.

### R6 — Trusted session/device security (P2-03, P2-10, P2-13)

**Blocked until D-03 and D-11.** Treat as a **separate scope** from truth-in-UI R2.

1. Do not treat client-writable `public.user_sessions` as an Auth session registry. Audit and consider retiring/hiding the legacy session interface independently of any future real feature.
2. If approved and technically supported, design server-trusted device/session inventory and revocation with authenticated, owner-scoped operations, no service-role key in Flutter, audited actions and provider-accurate invalidation semantics.
3. Consider access/refresh token lifetimes, remote revocation guarantees, local cache purge, offline devices, session reuse and failure/retry. Clearly state limitations and never promise immediate deletion of already-issued tokens without supporting evidence.
4. Preserve sign-out availability and privacy if the remote service fails.

**Acceptance:** A fabricated client-side session row cannot appear as trusted active Auth device; a real session revoke operation demonstrably affects the target access/refresh flow on a second client in the supported timeframe; failures are visible; unrelated users' sessions cannot be listed/revoked.

**Quality gate:** Two authenticated non-production clients/device simulations, real Auth integration, negative owner/RPC tests and realistic token lifecycle verification. If the provider/API cannot deliver the approved contract, do **not** ship fake device management.

### R7 — Governed guest → institutional activation (P2-14)

**Blocked until D-05 and D-09. Not an automatic substep of a password recovery fix.**

1. Produce a university-approved workflow for verified affiliation, authorized reviewer, scope, grant duration/expiry, audits, notification and reversal/appeal. Self-registration must remain least-privilege guest-only.
2. If explicitly authorized later, implement trusted server-side role assignment; **never** allow metadata, direct client role table CRUD, editable profile roles or email-suffix checks to become a promotion path.
3. Preserve existing signup and RBAC guest-denial regressions.

**Acceptance:** Only an approved administrative authority can change canonical institutional roles; all grants/revocations are audited and scope-limited; anonymous, guest and external accounts cannot self-promote; stale UI privileges reconcile correctly.

**Quality gate:** Auth+RLS integration, malicious metadata tests, cross-department reviewer negatives, expiration/revocation cases, review of audit trail and approval records, all project regression suites.

## 5. Universal acceptance and security gates — mandatory for every implementation PR

1. **Small scope:** One independently reviewable phase/subphase per PR. If a product decision blocks part of a phase, split it; do not invent policy.
2. **Code ownership:** Read all relevant `AGENTS.md` instructions and the current goals. Use the actual Git branch and a new fix branch from updated `main` for implementation; preserve `audit/phase2-identity-security` and its reports. Avoid unrelated UI restyles and the saved shell/localization stash.
3. **Threat boundary:** Flutter gates are UX only. Server Auth/RLS/RPC enforces access. No security-critical decision should rely solely on a role string, metadata, client email-domain check, cached permission set, or client-controlled department.
4. **Forward-only DB:** When needed, add a new timestamped migration. Never edit historical applied migrations, reset production, broaden grants, disable RLS, or expose a service-role key in Flutter. Prove that the local database is an isolated disposable project before DB writes/tests.
5. **Testing:** Add regression for both positive and negative identities, account switch, revocation, stale async responses, and direct API/RPC bypass. Preserve the 54 project-RLS assertions and S1/S2 test contracts. Re-run full local DB and Flutter suites, lint, role/route verifier and platform builds if affected. Report **actual new counts**, not hardcoded expected totals.
6. **Real integration:** A mock/widget test never counts as proof of email delivery, GoTrue password reset, token invalidation, Storage HTTP behavior or Realtime delivery. Run dedicated approved non-production integration tests for those claims or mark them blocked/unverified.
7. **No fake success:** UI must never show “sent”, “revoked”, “verified” or “saved” merely because a local callback ran. Use status/error information from the actual authority.
8. **Evidence:** Report changed files, before/after behavior, migration SQL if any, tests with commands/outcomes, residual risk, product decisions, and rollback/forward-fix steps. Avoid copying passwords, tokens, private profile data or full user emails into test output.
9. **Release control:** Stop before commit/push/PR/merge until the user has reviewed the batch, unless the user grants separate explicit authorization. Production schema/Auth settings and mail provider changes always require their own verified deployment plan and explicit approval.

### Mandatory quality command family (adjust to actual repository scripts)

```bash
# Before changes:
git status --short
git log -1 --oneline

# Application regression checks:
dart format --output=none --set-exit-if-changed lib test
flutter analyze
dart run custom_lint
flutter test

# Safe DB checks: ONLY against a verified isolated disposable Supabase instance.
supabase db lint --local --fail-on error
supabase test db --local
python3 scripts/database/verify_role_route_matrix.py

# Review:
git diff --check
git diff --stat
git status --short
```

**CAUTION:** `supabase ... --local` is only safe after positively verifying the intended local instance and workdir; do not run an implicit reset of a valuable local project. Run `flutter build web --release`, Android debug and Linux debug only when the batch or its release checks warrant them.

## 6. Proposed execution sequence and decision gates

| Order | Deliverable | Depends on | Ready-to-start condition | Stop condition |
|---|---|---|---|---|
| **0** | R0 documented baseline, decision register, repo ownership map | None | Clean audit branch | Missing baseline/unsafe environment |
| **1** | R1-A/B auth refresh and profile-controller isolation | R0 | Reproducible widget/integration cases | Unverified policy assumptions; broad grants required |
| **2** | R2 truth-in-UI safety patch and logout feedback | R0; D-02 for official wording, D-07 for contacts | Current behavior documented | Claims of actual Auth/device revocation without proof |
| **3** | R1-C profile RPC/grant alignment | D-04 | University role/field contract recorded | Existing guest self-edit test contradicts proposal |
| **4** | R3 password recovery and confirmation | D-01, D-05, D-11 | Isolated Auth test environment and callback contract ready | Mail/deeplink/session policy unknown |
| **5** | R4 avatar lifecycle and profile credibility | R1, D-02, retention decision | Safe Storage test sandbox | Identity trust or deletion requirements unresolved |
| **6** | R5 notification/settings/localization consistency | D-06, D-07, D-08 | Explicit stash separation plan | WIP locale/shell changes collide with new patch |
| **7** | R6 actual device/session management | D-03, D-11 | Supported authenticated backend capability proven | Cannot revoke real sessions safely/reliably |
| **8** | R7 guest activation, if approved | D-05, D-09 | Written university approval workflow | No auditable authority/affiliation contract |

A lower-priority independent patch may proceed while a policy-gated item waits, provided it does not change authorization or preempt the unresolved decision.

## 7. Acceptance register and traceability

- **Audited workflows:** Login; guest signup; email confirmation; password recovery; password change; logout; startup restoration; token/grant refresh; disabled accounts; guest promotion; debug Auth; RBAC/deep links; Digital ID; profile read/edit; avatar; settings/preferences; notifications; sessions/device security; Support/feedback; directory privacy — **20 review areas**, not 20 independently executed integration tests.
- **Finding coverage:** R3 P2-01/P2-05/P2-10; R2/R4 P2-02; R2/R6 P2-03/P2-13; R1 P2-04/P2-06/P2-09; R5 P2-07/P2-11/P2-12; R4 P2-08; R7 P2-14. Every one of the 14 IDs is mapped to a concrete phase, test gate and—where necessary—a decision.
- **Audit baseline tests reported (not re-executed for this plan):** 13 SQL test files / 555 assertions passed; 327 Flutter tests passed; analyze, custom lint, schema lint and 21-role/30-permission route verifier passed. The earlier PR #17 finalization reported different counts; **use the counts measured for each actual branch/run rather than merging results across runs**.
- **No confirmed Critical vulnerability** from these source reports; unresolved backend/production Auth policy questions must not be labelled confirmed exploits.
- **No production tests or deployments occurred as part of this plan.**

## 8. Suggested first Codex implementation brief — ONLY AFTER APPROVAL

> **HORUS R1-A/B — Identity Freshness and Profile Lifecycle**<br>
> Read `AGENTS.md` and the three Phase 2 audit reports plus this remediation plan. Start from an updated clean `main` on a dedicated `fix/phase2-identity-freshness` branch. Do not apply either stash. Reproduce and test P2-06's missed Realtime/role-definition refresh and P2-09's mounted identity-switch state, then implement only independently verified UI-level safe reconciliation and profile state isolation. Keep server RLS authoritative; do not change canonical role grants, guest self-edit behavior, database publication, email recovery, or production systems. Add focused negative regression tests for revocation, account switch, stale in-flight replies and foreground/reconnect. Run the complete Flutter suite and relevant local database checks. Prepare a short evidence report. Stop before commit/push/PR until reviewed. Escalate any needed auth/RLS policy decision; do not silently choose it.

**End of proposed plan. No application code has been modified.**
