# HORUS — Scoped Academic Permissions and App Continuity (Revision 1.1)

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
