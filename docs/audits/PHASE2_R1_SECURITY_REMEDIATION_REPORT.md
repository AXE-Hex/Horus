# Phase 2 R1-A / R1-B security remediation

**Date:** 2026-10-09

**Branch:** `audit/phase2-identity-security`

**Baseline HEAD:** `f11cb0e0eac6233d82038ad7133eeb464e03282c`

**Scope:** Client identity freshness and mounted Profile form isolation only. No migration, role definition, permission assignment, S1/S2 rule, PR #17 policy, production service, commit, push, or merge was changed.

## Findings verified before editing

- **P2-06 / R1-A:** Same-user `tokenRefreshed` and `userUpdated` retained the loaded permission set. Realtime callbacks started a profile reload without first removing the old grants. The controller subscribed to `role_definitions`, although the checked-in Realtime publication includes `profiles`, `user_roles`, and `role_permissions`, but not `role_definitions`. There was no foreground reconciliation. These are client authorization-snapshot freshness defects; the audit did not demonstrate a backend RLS bypass.
- **P2-09 / R1-B:** A mounted `ProfileScreen` populated its text controllers once. A widget regression reproduced the prior account's name and phone remaining visible after a same-route account switch. The old avatar selection and in-flight save state also had no identity boundary.

## Changes

- `AuthController` now clears the loaded profile and grants before same-user token, sign-in, foreground, and Realtime reconciliation. It reloads canonical assignments and permission rows, fails closed on query failure, and rejects late responses from an earlier generation or account. The existing role-expiry timer remains authoritative for loaded expirations. Realtime reconnect triggers a reload; role-definition changes reconcile through canonical reload on other triggers instead of relying on a table absent from the publication. A local sign-out latch prevents a later resume from restoring a locally cleared identity. There is no periodic polling.
- `ProfileScreen` keys its form state to the ready authenticated user ID with the route's existing `profiles.self_edit` capability. Loading, failed, signed-out, and unauthorized states clear the private controllers and selected image and render no previous-user form. Image selection, upload, and save check the current identity after asynchronous boundaries. Profile RPC requests pin the initiating session's access token, so an account switch cannot make an earlier form payload execute under the new account's token. Late save/upload responses do not show a success or error message to a different account.
- Added focused HTTP-backed provider tests for permission revocation, role deactivation, token refresh, role expiry, account switch, late prior-account response, and logout/resume. Added mounted-widget tests for private-field isolation, unavailable states, and a late save response. Regenerated the Riverpod source hash from `auth_provider.dart`.

## Controls already correct and preserved

- Canonical `user_roles`/`role_definitions`/`role_permissions` remain the client vocabulary; the legacy `profiles.roles` field is not used for authorization.
- Database RLS/RPC remains the access authority. Existing local tests verify account and role denial, including PR #17 department-project scope. No client permission definition or SQL policy was changed.
- Sign-out already cleared the local AuthState, and `_loadGeneration` already rejected older profile loads; both behaviors remain.
- S2D-06 and unrelated Phase 2 decisions remain open. The profile-edit RPC versus direct-UPDATE policy mismatch (D-04/R1-C) was not changed.

## Validation

| Command / check | Result |
|---|---|
| `dart format --output=none --set-exit-if-changed lib test` | PASS, exit 0; 318 files checked, none changed |
| `flutter analyze` | PASS, exit 0; no issues |
| `dart run custom_lint` | PASS, exit 0; no issues |
| Focused `flutter test` for the two new test files | PASS, exit 0; 8 tests |
| `flutter test --reporter compact` | PASS, exit 0; 335 tests |
| `dart run build_runner build` | PASS, exit 0; regenerated the AuthController hash; emitted a nonfatal SDK/analyzer language-version warning |
| Disposable local `supabase test db --local` | PASS, exit 0; 13 files, 555 pgTAP assertions |
| Disposable local `supabase db lint --local --fail-on error` | PASS, exit 0; no schema errors |
| Disposable local role/route verifier | PASS, exit 0; 21 roles, 30 codes, 52 protected routes, and negative role contracts |

The database checks used a new project, `HorusR1Validationijryqw`, on port 63322 in `/tmp/horus-r1-validation-1lijryqw`. Its container identity was verified before testing; it was stopped with `--project-id HorusR1Validationijryqw --no-backup` afterward. Existing local Supabase projects and volumes were untouched. No production connection was used.

## Limits and follow-up

- A client cannot know about a missed server change until a reconciliation trigger. While a device stays foregrounded with no Realtime delivery or token refresh, route visibility may remain stale; canonical server RLS/RPC denies revoked access immediately. Actual Realtime delivery and reconnection against a live non-production Auth/Data API stack were not exercised by these mock-backed tests.
- Reconciliation currently uses the existing route guard's loading behavior, which can redirect a mounted protected route through Splash. This is safe for private data but can interrupt unsaved UI work. Preserve or restore route position in a separate reviewed navigation change if product UX requires it.
- An avatar uploaded immediately before an identity switch may become an unused Storage object when the subsequent profile RPC is intentionally suppressed. Avatar retention and cleanup belong to R4 and need their separate policy decision.
- Existing D-04 guest profile-edit policy, D-02 identity-card trust, recovery, device sessions, and other Phase 2 findings remain outside this R1-A/B batch. No claim is made about production Auth settings, deployed RLS state, email delivery, or cross-device token revocation.

**Review state:** Changes are uncommitted. The four pre-existing `PHASE2_IDENTITY_SECURITY_*` documents and both Git stash entries remain preserved.
