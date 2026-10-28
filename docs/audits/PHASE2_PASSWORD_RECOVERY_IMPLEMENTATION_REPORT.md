# Phase 2 password recovery implementation report

**Date:** 2026-10-09

**Branch:** `audit/phase2-identity-security`

**HEAD:** `f11cb0e0eac6233d82038ad7133eeb464e03282c`

**Scope:** approved self-service password recovery only. The existing R1-A/R1-B work and both Git stashes were preserved.

The earlier Phase 2 remediation plan's D-01 email-link path was a proposal. This approved SMS workflow supersedes it for this implementation; the historical audit and S1/S2 phase contracts were not rewritten.

## Implementation summary

The login screen already links to `/forgot-password`. The placeholder at that route has been replaced with a responsive, accessible sequence for full registered email, verified phone, student ID, university ID image, SMS code, new password, and success. The screen previews and replaces an image before upload, validates fields, shows loading/error states, clears sensitive state, and returns to login after a successful reset. An existing signed-in session on that device is signed out after success. English, Arabic, German, and Chinese source translations were updated and Slang output regenerated.

The public `password-recovery` Edge Function is the sole server entry point. It uses server-only credentials to invoke tightly granted database RPCs and [Supabase Auth Admin's password update](https://supabase.com/docs/reference/javascript/auth-admin-updateuserbyid). It never returns an Auth UUID, OTP, stored phone, image URL, or service key to Flutter. The function includes a configurable Twilio SMS boundary and a local-only deterministic SMS test adapter. With no configured live provider, it returns `recovery_unavailable` and never claims an SMS was sent.

The ID image is stored as bounded `bytea` in the RLS-enabled `private` schema, not in a public Storage bucket. This is private server-authorized document storage with no public URL or client read grant. The image is removed on successful consumption and expired requests are cleaned hourly. The image is supporting evidence; it is not automatically authenticated or treated as proof of identity.

## Files

- Replaced `lib/features/auth/presentation/screens/forgot_password_screen.dart` and added `lib/features/auth/data/password_recovery_repository.dart`.
- Added `supabase/functions/password-recovery/index.ts`, `supabase/migrations/20261009065901_password_recovery.sql`, and public-function configuration in `supabase/config.toml`.
- Updated `assets/translations/{en,ar,de,zh}.i18n.json` and regenerated `lib/core/i18n/strings*.g.dart` with `dart run slang`.
- Added `supabase/tests/password_recovery.test.sql`, `scripts/database/verify_password_recovery_local.py`, and `test/features/auth/password_recovery_screen_test.dart`.
- Updated only the password-recovery current-state section and reconciliation note in `docs/PROJECT_GOALS.md`.
- The pre-existing R1-A/R1-B auth, profile, generated-provider, audit-document, and regression-test changes remain uncommitted and untouched by this implementation.

## Database migration and security controls

- `private.password_recovery_requests` records opaque HMAC-hashed request, OTP, and reset tokens; bounded private image bytes; server-matched Auth account; previously confirmed Auth phone; attempt/send counters; status; and expiration. `private.password_recovery_audit` stores minimal event metadata without OTPs or credentials.
- Both tables have RLS enabled and no `anon` or `authenticated` access. Recovery RPCs are granted only to `service_role`. No university role assignments, permission definitions, S1/S2 contracts, or PR #17 security behavior changed.
- The server matches the *same* active account's profile email and student ID with its confirmed Auth email and phone. Supabase Auth normalizes stored phones without a leading `+`; the RPC compares normalized digits and sends to the confirmed stored destination. It denies unconfirmed phone/email, banned, inactive, or deleted accounts. It rechecks account status and unchanged phone before SMS, then account status before password update.
- OTPs are six digits, HMAC-hashed at rest, expire after five minutes, allow at most five guesses per issued code, and have at most three sends with a 60-second resend cooldown. Request and email-keyed rate limits are enforced transactionally. The short-lived reset token expires after ten minutes and is consumed once under a row lock before the privileged Auth update. A failed Auth update fails closed; the person must restart recovery.
- Images are limited to 5 MB and JPEG, PNG, or WebP magic bytes on the server. The request body is bounded at 7 MB even without `Content-Length`. The function logs operation names and provider HTTP status only, never OTP, password, identity fields, or tokens.
- `pg_cron` schedules `private.cleanup_password_recovery()` hourly. Expired request rows and images are deleted after a one-hour cleanup grace period; audit events are retained for 30 days.
- The function handles web CORS preflight. Public responses avoid account existence details. Timing differences around an actual SMS provider call may remain observable; a hosted gateway rate limiter is recommended in addition to the database limits.

## Validation results

| Check | Result | Evidence |
|---|---|---|
| `dart run slang` | PASS (0) | Four locales generated successfully. |
| `dart format --output=none --set-exit-if-changed lib test` | PASS (0) | 320 files checked, 0 formatting changes. |
| `flutter analyze` | PASS (0) | No issues found. |
| `dart run custom_lint` | PASS (0) | No issues found. |
| Focused recovery widget tests | PASS (0) | 3 tests: full email and image requirement, network retry, and cancel clears fields. |
| `flutter test` | PASS (0) | 338 tests, including existing R1-A/R1-B regressions. |
| Migration replay in disposable local stack | PASS (0) | Unique `HorusRecoveryDisposable` project under `/tmp`, ports `563xx`; final migration applied from scratch. |
| `supabase test db --local` | PASS (0) | 582 pgTAP assertions across 14 files; recovery test has 27 assertions, including the email-keyed rate limit. |
| Local Edge/Auth recovery test | PASS (0) | Real local university-domain Auth users and RPCs: image upload, OTP, new password login, invalid image/code, unauthorized reset, replay, duplicate reset, cross-account denial, and old refresh-token rejection. Temporary test users removed. |
| Browser CORS preflight | PASS (0) | Local `OPTIONS` returned 200 with allow-origin header. |
| `supabase db lint --local` | PASS (0) | No schema errors. |
| Role/route matrix verifier | PASS (0) | 21 roles, 30 permission codes, 52 protected routes, and negative contracts. |
| Live Twilio SMS delivery | BLOCKED | No `TWILIO_ACCOUNT_SID`, `TWILIO_AUTH_TOKEN`, `TWILIO_FROM_NUMBER`, or `RECOVERY_HMAC_SECRET` in this environment. No production provider or number was contacted. |
| Production Supabase compatibility | NOT RUN | Production was not accessed or modified. |

The isolated local function used `RECOVERY_SMS_TEST_MODE=true` with a fixed code configured in its disposable environment and passed to the local verifier. That adapter cannot activate on a hosted Supabase URL. No provider credential was committed or logged by the function. The uniquely named disposable stack was stopped without backup after validation; its temporary key files were removed.

## Known limits and deployment dependencies

1. **Live service blocker:** Provision a supported Twilio sender, place the three Twilio variables and a random high-entropy `RECOVERY_HMAC_SECRET` in the Edge Function's server secrets, deploy the function and migration, then validate actual delivery in an approved nonproduction environment. No live SMS success is claimed here.
2. **Verified phone population:** The checked-in local Auth configuration does not itself establish previously verified phone numbers for current users. Only a confirmed `auth.users.phone` is eligible. Users without one cannot self-reset and must use university IT. University phone verification/provisioning is a separate approved operational dependency, not implemented here.
3. **Existing JWTs:** In the disposable local Auth stack, changing the password invalidated the old refresh token. An already issued access JWT can remain valid until its configured expiry (currently 3600 seconds locally), as described in [Supabase's session guidance](https://supabase.com/docs/guides/auth/sessions). Strict immediate revocation for every resource would require server checks of Auth session state; that wider authorization change was outside this task.
4. **Delivery visibility:** A successful Twilio API response means the provider accepted the SMS, not that the handset received it. The UI uses conditional language and exposes the IT route.
5. **Deployment configuration:** The HMAC secret must stay stable while recovery requests are pending; rotating it invalidates those requests. The hourly cleanup job and function configuration should be checked in the target nonproduction project before release.
6. **Existing login email policy:** Recovery accepts a full registered email and does not append a domain. The existing `LoginScreen` and `AuthController.signIn` still enforce the project's university-email login policy. The local end-to-end fixture used a university-domain account. Allowing normal UI login for any pre-existing external-domain Auth account would require a separate approved login-policy change.

## Separate future IT-assisted recovery contract

The IT route is informational only. A future implementation must require in-person university ID verification by authorized IT staff, lookup using an approved student/account identifier, server-side account resolution without exposing Auth UUIDs, audited recovery actions, a secure temporary credential or challenge, and no disclosure of existing passwords or service-role credentials to ordinary staff. No privileged IT reset was implemented.

## Git state and review

At the final review, branch `audit/phase2-identity-security` remains at HEAD `f11cb0e0eac6233d82038ad7133eeb464e03282c`. There are no staged files, no unmerged index entries, no commit, push, or merge. Existing stash entries `stash@{0}` and `stash@{1}` remain unchanged. Modified tracked files are four translation sources, `docs/PROJECT_GOALS.md`, the existing R1 auth/profile files, five generated localization files, the recovery screen, and `supabase/config.toml`. Untracked files are the five existing Phase 2 R1/audit documents, existing R1 tests, and the recovery repository, function, migration, SQL/widget/local integration tests, and this report. The final command results and any later working-tree changes should be rechecked immediately before staging.
