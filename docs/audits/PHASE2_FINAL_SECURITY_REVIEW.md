# Phase 2 final security review

**Date:** 2026-10-09<br>
**Branch:** `audit/phase2-identity-security`<br>
**HEAD:** `f11cb0e0eac6233d82038ad7133eeb464e03282c`<br>
**Scope:** uncommitted R1-A/R1-B and password recovery changes against HEAD. This report supersedes earlier test counts; those reports remain historical records.

## Reviewed files and contracts

- Project instructions and decisions: `AGENTS.md`, `docs/PROJECT_GOALS.md`, `docs/DESIGN_SYSTEM.md`, `docs/agents/PHASE2_IDENTITY_SECURITY_REMEDIATION_PLAN.md`, `docs/audits/PHASE2_IDENTITY_SECURITY_MASTER_AUDIT.md`, `docs/audits/PHASE2_IDENTITY_SECURITY_FINDINGS.md`, `docs/audits/PHASE2_IDENTITY_SECURITY_TEST_MATRIX.md`, `docs/audits/PHASE2_R1_SECURITY_REMEDIATION_REPORT.md`, and `docs/audits/PHASE2_PASSWORD_RECOVERY_IMPLEMENTATION_REPORT.md`.
- Flutter authorization and profile: `lib/core/auth/auth_provider.dart`, `lib/core/auth/auth_provider.g.dart`, `lib/core/auth/roles.dart`, `lib/core/auth/role_extensions.dart`, `lib/core/router/route_guard.dart`, `lib/features/settings/presentation/screens/profile_screen.dart`, `profile_editing_sections.dart`, and `profile_display_sections.dart` in that directory.
- Recovery client and localization: `lib/features/auth/presentation/screens/forgot_password_screen.dart`, `lib/features/auth/data/password_recovery_repository.dart`, `assets/translations/en.i18n.json`, `assets/translations/ar.i18n.json`, `assets/translations/de.i18n.json`, `assets/translations/zh.i18n.json`, `lib/core/i18n/strings.g.dart`, `lib/core/i18n/strings_en.g.dart`, `lib/core/i18n/strings_ar.g.dart`, `lib/core/i18n/strings_de.g.dart`, and `lib/core/i18n/strings_zh.g.dart`.
- Backend and tests: `supabase/config.toml`, `supabase/functions/password-recovery/index.ts`, `supabase/migrations/20261009065901_password_recovery.sql`, `supabase/tests/password_recovery.test.sql`, `scripts/database/verify_password_recovery_local.py`, `scripts/database/verify_role_route_matrix.py`, `test/core/auth/authorization_refresh_test.dart`, `test/features/settings/profile_identity_isolation_test.dart`, and `test/features/auth/password_recovery_screen_test.dart`. Existing `update_my_profile`, profile RLS, RBAC, and avatar policies were checked in their effective migrations.

No university role definitions, permission codes, S1/S2 contracts, production resources, or Git stashes were changed.

## Confirmed findings and changes

| Severity | Finding | Resolution and evidence |
|---|---|---|
| High, fixed | Unmatched recovery identities persisted up to 5 MB of image bytes per request. Caller-controlled IP forwarding headers could rotate the actor rate key. | The recovery migration now keeps unmatched image bytes/MIME null while preserving the same public upload result. The Edge Function no longer trusts IP headers. SQL adds a transaction-serialized aggregate cap of 1,000 starts/hour and an index on `created_at`. pgTAP verifies unmatched images are absent. A hosted gateway limiter remains advisable because an attacker can exhaust the global cap. |
| High, fixed | SMS provider failure returned HTTP 503 only for matched accounts; unmatched requests returned 200. Provider latency also exposed a normal-case timing difference. | Matched and unmatched upload/resend now return the same `pending` response even when delivery fails. Failed codes are cleared and cannot verify. The provider request has a five-second timeout and public responses have a six-second minimum from upload/resend processing. Local Edge tests exercised successful delivery and simulated failure. This is a pending request, not a delivery claim; the UI says a code arrives *if* details match and offers IT assistance. Timing differences beyond the bound or during database errors remain possible. |
| Medium, fixed | Image picker/read failures escaped the recovery screen's error handler. | Image selection now runs through the existing guarded `_perform` path, retaining the form and showing a localized service error. A widget test forces a platform picker failure and verifies that the recovery step remains available. |
| Medium, fixed | PostgreSQL enforced recovery rate limits, but PostgREST surfaced them as HTTP 400/P0001 and the Edge Function returned a generic service failure. | The function recognizes only the fixed `recovery_rate_limited` database error and returns public HTTP 429. The final local Edge integration exercises the sixth same-email request. |
| Low, fixed | Recovery validation did not focus the first invalid input. | Added focus nodes for identity, OTP, and password inputs and a widget regression for invalid identity focus. |
| Low, fixed | A Phase 2 audit link pointed to the wrong directory; two untracked audit documents had Markdown hard-break whitespace that would fail a staged whitespace check. | Corrected the relative link and replaced intentional trailing-space hard breaks with explicit `<br>` markup. Historical audit content remains unchanged. |

## Verified controls and tests

- R1-A replaces prior grants before same-user token, sign-in, resume, and Realtime reconciliation; role expiry has a timer; failed loads deny grants. Generation and current Auth UID checks discard old-account responses. Realtime reconnection triggers reconciliation on a second `subscribed` event on the same channel. The initial subscription intentionally does not cause a recursive reload. Backend RLS/RPC remains the authorization boundary.
- R1-B clears mounted form/image state on account change or loss of authorization, pins profile RPC writes to the initiating session token, and suppresses late UI success/error for another account. The route already requires `profiles.self_edit`; the separate guest self-edit policy mismatch is an existing D-04 decision, not changed here.
- Recovery matches email, student ID, and confirmed stored Auth phone to one active account; an ID image alone grants nothing. Image evidence is private database `bytea` with RLS and restricted grants, rather than a Supabase Storage object. OTP/reset hashes use a server-only HMAC key. SQL limits expiry, attempts, resends, replay, and one-time reset consumption; only the service role can call the recovery RPCs. The Edge Function alone uses Auth Admin for password update. No service key reaches Flutter.
- The local integration test created disposable Auth users, checked new-password login, rejected the old refresh token, duplicate reset, cross-account verification, invalid image/code, and a failed SMS branch. pgTAP covered wrong email/student ID/phone, unverified phone, banned account, changed phone, expiry, attempt cap, grant restrictions, and private image deletion. Already-issued access JWTs may remain usable until expiry.

| Command or check | Exit | Result |
|---|---:|---|
| `dart format --output=none --set-exit-if-changed lib test` | 0 | 320 files, no pending formatting changes. An earlier run exited 1 on the new widget test; `dart format` corrected it and the check was rerun. |
| `flutter analyze` | 0 | No issues. |
| `dart run custom_lint` | 0 | No issues. An initial concurrent invocation exited 1 due to a Flutter cache stamp race; a sequential rerun passed. |
| Focused recovery, authorization, and profile widget/provider tests | 0 | 13 tests passed. A sandboxed first attempt to rerun the picker test exited 1 before loading because loopback socket creation was denied; the approved loopback rerun passed. |
| `flutter test --reporter compact` | 0 | 340 tests passed. |
| `python3 -m py_compile scripts/database/verify_password_recovery_local.py` | 0 | Python syntax valid. |
| Disposable `supabase test db --local` | 0 | 14 files, 584 pgTAP assertions passed. |
| Disposable `supabase db lint --local --schema public,private --fail-on error` | 0 | No application schema errors. A broader first run exited 1 on pre-existing pgTAP extension function diagnostics, which are outside the application schemas. |
| Local Edge/Auth recovery integration, normal SMS test adapter | 0 | Recovery completed, new password logged in, old refresh rejected, replay and cross-account attempts denied; sixth same-email request returned 429. |
| Local Edge/Auth recovery integration, forced SMS failure adapter | 0 | Matched/unmatched public responses equal; no OTP usable. |
| Disposable role/route verifier | 0 | 21 roles, 30 permission codes, 52 protected routes and negative guest/restricted-role contracts passed. An initial invocation against the original checkout exited 1 because it targeted a stopped local project; rerun from the disposable copy passed. |
| `git diff --check`, `git diff --cached --check`, unmerged-index/conflict-marker scan | 0 | No whitespace errors, staged changes, unmerged entries, or conflict markers. Untracked text was checked separately. |

The database and Edge checks used only the uniquely named disposable `HorusRecoveryDisposable` stack on loopback ports `563xx`. Production Supabase was not accessed. The broad lint result above was investigated rather than hidden.

## Remaining limitations and decisions

| Category | Item | Required before |
|---|---|---|
| PRE-RELEASE | Live Twilio delivery and phone enrollment are unverified; this environment lacks Twilio credentials and a deployed recovery HMAC secret. Provision server-side secrets and a verified sender, then test actual delivery and configuration in approved nonproduction. No live SMS success is claimed. | Production release |
| PRE-RELEASE | Deploy and review the new migration, cleanup cron, function with `verify_jwt=false`, server secrets, and gateway abuse limits in a nonproduction Supabase project. Confirm the private schema grants and retention job after deployment. | Production release |
| PRE-RELEASE | A foreground device with missed Realtime events and no token refresh can temporarily show stale route visibility until resume/refresh/role expiry. Canonical RLS/RPC still denies revoked data access. A polling or navigation-preserving reconciliation design needs focused review to avoid repeatedly discarding unsaved forms. | Production release if immediate client visibility revocation is required |
| PRE-RELEASE | Existing access JWTs can remain valid until expiry after password reset; the local old refresh token was revoked. Resource-wide immediate JWT invalidation needs a separate server authorization design. | Any promise of immediate session revocation |
| PRE-RELEASE | Recovery accepts full registered email, but existing login policy admits only university-domain addresses. Confirm whether external-domain Auth accounts are eligible for normal Horus login before promising recovery for them. | External-domain recovery rollout |
| FOLLOW-UP | A timed-out Twilio request might be accepted by the provider after the function has marked the OTP unusable. The user can retry after cooldown or use IT. Provider delivery receipts/operational monitoring can reduce this ambiguity. | Operational hardening |
| FOLLOW-UP | The existing guest `update_my_profile` RPC versus `profiles.self_edit` route policy is the separately documented D-04 contract question. No policy or role grant was silently changed. | D-04 product decision |

The missed-event visibility limit remains an in-scope R1-A risk for security review; the server still denies revoked data access. Opening a review PR does **not** authorize merging or deployment, and the reviewer should decide whether that remaining client visibility window must be closed before merge. The university IT-assisted reset remains a separate future workflow.

## PR preparation and Git state

At the security-review checkpoint, the branch remained at the HEAD shown above with no staged files, commit, push, merge, or PR. During subsequent PR preparation, exactly 32 reviewed source, migration, test, translation/generated, and Phase 2 document files were staged and passed `git diff --cached --check` plus a staged-content credential scan. There are no unstaged changes, commit, push, merge, or PR. Both original stash entries remain present. Temporary local stack files, logs, and secrets are excluded. The local function test adapter is gated to loopback and its credentials existed only in the disposable temporary environment.

**Ready for a review PR:** YES, with the staged diff checked. **Ready for production release:** NO, until the PRE-RELEASE items are resolved or explicitly scoped by the product and security owners.
