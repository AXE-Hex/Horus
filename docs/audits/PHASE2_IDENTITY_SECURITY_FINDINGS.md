# Phase 2 identity and security findings

**Baseline:** `audit/phase2-identity-security` / `f11cb0e`, 2026-10-09. These are audit findings, not implemented fixes. Severity reflects impact if the documented feature is used as presented. “Confirmed” is supported by source or the isolated local database; “unverified” states the missing runtime/policy evidence. There is **no confirmed Critical finding**. Production configuration and data were not inspected.

## P2-01 — Online password recovery cannot complete

- **Severity / subsystem / status:** High / Auth recovery / Confirmed from source.
- **Evidence:** `lib/features/auth/presentation/screens/forgot_password_screen.dart:22-27,36-79,90-97,278-349` fixes `_isIdUploaded` to `false`, offers only a snackbar on upload tap, and rejects online submission while that flag is false. The provider has a real `auth.resetPasswordForEmail` call at `lib/core/auth/auth_provider.dart:257-280`, but the form never reaches it through normal UI. No recovery completion route is declared in `lib/core/router/routes/auth_routes.dart`.
- **Impact:** A user cannot request a reset through the presented online flow. The form asks for phone/ID steps without a verification backend, creating a misleading recovery path and avoidable sensitive-data prompt.
- **Required decision/verification:** Approve the email-link recovery journey and callback/deep-link contract; verify delivery and completion against isolated Auth before claiming recovery works.

## P2-02 — Digital ID presentation uses self-editable identity fields

- **Severity / subsystem / status:** High / Digital ID and profile integrity / Confirmed source; credential misuse is a risk, not a demonstrated exploit.
- **Evidence:** `digital_id_screen.dart:56-62,454-466` renders the authenticated profile's `full_name`/`full_name_ar` and `student_id`. `profile_editing_sections.dart:141-163` and `20260929205234_complete_database_hardening.sql:163-181` permit the owner to change `full_name`; the card falls back to that editable field when an Arabic name is absent. `PROJECT_GOALS.md:2258-2295` explicitly states that the card is not a signed/verifiable credential.
- **Impact:** The displayed name can be changed by the account holder and must not be interpreted as university-verified identity. Route checks and a real `student_id` prevent fabrication of that identifier, but do not make all visual fields authoritative.
- **Required decision/verification:** Define official versus user-editable card fields and any future signed verification flow. Preserve the current non-verifiable labeling until that contract exists.

## P2-03 — Custom “active sessions” are not Auth sessions

- **Severity / subsystem / status:** High / Session security / Confirmed source and local grants.
- **Evidence:** `004_identity.sql:140-152` defines `public.user_sessions`; `20260928170000_rls_database_authorization.sql:861-869` grants owner-scoped client CRUD. Local catalog confirmed those grants/policies. `shared_repository.dart:122-135` reads the rows and `revokeSession` merely updates `is_active`; `sessions_screen.dart:14-79` shows rows and has no enabled revoke control. No inspected auth path writes these rows or binds them to `auth.sessions`/token revocation.
- **Impact:** Rows can be client-created/edited within the owner account and cannot establish which Auth sessions are active. The screen’s security framing can falsely reassure users, and flipping a row would not revoke a token.
- **Required decision/verification:** Specify trusted session metadata and actual remote-session revocation before presenting device management as authoritative.

## P2-04 — Profile edit RPC and direct UPDATE use different authorization rules

- **Severity / subsystem / status:** Medium / Profile authorization contract / Confirmed from effective policy, function body and existing pgTAP; intended guest policy unresolved.
- **Evidence:** Local `profiles_update_self` RLS requires `has_permission('profiles.self_edit')`; `20260929205234_complete_database_hardening.sql:163-181` defines the executable SECURITY DEFINER `update_my_profile` using only `get_my_role() IS NOT NULL` before updating the caller's row. The local catalog confirmed `authenticated` EXECUTE. `20260929192617_secure_guest_signup_and_permissions.sql:44-54` removes guest grants; an active guest still has a canonical role.
- **Impact:** An active authenticated role without self-edit permission can call the RPC directly to edit its own name, phone, bio and avatar URL. `phase3_profile_security.test.sql:72-78` explicitly expects guest self-edit to succeed, so this may be intentional despite the named permission. Row ownership remains bound to `auth.uid()`; no cross-account update is evidenced.
- **Required decision/verification:** Confirm whether guest/other non-self-edit roles may edit these fields. Then document or align RPC and direct UPDATE contracts and add negative pgTAP cases for roles that should be denied.

## P2-05 — University email ownership is not established by the checked-in local Auth configuration

- **Severity / subsystem / status:** Medium / Signup and verification / Confirmed local configuration; production status unverified.
- **Evidence:** `auth_provider.dart:108-128,212-239` enforces the university domain only in Flutter; `handle_new_user` (`20260929192617...:3-38`) does not check the email domain. Local `supabase/config.toml:175-225` has `enable_signup=true` and `enable_confirmations=false`; `AuthState.phase` does not check `is_verified`. Existing signup pgTAP tests insert `example.invalid` users to test least-privilege roles, not email ownership.
- **Impact:** A direct Auth client could create a guest account with a non-university address in this local configuration. Guest academic access remains denied, but the intended verified-university-account activation claim is not established. Production Auth settings were not viewed.
- **Required decision/verification:** Define the authoritative email ownership/domain policy and verify deployed Auth settings and confirmation behavior in an approved non-production environment.

## P2-06 — Client role snapshot can remain stale after some canonical changes

- **Severity / subsystem / status:** Medium / RBAC refresh / Confirmed mechanism gap; runtime delivery frequency unverified.
- **Evidence:** `auth_provider.dart:155-181` does not reload canonical grants on same-user `tokenRefreshed`; `auth_provider.dart:406-455` relies on Realtime callbacks and the role-expiry timer. `20260928222244_close_audit_authorization_findings.sql:352-370` adds `profiles`, `user_roles`, and `role_permissions` to the publication, but not `role_definitions`, even though the controller subscribes to that table. No reconnection/foreground refresh path was found in this controller.
- **Impact:** A revoked/deactivated role definition or missed Realtime event can leave Flutter route and entry visibility stale. Current RLS/RPC helpers evaluate canonical rows and remain the backend authority; data escalation was not demonstrated.
- **Required decision/verification:** Specify a refresh/reconciliation rule and test role-definition changes, dropped Realtime, foreground resume, and grant revocation against route visibility and database denial.

## P2-07 — Notification switch is device-global presentation state

- **Severity / subsystem / status:** Medium / Settings and notification consent / Confirmed source.
- **Evidence:** `settings_screen.dart:35-57` reads/writes `SharedPreferences['notifications_enabled']` without a user key; `settings_screen_sections.dart:131-170` labels notifications active/off. `004_identity.sql:106-134` defines per-user backend preference tables, but the inspected Settings path does not use them. Notification reads in `notification_provider.dart` are authorized separately and do not consult this switch.
- **Impact:** The setting can carry across accounts on one device, does not sync to other devices, and does not establish delivery suppression. The label implies a backend effect that the source does not provide.
- **Required decision/verification:** Define source-of-truth preference semantics and channels; test account switching, offline writes, delivery, and cross-device persistence.

## P2-08 — Avatar lifecycle and URL trust are incomplete

- **Severity / subsystem / status:** Medium / Profile photos and privacy / Confirmed source; downstream URL risk not runtime-tested.
- **Evidence:** `profile_editing_sections.dart:34-45,92-136` clears only `_selectedImage` on “Remove photo,” uploads each replacement to a new timestamped path, and obtains a public URL. `update_my_profile` accepts any `p_avatar_url` and uses `COALESCE`, so it cannot clear an existing URL with null. The `avatars` bucket is public-read, owner-path write scoped, and limited to 5 MB plus JPEG/PNG/WebP (`20260928180000_storage_access.sql:5-13,95-118`).
- **Impact:** Old objects can remain public after replacement; “Remove photo” does not remove a persisted remote image. Direct RPC callers can store an arbitrary external avatar URL, with potential tracking and identity-presentation consequences.
- **Required decision/verification:** Define deletion/retention and allowed URL provenance; test replacement cleanup, true removal, invalid MIME/size, and remote RPC validation.

## P2-09 — Profile form lifecycle has a potential identity-switch stale-data path

- **Severity / subsystem / status:** Medium / Profile privacy / Source-confirmed mechanism; visible cross-account leakage unverified.
- **Evidence:** `profile_screen.dart:34-70` loads controllers once behind `_isLoaded`; `profile_display_sections.dart:4-12` calls `_loadProfile()` before watching the current AuthState. No reset of controllers or `_selectedImage` on identity change appears in this widget. GoRouter normally redirects during auth transitions, which may dispose the screen.
- **Impact:** If the widget instance survives a same-route identity change or failed refresh, private fields could remain in controllers and could be submitted under a later identity. The router may prevent this in ordinary navigation; no lifecycle widget test proves the boundary.
- **Required decision/verification:** Reproduce account switching while Profile is mounted; assert old fields disappear before another identity can read or save them.

## P2-10 — Credential change and recovery completion lack a verified session policy

- **Severity / subsystem / status:** Medium / Account security / Confirmed source/local config; production behavior unverified.
- **Evidence:** `change_password_screen.dart:38-68` updates password without a recent-auth challenge or security event; local `supabase/config.toml:227` sets `secure_password_change=false`. `auth_provider.dart:155-181` has no `passwordRecovery` branch, and `auth_routes.dart` has no reset-link completion route. `test/features/settings/change_password_screen_test.dart` mocks HTTP success/error but not real Auth email/session behavior.
- **Impact:** Sensitive credential changes lack a demonstrated recent-auth policy and users have no complete in-app reset-link destination. The remote Auth service might apply additional controls in production; that was not verified.
- **Required decision/verification:** Approve the credential policy and test confirmation, link handling, challenge, token/session behavior, and user notification in non-production Auth.

## P2-11 — Feedback, test notification, and support contacts imply actions that do not occur

- **Severity / subsystem / status:** Low / Settings and support / Confirmed source.
- **Evidence:** `settings_screen_sections.dart:170-177` shows “test notification sent” from a snackbar only. `settings_screen_dialogs.dart:4-36,40-225` closes contact rows without launching a channel and shows feedback-submitted after local text input without persistence. The settings dialog displays `support@horus.edu.eg`; the separate Support route uses a different `support@hue.edu.eg` in the earlier route audit.
- **Impact:** Users may believe a notification or feedback request reached the university when none was sent; conflicting contact addresses have no verified authoritative source.
- **Required decision/verification:** Verify official contacts and hide or relabel actions until delivery is real.

## P2-12 — Language options exceed the approved product scope

- **Severity / subsystem / status:** Low / Settings and localization / Confirmed source/product mismatch.
- **Evidence:** `settings_screen_preferences.dart:17-38` presents Arabic, English, German and Chinese; `PROJECT_GOALS.md:849-855` approves Arabic and English unless other languages receive explicit full-product authorization.
- **Impact:** Partial or unsupported translations may be presented as finished language options. Existing shell/localization stash work was not restored or evaluated.
- **Required decision/verification:** Obtain product approval or narrow the exposed choices in a later implementation phase.

## P2-13 — Logout failure is not surfaced to the initiating Settings flow

- **Severity / subsystem / status:** Low / Logout reliability / Confirmed source; SDK remote-revocation outcome unverified.
- **Evidence:** `auth_provider.dart:241-254` catches `auth.signOut()` failure and stores `sign_out_failed` on a signed-out state; `settings_screen_items.dart:36-43` unconditionally routes to Login after awaiting the method. There is no retry or error presentation in that action.
- **Impact:** A remote sign-out failure may be invisible. The UI clears local identity, but cross-device or remote token invalidation is not established by this flow.
- **Required decision/verification:** Define the user-visible failure/retry contract and test local versus remote session outcomes.

## P2-14 — Guest-to-institutional activation workflow is unspecified in this client

- **Severity / subsystem / status:** Medium / Account provisioning / Confirmed product gap, not a current privilege escalation.
- **Evidence:** `handle_new_user` grants only guest; no inspected Auth/Profile route provides role-approval/linking. `PROJECT_GOALS.md:768-785` calls for university linking/approval. Canonical `user_roles` has no direct client write grant in the local catalog.
- **Impact:** Self-registered users can remain in pending/guest state with no documented in-app progression, while institutional role changes rely on an out-of-band trusted process.
- **Required decision/verification:** Define that trusted process, audit trail, reviewer scope, guest revocation, and lifecycle tests before implementing promotion.

## Decision log and non-findings

- **Digital ID Alumni:** Existing student-category logic permits Alumni with `profiles.read` and `studentId`; the intended policy is unresolved. No behavior change is authorized. See [route audit](ROUTE_AUTHORIZATION_ALIGNMENT_REPORT.md).
- **Backend role source:** No client authorization fallback to `profiles.roles` was found. Direct client role mutation is denied; canonical RBAC and PR #17 project RLS passed local tests. These controls should be preserved.
- **Directory scope:** `profile_directory` exposes a narrow set of fields across active profiles to accounts with `profiles.read`. Whether college/department narrowing is required is a university privacy decision; no cross-scope vulnerability is asserted without that policy.
