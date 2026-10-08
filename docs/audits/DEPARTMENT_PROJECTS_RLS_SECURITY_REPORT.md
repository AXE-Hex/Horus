# Department Projects RLS Security Report — 2026-10-09

## Decision and scope

The university approved a read-only client contract for `public.department_projects`: a signed-in user needs an active, non-banned, non-deleted profile, a current canonical assignment to one of seven academic roles, `profiles.read`, and exact equality between their profile department and the project's department. The seven roles are `student`, `regular_student`, `freshman`, `class_representative`, `professor`, `lecturer`, and `teaching_assistant`. Multi-role users qualify only through a current permitted role. Direct authenticated INSERT, UPDATE, and DELETE are suspended until a separately designed trusted administration workflow exists.

This is a Level 4 authorization change in University. No other university management table, S1 registration, S2 grade-entry contract, role definition, or permission grant was changed. Earlier uncommitted Digital ID, Support, route, widget, and documentation work was preserved. No production database was contacted.

## Root cause and effective policies before the migration

`20260928170000_rls_database_authorization.sql` granted authenticated SELECT, INSERT, UPDATE, and DELETE on projects. Its permissive `department_projects_read_scope FOR SELECT` allowed the actor's department **or** `can_manage_department(project.department_id)` without a qualifying role or `profiles.read` test. Its permissive `department_projects_manage_scope FOR ALL` also contributed to SELECT with OR semantics, so narrowing only the read policy would have left a management bypass.

`20260929205234_complete_database_hardening.sql` later added the restrictive `department_projects_account_boundary FOR ALL`, which uses `is_active_university_member()`. That boundary already rejected inactive, banned, deleted, unassigned, and guest/parent/recruiter-only accounts. It did not exclude alumni or managers. Later canonical `has_permission` hardening remained in force. No subsequent projects policy or grant was found before this migration.

## Implementation and final effective contract

**Forward migration:** `supabase/migrations/20261008215629_restrict_department_project_reads.sql`. It drops both old permissive project policies, revokes direct INSERT/UPDATE/DELETE from `PUBLIC`, `anon`, and `authenticated`, removes anonymous SELECT, retains authenticated SELECT, and creates one permissive SELECT policy. The existing restrictive account boundary stays in place. Historical migrations were not edited.

The new `department_projects_read_scope` requires `auth.uid()`, the existing `public.has_permission('profiles.read')` helper, and a row matching the caller's profile department plus a current active `user_roles`/`role_definitions` assignment to one of the seven roles. The assignment must have `granted_at <= now()` and no expiry or `expires_at > now()`. It never uses `profiles.roles`, a client-supplied role, or a client-supplied department as authority. The restrictive boundary and canonical permission helper enforce profile activation/deletion and valid grants. No new SECURITY DEFINER helper or permission code was added.

Live catalog inspection on the isolated local database showed only:

| Policy | Command | Type |
|---|---|---|
| `department_projects_read_scope` | SELECT | PERMISSIVE, exact academic department scope |
| `department_projects_account_boundary` | ALL | RESTRICTIVE, active university identity boundary |

Authenticated clients have SELECT and no INSERT, UPDATE, or DELETE table or column grants. Anonymous clients have no project table grant. RLS is enabled and forced. A scan of local view and function definitions found no alternate projects view or SECURITY DEFINER RPC. `postgres` and `service_role` retain their expected privileged grants; service-role credentials must remain server-only.

## Before/after access matrix

| Actor and operation | Before | After |
|---|---|---|
| Current permitted academic role with `profiles.read`, same department | SELECT | SELECT |
| Same college, different department | Manager could SELECT; ordinary academic user denied | Denied for every client role |
| Different college | University manager could SELECT; ordinary academic user denied | Denied for every client role |
| Guest, parent, recruiter only | Denied by restrictive account boundary | Denied |
| Alumni in same department | SELECT if active member | Denied |
| Leadership/manager only | Could SELECT managed projects and directly write | SELECT and direct writes denied |
| Manager with separate valid permitted academic role | Could SELECT management scope | SELECT only in exact profile department; direct writes denied |
| Expired, future-dated, inactive, revoked or absent canonical role | Denied by existing account checks where applicable | Denied |
| Inactive, banned, deleted profile or missing department | Denied by account boundary or no match | Denied |
| Anonymous | Denied | Denied |
| Student or manager direct INSERT/UPDATE/DELETE | Manager writes allowed by table grant and `FOR ALL` policy | Denied at SQL grant boundary |

An arbitrary project ID or department filter cannot widen RLS. The policy compares each row with the department on the authenticated profile. The Flutter repository's department filter is a query optimization and presentation choice, not the security boundary.

## Isolated local validation

The initial replay used cached Supabase CLI `2.118.0`; finalization reran the checks with cached CLI `2.119.0`. An isolated copy of `supabase/config.toml`, migrations, tests, and seed was created at `/tmp/horus_dept_projects_p1_validation_20261009`. Its unique project ID is `HorusDeptProjectsP1Validation20261009`; ports were changed to the `5832x` range. Before startup, those ports were unbound and no container or volume matched that project ID. Existing stopped `Web` and Horus validation projects were left untouched. Only the new project's database service was started through Podman; startup replayed every migration from `001_reset.sql` through the new migration. No reset command was used. Supabase status and the running container name/port independently confirmed the local database at `127.0.0.1:58322/postgres` before tests. The local migration list showed version `20261008215629` applied.

| Check | Actual result |
|---|---|
| New projects pgTAP file, under `SET LOCAL ROLE authenticated`/`anon` with JWT subject fixtures | **54/54 passed.** Seven allowed roles; exact department; same-college and cross-college denial; external/alumni, absent/expired/future/inactive/revoked roles; inactive/banned/deleted profiles; missing department; mixed roles; direct-ID reads; DML denial for student, manager, and anon; account boundary; unrelated notifications RLS. |
| Complete `supabase test db --local` suite | **13 files, 555 tests passed**, including existing S1, S2, storage, profile, guest, and Phase 4 RLS tests. |
| Live `pg_policies`, table/column grants, RLS flags | Confirmed only the two policies above; authenticated SELECT only; anon denied; RLS enabled and forced. |
| `supabase db lint --local --fail-on error` | Passed: no schema errors. |
| Local `verify_role_route_matrix.py` | Passed: 21 roles × 52 protected routes, 30 permissions, and all GoRouter paths classified. The unchanged verifier and current route files were copied to the isolated project so its local-only SQL queries targeted the correct database. |
| Focused Flutter route/auth/repository tests | Passed, 29 tests in the initial RLS validation; 38 tests passed on finalization rerun. |
| Full Flutter tests | Passed, 327 tests in the initial RLS validation; 329 tests passed on finalization rerun. |
| Dart format verification, `flutter analyze`, `dart run custom_lint` | Passed; no analysis or lint issues. |
| `flutter build web --release`, `flutter build apk --debug`, `flutter build linux --debug` | All passed. |
| `git diff --check` | Passed. |

The first focused pgTAP attempt exposed an invalid expired-role fixture (`expires_at` before `granted_at`), which was corrected. A full-suite attempt used an older temporary copy of that fixture; syncing the corrected file produced the final 555-test pass. These fixture errors did not require weakening the migration or tests.

## Flutter alignment

`/specialization-projects` and its University entry use the seven approved roles, `profiles.read`, and profile department context. The destination checks eligibility before it watches the projects provider. That provider rechecks live auth and keys cached rows by user ID and department ID; tests switch accounts and revoke permissions to verify old rows are not reused. The screen retains its existing no-department/denied empty state, loading, empty-result, error, and retry paths. There is no Specialization Projects entry in Profile / More.

The earlier Digital ID and informational Support fixes were kept. Flutter authorization remains a navigation and fetch guard; the database policy is authoritative for every direct ID and arbitrary filter request.

## Remaining bypass review and deployment

No client-accessible alternate view or project RPC was found in the replayed schema. The remaining privileged routes are `postgres` and `service_role`, which bypass client RLS by design; their credentials must never enter the app. Future views, functions, and administration workflows must be reviewed against this read rule. The local test does not establish production deployment state or device end-to-end behavior.

Before production deployment, review the migration in order, confirm any existing direct project administration clients are disabled or migrated to a later trusted workflow, take the approved schema/data backup, and run the migration through the normal controlled rollout. Verify policies and grants after deployment with authorized and denied identities. If a rollout fails, prefer a forward corrective migration that preserves academic-only reads and suspended direct writes; do not restore the broad `FOR ALL` management policy or reset production as a quick rollback. Git finalization is separate from production deployment; this report does not claim that the migration has been deployed or merged.
