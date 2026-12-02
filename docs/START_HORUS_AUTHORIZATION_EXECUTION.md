# HORUS — NEW ACADEMIC AUTHORIZATION SYSTEM

> **Corrected readable edition** — 2026-11-10. This file replaces the previous
> `START_HORUS_AUTHORIZATION_EXECUTION.md` text without changing authorization scope.
> To install, extract the contents of the accompanying ZIP **directly** into
> `/home/axe/Documents/app/Horus/docs/authorization/`.
> The ZIP has no extra enclosing directory. Preserve/compare existing local files
> before replacing them. The execution starts only when Codex runs in that repository.

## Codex implementation directive | 2026-11-10 | H13-00–H13-21 | UI/UX expansion 2026-11-10

### Authorization to begin

The owner has **now expressly authorized starting implementation** of HORUS's new
academic/administrative authorization system. This supersedes the earlier instruction to wait for
complete V4 modernization **only for starting this new authorization project**. It does NOT authorize
elevated institutional privileges, live deployment, hosted Supabase mutations, permission activation
without evidence, package installations, Git commits, or overwriting prior work.

Use `/home/axe/Documents/app/Horus` as the repository root. The following files from this package should
be accessible at `docs/authorization/` (or reconcile with their existing canonical copies rather than
duplicating them):

- `specs/HORUS_ACADEMIC_AUTHORIZATION_V1_3_IMPLEMENTATION_READY.md`
- `specs/HORUS_ACADEMIC_AUTHORIZATION_V1_3_1_EXTENDED_RESOURCE_ROLES_DRAFT.md`
- `specs/V13_NORMATIVE_ADDENDUM.md`
- `registers/PERMISSION_POLICY_MATRIX_443.csv`
- `registers/TITLE_NORMALIZATION_MATRIX_140.csv`
- `registers/LEGACY_PERMISSION_CROSSWALK_30.csv`
- `registers/PERMISSION_TEST_REQUIREMENTS_1772.csv`
- `registers/AUTHORITY_DECISION_REGISTER.csv`
- `registers/PERMISSION_TEMPLATE_PROPOSALS.csv`
- `registers/HORUS_RESOURCE_LOCAL_ROLES_48_CANDIDATES.csv`
- `registers/HORUS_AUTHORIZATION_UI_PERMISSION_COVERAGE_443_PLUS_CANDIDATES.csv`
- `AUTHORIZATION_UI_UX_IMPLEMENTATION_CONTRACT.md` **(mandatory: complete current-screen audit,
  missing-screen implementation and UX modernization)**

**Mandatory precedence:** current explicit user instructions > repository `AGENTS.md` / applicable
`docs/ai/` and safe platform constraints > current V1.3.1 resource-role addendum (proposal status
respected) > V1.3 normative addendum and 443-key policy register > older source prose > examples. If
these conflict, preserve security and log an authority decision. **Riverpod 3 ONLY**, regardless of
historical BLoC/Cubit suggestions. Keep GoRouter, Slang, Material 3, Flutter/Dart, Supabase
Auth/PostgreSQL/RLS/RPC/Storage/Realtime, typed repositories, feature-first pragmatic Clean Architecture
and constructor/provider injection.

### 0. Concurrent-work safety and checkpoint

1. Read `AGENTS.md`, relevant nested agent rules, `docs/ai/` security/authorization/architecture rules,
   the canonical task tracker (`planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md`), and
   `docs/audits/preauth_architecture/RUN_STATE.json`.
2. The existing V4 W04 effort is INCOMPLETE. Preserve its latest verified 1,056-test snapshot and later
   in-flight route-owner experiment, with their exact verified/unverified boundaries. **Do not mark V4
   complete.** Ensure no other Codex process writes the same source tree simultaneously. Stop/pause V4
   execution safely while starting authorization. Preserve all uncommitted changes and active project
   state. Do not reset, clean, stash, switch branches, or create a risky worktree over uncommitted
   changes without first verifying and obtaining any required approval.
3. Capture working tree, branch, HEAD, current database migration chain and permission-related paths.
   Reuse protected snapshots; create minimally scoped new backups without overwriting prior snapshots.
4. Keep the canonical Markdown tracker as the **sole task-status authority**. Insert a distinct
   authorization program namespace `AUTH-H13-*` in that tracker, preserving V4 tasks. Audit evidence may
   be in `docs/audits/academic_authorization/` but must not be a competing task register.
5. Document current security behavior, legacy role/permission tables, all current RLS, RPCs, Storage and
   Realtime checks, authorized app screens/actions/routes and existing negative tests. Do not change
   compliant functionality merely to match examples.

### 0A. NEW OWNER REQUIREMENT — implement missing screens and modernize existing screens

The owner has now explicitly authorized **complete auditing and improvement of the current HORUS screen
system** plus **implementation of all genuinely missing screens/dialogs/controls required for approved
academic authorization workflows**. This is an implementation directive, not a design-only proposal.

Read and execute **all** requirements in `AUTHORIZATION_UI_UX_IMPLEMENTATION_CONTRACT.md`. Audit every
existing active page, route, tab, sheet, modal, embedded view, control, data action, and appropriate
shared component. Build an evidence-based screen/action/permission/backend map; document any missing
route or workflow; improve current UI quality, structure, responsiveness, accessibility, RTL/LTR,
light/dark, navigation, error/empty/loading states and state isolation. Implement justified missing
screens and fix real defects **in source with tests**. New UI flows must remain inactive/deny-safe if
underlying institutional authority is unresolved. Do not add a page for every permission key or create
placeholders and duplicate primary navigation. Use the latest live HORUS design system and navigation
requirements, not superseded historic tab layouts.

This expands authority to improve existing screens throughout the app, but **not** to invent unrelated
product features, independently activate reserved powers, replace the design identity, or weaken server
security. UI-only screens cannot claim backend enforcement. Preserve all V4 messaging/privacy and scoped
lifecycle corrections; pause concurrent V4 modification while this program owns the repository. Create
unique `AUTH-H13-UI-*` tasks only in the canonical Markdown tracker and keep derived screen matrices as
evidence, not a competing tracker.

### 1. Policy-model boundaries — non-negotiable

- There are **140 proposed bilingual institutional title/display labels**. These are not 140 security
  super-roles. Model `academic_rank`, employment/status, appointment/office, portfolio, council seat,
  program/department/teaching assignment and actual resource relationships as distinct dimensions.
- The V1.3 baseline contains **443 proposed canonical permission keys in 28 domains**; inspect,
  deduplicate and reconcile every key against existing behavior. The **10 post/group candidate
  additions** and **48 proposed resource-local roles** in V1.3.1, and additional illustrative keys, are
  DRAFT/INACTIVE until exact scope, legal authority, key coverage and risk are approved. Do not
  auto-activate or derive rights from role names.
- Institutional permission, an individual scoped grant, an operational assignment, and a resource-local
  membership/role are independent authorities. Exact resource IDs, real ancestry, current scope, status,
  time/expiry, approval provenance and hard denial must be verified SERVER-SIDE at each sensitive
  operation. No cross-faculty widening or self-promotion; `P1/P2*` are classification hints, not rights.
- User-editable JWT `user_metadata`, client-provided effective permissions, display labels and route
  visibility are never authoritative. Do not expose `service_role` or secret keys to Flutter. Keep
  technical/IT/security administrator ranks and the separate security application wholly out of academic
  authorization.
- Unknown source of institutional authority = `AUTHORITY_UNVERIFIED`, enforce deny/inactive. Appointment
  alone, Dean title alone, a permission-template proposal, a granted request without a valid issued
  grant, and council chair title alone DO NOT authorize a reserved action.
- Highest-risk operations: grade approval/publication/correction, official faculty/university
  announcements, sensitive documents, financial/appeal/council decisions, appointment changes, and new
  delegated grants. Enforce independent authorizer and separation of duties where specified. Do not
  auto-grant Dean blanket university authority or message/note inspection.
- Existing behavior must remain protected during shadow migration. Never replace safe current RLS with
  permissive policies or silently migrate broad legacy keys into every new child permission.

### 2. Dependency-driven implementation — execute code, not only reports

Execute the existing **H13-00 through H13-21 work-package DAG** from V1.3 Section 16.13, with the
following bounded checkpoints. Keep moving after each verified step and stop only for actual
blockers/approvals.

**H13-00 / H13-01 — Baseline, complete screen inventory and canonical catalog.** Inspect the live
repository and database in a read-only/local manner. Map all 140 titles, 443 keys, 28 domains, 30 legacy
crosswalk codes, 10 proposed keys and 48 resource-role candidates against the actual schema and routes.
Enumerate all existing screens/controls and identify missing approved journeys, interaction failures,
adaptive/a11y/localization gaps and the canonical navigation/design system; record the screen/action map
from the UI contract. Validate machine-readable uniqueness and `AUTHORITY_DECISION_REGISTER.csv`. Assign
verified vs blocked vs not-applicable statuses for individual authorities. Do not claim external
university statute approval.

**H13-02 / H13-03 — Authority provenance and normalization.** Implement or adapt typed definitions and
source-backed authority metadata, with disabled/inactive defaults for unverified appointments and
reserved powers. Record actual actor, resource, office term and approval source. Add tests for
title-only denial and independent overlapping appointments.

**H13-04 / H13-05 — Local additive database and evaluator.** Implement schema/migrations locally only:
definitions, explicit scoped grants, limited delegations, resource-local assignments where approved
structurally, request/approval revisions, audit/events, expiry and idempotency constraints. Match live
naming and types before creating objects. Enforce safe RLS and minimal execution grants. Build one
authoritative, testable server-side capability resolver with exact action + resource + current real
membership/assignment + status + time + hard denial. Prefer SECURITY INVOKER; narrowly justify
restricted private SECURITY DEFINER helpers only when unavoidable, with explicitly controlled EXECUTE
and search path. Verify current Supabase/Postgres SDK/CLI documentation and local tool versions before
commands.

**H13-06 — Exact action policy and shadow mapping.** Map all 443 keys and each legacy permission to real
action and data endpoints; run the new evaluator in shadow/read-only comparison before cutover. Unknown
mappings deny, never broaden. Add positive and negative SQL/pgTAP/RPC scenarios including cross-faculty,
anonymous, expired, revoked, impersonated and wrong-resource attempts.

**H13-07–H13-09 — Templates, temporary grants, requests and issuance.** Implement versioned templates
(proposals are not entitlements), bounded duration, renewal as new approval, suspension/revoke,
independent reviewers, approval/SoD checks, idempotent atomic issuance plus audit, grant provenance,
precise scope and expiry. Pending/approved requests alone never confer access.

**H13-10–H13-15 — Complete UI and protected domain flows.** Implement all justified missing
permission-management screens and complete approved UI journeys, improve existing permission-bearing app
screens, and integrate Dean Faculty Access Manager into EXISTING university/faculty management area (not
another primary navigation destination), with members, permissions, delegations, approval inbox, audit
and access preview. Implement course/TA/student/advisor and announcements/posts/groups workflows
according to exact approved keys, membership and audience revisions. Preserve private chat isolation.
Cover university-reserved decisions, SoD, acting/handover and side-effect-free access simulation; leave
unapproved authority workflows inactive.

**H13-16–H13-18 — Full existing-screen modernization, Flutter lifecycle/drafts/UX.** Perform the
cross-app active-screen audit and UX modernization described in the UI contract; implement
account-scoped encrypted private drafts only where specified with safe local storage available or
separately approved; never persist secret notes in plaintext. One canonical auth/capability
provider/repository with Riverpod 3; GoRouter guards cannot replace backend checks. Slang
Arabic/English, RTL/LTR, phone/tablet/desktop, light/dark, keyboard/accessible UI; no duplicate
destinations. Preserve V4 account-switch, stale async, route-owner and upload security repairs.

**H13-19–H13-21 — Controlled migration, audit, acceptance.** Versioned backfill/feature flags,
deny-first shadow comparison, rollback/disable, local migration replay and pgTAP,
RPC/RLS/Storage/Realtime tests, UI/widget/integration and idempotency/race tests. Use the 1,772
generated per-key scenarios as a coverage input, not proof of passing tests. No production cutover,
hosted changes, commit/push or deployment without separate explicit authorization. Provide actual test
results and unresolved authority decisions.

### 3. First executable batch — start immediately

Do not defer all implementation until V4 global gates close. First perform H13-00/01 safety and
compatibility reconciliation, then in the **same eligible session** begin H13-02/03 and the first safe
H13-04 local additive schema + negative tests where the existing repository makes the scope unambiguous.
If an authority decision is missing, keep that **specific** capability disabled and continue other
independent safe work. Do not create test-only policies that silently become active grants.

Produce concrete source changes and focused tests as soon as safe. Do not stop after a plan/status
document or after one implementation subtask. Before altering RLS of existing tables or performing
backfill, demonstrate compatibility/deny coverage on the local stack and preserve a reversible migration
path.

### 3A. UI implementation cannot be skipped or reported as mockups

At every implementation checkpoint, report (a) **existing active screens inventoried**, (b) **existing
screens reviewed**, (c) **current screens fixed and verified**, (d) **missing approved screens
implemented and verified**, (e) **remaining broken or missing screens**, (f) **blocked/unapproved
screens**, (g) **routes and controls with exact permission and backend mapping**, and (h) tests for
phone/tablet/desktop, RTL/LTR, theme, 200% text, keyboard/semantics and lifecycle/privacy. Do not invent
percentages or mark a screen done when its UI is only rendered without an authorized functioning action.
Perform actual UX/source improvements while authorization work proceeds; not only at the end.

### 4. Quality/verification — every source batch

Red/green behavior tests for actual failures; `dart format`, Flutter analyze, custom lint, relevant
Flutter tests; local migration replay, database constraints, RLS/pgTAP and RPC tests, SQL
syntax/security advisors where available, relevant Web/Android builds. Never weaken existing assertions,
bypass auth in fixtures, or claim hosted security enforcement from mock HTTP tests. Account A cannot
see/use B's notes, grants, files, chats, drafts or grade actions. Revocation/expiry and role/scope
changes must apply at next server request. Verify race, same-account refresh, duplicate requests, denied
requests, idempotency and logout. Track exact CLI commands, exit codes, source hashes and remaining
proof.

### 5. Single status authority and reporting

At each checkpoint update existing `planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md` using unique
`AUTH-H13-XX` IDs with `PLANNED`, `IN_PROGRESS`, `VERIFIED_DONE`, `BLOCKED_APPROVAL` or clearly grounded
equivalent statuses; never create competing live status trackers. Evidence goes in
`docs/audits/academic_authorization/` with actor/action/resource/decision mapping, source and test
paths, scope and known limitations. Persist an authorization resume pointer without overwriting the
separate V4 checkpoint.

Report: completed H13 work packages; code paths changed; screens audited/modernized/newly added and
their exact route/action tests; exact test results; how many 140 title labels reconciled and how many
443 keys and 28 domains mapped, tested, blocked or inactive; 10 and 48 candidates kept pending vs
approved; local schema/RLS state; unresolved institutional decisions; next safe actionable task. **Never
infer a completion percentage from test totals.**

### 6. Tool/approval boundaries

Use ANY relevant already-installed and authorized skill, including Supabase, code-security, test-guard,
clean-code-guard and Flutter skills; read instructions before use. New skill/tool/dependency
installations need separate explicit approval. No hosted Supabase writes, service-role exposure, Git
commit/push/merge/rebase, branch switch that risks dirty work, version bump, package install, production
migration, or deployment without separate explicit approval. Honor automatic safety review rejections.
Record the blocker, pursue other safe tasks, and never bypass reviews.

**Start now. First H13-00/H13-01 including the full current-screen inventory and missing approved UX
journeys. Then immediately implement the first safe local authorization schema/domain/test task and, as
verified backend contracts permit, the required new screens and upgrades to existing screens. Apply the
companion UI/UX contract through H13-21. Preserve V4 in a truthful paused state.**
