# HORUS — Scoped Academic Permissions and App Continuity (Revision 1.2)

**Status:** Implementation roadmap; NOT a claim that all permissions exist or are deployed. This branch includes a focused navigation-restoration patch. Academic/administrative grants remain pending schema/RPC/RLS implementation and local verification.

## Product decisions

- Present four recognizable workspaces: Faculty Dean, Instructor (Professor/Lecturer), Teaching Assistant, Student. Preserve all existing official/specialty/council/administrative appointments; **do not reduce the underlying title catalog to four roles**.
- A title is display/appointment metadata, never an authorization inheritance rule.
- Authorization sources: verified ownership/membership; active assigned course/section/case policy; explicit scoped grants; verified reserved institutional authority.
- The Faculty Dean may grant **delegable faculty operational permissions** to eligible doctors/teaching assistants/staff within their faculty only, subject to policy and authority provenance. The Dean has no global private-message access, automatic grade approval, university cross-faculty power or unrestricted grant picker.
- Backend authenticated RLS/RPC/Storage/Realtime is authoritative; Flutter capability projections may only inform UI.

## Core user stories

1. **Dean grants faculty post creation:** Dean selects Instructor/TA → chooses eligible `posts.create` → faculty/department/course audience → expiry/reason → independent approval where needed → atomic grant → auditable notification. The grantee can create a scoped social post; official announcements separately require `announcements.publish`.
2. **Dean grants course content management:** Dean chooses `courses.offering.update`, `courses.materials.create/update/publish` or a narrower course/section action, never unbounded `courses.manage`; request is verified against actual course assignment and faculty.
3. **Dean grants groups:** Official course groups require `groups.course.create/manage_members/archive` candidate keys; study groups use ownership/membership. A group moderator cannot read unrelated direct-message history.
4. **Instructor workflow:** Assigned course offerings provide only approved course tasks, lectures, attendance and grades; publish final results through independent approval. No assumed faculty announcement right.
5. **Teaching assistant workflow:** Assigned sections and permitted practical/attendance/assessment operations. Scoped grants may add posts, announcements, course groups or selected course edits.
6. **Student workflow:** Self-records, enrollment, submissions, approved discussions, personal study/project groups, comments and reactions, and participant-only messages.

## Permission taxonomy

Retain the attached `HORUS_ACADEMIC_ADMIN_AUTHORIZATION_IMPLEMENTATION_MASTER.md` baseline with **140 nominal display labels, 28 domains and 443 baseline permission keys**. Reconcile rather than overwrite old keys. Areas: governance, faculty, department, programs/regulations, courses/materials, admissions, scheduling, attendance, assignments/quizzes, exams, grades, student affairs, graduation, personnel, projects, messaging, announcements, documents/notes, calendar/notifications, research, quality, clinical/lab, finance, services, complaints, councils, access governance and analytics.

Candidate additional keys to review (NOT active): `posts.create`, `posts.edit_own`, `posts.delete_own`, `posts.moderate_scoped`, `groups.study.create`, `groups.study.manage_members`, `groups.course.create`, `groups.course.manage_members`, `groups.course.archive`, `groups.academic.moderate`. `posts.create` already exists as a legacy code; avoid creating duplicates when seeding the new registry. Current `groups.manage` is a legacy broad key and needs a controlled migration. The raw arithmetic is 443 + 10 = 453 candidates, subject to deduplication/approval.

## Dean's Permission Management UI

Place **Permission Management** under the existing University/Faculty area (not another navigation destination). Screens: Members; Active Grants; Delegations; Approvals; History; Access Preview. Grant/revoke forms must specify beneficiary, verified faculty, applicable resource, action, reason, validity period, risk, origin authority, separation-of-duties result, approved state and preview of additional effective rights. Supply Arabic/English via Slang, RTL/LTR, light/dark, adaptive Material 3, and accessible errors/loading/empty states. Never make UI buttons function without secure backend enforcement.

## Database/security migration

1. Inventory `role_definitions`, `user_roles`, `permissions`, `role_permissions`, related RLS/RPC and app gates; map old code to exact resource-scoped key.
2. Model official appointments, active course/section relationships, authority sources, permission definitions, grants, bounded delegations, independent approvals and immutable audit events.
3. Implement scoped, server-authenticated issue/revoke/simulate APIs with no self-grant and no expansion beyond delegator bounds; concurrent revoke/grant must fail closed.
4. Protect posts, announcements, groups, course edits, Storage and Realtime at server boundary, and test each allowed/denied faculty/department/course/section identity.
5. Backfill only verified assignments and authorized grants; do not auto-activate roles from rank/title.
6. Keep sensitive grades, examinations, finance, complaints and reserved decisions under their own authority and independent approval.
7. No hosted Supabase modifications or production migration as part of this document.

## Navigation/app restart behavior

The branch enables restoration IDs for MaterialApp.router, GoRouter, authenticated ShellRoute(s) and StatefulShellRoute. It also prevents auth refresh from redirecting an existing protected route to /splash and shows a blocking progress surface until the identity is revalidated. This addresses one **possible** route-reset mechanism; it does not stop Android from legitimately killing an inactive process or prove the specific device issue is resolved.

Required device verification: switch apps and return; background 2+ minutes; Android 'Don't keep activities'; process-death restoration; nested course and conversation routes; role expiry; sign-out/account switching; unauthorized restored deep links. Collect `adb logcat` and Flutter traces when any step restarts or crashes. Preserve unsent drafts with explicit safe storage where needed.

## Acceptance and exclusions

- 4 principal workspaces operational and all other approved title/assignment types still represented.
- Posts, announcements, course updates and group creation are separately permissioned at DB and UI boundaries.
- Dean can issue and revoke valid **faculty-scoped** instructor/TA grants; cannot self-grant, exceed authority, or grant reserved decisions.
- Passing positive/negative pgTAP, Flutter auth/router, widget and real-device integration checks is mandatory before claiming completion.
- The separate technical/security administrator app remains entirely out of scope.
- **Current progress:** navigation-restoration source changes proposed; entire authorization migration and Dean UI remain **NOT IMPLEMENTED**. Do not mark their checklist boxes done until real code/tests prove them.

---

## Revision 1.2 — eight operational modules

**Specification status:** Proposed, NOT implemented. Preserve all 140 nominal labels, 28 domains, original 443 permission keys and 10 previously proposed posts/groups keys. These eight features are separate operational contracts, NOT eight new superroles or automatic grants.

### 1. Permission templates (AUTH-12.01)

Versioned candidate bundles for instructor course delivery, TA section delivery, faculty social posting, approved official announcements, official course group management, department operations, academic advising and student self-service policy. Every template item has a canonical permission key, eligible assignment, bounded resource scope, authority source, approval requirement and maximal term. Templates are proposals, not entitlements. Granting requires verifying recipient eligibility, specific resource, Dean's grantable allowlist and independent approval where necessary. Template changes must not change already-issued grants. Bulk templates must validate each beneficiary independently and never include an unrestricted grant-all option.

### 2. Temporary permissions (AUTH-12.02)

A scoped grant has server-side UTC validity from/start and strictly-before end, explicit authority provenance, beneficiary, exact action and resource, optional parent delegation, purpose, approval and audit trail. Choose bounded periods such as one session, one day, one week or through academic term, only within verified per-key policies. Revocation, expiry, suspension or termination of a required appointment/delegation blocks the NEXT server-side operation even when the UI is offline or realtime has not arrived. Renewal requires a new reviewable decision, not untracked extending of an expired row. Preserve historical grant events.

### 3. Request a permission (AUTH-12.03)

Instructor, TA and other eligible people may request a precise capability or template for faculty/department/course/section with reason and requested duration. The server resolves the competent reviewer from official authority; user-supplied dean/faculty data cannot override that. Request states: Draft, Submitted, Needs Information, Under Review, Approved, Rejected, Withdrawn and Expired. An APPROVED request is NOT a usable permission until an atomic issue transaction checks current eligibility, scope, time, conflicts and source approval and creates an auditable grant. Block self-approval, duplicate open requests, replayed issuance and privilege widening. Notify requesters and reviewers with privacy-safe localized summaries only.

### 4. Audience management (AUTH-12.04)

Distinguish social posts from official announcements, and content authorship from publication rights. Allowed recipient scopes: own profile, selected members, study group, course offering, section, department, faculty, and university-wide ONLY with separately verified institutional authority. Validate each audience resource ancestry and viewer membership on server. A social posts permission cannot become official announcement publishing by setting an announcement type or forged sender name. Official publish approval binds the CONTENT revision, AUDIENCE revision, scope and time window; widening or changing either revision requires new approval. Maintain publication recipient snapshots for audit/delivery without granting permanent future reads. Recheck scheduled delivery and Storage/Realtime permissions.

### 5. Conflict of interest / separation of duties (AUTH-12.05)

A versioned, verified conflict rules registry applies to individual transactions regardless of the user's many titles. Block self-approval of grants, high-risk grade correction, scholarship/refund, independent appeals and other reserved operations. Council chair cannot independently adopt a council resolution; confirm eligibility, quorum, votes and abstentions. If formal academic policy demands independent approval of an official announcement, do not allow its author to approve it. Re-evaluate conflicts at final commit, not only the initial UI preview. Store minimal restricted conflict evidence; denial reasons cannot expose another person's private relationship.

### 6. Business continuity and succession (AUTH-12.06)

Separate office mandate, personal delegation, resource assignment and pending business cases. On Dean, Head, Instructor or TA departure/leave/suspension, show impact, obtain verified acting/successor appointment and issue NEW bounded permissions. Transfer only authorized operational cases and queues; preserve original authorship, decisions, grade history and audit. Never migrate predecessor's personal grants, notes, private messages or sensitive drafts into successor account. An orphaned reserved approval remains blocked until a qualified decision maker exists. Revalidate any queued or scheduled action immediately before execution.

### 7. Permission simulation / Access Preview (AUTH-12.07)

Read-only What-If view of Before/After effective permissions for a beneficiary and precisely scoped resources. Deans can simulate staff within their competent faculty; users can inspect their own permissions. Run the SAME server-side access evaluator with writes disabled; check active assignment, grant/delegation ancestry, timeframe, conflict rules, approval need, audience and real resource ancestry. Return allowed/denied/requires-review/future/conditional with safely redacted explanations. A simulation is NOT a grant/approval/token, and real issuance repeats all checks transactionally so a stale preview cannot escalate.

### 8. Secure unsent drafts (AUTH-12.08)

Draftable screens: ordinary posts, announcements, materials/assignments, projects/tasks, message composers, academic notes and access requests, according to actual existing features. Separate unsent/local draft from submitted/cloud state. Save drafts in an approved encrypted local store or platform secure storage with account+domain+resource+composer+schema isolation; DO NOT write private chat/student cases into plaintext SharedPreferences, logs or notifications. On resume/process recreation, revalidate session and resource membership then offer restore/discard; never auto-send. Keep unsent draft through network failure and clear only after idempotent confirmed server commit. Handle stale attachments, cross-device conflicts, retention limits, quota, encryption errors and account switch/logout cleanup. Cross-device sync requires separate explicit design approval.

### Architecture, UX, testing and rollout

Reuse existing Faculty Access Management within University/Faculty (no new main tab), with Template Library, Requests, Active/Expiring Grants, Approvals, Audience Preview, Conflicts, Handover, Access Simulation, and current-user Drafts under Profile/More. Keep instructor/TA/student journeys accessible from their existing screens. Material 3 adaptive layouts, Slang ar/en, RTL/LTR, light/dark, Back, loading/error/empty and accessible status states. Maintain one authoritative server permission engine enforced by Supabase RLS, RPC, Storage and Realtime; client capability projections only guide UI and must be invalidated when necessary. Follow ongoing BLoC/Cubit migration without duplicating sources of authority.

Candidate server models, after inspecting existing schema: versioned permission_templates/items, scoped permission_grants, permission_requests/decisions, policy-bound audience/publication revisions, conflict rule versions/decisions, acting/handover events and immutable audit records; owner-isolated DraftRepository for client persistence. No hosted Supabase changes, role assignment mutations, production deployment or release before explicit authorization and verified local tests.

**Acceptance checklist** (all pending until implemented and tested):
- [ ] AUTH-12.01 Template library, eligibility, immutable versions, no auto-grants
- [ ] AUTH-12.02 Temporary grants, expiry, renew, revoke, delegated ancestry
- [ ] AUTH-12.03 Requests, independent review, atomic issuance and notifications
- [ ] AUTH-12.04 Scoped posts, official announcements and revision-bound audience
- [ ] AUTH-12.05 Protected conflict/SoD policies across grades, access, appeals, finance, councils
- [ ] AUTH-12.06 Acting appointments, audited handover and predecessor revocation
- [ ] AUTH-12.07 Read-only simulations using authoritative policy engine
- [ ] AUTH-12.08 Per-user encrypted draft persistence/recovery and safe cleanup
- [ ] AUTH-12.09 UI integration / localization / accessibility / responsive behavior
- [ ] AUTH-12.10 pgTAP/RLS/RPC/Storage/Realtime, Flutter and real-device tests
- [ ] AUTH-12.11 Controlled migration/backfill, secure rollback and documentation

**Critical end-to-end tests:** Dean grants TA one-week faculty social-post right with no official announcement right; TA requests limited group creation; revoked/expired authority denies direct RPC despite stale UI; approved content cannot be sent to widened audience; author cannot approve own sensitive decision; successor has no predecessor personal rights; student restores own unsent group message after process death but another account never sees it. Only real verified tests may close these items.
