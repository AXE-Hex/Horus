> **HORUS AUTHORIZATION V1.3.1 — ADDITIVE DRAFT, NOT APPROVED POLICIES**
>
> This document copies the complete historical v1.3 specification below and appends the proposed resource-role extension. It does **not** approve, activate, or deploy any right. **Riverpod 3 is mandatory**: historical lines mentioning BLoC/Cubit in the retained v1.3 document are superseded, and must NOT be implemented. The 140 institutional labels and 443 baseline permission keys remain unchanged. Resource roles are separate assignments scoped to concrete group/channel/project/club/event/committee resources. See the final addendum for details. Do not edit hosted Supabase without explicit authorization.

---

# HORUS — Academic & Administrative Authorization Transformation

**Canonical execution specification and implementation checklist**  
**Revision:** 1.3 | **Prepared:** 2026-11-01 | **Language:** English | **Status:** Proposed implementation baseline, not deployed  
**Domain:** Horus University academic and administrative workflows  
**Security model:** Nominal titles + explicit scoped permission grants + bounded delegation + contextual authorization + approval workflows  
**Out of scope:** Technical platform administration, security-operations administration, infrastructure privileges, the separately planned security administration application.

> **Primary instruction to Codex:** Implement this specification across the existing Horus repository, preserving currently functioning behavior, data, and project conventions. Treat this as the target architecture, not as proof that the checked-out repository already has the listed tables, roles, or permissions. First reconcile the actual repository and binding university regulations, then deliver incremental, tested changes with traceable evidence. **Do not silently assign unrestricted permissions or turn every listed title into a database security role.**

**Normative precedence:** Revision 1.3 appendices and machine-readable registers below supersede earlier *proposed* defaults if a conflict exists. Institutional-law/authority verification can only constrain or confirm activation; it cannot be assumed. All prior catalog entries and original negative test scenarios remain part of this document.

**Academic correction.** The [academic material and faculty timetable contracts](../ai/backend/AUTHORIZATION_RLS.md#academic-materials-and-faculty-timetables) control course file access, faculty timetable administration, and bounded delegation. Direct course materials are available to their verified academic audience upon committed folder creation and successful file validation. The separate file-draft and manual publication lifecycle is superseded. Current institutionally verified Dean appointments and explicit subordinate grants govern timetable writes in their exact scope.

## Quick navigation

0. Operational model (Revision 1.1) and eight additional capabilities (Revision 1.2: templates, temporary grants, requests, audiences, SoD, continuity, simulation, draft recovery)

1. Non-negotiable principles and boundaries
2. Source-of-truth discovery and decision register
3. Catalog model and all 140 proposed labels
4. Permission inventory (28 domains)
5. Authorization decision semantics and policy precedence
6. Appointment, delegation, and templates
7. Approval workflows and separation of duties
8. Data schema, RLS, RPC and API contracts
9. Flutter UX and application integration
10. Data migration and phased rollout
11. Test matrix, acceptance criteria, execution checklist
12. Risks, unresolved authority decisions, final reporting format

---

## 0. Revision 1.1 — operational model for Horus roles, posting, groups, course management and session continuity

**Status:** PROPOSED/UNVERIFIED. This section clarifies product behavior. It does not claim that the repository or hosted Supabase has implemented the changes. The 140 bilingual title labels, 28 domains and 443 proposed canonical keys later in this document remain the preserved baseline; the new candidate keys below are additional pending definitions, not live permissions.

### 0.1 Visible personas and all other appointments

The app presents four primary workspaces, **Faculty Dean**, **Instructor (Professor/Lecturer)**, **Teaching Assistant/Demonstrator**, and **Student**. These are navigation/persona groupings only, not super-roles. All other university/faculty leadership, department heads, administrative offices, registrar, academic advisors, quality officers, research appointments, student representative positions, council/committee memberships, postgraduate variants, clinical and laboratory assignments, and other labels in the 140-entry inventory remain supported as independent appointments, attributes or scoped assignments. A person can hold multiple simultaneous appointments without inheriting permissions across scopes.

- A **Dean** receives a faculty-scoped access-management workspace only when the recorded active appointment and separately verified delegation policy authorize it. The Dean cannot grant university reserved approvals, inspect private chats/notes, administer unrelated faculties, or edit grades without an authorized grade workflow.
- An **Instructor** may edit and deliver assigned course offerings, prepare lectures/materials, record attendance, create assignments/quizzes, and enter/release grades only where those operations are explicitly permitted for the active course and term. Faculty-wide announcements and social posts require a separate publishing grant.
- A **Teaching Assistant** may operate assigned sections, attendance, practical materials, discussions and permitted assessment tasks. The Dean may grant a separate post/group/course capability with a limited faculty, department, course or section scope and expiry; being a TA does not automatically imply posting or editing official course data.
- A **Student** may view own records, enroll in eligible offerings, submit work, interact with permitted feed posts, converse with authorized participants, and operate personal study/project groups under the owner/membership policy. Students must not use faculty publishing, grading or academic record administration.
- Others receive the nearest relevant workspace controls through **actual scoped capabilities**, not a separate app or a blanket technical-admin persona. The dedicated security/technical-administration product remains excluded.

### 0.2 Authorization source of truth and precedence

Effective access = authenticated active identity AND no overriding restriction AND one of: **(A)** validated self/ownership/active-membership relationship; **(B)** formally approved active resource assignment with an explicit policy-defined operational capability; **(C)** auditable explicit scoped grant; or **(D)** reserved-body authority established by verified council/appointment/decision evidence. A title by itself grants nothing. For every action the resource's true faculty, department, course offering, section, organization, term, case, team or conversation scope must be resolved server-side. Never trust client-provided role names, user IDs, faculty IDs, effective permissions or editable metadata.

Direct grants and appointment-based operational policies should be reflected in one effective-capability projection, but enforcement remains on server-side authenticated RPCs/RLS and relevant Storage/Realtime checks; Flutter visibility is advisory. Do not use P1–P5 classifications as a numerical role ordering. Independently validate risk, delegability, resource scope, data visibility, separation-of-duties, approver requirements and maximum duration.

### 0.3 Full feature permission groups

| Product feature | Required distinct operations and guard conditions |
|---|---|
| Course catalog/offering | View, propose/create approved offerings, edit draft vs approved fields, staff assignment, section/timetable, archive, faculty/term scoped; no retroactive curriculum edits |
| Course materials | Upload, edit own/assigned, review, publish, archive, attach to lecture or section; material visibility depends on enrollment and release window |
| Lecture and section schedules | Create, change, cancel, substitute, resolve room conflicts, approve, publish; notify affected parties with course, lecture/section, time and room |
| Attendance | View own or assigned, mark, correct, finalize, approve excuses, review warnings; each action limited to course/section and period |
| Assignments/quizzes | Create/edit/publish, grade, release feedback, extend deadline, submit/resubmit/attempt as enrolled student, audited reset after authorization |
| Exams/question bank | Plan and approve exam schedule, prepare/review/release paper, invigilate and report incidents, confidential question bank access separate and time-limited |
| Grades/transcripts | Enter, verify, approve, publish, lock, correction request/review/approve/apply, GPA calculation, student self-view; no unilateral final result change |
| Posts and announcements | Ordinary personal/course posts separate from official department/faculty announcements; create, edit own, delete own, attach media, comment, react, moderate assigned scope, approve and publish official announcements only after decision |
| Study/course/chat groups | Create personal study group, create official course group, invite/remove/approve membership, manage settings, moderate, close/archive, chat attachments; group ownership must not expose other private conversations |
| Messaging | Direct/group/project membership, send/reply/react/edit/delete/forward, attachments, receipt/typing privacy, participant-only search and realtime membership |
| Projects/tasks | Create own/assigned project, invite/remove team members, manage tasks, milestone/deliverable workflows and approvals, deadlines and notices |
| Calendar/notifications | Personal events and preferences, published academic schedules, source-backed reminders, scoped notification audiences |
| Student records/registration | Own profile, enroll/drop/withdraw, transfer/equivalency/override by authorized bodies, academic advising, warnings and progress |
| Councils/appointments | Appointment verification, member seats, agenda, vote/quorum, committee recommendations, decisions and signing, no chair-as-council shortcut |
| Personnel/finance/support | Appointment, HR, financial transaction/adjustment/refund, scholarships, housing, library, complaints and appeal case permissions independently scoped |
| Documents/research/quality/reports | Owner/assigned/shared visibility; restricted exports; postgraduate/research ethics and clinical work with approved specialist authority |
| Access governance | View own capability provenance, request grants, review, authorize, grant, delegate with bounds, suspend, revoke, inspect audit, simulate the resulting access |

Do not collapse operation pairs like `courses.offering.update` vs `courses.catalog.update`, `announcements.create` vs `announcements.publish`, `grades.enter` vs `grades.approve`, or `messages.group.edit_settings` vs `groups.course.manage_members`.

### 0.4 Candidate additions missing from the 443-key baseline

The legacy app already has `posts.create` and `groups.manage`; those two keys are transitional aliases/legacy feature checks, **not proof of a faculty-wide right**. The 443-key baseline includes announcement and messaging permissions but does not fully specify normal post editing and separate official-course/study group creation. Propose these **10 additional candidate keys**, giving **453 candidate keys only if all are accepted**; keep them inactive pending a schema/feature reconciliation:

| Candidate permission key | Allowed default scope / notes |
|---|---|
| `posts.create` | Authenticated allowed audience/course or separately delegated faculty scope; existing legacy key, now a catalog candidate |
| `posts.edit_own` | Own post before lock/removal; not others' official announcements |
| `posts.delete_own` | Own post with retention/moderation policy |
| `posts.moderate_scoped` | Specifically assigned feed/community; never all faculty messages |
| `groups.study.create` | Student self-service only under configurable membership/eligibility policy |
| `groups.study.manage_members` | Actual creator/appointed moderator, not other groups |
| `groups.course.create` | Active course assignment or explicit course-scoped delegated grant |
| `groups.course.manage_members` | Named official course group, assignment/explicit delegation |
| `groups.course.archive` | Named official group and retention rules |
| `groups.academic.moderate` | Named academic groups under bounded moderation grant |

Retain the 443 original keys without rewriting them. Every new key requires catalog metadata, scoped server enforcement, a migration/legacy crosswalk, denial tests, applicable UI controls and a deprecation strategy for broad legacy keys. **Never create a front-end-only granted permission.** The exact total must be recalculated after final key deduplication and reconciliation.

### 0.5 Dean permission management UX

Place **Permission Management** inside the existing University/Faculty management area, never as another bottom-navigation primary domain. The Dean sees **Members**, **Permission Grants**, **Delegations**, **Approval Inbox**, **Audit History**, and **Access Preview**. Faculty, department, course and section selection must reflect the Dean's approved faculty and any narrower limit. Display user name, canonical appointment(s), current eligible resource assignments, current permissions, grant provenance, expiry, pending approvals and risk/separation-of-duties alerts.

Grant flow: choose eligible instructor/TA/other authorized faculty staff → choose eligible feature domain → choose exact action (e.g. create course post, publish faculty announcement, manage official course group, upload materials, edit course offering) → choose faculty/department/course/section scope → choose duration, purpose and justification → simulate effective changes/conflicts → required review/approval → issue grant in authenticated atomic server transaction → notify grantee. Show only actions that this Dean can grant; disable restricted/unverified actions. No self-grant, no delegation to unrelated faculty, no unlimited end date for sensitive access. Revocation and suspension are effective at the server boundary immediately, logged and surfaced on next client refresh.

Example: AI Dean grants Teaching Assistant X `posts.create` for `faculty AI`, valid 2026-11-01 to 2026-12-31, with authority reference; X can create faculty posts inside that explicit audience only. Distinguish a delegated **social post** from an **official announcement**, which needs separate `announcements.publish` approval. If X also receives `groups.course.create` for course offering C, this does not allow changing C's curriculum or reading another course's grades.

### 0.6 App background/foreground, process recreation and data continuity

- Normal background/resume **MUST NOT** call `runApp` again, reset the provider container, sign out, reset GoRouter to `/splash`, re-run onboarding or clear the current active branch.
- Revalidate authentication and permissions without replacing a live route with splash. When identity is temporarily unresolved, keep the location but show a blocking loading surface; when finished deny/re-route if the session is invalid or the scope is revoked.
- Enable platform router restoration at `MaterialApp.router`, `GoRouter`, `StatefulShellRoute` and `ShellRoute` levels, including restorable branch navigators and URL/ID-based deep routes; don't rely on unserializable `state.extra` for essential route identity.
- Restore the current tab, nested path, and eligible view state after OS process recreation where supported; persist only non-sensitive user preferences and drafts using suitable safe storage. Never persist raw access tokens or authority snapshots as a client-side security source. For account switch/logout, invalidate prior user caches and deny reusing old route content.
- Distinguish three observations in QA: **(1)** process stays alive but UI resets, **(2)** Android killed the process and restored it, **(3)** app crashes/relaunches. Capture Android `adb logcat`, Flutter errors, memory conditions and app session events before claiming root-cause resolution.
- Required tests: app switch for 5 seconds, 2 minutes and extended background, device memory pressure, OS 'Don't keep activities', Android process death restoration, active course/chat navigation, unsent form draft handling, sign-out while backgrounded, role expiry and account switch. Verify device behaviour with a release-profile build; a source change alone does not prove the bug fixed.

### 0.7 Scope, privacy and separation-of-duties safety

- The Dean cannot bypass privacy for direct messages, private notes, sealed complaints, individual medical/patient records or private HR/financial cases.
- Faculty-level publishing does not imply university-level announcements; departmental scope cannot expand to faculty scope through a forged resource ID.
- No instructor/TA can change an official result outside a versioned grade approval/correction workflow. No user approves their own conflict-sensitive decision or grant request.
- Long-term office grants should be separately reviewed from person-bound delegations. Expiry, suspension, acting appointments, replacements and temporary secondments must be deterministic and auditable.
- All changes that affect existing Supabase RLS/RPC/Storage/Realtime must be implemented with additive migrations, local pgTAP tests and approved rollout, preserving previous user data and all historical academic decisions.

### 0.8 Release checklists and truthful status

1. Reconcile old `role_definitions`/`user_roles`/`role_permissions`, 140 title catalog and 443 original + proposed new keys into one canonical registry; do not auto-activate by title.
2. Introduce safe scoped grant schema, authority provenance, independent approvals, revocation, audit and capability projections; prepare local DB migrations and test rollback.
3. Update actual post/announcement/course/group repositories and RLS/RPC endpoints before enabling grantable action buttons.
4. Add faculty Permission Management UI using existing DS components and Slang ar/en, RTL/LTR, light/dark, mobile/tablet/desktop, Back navigation and accessible form controls.
5. Use one capability source in client state; integrate with the ongoing BLoC migration without introducing competing Riverpod and BLoC authorization authorities.
6. Implement Android/iOS state restoration and test foreground/resume/process death on physical devices; capture failure logs.
7. Run role/scoping authorization negative tests and existing Flutter/SQL regression suites. Do not deploy or mutate hosted Supabase without explicit authorization.
8. Update the canonical task register with explicit phases and verified completion evidence; leave unimplemented requirements unchecked.

---

## 0.9 Revision 1.2 — eight approved operational capabilities

**Decision status:** Product requirements approved for specification by user on 2026-11-01; official university delegating/decision authorities remain subject to verification. **Engineering status:** These are implementation requirements, not proof of completed backend/UI behavior. All new database objects, action keys, routes and package selections below are *proposed*. The 140-label and 443-key original catalogs and 10 Revision 1.1 candidate keys are retained; do not auto-activate additions or silently increase the canonical active key count.

### 0.9.1 Non-negotiable outcome

Add eight integrated modules to the existing **Faculty Access Management** workspace and user journeys: **(1) permission templates; (2) temporary permissions; (3) permission requests; (4) audience governance; (5) conflict-of-interest/separation of duties; (6) continuity and succession; (7) authorization simulation; (8) secure unsent-draft recovery**. All eight must work for Faculty Dean, Instructor, Teaching Assistant, Student, and any other legitimately scoped office/assignment; the four primary personas are UI groupings only. Existing university/council reserved authorities remain outside a Dean's grantable pool. The separate technical/security administration application is excluded.

### 0.10 Permission templates — proposals with explicit activation

**Goal:** issue only correct, bounded sets of capabilities without requiring a Dean to search hundreds of raw keys.

**Template model:** `template_code`, `template_version`, `name_ar`, `name_en`, `description`, `category`, `is_official`, `status` (`draft|review|approved|retired`), `eligible_assignment_types`, `permission_items` (each action + permissible resource type + constraints + optional duration cap), `authority_source`, `approved_by`, `effective_at`, `supersedes_version`, `risk_summary`, `exclusion_rules`. A template is **never an active role or automatic entitlement**; changing its definition must not mutate existing grants. User-specific permission records must preserve the precise activated template version and independent approval proof. University-specific legal decisions may restrict or prohibit any item regardless of template content.

| Template code (proposed) | Example permitted scope and candidate items | Forbidden implication |
|---|---|---|
| `instructor_course_delivery_v1` | Assigned offering: lectures/materials, coursework, attendance and grade-entry workflow as documented in the assignment policy | Faculty-wide publishing, final grade approval or other courses |
| `ta_section_delivery_v1` | Assigned section: attendance, practical materials and permitted feedback | Other sections' grades or exam papers |
| `faculty_social_post_publisher_v1` | Authorized faculty or department post creation, own-post edits, approved audience | Official faculty announcements; private message inspection |
| `faculty_official_announcement_publisher_v1` | Specifically approved announcement publication to one audience, separately from drafting/review | University-wide broadcasts, bypassing review |
| `course_group_manager_v1` | One named course offering: create official group, approve members, manage group settings | Arbitrary course groups or all messaging |
| `department_operations_v1` | Department reports, limited scheduling and workload proposals, if delegated | Faculty-wide HR, finance, grading decisions |
| `academic_advisor_v1` | Named advisees: see approved progress, academic plan/recommendations | All students' records or private notes |
| `student_member_v1` | Ownership/enrollment-based self-service **policy reference**, not a bulk administrative grant | Official publishing or institution-managed enrollment overrides |

**UX:** Template Library (faculty/department/course filters, official version, action list, sensitivity), select recipient(s) with individual eligibility checks, select exact resources, preview additions/removals, choose validity, display exceptions/conflicts, submit a grant request. Allow a **custom selection** but do not offer a grant-everything option. Bulk grants must validate every recipient independently; return partial approval results without creating unreviewed privileges. Never apply a template merely because a nominal title matches its label.

**Controls:** No unverified keys, inactive modules or P5 reserved decisions. P4 actions need verified authority and reviewer workflow; no self-approval. Template edit requires separate catalog-governance authority and immutable version history. Existing grants follow their source and expiration, not mutable template contents. Store `template_version` provenance on each grant and mark exceptional additions clearly.

**Tests:** Template proposals grant nothing until an authorized activation; wrong faculty recipient rejected; retired/altered template cannot silently widen active rights; mixed batch cannot elevate invalid recipient; duplicate activation idempotent; screenshot/REST replay cannot grant.

### 0.11 Temporary and time-bounded permissions

**Goal:** fine-grained faculty/department/course/section/time-limited delegation that automatically becomes ineffective when any prerequisite ends.

**Required fields per grant:** `subject_user_id`, `permission_key`, `scope_type`, validated `scope_id`, `valid_from`, `valid_until`, `granted_by`, `authority_id`, optional `parent_delegation_id`, `request_id`, `approval_id`, `template_version`, `purpose`, `status`, `revoked_at/by`, `created_at`, `revision`, `last_review_at`, and `audit_correlation_id`. Use server time for effective evaluation and a half-open interval `[valid_from, valid_until)` in UTC. Show dates in user's timezone but never authorize from client time. The maximum lifetime comes from **verified per-key and per-authority policy**, not a universal unrestricted default; business examples like one lecture, seven days, term end are configurable presets, not legal assertions.

**Grant lifecycle:** `requested -> approved -> active -> expired|suspended|revoked` (rejected requests do not produce grants); future-approved grants become active only at start time. Renewal is a **new bounded authorization decision**, never rewriting an already reviewed grant's end without provenance. Expiration must deny immediately at query/RPC time even if an asynchronous sweep or realtime event fails. When a parent appointment, membership, delegation or authority is suspended/terminated, child grants become ineffective immediately; any remaining independent authorization chain should be evaluated separately.

**UI:** Time presets `one session`, `one day`, `one week`, `through term`, `custom within policy`; readable start/end; reminder to grantor/grantee before expiration (notification is optional/non-authoritative); renew/revoke/suspend with reason; active/expiring/expired history; filter and export only metadata that the viewer is authorized to inspect.

**Tests:** Expiry at exact boundary; revoked during open screen; timezone/DST transitions; parental delegation shortened, revoked or expired; clock tampering; overlap/repeated grants; revoked parent with valid alternate grant; concurrent grant/revoke and approval revisions; offline client cannot execute after expiry.

### 0.12 Permission request and approval workflow

**Goal:** Instructor, Teaching Assistant, and other qualified users can request a missing operational permission without assuming it has been approved.

**Request schema:** `requester`, `beneficiary` (usually requester; acting on behalf requires separate power), `permission_keys`, `resource_type/id`, `faculty_id` resolved from resource, `justification`, `requested_duration`, `template_code/version` (optional), `supporting_evidence_reference`, `risk_snapshot`, `status`, `assigned_reviewers`, `decision_reference`, `created_at`, `decision_at`, `version`, `idempotency_key`. Never trust a client-supplied dean, reviewer, approver or scope ancestry.

**States and valid transitions:** `draft -> submitted -> needs_information|under_review -> approved|rejected|withdrawn|cancelled|expired`; `needs_information -> resubmitted -> under_review` with versioned history. Review only by the **verified current competent scope authority**. A pending or approved request does not by itself create an active grant; a server-side issuance transaction verifies the still-valid authority, current subject eligibility, duration, risk, conflicts and audience, then creates the grant plus audit event atomically. Auto-approval may exist **only** for explicitly approved low-risk relationship-based policies; no silent automation for sensitive actions.

**Notifications:** Acknowledge request, ask for more information, notify reviewer, approve/reject with localized reason, notify on activated grant and on later revocation. Notifications contain only safe action/scope summaries; no sealed cases or private content. Rate-limit submissions, deduplicate equivalent open requests, allow the requester to withdraw, and provide an appeal/escalation route only to a separately authorized body (not an automatic university super-admin).

**Example:** TA requests `posts.create` for Faculty AI for seven days → Dean authorized for that faculty reviews, sees actual audience and simulated changes → approves → issuance creates *faculty-scoped social posting only*; official announcement publishing remains a separate key and approval chain.

**Tests:** Student requests reserved grades approval = blocked/unreviewable; self-approval denied; requester supplies fake dean/foreign faculty IDs = ignored/denied; stale review after subject changes faculty = denied; double-click/replay issues once; withdrawal after approval but before issuance blocks grant; no leaked details when request targeted at unknown staff.

### 0.13 Audience management and publication governance

**Goal:** separate the content author's permission from **who may receive or view it**. This applies to social posts, formal announcements, course materials, group invitations, academic notifications and event broadcasts. It does **not** weaken participant-only private messaging.

**Audience types:** `own_profile`, `named_members`, `study_group`, `course_offering`, `section`, `department`, `faculty`, `approved_university_audience`, and named institutional committees/cases where relevant. These are *not* freely selectable broad scopes: each action has an allowlist of audience classes and source-verified resource IDs. Visibility must also check enrollment/active membership, block/restriction policies, academic term, release window and content state. Cross-faculty course enrollment grants course content access but not faculty administration.

**Separate actions:** `posts.create`, `posts.edit_own`, `posts.moderate_scoped`; `announcements.create`, `.review`, `.approve`, `.publish`, `.schedule`; `notifications.announcement.send` only for an already approved announcement/audience. A person with social-feed `posts.create` must **not** publish official announcements using a lookalike post type. A staff member may draft an official notice without being able to approve/publish it. Official sender identity must be sourced from an authorized institutional office, not a user-edited display string.

**Audience-change rule:** changing a post/announcement from a narrower to broader audience is a **new authorization/approval event**. Pending posts may be edited under documented conditions, but approved publication must bind `(content_revision, audience_policy_revision, eligible_scope)` to the approval; edits that change any bound component invalidate the former approval. Already delivered notification events cannot be revoked by hiding a post; future views use current policy, and historical delivery logs are retained with sensitive fields minimized.

**Recipient semantics:** choose dynamically evaluated membership for future visibility, and record an **immutable publication-time recipient/eligibility snapshot** for audit/delivery when needed. Do not treat that snapshot as permanent access: someone removed from a group must lose future reads. Broadcasts should use strict segmentation and deduplication, respect notification preferences where policy permits, and exclude users whose membership was not established.

**UI:** content type selector, audience chips, resolved estimated reach (only if the actor may view counts), clear banner `Personal post / Course post / Official faculty announcement`, preview as selected audience, confirmation for cross-department broadening, explanation when an audience is unavailable, and review trail.

**Tests:** FAKE faculty ID, TA attempts university-wide audience, post type masquerading as announcement, changing approved audience after approval, removed section member, anonymous URL/direct storage access, queued push after membership withdrawal, audience inference from counts, and private-group leak across faculties.

### 0.14 Conflict of interest and separation of duties

**Goal:** reject a transaction when its actors or relationships violate impartiality, **even when the user possesses every individually necessary permission**.

**Rule registry:** versioned predicates per action family with `conflict_rule_id`, forbidden actor relationships, scope, decision phase, required independence/quorum, source authority, effective dates, test references. Rules apply at both request/preview and **transaction commit** using current trusted backend data; UI hiding is not sufficient. Treat hard conflicts as a **deny** that cannot be overridden by a Dean grant. Exceptions require an independently authorized formal process, logged evidence and an explicit risk policy, not a manual checkbox.

| Case | Required separation/constraint |
|---|---|
| Grant, renew, delegate access | Requester/beneficiary cannot be final approver of their own privileged grant; grantor cannot exceed grantability |
| Exam result and published grade correction | Enter, verify, approve and apply transitions follow designated independent rules; no self-approval of own risky correction |
| Scholarship, payment adjustment or refund | Beneficiary/related case actor cannot approve or release their own financial benefit |
| Appeals/disciplinary cases | Original decision maker/conflicted case participant cannot act as independent appeals reviewer |
| Procurement and vendor-connected business | Declaration of relevant financial/organizational interest; independent reviewer if applicable |
| Council or committee decisions | Eligible active membership and quorum; conflicted member abstains; chair does not unilaterally cast council vote |
| Official faculty-wide announcement | If formal policy requires review, creator and approver must be distinct; publishing bound to reviewed content/audience |

**Relationship evidence:** direct actor identity, assignment to case, beneficiary, verified conflict declaration, immediate academic supervision where policy requires separation, applicable institutional HR/financial relationships; **do not infer private family relationships** from public profile information. Store minimal evidence references with protected RLS and restricted retention. Denial errors must not disclose another person's sensitive relationship.

**Tests:** Requester uses alternate appointment to approve self; author attempts review from separate device; revoked reviewer remains cached; approval through direct RPC without prerequisite; approval and scope switch race; valid multi-role appointment still allowed when no actual conflict.

### 0.15 Operational continuity, substitution and succession

**Goal:** academic activity continues when Dean, Head, Instructor, TA or office holder is on leave, changes faculty, is suspended, or ends an appointment, while terminated personal privileges stop immediately.

**Model:** distinguish (A) legally valid **office mandate** held by an eligible appointed person; (B) **person-specific delegated grant**; (C) course/section assignment; (D) approved pending business case. A person's grant **never automatically moves** to their replacement. If an office mandate continues through personnel change, new holder must have a *separately verified appointment/authority* before office-based powers become effective. Define `acting`/`substitute` appointments with start/end and source decision; no silent emergency admin bypass.

**Continuity workflow:** `notice of absence/end -> impact preview -> propose named substitute/acting authority -> competent approval -> new bounded assignment/grants -> atomic handover -> revoke/expire predecessor's live authority -> verify business queue ownership`. Preserve immutable decisions, audit, historical messages and grade versions. Transfer only authorized **work items** (approval inbox, schedules, course administrative tasks) while preserving original authorship. Never transfer personal messages/notes or sealed complaint access by copying role permissions. Case access is re-evaluated for the new holder.

**Orphan-task handling:** when no successor exists, route eligible operational work to a verified competent institutional queue with minimal read scope; sensitive approval remains blocked until a qualified new decision maker is appointed. High-risk pending actions may require re-approval after a change of reviewer/authority. A scheduled publication or job is revalidated against current authority immediately before execution.

**Tests:** Dean replaced mid-request; acting appointment expiry; TA teaching assignment ends during grading; substitute from another faculty; old authorized signed URL after expiry; queued notices after departure; predecessor retained personal drafts; proper historical preservation; legitimate alternate independent source of authority continues.

### 0.16 Authorization simulation / access preview

**Goal:** display accurate **what-if effective capability changes**, with no privileged mutation and no disclosure of unrelated resources.

**Two modes:** (1) **Grant Preview:** before requesting or activating a template/individual grant show added, existing, denied, approval-required, expiring, and future-effective capabilities for one beneficiary and exact resources; (2) **Access Explanation:** authorized person can view why *their own* capability is present/absent, without revealing other people's private data. Dean can preview a staff member only within their verified managed scope.

**Normative algorithm:** evaluate hypothetical request through **the same policy engine** used for actual server decisions, but with side effects disabled. Resolve actor/beneficiary/resource IDs server-side, active membership, office/term, legal/approval status, scope ancestry, time window, conflicts, per-key grantability, content/audience state and independent approval requirements. Return only coarse safe outcome codes for unavailable resources; do not provide a hidden scope/resource existence oracle. Include a time/version label and flag that preview is non-authoritative if facts change. **On actual commit, repeat all checks atomically; a simulation token is not a permission or approval.**

**UI:** side-by-side Before/After; grant set per resource; risk summary; scope badges; expiry timeline; reason for denied candidates; estimated number of affected items if permitted; export an authorization *proposal* (never bearer credential); accessible diff labels. For future dates, evaluate on authoritative known schedule and report unknown future conditions as `conditional`, not guaranteed.

**Tests:** preview of other faculty rejected; simulated allow followed by revoked parent cannot commit; no persistent mutation or notification; concurrent approval invalidates prior preview; no data leak from denied reasons; backend shadow evaluation agrees with actual permissions for stable snapshots.

### 0.17 Unsent drafts — secure recovery across app background, process death and crashes

**Goal:** preserve work-in-progress without retaining sensitive content across accounts or bypassing current authorization.

**Draftable screens:** feed posts, official announcement compositions, unsent course description edits, course assignments, project/task descriptions, direct/team/project message composers, academic notes/forms and permission request explanations; expand only to screens that actually offer unsent input. Mark each screen by sensitivity, ownership and retention requirement rather than storing all text in shared preferences.

**Storage design:** in-session drafts use scoped state; device-persistent drafts must use an application-approved secure storage or encrypted local database approach with platform-appropriate key management, no raw credentials in cache, and migration/versioning. **Do not put private messages, sensitive student cases or sealed academic records into plaintext SharedPreferences or logs.** Keys and draft IDs are scoped by `(account_id, domain, resource_id, composer_instance_id, draft_schema_version)`; drafts for a prior account are never shown after account switch. Destroy or quarantine on logout according to user-facing retention policy (default: remove local private drafts). Lock/corruption/decryption failure yields a safe recover/discard path, not fallback to insecure plaintext.

**Lifecycle:** dirty input -> debounce save -> acknowledge `saved locally` (distinct from `sent`/`saved to cloud`) -> background flush within OS constraints -> restore after OS recreation/login -> revalidate actor and resource membership -> offer restore/discard if there is a conflicting server revision -> send only after explicit user action -> clear draft **only after confirmed server commit** with idempotency key. On network failure, retain draft; no duplicate submissions when reattempting. File attachment drafts store *safe references and validation metadata* rather than assuming expired signed URLs or temporary file handles remain valid; ask user to reselect when needed. On account revocation, hide draft and prevent sending.

**Retention:** per-domain configurable maximum retention and storage quota; show a Drafts management surface under Profile/More to recover or delete drafts owned by the current user. Avoid an extra primary navigation destination. Optional cross-device sync requires an independent encrypted, RLS-protected design and explicit product approval; not part of implicit local restoration.

**UI:** small `Saved locally` indicator and restored-draft banner with preview, `Restore`, `Discard`, `Keep editing`; do not display sensitive previews in system notifications, splash or account switch. Provide user confirmation before destroying unsent edits during app-driven navigation when appropriate; do not promise recovery if the OS kills a process before data is durably saved.

**Tests:** Android/iOS background/resume, process death, force close, app crash, phone/tablet desktop flow; switch from account A to B; sign-out, session expiry, revoked conversation membership, edit on another device, attachment upload failure, double-send and offline retry, secure-storage unavailable, storage quota, RTL/LTR and screen-reader controls. No test claim until executed on actual devices where required.

### 0.18 Data architecture and endpoint contracts (proposed; reconcile existing schema)

| Entity / contract | Purpose and mandatory safeguards |
|---|---|
| `permission_templates` + `permission_template_items` | Versioned proposed templates; active grants never derive dynamically from mutable template rows |
| `permission_grants` | Scoped person/action/resource/date/provenance/approval and state; RLS denies direct client writes |
| `permission_requests` + `permission_request_decisions` | Versioned request, reviewer, status, source/evidence, independent audit and idempotency |
| `authorization_conflict_rules` + `conflict_declarations` | Immutable policy revisions and privacy-restricted conflict evidence, never publicly browsable |
| `audience_policies` + `publication_revisions` | Author/source audience, recipient policy, approved content/audience revision and immutable publish audit |
| `office_handover_events` | Source appointment/successor, accepted handover cases and valid authority evidence, no inherited personal grants |
| `authorization_simulations` (optional ephemeral audit, no token) | Safe simulated result/provenance digest without storing sensitive enumerations; never active privileges |
| Device-scoped `DraftRepository` | Account-isolated encrypted persistence with domain-specific retention; not itself an authorization source |

**Candidate APIs:** `list_eligible_permission_templates(resource)`, `preview_permission_change(subject, keys, resource, window)`, `submit_permission_request(...)`, `review_permission_request(id, version, decision)`, `issue_approved_grant(request, idempotency_key)`, `revoke_or_suspend_grant(id, reason)`, `list_own_grants()`, `list_scoped_managed_grants()`, `compute_approved_audience(content_revision, audience_revision)`, `validate_publish(...)`, `preview_handover(appointment_id)`, `approve_handover(...)`. Resolve acting user from authenticated session, not caller-provided actor field. Token-based helpers must not expose extra metadata to unauthorized users. No background job may bypass authorization merely because it uses service credentials. Database functions that elevate privileges must be private, restricted, reviewed and tested.

**Flutter integration:** one scoped authorization repository/projection for all eight modules; follow ongoing BLoC/Cubit transition without creating a competing capability cache; grant/request/revoke/expired events invalidate cached projections, while underlying server decisions always re-evaluate live eligibility. Keep five existing top-level product destinations. Reuse the canonical design system, Slang `ar/en`, adaptable Material 3 and sensible Back behavior. Draft repository must have a separate owner-scoped interface and secure lifecycle.

### 0.19 End-to-end user journeys / worked examples

1. **Dean grants TA a one-week faculty social-post template.** Dean selects eligible TA and faculty → chooses template `faculty_social_post_publisher_v1` → checks seven-day period and faculty scope → simulation returns one permitted social-post action and no official announcement right → verified dean approves → atomic issuance → TA posts to authorized faculty audience → expiry blocks new posts automatically, including if offline UI still shows the button.
2. **Instructor requests official announcement permission.** Assigned instructor selects missing right → requests `announcements.publish` for one faculty, date range and official audience → reviewer verifies policy and author/reviewer separation → approved content+audience revision is published through a separate action → changing audience later invalidates prior approval.
3. **Department Head changes mid-term.** Appointment ends → delegated child grants become ineffective → pending tasks routed to competent review queue without sharing private notes → approved acting successor receives new appointment and separately authorized bounded powers; historic decisions keep original actor identity.
4. **Student writes a group message then background-kills app.** Draft is saved in current account's encrypted local area → process recreates → app validates current session and group membership → restore offered to same user only → message sent once after explicit confirmation and server success → clear local draft only after durable send confirmation.

### 0.20 Executable acceptance checklist — additions to the canonical task register

The following checkboxes are **NOT completed** by authoring this specification. Register them in the existing canonical task tracker with stable IDs before claiming implementation.

- [ ] **AUTH-12.01** Template definitions, eligibility, item constraints and immutable versions; pending template never becomes a grant; test batch validation and scope boundaries.
- [ ] **AUTH-12.02** Temporary grant windows, expiry, renewal, suspension and delegated ancestor revocation, with server-time and concurrency tests.
- [ ] **AUTH-12.03** End-to-end permission requests, reviewer inbox, protected decision transitions, atomic issuance, deduplication and localized notifications.
- [ ] **AUTH-12.04** Audience policies and post-vs-announcement identity, content/audience revision approval, scheduled/delivery revalidation and leak tests.
- [ ] **AUTH-12.05** Conflict-of-interest rules, evidence privacy and workflow SoD checks across grades, access, councils, finance and appeals.
- [ ] **AUTH-12.06** Office continuity and acting appointments, handover previews, queue reassignment and explicit predecessor revocation.
- [ ] **AUTH-12.07** Read-only access simulator using production-equivalent policy evaluator; safe result codes and commit-time revalidation.
- [ ] **AUTH-12.08** Secure, per-account draft recovery for actual composing screens with pending-send state, retention, conflict recovery and logout cleanup.
- [ ] **AUTH-12.09** Dean UI and user-owned request/draft journeys: Slang ar/en, responsive, RTL/LTR, light/dark, keyboard/accessibility and no duplicate navigation.
- [ ] **AUTH-12.10** pgTAP/RPC/RLS/Storage/Realtime and Flutter integration/device tests for the eight modules and cross-faculty privacy boundaries.
- [ ] **AUTH-12.11** Controlled legacy mapping/backfill and feature flag; no permission widening, production deployment or hosted DB mutation without separate authorization.

**Release gates:** all critical access-negative tests pass; no unauthorized publication, grant, privilege escalation or leakage; revoke/expiry effective on next server decision; old data/drafts preserve correct ownership and retention; no dangerous implicit privileges from titles/templates; test run IDs and known unverified official-authority decisions reported. A checklist/document update does **not** satisfy these gates.

---

## 1. Non-negotiable architecture decisions

- **Roles/titles are nominal metadata.** A label such as Dean, Professor, Head of Department, Teaching Assistant, or Student Union President must not automatically inherit any other role's privileges.
- **No implicit role hierarchy.** No higher title means “all lower permissions.” The model must prohibit authorization by comparisons such as `user.role >= head_of_department` or `isDean || isAdmin` as a substitute for permission checks.
- **The authorization grant is explicit and scoped.** Every administrative/academic capability must be granted through a validated authority, or allowed by an explicitly documented ownership/membership/business-rule policy (e.g., a student's own records).
- **Faculty-first management.** The Dean is the primary faculty-level authority to administer *delegable operational academic/administrative access* in their faculty, bounded by approved university governance and external law. Department Heads and Vice Deans receive bounded delegations; they gain no blanket access just by holding the title.
- **Reserved decisions stay reserved.** Boards, councils, appointment authorities, examination/grade-approval bodies, and legally defined decision-makers remain independent of the Dean's faculty grant console. A delegated user may record an already-authorized decision without being empowered to make it.
- **Least privilege and deny by default.** No grant = no protected action, except explicit self-service and relationship policies. Authorization is re-evaluated at the data boundary and on sensitive writes.
- **Resource context matters.** Faculty, department, program, course offering, section, academic term, case, committee, student, project, conversation, and document are distinct scopes; identifiers must be immutable and verified.
- **Conflict of interest is a first-class deny condition.** Requester/reviewer/approver/beneficiary must be separated for designated high-risk operations.
- **Privacy is not negotiable.** Academic authority does not grant access to private conversations, personal notes, unrelated employee records, patient data, or sealed complaints.
- **Approval is not execution.** Issuing a resolution, approving it, executing it, publishing it, and revoking it are separately permissioned operations.
- **System administration is deliberately excluded.** No UI screens, job titles, or `system_admin`/`security_admin` permissions from the separate application may enter this catalog. Authentication, RLS and server authorization enforcement remain mandatory parts of the academic application.
- **No destructive big-bang migration.** Use additive schema, backfill with approvals, parallel verification, feature-flagged rollout, rollback plan, and only then remove old inheritance paths.
- **Never auto-apply a title template.** Templates are grant proposals, not grants; every activated grant has a verified provenance and policy-approved assignment.
- **Keep prior data.** Academic decisions, grades, old appointments, historical messages, and audit trails remain traceable even after the actor loses an appointment.
- **Formal authority caveat.** Every proposed title, appointment, and reserved action below is subject to Horus University's actual statutes, bylaws, organizational chart, and competent authority decisions. Unverified items remain `proposed` or `inactive`, never silently enabled.

### Explicit exclusions

No platform root account design, security administrator, technical-support administrator, security officer, SOC, DevOps, secret-management panel, break-glass infrastructure access, or shared technical admin console. Do not mix administrative academic access with database maintenance or service-role credentials. Preserve independently planned security-app boundaries.

### Existing project compatibility

Target Flutter (Android/iOS/Web/Desktop), GoRouter, Slang localization, Supabase Auth/PostgreSQL/RLS/RPC/Storage/Realtime. The longer-term client architecture goal is BLoC/Cubit; prefer the agreed BLoC pattern for new authorization state, but *inspect the actual repository and migration plan* before replacing existing Riverpod state. Do not introduce a second conflicting source of truth. Apply Clean Architecture, feature-based boundaries, small focused files, typed models, dependency injection, and reusable theme/UI components; avoid duplicating navigation destinations or permission screens.


## 2. Discovery, baseline, and approval of sources of authority

Before coding, Codex MUST:

1. Inspect the checked-out repository, branch, root architecture instructions, task register, features, current roles, all RLS policies, all RPCs/Edge Functions, generated database typings, migrations, permissions in routing/UI, tests, and current permission-related defects.
2. If present, reconcile `HORUS_ARCHITECTURE_INSTRUCTIONS.md`, `planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md`, `planning/HORUS_DETAILED_37_PHASE_MASTER_PLAN_EN.md`, `planning/EXECUTION_SCHEDULE.md`, `tasks/HORUS_MASTER_TASKS.md`. The existing canonical live register remains canonical; this document is an implementation specification, not a competing status register.
3. Produce `current -> target` mapping for every legacy role, permission, permission branch, feature gate, UI guard, and database policy. Mark every legacy grant as `verified`, `requires approval`, `rejected`, or `unmapped`.
4. Obtain the institution's approved organizational titles and legal/academic approval requirements from provided authorized source documents. Maintain an `Authority Decision Register` with authority, source/document revision, effective dates, affected actions, and unresolved questions. **Do not fabricate formal appointments or decision powers.**
5. Identify actual college/faculty and department identifiers from the database rather than assuming example abbreviations such as `AI` or `CS301` are production IDs.
6. Take a baseline of unit, widget, integration, SQL/pgTAP, lints, format, platform builds, RLS behavior, and existing permission-sensitive flows. Previously reported counts (e.g., 698 Flutter tests / 622 SQL assertions) are historical, NOT an acceptable substitute for rerunning tests.
7. Enumerate Supabase data flows that bypass RLS (functions, server-side service clients, views, triggers, scheduled jobs). Explicitly protect each and test its permission semantics.
8. Flag any action whose legitimate authorizing body is unknown as `AUTHORITY_UNVERIFIED`. Implement the workflow in a disabled/approval-required state, not with permissive defaults.
9. Do not edit hosted Supabase, production data, remote secrets, release configuration, or deploy without explicit authorization; local migrations and tests are allowed. Preserve uncommitted work and keep generated changes minimal.

**Required discovery artifact:** A section in the implementation report mapping all affected domains, owners, old logic, target permission keys, RLS/RPC entry points, route guards, tests, and discovered deviations.


## 3. Complete proposed title and assignment catalog (140 display labels)

**Important:** The following 140 rows are a *display-label and business-appointment coverage catalog*, **NOT 140 database security roles**. It preserves the previously agreed 112 rows and 28 additional proposed rows. Check exact official appointment names, availability and translation before activation. `Emeritus` rows are variants of academic rank + employment status; faculty Vice Dean/VP portfolios and Acting/Visiting/Seconded are dimensions, not necessarily new appointment types. The UI can display composite titles without making composite security roles.

Recommended normalization:
- `academic_rank`: professor, associate_professor, lecturer, assistant_lecturer, demonstrator;
- `employment_status`: active, emeritus, visiting, seconded, suspended, ended, etc.;
- `appointment_type`: president, vice_president, dean, vice_dean, department_head, program_director, etc.;
- `portfolio`: education, research, community_service, or institution-specific named portfolio;
- `functional_assignment_type`: lecturer, grader, advisor, program_coordinator, etc.;
- `council_membership_type`, `student_phase`, `student_status`, `student_assignment_type` independent;
- `display_label_code` from the canonical catalog; `is_official`, `approval_source`, `enabled`, `valid_from`, `valid_until` recorded per item.


### BT — Board of Trustees (4)

| Code | Display label (English) | Model type | Typical scope |
|---|---|---|---|
| BT01 | Board of Trustees Chair | Council appointment | University governance |
| BT02 | Board of Trustees Vice Chair | Council appointment | University governance |
| BT03 | Board of Trustees Member | Council membership | Board scope |
| BT04 | Board of Trustees Secretary | Council office | Board records |


### LD — University / Faculty Leadership (13)

| Code | Display label (English) | Model type | Typical scope |
|---|---|---|---|
| LD01 | University President | Executive appointment | University |
| LD02 | University Vice President | Executive appointment | University/assigned portfolio |
| LD03 | VP for Education and Student Affairs | Executive appointment/portfolio | University/education |
| LD04 | VP for Postgraduate Studies and Research | Executive appointment/portfolio | University/research |
| LD05 | VP for Community Service and Environmental Development | Executive appointment/portfolio | University/community |
| LD06 | Faculty Dean | Faculty appointment | One faculty |
| LD07 | Vice Dean for Education and Student Affairs | Faculty appointment/portfolio | One faculty/education |
| LD08 | Vice Dean for Postgraduate Studies and Research | Faculty appointment/portfolio | One faculty/research |
| LD09 | Vice Dean for Community Service and Environmental Development | Faculty appointment/portfolio | One faculty/community |
| LD10 | Head of Department | Department appointment | One department |
| LD11 | Deputy Head of Department | Department appointment (if official) | One department |
| LD12 | Academic Program Director | Program appointment | One program |
| LD13 | Academic Program Coordinator | Program assignment | One program |


### AR — Academic Ranks / Employment Status (8)

| Code | Display label (English) | Model type | Typical scope |
|---|---|---|---|
| AR01 | Professor | Academic rank | Person |
| AR02 | Associate Professor | Academic rank | Person |
| AR03 | Lecturer | Academic rank | Person |
| AR04 | Assistant Lecturer | Academic rank | Person |
| AR05 | Demonstrator / Teaching Assistant | Academic rank | Person |
| AR06 | Emeritus Professor | Rank plus employment status | Person |
| AR07 | Emeritus Associate Professor | Rank plus employment status | Person |
| AR08 | Emeritus Lecturer | Rank plus employment status | Person |


### AS — Teaching and Academic Assignments (20)

| Code | Display label (English) | Model type | Typical scope |
|---|---|---|---|
| AS01 | Academic Advisor | Academic assignment | Assigned students |
| AS02 | Course Coordinator | Academic assignment | Course offering |
| AS03 | Course Lead | Academic assignment | Course offering |
| AS04 | Course Lecturer | Teaching assignment | Course offering |
| AS05 | Section Supervisor | Teaching assignment | Section |
| AS06 | Section Instructor | Teaching assignment | Section |
| AS07 | Practical Training Coordinator | Academic assignment | Program/training |
| AS08 | Field Training Coordinator | Academic assignment | Program/training |
| AS09 | Training Supervisor | Academic assignment | Assigned trainees |
| AS10 | Graduation Project Supervisor | Academic assignment | Assigned projects |
| AS11 | Graduation Projects Coordinator | Academic assignment | Program/projects |
| AS12 | Research Supervisor | Academic assignment | Assigned research |
| AS13 | Timetable Coordinator | Academic assignment | Department/program |
| AS14 | Examinations Officer | Academic assignment | Exam cycle |
| AS15 | Examination Control Head | Academic assignment | Examination control |
| AS16 | Examination Control Member | Academic assignment | Examination control |
| AS17 | Exam Invigilator | Academic assignment | Assigned exam |
| AS18 | Examiner / Grader | Academic assignment | Assigned assessments |
| AS19 | External Examiner | Academic assignment | Assigned assessments |
| AS20 | Assessment Coordinator | Academic assignment | Program/faculty |


### AD — University / Faculty Administration (28)

| Code | Display label (English) | Model type | Typical scope |
|---|---|---|---|
| AD01 | University Secretary-General | Administrative appointment | University |
| AD02 | Faculty Secretary | Administrative appointment | Faculty |
| AD03 | Faculty Administrative Director | Administrative appointment | Faculty |
| AD04 | Student Affairs Director | Administrative appointment | Faculty/services |
| AD05 | Student Affairs Officer | Administrative assignment | Assigned cases |
| AD06 | Academic Registrar | Administrative appointment | University/faculty |
| AD07 | Admissions and Registration Officer | Administrative assignment | Assigned applicants |
| AD08 | Academic Records Officer | Administrative assignment | Assigned records |
| AD09 | Postgraduate Affairs Officer | Administrative assignment | Assigned cases |
| AD10 | Alumni Affairs Officer | Administrative assignment | Alumni services |
| AD11 | Faculty Affairs Officer | Administrative assignment | Assigned personnel cases |
| AD12 | Human Resources Manager | Administrative appointment | Organization |
| AD13 | Human Resources Officer | Administrative assignment | Assigned employee cases |
| AD14 | Finance Manager | Administrative appointment | Authorized financial unit |
| AD15 | Accountant | Administrative assignment | Assigned ledgers |
| AD16 | Tuition Fees Officer | Administrative assignment | Student fees |
| AD17 | Scheduling and Rooms Officer | Administrative assignment | Rooms / schedules |
| AD18 | Student Housing Officer | Administrative assignment | Housing |
| AD19 | Student Activities Officer | Administrative assignment | Activities |
| AD20 | Student Welfare Officer | Administrative assignment | Assigned support cases |
| AD21 | Library Officer | Administrative assignment | Library |
| AD22 | Quality Assurance Unit Director | Administrative appointment | Quality unit |
| AD23 | Quality Assurance Officer | Administrative assignment | Quality evidence |
| AD24 | Complaints and Appeals Officer | Administrative assignment | Assigned cases |
| AD25 | International Relations Officer | Administrative assignment | Partnerships/exchange |
| AD26 | Career Services Officer | Administrative assignment | Training and careers |
| AD27 | Procurement Officer | Administrative assignment | Purchase requests |
| AD28 | Legal Affairs Officer | Administrative assignment | Assigned legal cases |


### ST — Student Designations / Assignments (18)

| Code | Display label (English) | Model type | Typical scope |
|---|---|---|---|
| ST01 | Student | Student membership | Own records and enrollments |
| ST02 | Undergraduate Student | Academic phase | Own enrollment |
| ST03 | Postgraduate Student | Academic phase | Own enrollment |
| ST04 | Postgraduate Diploma Student | Program phase | Own enrollment |
| ST05 | Master's Student | Program phase | Own enrollment |
| ST06 | Doctoral Student | Program phase | Own enrollment |
| ST07 | Visiting Student | Enrollment type | Authorized visit |
| ST08 | Exchange Student | Enrollment type | Authorized exchange |
| ST09 | Alumnus / Alumna | Academic status | Own alumni records |
| ST10 | Newly Enrolled Student | Academic status | Own enrollment |
| ST11 | Deferred Student | Academic status | Own student records |
| ST12 | Suspended Student | Academic status | Own student records |
| ST13 | Class Representative | Student assignment | Cohort |
| ST14 | Student Union President | Student appointment | Student union |
| ST15 | Student Union Vice President | Student appointment | Student union |
| ST16 | Student Union Member | Student membership | Student union |
| ST17 | Project Team Leader | Project membership | Project |
| ST18 | Project Team Member | Project membership | Project |


### CM — Councils and Committees (13)

| Code | Display label (English) | Model type | Typical scope |
|---|---|---|---|
| CM01 | Faculty Council Chair | Council membership | Faculty council |
| CM02 | Faculty Council Member | Council membership | Faculty council |
| CM03 | Faculty Council Secretary | Council office | Faculty council |
| CM04 | Department Council Chair | Council membership | Department council |
| CM05 | Department Council Member | Council membership | Department council |
| CM06 | Examination Committee Chair | Committee membership | Exam committee |
| CM07 | Examination Committee Member | Committee membership | Exam committee |
| CM08 | Quality Committee Member | Committee membership | Quality committee |
| CM09 | Appeals Committee Member | Committee membership | Appeals committee |
| CM10 | Student Affairs Committee Member | Committee membership | Student affairs committee |
| CM11 | Postgraduate Studies Committee Member | Committee membership | Postgraduate committee |
| CM12 | Research Committee Member | Committee membership | Research committee |
| CM13 | Disciplinary Committee Member | Committee membership | Disciplinary committee |


### SP — Clinical / Laboratory Assignments (8)

| Code | Display label (English) | Model type | Typical scope |
|---|---|---|---|
| SP01 | Clinical Training Supervisor | Specialized assignment | Clinical trainees |
| SP02 | Clinical Training Coordinator | Specialized assignment | Clinical placement |
| SP03 | Internship Supervisor | Specialized assignment | Internship |
| SP04 | Internship Coordinator | Specialized assignment | Internship |
| SP05 | Laboratory Supervisor | Specialized assignment | Laboratory |
| SP06 | Laboratory Technician | Specialized employment function | Laboratory |
| SP07 | Teaching Clinics Supervisor | Specialized assignment | Teaching clinics |
| SP08 | Hospital Training Coordinator | Specialized assignment | Hospital training |


### EX — Additional Academic / Administrative Bodies (28)

| Code | Display label (English) | Model type | Typical scope |
|---|---|---|---|
| EX01 | University Council Chair | Council appointment | University council |
| EX02 | University Council Member | Council membership | University council |
| EX03 | University Council Secretary | Council office | University council |
| EX04 | University Education and Student Affairs Committee Chair | Committee membership | University committee |
| EX05 | University Education and Student Affairs Committee Member | Committee membership | University committee |
| EX06 | University Postgraduate Studies and Research Committee Chair | Committee membership | University committee |
| EX07 | University Postgraduate Studies and Research Committee Member | Committee membership | University committee |
| EX08 | University Community Service Committee Chair | Committee membership | University committee |
| EX09 | University Community Service Committee Member | Committee membership | University committee |
| EX10 | Central Assessment and Evaluation Unit Director | Academic administration | Central unit |
| EX11 | Deputy Central Assessment and Evaluation Unit Director | Academic administration | Central unit |
| EX12 | Faculty Assessment and Evaluation Coordinator | Academic assignment | Faculty |
| EX13 | Question Bank Custodian | Sensitive academic assignment | Question bank |
| EX14 | Academic Advising Unit Director | Academic administration | Advising unit |
| EX15 | Academic Advising Unit Coordinator | Academic assignment | Advising unit |
| EX16 | Learning Outcomes and Evaluation Officer | Quality assignment | Program |
| EX17 | Dean's Office Director | Administrative appointment | Faculty office |
| EX18 | Dean's Office Secretary | Administrative assignment | Faculty office |
| EX19 | Scholarships and Financial Aid Officer | Administrative assignment | Assigned applications |
| EX20 | Academic Equivalency Officer | Administrative assignment | Equivalency cases |
| EX21 | Transfer Applications Officer | Administrative assignment | Transfer cases |
| EX22 | Certificates and Statements Officer | Administrative assignment | Authorized certificates |
| EX23 | Clearance Officer | Administrative assignment | Clearance cases |
| EX24 | Academic Records Archivist | Administrative assignment | Academic archive |
| EX25 | Appeals Committee Chair | Committee membership | Appeals committee |
| EX26 | Results Review Committee Member | Committee membership | Results committee |
| EX27 | Research Ethics Committee Member | Committee membership | Ethics committee |
| EX28 | Course Equivalency Committee Member | Committee membership | Equivalency committee |


### Arabic translations and canonical display mapping

Preserve the Arabic labels from the existing project when officially correct. Introduce localized names for every row in `ar` and `en`, preferably in the existing Slang translation catalogs, not hardcoded widgets. **Canonical Egyptian academic-rank mapping** proposed for user review: Professor = أستاذ; Associate Professor = أستاذ مساعد; Lecturer = مدرس; Assistant Lecturer = مدرس مساعد; Demonstrator = معيد. `Assistant Professor` must not be introduced as a sixth Egyptian academic rank without the institution's explicit translation decision. `Teaching Assistant` may be used as an English display alias for معيد; do not create a duplicate rank. `Emeritus` is employment status linked to base rank where institutionally supported. For the other 135 labels use the preceding Arabic requirements as glossary and require institutional terminology validation.

Appointments may be `substantive`, `acting`, `temporary`, `fully_seconded`, `partially_seconded`, `visiting`, `adjunct`, `emeritus`, `suspended`, `ended`. These are **states/qualifiers**, not extra permission-granting roles.


### 3.10 Full bilingual label dictionary (140/140)

These are the proposed Arabic display labels to seed through the existing localization system. Names must be validated against Horus University official terminology before being enabled as *official appointment types*. Preserve aliases and historical labels during migration.

| Code | Arabic display label | English display label |
|---|---|---|
| BT01 | رئيس مجلس الأمناء | Board of Trustees Chair |
| BT02 | نائب رئيس مجلس الأمناء | Board of Trustees Vice Chair |
| BT03 | عضو مجلس الأمناء | Board of Trustees Member |
| BT04 | أمين مجلس الأمناء | Board of Trustees Secretary |
| LD01 | رئيس الجامعة | University President |
| LD02 | نائب رئيس الجامعة | University Vice President |
| LD03 | نائب رئيس الجامعة لشؤون التعليم والطلاب | VP for Education and Student Affairs |
| LD04 | نائب رئيس الجامعة للدراسات العليا والبحوث | VP for Postgraduate Studies and Research |
| LD05 | نائب رئيس الجامعة لخدمة المجتمع وتنمية البيئة | VP for Community Service and Environmental Development |
| LD06 | عميد الكلية | Faculty Dean |
| LD07 | وكيل الكلية لشؤون التعليم والطلاب | Vice Dean for Education and Student Affairs |
| LD08 | وكيل الكلية للدراسات العليا والبحوث | Vice Dean for Postgraduate Studies and Research |
| LD09 | وكيل الكلية لخدمة المجتمع وتنمية البيئة | Vice Dean for Community Service and Environmental Development |
| LD10 | رئيس القسم الأكاديمي | Head of Department |
| LD11 | نائب رئيس القسم | Deputy Head of Department |
| LD12 | مدير البرنامج الأكاديمي | Academic Program Director |
| LD13 | منسق البرنامج الأكاديمي | Academic Program Coordinator |
| AR01 | أستاذ | Professor |
| AR02 | أستاذ مساعد | Associate Professor |
| AR03 | مدرس | Lecturer |
| AR04 | مدرس مساعد | Assistant Lecturer |
| AR05 | معيد | Demonstrator / Teaching Assistant |
| AR06 | أستاذ متفرغ | Emeritus Professor |
| AR07 | أستاذ مساعد متفرغ | Emeritus Associate Professor |
| AR08 | مدرس متفرغ | Emeritus Lecturer |
| AS01 | المرشد الأكاديمي | Academic Advisor |
| AS02 | منسق المقرر | Course Coordinator |
| AS03 | مسؤول المقرر | Course Lead |
| AS04 | محاضر المقرر | Course Lecturer |
| AS05 | مشرف السكشن | Section Supervisor |
| AS06 | مدرس السكشن | Section Instructor |
| AS07 | منسق التدريب العملي | Practical Training Coordinator |
| AS08 | منسق التدريب الميداني | Field Training Coordinator |
| AS09 | مشرف التدريب | Training Supervisor |
| AS10 | مشرف مشروع التخرج | Graduation Project Supervisor |
| AS11 | منسق مشاريع التخرج | Graduation Projects Coordinator |
| AS12 | مشرف البحث العلمي | Research Supervisor |
| AS13 | منسق الجداول الدراسية | Timetable Coordinator |
| AS14 | مسؤول الامتحانات | Examinations Officer |
| AS15 | رئيس الكنترول | Examination Control Head |
| AS16 | عضو الكنترول | Examination Control Member |
| AS17 | مراقب الامتحانات | Exam Invigilator |
| AS18 | المصحح | Examiner / Grader |
| AS19 | الممتحن الخارجي | External Examiner |
| AS20 | منسق التقييم الأكاديمي | Assessment Coordinator |
| AD01 | أمين عام الجامعة | University Secretary-General |
| AD02 | أمين الكلية | Faculty Secretary |
| AD03 | مدير الإدارة العامة للكلية | Faculty Administrative Director |
| AD04 | مدير شؤون الطلاب | Student Affairs Director |
| AD05 | مسؤول شؤون الطلاب | Student Affairs Officer |
| AD06 | مدير التسجيل الأكاديمي | Academic Registrar |
| AD07 | مسؤول القبول والتسجيل | Admissions and Registration Officer |
| AD08 | مسؤول السجلات الأكاديمية | Academic Records Officer |
| AD09 | مسؤول الدراسات العليا | Postgraduate Affairs Officer |
| AD10 | مسؤول الخريجين | Alumni Affairs Officer |
| AD11 | مسؤول شؤون أعضاء هيئة التدريس | Faculty Affairs Officer |
| AD12 | مدير الموارد البشرية | Human Resources Manager |
| AD13 | مسؤول الموارد البشرية | Human Resources Officer |
| AD14 | المدير المالي | Finance Manager |
| AD15 | مسؤول الحسابات | Accountant |
| AD16 | مسؤول المصروفات الدراسية | Tuition Fees Officer |
| AD17 | مسؤول الجداول والقاعات | Scheduling and Rooms Officer |
| AD18 | مسؤول السكن الجامعي | Student Housing Officer |
| AD19 | مسؤول الأنشطة الطلابية | Student Activities Officer |
| AD20 | مسؤول رعاية الطلاب | Student Welfare Officer |
| AD21 | مسؤول المكتبة | Library Officer |
| AD22 | مدير وحدة الجودة | Quality Assurance Unit Director |
| AD23 | مسؤول الجودة والاعتماد | Quality Assurance Officer |
| AD24 | مسؤول الشكاوى والتظلمات | Complaints and Appeals Officer |
| AD25 | مسؤول العلاقات الدولية | International Relations Officer |
| AD26 | مسؤول التدريب والتوظيف | Career Services Officer |
| AD27 | مسؤول المشتريات | Procurement Officer |
| AD28 | مسؤول الشؤون القانونية | Legal Affairs Officer |
| ST01 | طالب | Student |
| ST02 | طالب بكالوريوس | Undergraduate Student |
| ST03 | طالب دراسات عليا | Postgraduate Student |
| ST04 | طالب دبلوم دراسات عليا | Postgraduate Diploma Student |
| ST05 | طالب ماجستير | Master's Student |
| ST06 | طالب دكتوراه | Doctoral Student |
| ST07 | طالب زائر | Visiting Student |
| ST08 | طالب تبادل | Exchange Student |
| ST09 | خريج | Alumnus / Alumna |
| ST10 | طالب مستجد | Newly Enrolled Student |
| ST11 | طالب مؤجل القيد | Deferred Student |
| ST12 | طالب موقوف القيد | Suspended Student |
| ST13 | ممثل الدفعة | Class Representative |
| ST14 | رئيس اتحاد الطلاب | Student Union President |
| ST15 | نائب رئيس اتحاد الطلاب | Student Union Vice President |
| ST16 | عضو اتحاد الطلاب | Student Union Member |
| ST17 | قائد فريق المشروع | Project Team Leader |
| ST18 | عضو فريق المشروع | Project Team Member |
| CM01 | رئيس مجلس الكلية | Faculty Council Chair |
| CM02 | عضو مجلس الكلية | Faculty Council Member |
| CM03 | أمين مجلس الكلية | Faculty Council Secretary |
| CM04 | رئيس مجلس القسم | Department Council Chair |
| CM05 | عضو مجلس القسم | Department Council Member |
| CM06 | رئيس لجنة الامتحانات | Examination Committee Chair |
| CM07 | عضو لجنة الامتحانات | Examination Committee Member |
| CM08 | عضو لجنة الجودة | Quality Committee Member |
| CM09 | عضو لجنة التظلمات | Appeals Committee Member |
| CM10 | عضو لجنة شؤون الطلاب | Student Affairs Committee Member |
| CM11 | عضو لجنة الدراسات العليا | Postgraduate Studies Committee Member |
| CM12 | عضو لجنة البحث العلمي | Research Committee Member |
| CM13 | عضو لجنة التأديب | Disciplinary Committee Member |
| SP01 | مشرف التدريب السريري | Clinical Training Supervisor |
| SP02 | منسق التدريب السريري | Clinical Training Coordinator |
| SP03 | مشرف سنة الامتياز | Internship Supervisor |
| SP04 | منسق سنة الامتياز | Internship Coordinator |
| SP05 | مشرف المختبر | Laboratory Supervisor |
| SP06 | فني المختبر | Laboratory Technician |
| SP07 | مشرف العيادات التعليمية | Teaching Clinics Supervisor |
| SP08 | منسق التدريب بالمستشفيات | Hospital Training Coordinator |
| EX01 | رئيس مجلس الجامعة | University Council Chair |
| EX02 | عضو مجلس الجامعة | University Council Member |
| EX03 | أمين مجلس الجامعة | University Council Secretary |
| EX04 | رئيس لجنة التعليم والطلاب بالجامعة | University Education and Student Affairs Committee Chair |
| EX05 | عضو لجنة التعليم والطلاب بالجامعة | University Education and Student Affairs Committee Member |
| EX06 | رئيس لجنة الدراسات العليا والبحوث بالجامعة | University Postgraduate Studies and Research Committee Chair |
| EX07 | عضو لجنة الدراسات العليا والبحوث بالجامعة | University Postgraduate Studies and Research Committee Member |
| EX08 | رئيس لجنة خدمة المجتمع وتنمية البيئة بالجامعة | University Community Service Committee Chair |
| EX09 | عضو لجنة خدمة المجتمع وتنمية البيئة بالجامعة | University Community Service Committee Member |
| EX10 | مدير وحدة القياس والتقويم المركزية | Central Assessment and Evaluation Unit Director |
| EX11 | نائب مدير وحدة القياس والتقويم المركزية | Deputy Central Assessment and Evaluation Unit Director |
| EX12 | منسق القياس والتقويم بالكلية | Faculty Assessment and Evaluation Coordinator |
| EX13 | مسؤول بنك الأسئلة | Question Bank Custodian |
| EX14 | مدير وحدة الإرشاد الأكاديمي | Academic Advising Unit Director |
| EX15 | منسق وحدة الإرشاد الأكاديمي | Academic Advising Unit Coordinator |
| EX16 | مسؤول مخرجات التعلم والتقييم | Learning Outcomes and Evaluation Officer |
| EX17 | مدير مكتب العميد | Dean's Office Director |
| EX18 | سكرتير مكتب العميد | Dean's Office Secretary |
| EX19 | مسؤول المنح والمساعدات الدراسية | Scholarships and Financial Aid Officer |
| EX20 | مسؤول المعادلات الأكاديمية | Academic Equivalency Officer |
| EX21 | مسؤول التحويلات | Transfer Applications Officer |
| EX22 | مسؤول استخراج الإفادات والشهادات | Certificates and Statements Officer |
| EX23 | مسؤول إخلاء الطرف | Clearance Officer |
| EX24 | مسؤول أرشفة السجلات الأكاديمية | Academic Records Archivist |
| EX25 | رئيس لجنة التظلمات | Appeals Committee Chair |
| EX26 | عضو لجنة مراجعة النتائج | Results Review Committee Member |
| EX27 | عضو لجنة أخلاقيات البحث العلمي | Research Ethics Committee Member |
| EX28 | عضو لجنة معادلة المقررات | Course Equivalency Committee Member |

## 4. Complete canonical permission inventory — 443 distinct keys / 28 domains

Every row below becomes one unique entry in `permission_definitions`; no permission may be assumed to be implied by another key. Keys match the agreed architecture, not necessarily the legacy project strings. Legacy aliases must map explicitly to a canonical key. Keys with `P1/P2*` need a verified ownership or membership check; this is a *classification hint*, NOT an entitlement.

**Mandatory metadata per permission:** stable code, domain, human description, risk classification (P1–P5), allowed scope types, resource type(s), applicable contextual predicates, requires-approval flag, delegable flag, maximum grant duration, revocation rules, applicable regulation/authority, test ID(s), and enabled/status flag.

**P1** own/member, **P2** operational, **P3** administrative, **P4** sensitive, **P5** legally reserved. These labels control review requirements only; they do not form a permission hierarchy. Risk hints below are draft classification to validate with real data/privacy owners. Some keys may be permitted under distinct self-ownership policy rather than an administrative grant. Never enable a P5 grant before authority verification.


### 01 Governance (12)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| governance.policy.view | View for governance / policy, limited to the authorized scope and workflow state. | P1/P2* |
| governance.policy.propose | Propose for governance / policy, limited to the authorized scope and workflow state. | P2 |
| governance.policy.edit_draft | Edit draft for governance / policy, limited to the authorized scope and workflow state. | P2 |
| governance.policy.review | Review for governance / policy, limited to the authorized scope and workflow state. | P1/P2* |
| governance.policy.approve | Reserved governance approval; require verified legal authority source. | P5 (authority verified) |
| governance.policy.publish | Publish for governance / policy, limited to the authorized scope and workflow state. | P3 |
| governance.policy.archive | Archive for governance / policy, limited to the authorized scope and workflow state. | P3 |
| governance.resolution.issue | Issue for governance / resolution, limited to the authorized scope and workflow state. | P5 (authority verified) |
| governance.resolution.revoke | Revoke for governance / resolution, limited to the authorized scope and workflow state. | P3 |
| governance.resolution.view | View for governance / resolution, limited to the authorized scope and workflow state. | P1/P2* |
| governance.structure.propose | Propose for governance / structure, limited to the authorized scope and workflow state. | P2 |
| governance.structure.approve | Approve for governance / structure, limited to the authorized scope and workflow state. | P5 (authority verified) |


### 02 Faculty Management (14)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| faculty.view | View for faculty, limited to the authorized scope and workflow state. | P1/P2* |
| faculty.profile.edit | Edit for faculty / profile, limited to the authorized scope and workflow state. | P2 |
| faculty.members.view | View for faculty / members, limited to the authorized scope and workflow state. | P1/P2* |
| faculty.members.assign | Assign for faculty / members, limited to the authorized scope and workflow state. | P3 |
| faculty.members.remove | Remove for faculty / members, limited to the authorized scope and workflow state. | P2 |
| faculty.appointments.propose | Propose for faculty / appointments, limited to the authorized scope and workflow state. | P2 |
| faculty.appointments.review | Review for faculty / appointments, limited to the authorized scope and workflow state. | P1/P2* |
| faculty.appointments.confirm | Confirm for faculty / appointments, limited to the authorized scope and workflow state. | P2 |
| faculty.plan.create | Create for faculty / plan, limited to the authorized scope and workflow state. | P2 |
| faculty.plan.update | Update for faculty / plan, limited to the authorized scope and workflow state. | P2 |
| faculty.plan.submit | Submit for faculty / plan, limited to the authorized scope and workflow state. | P2 |
| faculty.plan.approve | Approve for faculty / plan, limited to the authorized scope and workflow state. | P3 |
| faculty.statistics.view | View for faculty / statistics, limited to the authorized scope and workflow state. | P1/P2* |
| faculty.reports.export | Export for faculty / reports, limited to the authorized scope and workflow state. | P2 |


### 03 Department Management (12)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| department.view | View for department, limited to the authorized scope and workflow state. | P1/P2* |
| department.profile.update | Update for department / profile, limited to the authorized scope and workflow state. | P2 |
| department.staff.view | View for department / staff, limited to the authorized scope and workflow state. | P1/P2* |
| department.staff.propose_assignment | Propose assignment for department / staff, limited to the authorized scope and workflow state. | P2 |
| department.staff.assign | Assign for department / staff, limited to the authorized scope and workflow state. | P3 |
| department.courses.coordinate | Coordinate for department / courses, limited to the authorized scope and workflow state. | P2 |
| department.workload.propose | Propose for department / workload, limited to the authorized scope and workflow state. | P2 |
| department.workload.approve | Approve for department / workload, limited to the authorized scope and workflow state. | P3 |
| department.plan.create | Create for department / plan, limited to the authorized scope and workflow state. | P2 |
| department.plan.submit | Submit for department / plan, limited to the authorized scope and workflow state. | P2 |
| department.announcements.publish | Publish for department / announcements, limited to the authorized scope and workflow state. | P3 |
| department.reports.view | View for department / reports, limited to the authorized scope and workflow state. | P1/P2* |


### 04 Programs Curriculum Regulations (18)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| program.view | View for program, limited to the authorized scope and workflow state. | P1/P2* |
| program.propose | Propose for program, limited to the authorized scope and workflow state. | P2 |
| program.update_draft | Update draft for program, limited to the authorized scope and workflow state. | P2 |
| program.submit_for_review | Submit for review for program, limited to the authorized scope and workflow state. | P1/P2* |
| program.review | Review for program, limited to the authorized scope and workflow state. | P1/P2* |
| program.approve | Approve for program, limited to the authorized scope and workflow state. | P5 (authority verified) |
| program.archive | Archive for program, limited to the authorized scope and workflow state. | P3 |
| curriculum.view | View for curriculum, limited to the authorized scope and workflow state. | P1/P2* |
| curriculum.propose_change | Propose change for curriculum, limited to the authorized scope and workflow state. | P2 |
| curriculum.review_change | Review change for curriculum, limited to the authorized scope and workflow state. | P1/P2* |
| curriculum.approve_change | Approve change for curriculum, limited to the authorized scope and workflow state. | P5 (authority verified) |
| curriculum.publish_version | Publish version for curriculum, limited to the authorized scope and workflow state. | P3 |
| curriculum.prerequisites.update | Update for curriculum / prerequisites, limited to the authorized scope and workflow state. | P2 |
| curriculum.learning_outcomes.update | Update for curriculum / learning outcomes, limited to the authorized scope and workflow state. | P2 |
| regulations.view | View for regulations, limited to the authorized scope and workflow state. | P1/P2* |
| regulations.propose_amendment | Propose amendment for regulations, limited to the authorized scope and workflow state. | P2 |
| regulations.approve_amendment | Reserved university/statutory body approval; never default Dean grant. | P5 (authority verified) |
| regulations.publish | Publish for regulations, limited to the authorized scope and workflow state. | P3 |


### 05 Courses and Materials (19)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| courses.catalog.view | View for courses / catalog, limited to the authorized scope and workflow state. | P1/P2* |
| courses.catalog.propose | Propose for courses / catalog, limited to the authorized scope and workflow state. | P2 |
| courses.catalog.update | Update for courses / catalog, limited to the authorized scope and workflow state. | P2 |
| courses.catalog.archive | Archive for courses / catalog, limited to the authorized scope and workflow state. | P3 |
| courses.offering.create | Create for courses / offering, limited to the authorized scope and workflow state. | P2 |
| courses.offering.update | Update for courses / offering, limited to the authorized scope and workflow state. | P2 |
| courses.staff.assign | Assign for courses / staff, limited to the authorized scope and workflow state. | P3 |
| courses.staff.remove | Remove for courses / staff, limited to the authorized scope and workflow state. | P2 |
| courses.roster.view | View for courses / roster, limited to the authorized scope and workflow state. | P1/P2* |
| courses.dashboard.manage | Manage for courses / dashboard, limited to the authorized scope and workflow state. | P2 |
| courses.materials.create | Create for courses / materials, limited to the authorized scope and workflow state. | P2 |
| courses.materials.update | Update for courses / materials, limited to the authorized scope and workflow state. | P2 |
| courses.materials.publish | Publish for courses / materials, limited to the authorized scope and workflow state. | P3 |
| courses.materials.archive | Archive for courses / materials, limited to the authorized scope and workflow state. | P3 |
| courses.lectures.create | Create for courses / lectures, limited to the authorized scope and workflow state. | P2 |
| courses.lectures.update | Update for courses / lectures, limited to the authorized scope and workflow state. | P2 |
| courses.sections.manage | Manage for courses / sections, limited to the authorized scope and workflow state. | P2 |
| courses.discussions.moderate | Moderate for courses / discussions, limited to the authorized scope and workflow state. | P2 |
| courses.feedback.view | View for courses / feedback, limited to the authorized scope and workflow state. | P1/P2* |


### 06 Admissions Registration (21)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| admissions.applications.submit | Submit for admissions / applications, limited to the authorized scope and workflow state. | P2 |
| admissions.applications.view_assigned | View assigned for admissions / applications, limited to the authorized scope and workflow state. | P1/P2* |
| admissions.applications.review | Review for admissions / applications, limited to the authorized scope and workflow state. | P1/P2* |
| admissions.documents.verify | Verify for admissions / documents, limited to the authorized scope and workflow state. | P2 |
| admissions.applications.recommend | Recommend for admissions / applications, limited to the authorized scope and workflow state. | P2 |
| admissions.applications.approve | Finalize admissions only for formally authorized acceptance workflow. | P3 |
| admissions.applications.reject | Reject for admissions / applications, limited to the authorized scope and workflow state. | P2 |
| admissions.applications.request_changes | Request changes for admissions / applications, limited to the authorized scope and workflow state. | P1/P2* |
| registration.enroll | Enroll for registration, limited to the authorized scope and workflow state. | P2 |
| registration.drop | Drop for registration, limited to the authorized scope and workflow state. | P2 |
| registration.withdraw | Withdraw for registration, limited to the authorized scope and workflow state. | P2 |
| registration.override_prerequisite | Make limited recorded exception in valid academic period. | P3 |
| registration.override_load | Override load for registration, limited to the authorized scope and workflow state. | P3 |
| registration.freeze | Freeze for registration, limited to the authorized scope and workflow state. | P2 |
| registration.resume | Resume for registration, limited to the authorized scope and workflow state. | P2 |
| registration.transfer.request | Request for registration / transfer, limited to the authorized scope and workflow state. | P1/P2* |
| registration.transfer.review | Review for registration / transfer, limited to the authorized scope and workflow state. | P1/P2* |
| registration.transfer.approve | Approve for registration / transfer, limited to the authorized scope and workflow state. | P3 |
| registration.equivalency.propose | Propose for registration / equivalency, limited to the authorized scope and workflow state. | P2 |
| registration.equivalency.review | Review for registration / equivalency, limited to the authorized scope and workflow state. | P1/P2* |
| registration.equivalency.approve | Approve for registration / equivalency, limited to the authorized scope and workflow state. | P3 |


### 07 Scheduling Rooms (15)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| schedule.view | View for schedule, limited to the authorized scope and workflow state. | P1/P2* |
| schedule.draft.create | Create for schedule / draft, limited to the authorized scope and workflow state. | P2 |
| schedule.draft.update | Update for schedule / draft, limited to the authorized scope and workflow state. | P2 |
| schedule.conflicts.resolve | Resolve for schedule / conflicts, limited to the authorized scope and workflow state. | P2 |
| schedule.review | Review for schedule, limited to the authorized scope and workflow state. | P1/P2* |
| schedule.approve | Approve for schedule, limited to the authorized scope and workflow state. | P3 |
| schedule.publish | Publish for schedule, limited to the authorized scope and workflow state. | P3 |
| schedule.session.reschedule | Reschedule for schedule / session, limited to the authorized scope and workflow state. | P2 |
| schedule.session.cancel | Cancel for schedule / session, limited to the authorized scope and workflow state. | P2 |
| schedule.substitution.assign | Assign for schedule / substitution, limited to the authorized scope and workflow state. | P3 |
| rooms.view | View for rooms, limited to the authorized scope and workflow state. | P1/P2* |
| rooms.reserve | Reserve for rooms, limited to the authorized scope and workflow state. | P2 |
| rooms.release | Release for rooms, limited to the authorized scope and workflow state. | P2 |
| rooms.manage_availability | Manage availability for rooms, limited to the authorized scope and workflow state. | P3 |
| schedule.export | Export for schedule, limited to the authorized scope and workflow state. | P2 |


### 08 Attendance (11)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| attendance.view_own | View own for attendance, limited to the authorized scope and workflow state. | P1/P2* |
| attendance.view_assigned | View assigned for attendance, limited to the authorized scope and workflow state. | P1/P2* |
| attendance.mark | Mark for attendance, limited to the authorized scope and workflow state. | P2 |
| attendance.correct | Correct for attendance, limited to the authorized scope and workflow state. | P2 |
| attendance.finalize | Finalize for attendance, limited to the authorized scope and workflow state. | P2 |
| attendance.excuse.submit | Submit for attendance / excuse, limited to the authorized scope and workflow state. | P2 |
| attendance.excuse.review | Review for attendance / excuse, limited to the authorized scope and workflow state. | P1/P2* |
| attendance.excuse.approve | Approve for attendance / excuse, limited to the authorized scope and workflow state. | P3 |
| attendance.warning.propose | Propose for attendance / warning, limited to the authorized scope and workflow state. | P2 |
| attendance.warning.issue | Issue for attendance / warning, limited to the authorized scope and workflow state. | P2 |
| attendance.reports.view | View for attendance / reports, limited to the authorized scope and workflow state. | P1/P2* |


### 09 Assignments Quizzes (18)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| assignments.create | Create for assignments, limited to the authorized scope and workflow state. | P2 |
| assignments.update | Update for assignments, limited to the authorized scope and workflow state. | P2 |
| assignments.publish | Publish for assignments, limited to the authorized scope and workflow state. | P3 |
| assignments.close | Close for assignments, limited to the authorized scope and workflow state. | P2 |
| assignments.extend_deadline | Extend deadline for assignments, limited to the authorized scope and workflow state. | P2 |
| assignments.view_submissions | View submissions for assignments, limited to the authorized scope and workflow state. | P1/P2* |
| assignments.grade | Grade for assignments, limited to the authorized scope and workflow state. | P2 |
| assignments.feedback.write | Write for assignments / feedback, limited to the authorized scope and workflow state. | P2 |
| assignments.grades.release | Release for assignments / grades, limited to the authorized scope and workflow state. | P2 |
| assignments.submission.submit | Submit for assignments / submission, limited to the authorized scope and workflow state. | P1/P2* |
| assignments.submission.resubmit | Resubmit for assignments / submission, limited to the authorized scope and workflow state. | P2 |
| quizzes.create | Create for quizzes, limited to the authorized scope and workflow state. | P2 |
| quizzes.update | Update for quizzes, limited to the authorized scope and workflow state. | P2 |
| quizzes.publish | Publish for quizzes, limited to the authorized scope and workflow state. | P3 |
| quizzes.attempt | Attempt for quizzes, limited to the authorized scope and workflow state. | P1/P2* |
| quizzes.grade | Grade for quizzes, limited to the authorized scope and workflow state. | P2 |
| quizzes.results.release | Release for quizzes / results, limited to the authorized scope and workflow state. | P2 |
| quizzes.attempt.reset | Reset for quizzes / attempt, limited to the authorized scope and workflow state. | P1/P2* |


### 10 Exams Question Banks (19)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| exams.plan.create | Create for exams / plan, limited to the authorized scope and workflow state. | P2 |
| exams.plan.review | Review for exams / plan, limited to the authorized scope and workflow state. | P1/P2* |
| exams.plan.approve | Approve for exams / plan, limited to the authorized scope and workflow state. | P3 |
| exams.schedule.publish | Publish for exams / schedule, limited to the authorized scope and workflow state. | P3 |
| exams.paper.create | Create for exams / paper, limited to the authorized scope and workflow state. | P2 |
| exams.paper.review | Review for exams / paper, limited to the authorized scope and workflow state. | P1/P2* |
| exams.paper.approve | Approve for exams / paper, limited to the authorized scope and workflow state. | P3 |
| exams.paper.release | Release for exams / paper, limited to the authorized scope and workflow state. | P4 |
| exams.question_bank.create | Create for exams / question bank, limited to the authorized scope and workflow state. | P4 |
| exams.question_bank.edit | Edit for exams / question bank, limited to the authorized scope and workflow state. | P4 |
| exams.question_bank.review | Review for exams / question bank, limited to the authorized scope and workflow state. | P4 |
| exams.question_bank.access | Read only assigned confidential questions for an authorized exam phase. | P4 |
| exams.invigilation.assign | Assign for exams / invigilation, limited to the authorized scope and workflow state. | P3 |
| exams.invigilation.record_incident | Record incident for exams / invigilation, limited to the authorized scope and workflow state. | P2 |
| exams.incident.review | Review for exams / incident, limited to the authorized scope and workflow state. | P1/P2* |
| exams.absence.record | Record for exams / absence, limited to the authorized scope and workflow state. | P2 |
| exams.makeup.request | Request for exams / makeup, limited to the authorized scope and workflow state. | P1/P2* |
| exams.makeup.approve | Approve for exams / makeup, limited to the authorized scope and workflow state. | P3 |
| exams.results.analyze | Analyze for exams / results, limited to the authorized scope and workflow state. | P2 |


### 11 Grades Results (17)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| grades.view_own | Student may view only their own grades when visibility policy permits. | P1/P2* |
| grades.view_assigned | View assigned for grades, limited to the authorized scope and workflow state. | P1/P2* |
| grades.enter | Enter for grades, limited to the authorized scope and workflow state. | P2 |
| grades.edit_draft | Edit draft for grades, limited to the authorized scope and workflow state. | P2 |
| grades.submit | Submit for grades, limited to the authorized scope and workflow state. | P2 |
| grades.review | Review for grades, limited to the authorized scope and workflow state. | P1/P2* |
| grades.verify | Verify for grades, limited to the authorized scope and workflow state. | P2 |
| grades.approve | Approve grades as a distinct authorized reviewer under valid institution rule. | P4 |
| grades.publish | Release only approved grade version in allowed publication window. | P3 |
| grades.lock | Lock for grades, limited to the authorized scope and workflow state. | P2 |
| grades.correction.request | Request for grades / correction, limited to the authorized scope and workflow state. | P4 |
| grades.correction.review | Review for grades / correction, limited to the authorized scope and workflow state. | P4 |
| grades.correction.approve | Approve for grades / correction, limited to the authorized scope and workflow state. | P4 |
| grades.correction.apply | Apply an already approved, auditable correction; cannot self-authorize. | P4 |
| grades.gpa.calculate | Execute sanctioned GPA derivation; cannot write an arbitrary GPA. | P2 |
| grades.transcript.generate | Generate for grades / transcript, limited to the authorized scope and workflow state. | P2 |
| grades.statistics.view | View for grades / statistics, limited to the authorized scope and workflow state. | P1/P2* |


### 12 Student Affairs Advising (16)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| students.profile.view_own | View own for students / profile, limited to the authorized scope and workflow state. | P1/P2* |
| students.profile.update_own | Update own for students / profile, limited to the authorized scope and workflow state. | P2 |
| students.records.view_assigned | View assigned for students / records, limited to the authorized scope and workflow state. | P1/P2* |
| students.records.update | Edit only approved fields; no silent grade changes. | P2 |
| students.status.propose_change | Propose change for students / status, limited to the authorized scope and workflow state. | P2 |
| students.status.approve_change | Approve change for students / status, limited to the authorized scope and workflow state. | P3 |
| students.warning.issue | Issue for students / warning, limited to the authorized scope and workflow state. | P2 |
| students.warning.clear | Clear for students / warning, limited to the authorized scope and workflow state. | P2 |
| advising.students.assign | Assign for advising / students, limited to the authorized scope and workflow state. | P3 |
| advising.students.view | View for advising / students, limited to the authorized scope and workflow state. | P1/P2* |
| advising.notes.create | Create for advising / notes, limited to the authorized scope and workflow state. | P2 |
| advising.recommendation.submit | Submit for advising / recommendation, limited to the authorized scope and workflow state. | P2 |
| advising.academic_plan.propose | Propose for advising / academic plan, limited to the authorized scope and workflow state. | P2 |
| students.support.request | Request for students / support, limited to the authorized scope and workflow state. | P1/P2* |
| students.support.review | Review for students / support, limited to the authorized scope and workflow state. | P1/P2* |
| students.support.refer | Refer for students / support, limited to the authorized scope and workflow state. | P2 |


### 13 Graduation Certificates (14)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| graduation.eligibility.evaluate | Evaluate for graduation / eligibility, limited to the authorized scope and workflow state. | P2 |
| graduation.eligibility.review | Review for graduation / eligibility, limited to the authorized scope and workflow state. | P1/P2* |
| graduation.clearance.request | Request for graduation / clearance, limited to the authorized scope and workflow state. | P1/P2* |
| graduation.clearance.process | Process for graduation / clearance, limited to the authorized scope and workflow state. | P2 |
| graduation.list.propose | Propose for graduation / list, limited to the authorized scope and workflow state. | P2 |
| graduation.list.review | Review for graduation / list, limited to the authorized scope and workflow state. | P1/P2* |
| graduation.list.approve | Approve for graduation / list, limited to the authorized scope and workflow state. | P5 (authority verified) |
| certificates.request | Request for certificates, limited to the authorized scope and workflow state. | P1/P2* |
| certificates.prepare | Prepare for certificates, limited to the authorized scope and workflow state. | P2 |
| certificates.verify | Verify for certificates, limited to the authorized scope and workflow state. | P2 |
| certificates.issue | Issue only verified institutionally approved certificates. | P2 |
| transcripts.request | Request for transcripts, limited to the authorized scope and workflow state. | P1/P2* |
| transcripts.issue | Issue for transcripts, limited to the authorized scope and workflow state. | P2 |
| transcripts.verify | Verify for transcripts, limited to the authorized scope and workflow state. | P2 |


### 14 Personnel (19)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| personnel.directory.view | View for personnel / directory, limited to the authorized scope and workflow state. | P1/P2* |
| personnel.records.view_scoped | View scoped for personnel / records, limited to the authorized scope and workflow state. | P4 |
| personnel.appointment.propose | Propose for personnel / appointment, limited to the authorized scope and workflow state. | P4 |
| personnel.appointment.review | Review for personnel / appointment, limited to the authorized scope and workflow state. | P4 |
| personnel.appointment.approve | Approve for personnel / appointment, limited to the authorized scope and workflow state. | P5 (authority verified) |
| personnel.appointment.record | Record an already authorized appointment decision; not create legal appointment. | P4 |
| personnel.assignment.create | Create for personnel / assignment, limited to the authorized scope and workflow state. | P3 |
| personnel.assignment.update | Update for personnel / assignment, limited to the authorized scope and workflow state. | P3 |
| personnel.assignment.end | End for personnel / assignment, limited to the authorized scope and workflow state. | P3 |
| personnel.leave.request | Request for personnel / leave, limited to the authorized scope and workflow state. | P1/P2* |
| personnel.leave.review | Review for personnel / leave, limited to the authorized scope and workflow state. | P1/P2* |
| personnel.leave.approve | Approve for personnel / leave, limited to the authorized scope and workflow state. | P3 |
| personnel.workload.view | View for personnel / workload, limited to the authorized scope and workflow state. | P1/P2* |
| personnel.workload.propose | Propose for personnel / workload, limited to the authorized scope and workflow state. | P2 |
| personnel.workload.confirm | Confirm for personnel / workload, limited to the authorized scope and workflow state. | P2 |
| personnel.promotion.propose | Propose for personnel / promotion, limited to the authorized scope and workflow state. | P3 |
| personnel.promotion.review | Review for personnel / promotion, limited to the authorized scope and workflow state. | P3 |
| personnel.promotion.record | Record authorized promotion outcome; not unilaterally promote. | P5 (authority verified) |
| personnel.performance.review | Review for personnel / performance, limited to the authorized scope and workflow state. | P1/P2* |


### 15 Projects Collaboration (16)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| projects.create | Create for projects, limited to the authorized scope and workflow state. | P2 |
| projects.update | Update for projects, limited to the authorized scope and workflow state. | P2 |
| projects.archive | Archive for projects, limited to the authorized scope and workflow state. | P3 |
| projects.members.invite | Invite for projects / members, limited to the authorized scope and workflow state. | P2 |
| projects.members.remove | Remove for projects / members, limited to the authorized scope and workflow state. | P2 |
| projects.tasks.create | Create for projects / tasks, limited to the authorized scope and workflow state. | P2 |
| projects.tasks.assign | Assign for projects / tasks, limited to the authorized scope and workflow state. | P3 |
| projects.tasks.update | Update for projects / tasks, limited to the authorized scope and workflow state. | P2 |
| projects.tasks.complete | Complete for projects / tasks, limited to the authorized scope and workflow state. | P2 |
| projects.milestones.manage | Manage for projects / milestones, limited to the authorized scope and workflow state. | P2 |
| projects.deliverables.submit | Submit for projects / deliverables, limited to the authorized scope and workflow state. | P2 |
| projects.deliverables.review | Review for projects / deliverables, limited to the authorized scope and workflow state. | P1/P2* |
| projects.deliverables.approve | Approve for projects / deliverables, limited to the authorized scope and workflow state. | P3 |
| projects.feedback.write | Write for projects / feedback, limited to the authorized scope and workflow state. | P2 |
| projects.deadlines.update | Update for projects / deadlines, limited to the authorized scope and workflow state. | P2 |
| projects.team.manage | Manage for projects / team, limited to the authorized scope and workflow state. | P2 |


### 16 Messaging (15)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| messages.direct.create | Create for messages / direct, limited to the authorized scope and workflow state. | P1/P2* |
| messages.team.create | Create for messages / team, limited to the authorized scope and workflow state. | P1/P2* |
| messages.project.create | Create for messages / project, limited to the authorized scope and workflow state. | P1/P2* |
| messages.send | Send for messages, limited to the authorized scope and workflow state. | P1/P2* |
| messages.reply | Reply for messages, limited to the authorized scope and workflow state. | P1/P2* |
| messages.react | React for messages, limited to the authorized scope and workflow state. | P1/P2* |
| messages.edit_own | Edit own for messages, limited to the authorized scope and workflow state. | P1/P2* |
| messages.delete_own | Delete own for messages, limited to the authorized scope and workflow state. | P1/P2* |
| messages.forward | Forward for messages, limited to the authorized scope and workflow state. | P1/P2* |
| messages.attach | Attach for messages, limited to the authorized scope and workflow state. | P1/P2* |
| messages.search_member_content | Search only conversations where actor is currently an authorized participant. | P1/P2* |
| messages.group.invite | Invite for messages / group, limited to the authorized scope and workflow state. | P1/P2* |
| messages.group.remove_member | Remove member for messages / group, limited to the authorized scope and workflow state. | P1/P2* |
| messages.group.edit_settings | Edit settings for messages / group, limited to the authorized scope and workflow state. | P1/P2* |
| messages.group.moderate | Moderate only designated group, never general private-message access. | P1/P2* |


### 17 Announcements (14)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| announcements.view | View for announcements, limited to the authorized scope and workflow state. | P1/P2* |
| announcements.create | Create for announcements, limited to the authorized scope and workflow state. | P2 |
| announcements.edit_own | Edit own for announcements, limited to the authorized scope and workflow state. | P2 |
| announcements.edit_scoped | Edit scoped for announcements, limited to the authorized scope and workflow state. | P2 |
| announcements.submit | Submit for announcements, limited to the authorized scope and workflow state. | P2 |
| announcements.review | Review for announcements, limited to the authorized scope and workflow state. | P1/P2* |
| announcements.approve | Approve for announcements, limited to the authorized scope and workflow state. | P3 |
| announcements.publish | Publish only to permitted audience at authorized level. | P3 |
| announcements.schedule | Schedule for announcements, limited to the authorized scope and workflow state. | P2 |
| announcements.archive | Archive for announcements, limited to the authorized scope and workflow state. | P3 |
| announcements.pin | Pin for announcements, limited to the authorized scope and workflow state. | P2 |
| announcements.comment | Comment for announcements, limited to the authorized scope and workflow state. | P2 |
| announcements.react | React for announcements, limited to the authorized scope and workflow state. | P2 |
| announcements.moderate_comments | Moderate comments for announcements, limited to the authorized scope and workflow state. | P2 |


### 18 Documents Notes (16)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| documents.personal.create | Create for documents / personal, limited to the authorized scope and workflow state. | P1/P2* |
| documents.personal.edit | Edit for documents / personal, limited to the authorized scope and workflow state. | P1/P2* |
| documents.personal.delete | Delete only user-owned content, preserving applicable retention requirements. | P1/P2* |
| documents.shared.upload | Upload for documents / shared, limited to the authorized scope and workflow state. | P2 |
| documents.shared.update | Update for documents / shared, limited to the authorized scope and workflow state. | P2 |
| documents.shared.publish | Publish for documents / shared, limited to the authorized scope and workflow state. | P3 |
| documents.shared.download | Download for documents / shared, limited to the authorized scope and workflow state. | P2 |
| documents.shared.manage_access | Manage access for documents / shared, limited to the authorized scope and workflow state. | P3 |
| documents.official.submit | Submit for documents / official, limited to the authorized scope and workflow state. | P2 |
| documents.official.review | Review for documents / official, limited to the authorized scope and workflow state. | P1/P2* |
| documents.official.verify | Verify for documents / official, limited to the authorized scope and workflow state. | P2 |
| documents.official.archive | Archive for documents / official, limited to the authorized scope and workflow state. | P3 |
| notes.personal.create | Create for notes / personal, limited to the authorized scope and workflow state. | P1/P2* |
| notes.personal.update | Update for notes / personal, limited to the authorized scope and workflow state. | P1/P2* |
| notes.personal.share | Share own note with selected participants; no admin bypass. | P1/P2* |
| notes.collaborative.edit | Edit for notes / collaborative, limited to the authorized scope and workflow state. | P2 |


### 19 Calendar Events (14)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| calendar.personal.manage | Manage for calendar / personal, limited to the authorized scope and workflow state. | P1/P2* |
| calendar.academic.view | View for calendar / academic, limited to the authorized scope and workflow state. | P1/P2* |
| calendar.academic.create | Create for calendar / academic, limited to the authorized scope and workflow state. | P2 |
| calendar.academic.update | Update for calendar / academic, limited to the authorized scope and workflow state. | P2 |
| calendar.academic.cancel | Cancel for calendar / academic, limited to the authorized scope and workflow state. | P2 |
| calendar.academic.publish | Publish for calendar / academic, limited to the authorized scope and workflow state. | P3 |
| events.create | Create for events, limited to the authorized scope and workflow state. | P2 |
| events.review | Review for events, limited to the authorized scope and workflow state. | P1/P2* |
| events.approve | Approve for events, limited to the authorized scope and workflow state. | P3 |
| events.attendance.manage | Manage for events / attendance, limited to the authorized scope and workflow state. | P2 |
| notifications.preferences.manage_own | Manage own for notifications / preferences, limited to the authorized scope and workflow state. | P2 |
| notifications.academic.send | Send for notifications / academic, limited to the authorized scope and workflow state. | P2 |
| notifications.announcement.send | Send only an announcement already approved for that audience. | P2 |
| notifications.reminder.schedule | Schedule for notifications / reminder, limited to the authorized scope and workflow state. | P2 |


### 20 Research Postgraduate (18)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| research.proposal.create | Create for research / proposal, limited to the authorized scope and workflow state. | P2 |
| research.proposal.review | Review for research / proposal, limited to the authorized scope and workflow state. | P1/P2* |
| research.proposal.approve | Approve for research / proposal, limited to the authorized scope and workflow state. | P3 |
| research.supervisor.assign | Assign for research / supervisor, limited to the authorized scope and workflow state. | P3 |
| research.project.manage | Manage for research / project, limited to the authorized scope and workflow state. | P2 |
| research.progress.submit | Submit for research / progress, limited to the authorized scope and workflow state. | P2 |
| research.progress.review | Review for research / progress, limited to the authorized scope and workflow state. | P1/P2* |
| research.ethics.submit | Submit for research / ethics, limited to the authorized scope and workflow state. | P2 |
| research.ethics.review | Review for research / ethics, limited to the authorized scope and workflow state. | P1/P2* |
| research.ethics.approve | Require ethics committee mandate and conflict-free decision. | P4 |
| research.outputs.record | Record for research / outputs, limited to the authorized scope and workflow state. | P2 |
| postgraduate.registration.review | Review for postgraduate / registration, limited to the authorized scope and workflow state. | P1/P2* |
| postgraduate.thesis.submit | Submit for postgraduate / thesis, limited to the authorized scope and workflow state. | P2 |
| postgraduate.thesis.review | Review for postgraduate / thesis, limited to the authorized scope and workflow state. | P1/P2* |
| postgraduate.committee.propose | Propose for postgraduate / committee, limited to the authorized scope and workflow state. | P2 |
| postgraduate.committee.approve | Approve for postgraduate / committee, limited to the authorized scope and workflow state. | P3 |
| postgraduate.defense.record | Record for postgraduate / defense, limited to the authorized scope and workflow state. | P2 |
| postgraduate.degree.recommend | Recommend for postgraduate / degree, limited to the authorized scope and workflow state. | P2 |


### 21 Quality Assessment (15)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| quality.evidence.submit | Submit for quality / evidence, limited to the authorized scope and workflow state. | P2 |
| quality.evidence.review | Review for quality / evidence, limited to the authorized scope and workflow state. | P1/P2* |
| quality.indicators.record | Record for quality / indicators, limited to the authorized scope and workflow state. | P2 |
| quality.indicators.validate | Validate for quality / indicators, limited to the authorized scope and workflow state. | P2 |
| quality.self_study.prepare | Prepare for quality / self study, limited to the authorized scope and workflow state. | P2 |
| quality.self_study.review | Review for quality / self study, limited to the authorized scope and workflow state. | P1/P2* |
| quality.accreditation.manage | Manage for quality / accreditation, limited to the authorized scope and workflow state. | P2 |
| quality.improvement.propose | Propose for quality / improvement, limited to the authorized scope and workflow state. | P2 |
| quality.improvement.track | Track for quality / improvement, limited to the authorized scope and workflow state. | P2 |
| assessment.blueprint.create | Create for assessment / blueprint, limited to the authorized scope and workflow state. | P2 |
| assessment.blueprint.review | Review for assessment / blueprint, limited to the authorized scope and workflow state. | P1/P2* |
| assessment.analysis.view | View for assessment / analysis, limited to the authorized scope and workflow state. | P1/P2* |
| assessment.report.generate | Generate for assessment / report, limited to the authorized scope and workflow state. | P2 |
| assessment.report.approve | Approve for assessment / report, limited to the authorized scope and workflow state. | P3 |
| assessment.learning_outcomes.map | Map for assessment / learning outcomes, limited to the authorized scope and workflow state. | P2 |


### 22 Clinical Laboratory (15)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| clinical.placements.propose | Propose for clinical / placements, limited to the authorized scope and workflow state. | P2 |
| clinical.placements.assign | Assign for clinical / placements, limited to the authorized scope and workflow state. | P3 |
| clinical.rotations.schedule | Schedule for clinical / rotations, limited to the authorized scope and workflow state. | P2 |
| clinical.attendance.record | Record for clinical / attendance, limited to the authorized scope and workflow state. | P2 |
| clinical.logbook.submit | Submit for clinical / logbook, limited to the authorized scope and workflow state. | P2 |
| clinical.logbook.review | Review for clinical / logbook, limited to the authorized scope and workflow state. | P1/P2* |
| clinical.evaluation.enter | Enter for clinical / evaluation, limited to the authorized scope and workflow state. | P2 |
| clinical.evaluation.approve | Approve for clinical / evaluation, limited to the authorized scope and workflow state. | P3 |
| internship.progress.view | View for internship / progress, limited to the authorized scope and workflow state. | P1/P2* |
| internship.completion.verify | Verify for internship / completion, limited to the authorized scope and workflow state. | P2 |
| laboratory.sessions.schedule | Schedule for laboratory / sessions, limited to the authorized scope and workflow state. | P2 |
| laboratory.equipment.request | Request for laboratory / equipment, limited to the authorized scope and workflow state. | P1/P2* |
| laboratory.equipment.record | Record for laboratory / equipment, limited to the authorized scope and workflow state. | P2 |
| laboratory.incident.report | Report for laboratory / incident, limited to the authorized scope and workflow state. | P2 |
| laboratory.safety.acknowledge | Acknowledge for laboratory / safety, limited to the authorized scope and workflow state. | P2 |


### 23 Finance Scholarships (18)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| finance.fees.view_own | View own for finance / fees, limited to the authorized scope and workflow state. | P1/P2* |
| finance.fees.view_assigned | View assigned for finance / fees, limited to the authorized scope and workflow state. | P1/P2* |
| finance.fees.assess | Assess for finance / fees, limited to the authorized scope and workflow state. | P2 |
| finance.payment.record | Record verified payment evidence; no ability to mint successful payments. | P2 |
| finance.payment.verify | Verify for finance / payment, limited to the authorized scope and workflow state. | P2 |
| finance.adjustment.propose | Propose for finance / adjustment, limited to the authorized scope and workflow state. | P2 |
| finance.adjustment.approve | Approve documented financial adjustment within budget/authority. | P3 |
| finance.refund.request | Request for finance / refund, limited to the authorized scope and workflow state. | P1/P2* |
| finance.refund.review | Review for finance / refund, limited to the authorized scope and workflow state. | P1/P2* |
| finance.refund.approve | Approve refund only with independent reviewer / conflict checks. | P4 |
| scholarships.apply | Apply for scholarships, limited to the authorized scope and workflow state. | P1/P2* |
| scholarships.review | Review for scholarships, limited to the authorized scope and workflow state. | P1/P2* |
| scholarships.recommend | Recommend for scholarships, limited to the authorized scope and workflow state. | P2 |
| scholarships.approve | Approve for scholarships, limited to the authorized scope and workflow state. | P3 |
| finance.reports.view | View for finance / reports, limited to the authorized scope and workflow state. | P1/P2* |
| procurement.request | Request for procurement, limited to the authorized scope and workflow state. | P1/P2* |
| procurement.review | Review for procurement, limited to the authorized scope and workflow state. | P1/P2* |
| procurement.approve | Approve for procurement, limited to the authorized scope and workflow state. | P3 |


### 24 Campus Services (17)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| housing.apply | Apply for housing, limited to the authorized scope and workflow state. | P1/P2* |
| housing.application.review | Review for housing / application, limited to the authorized scope and workflow state. | P1/P2* |
| housing.assignment.propose | Propose for housing / assignment, limited to the authorized scope and workflow state. | P3 |
| housing.assignment.approve | Approve for housing / assignment, limited to the authorized scope and workflow state. | P3 |
| housing.room.change | Change for housing / room, limited to the authorized scope and workflow state. | P2 |
| housing.request.maintain | Maintain for housing / request, limited to the authorized scope and workflow state. | P1/P2* |
| activities.event.create | Create for activities / event, limited to the authorized scope and workflow state. | P2 |
| activities.event.review | Review for activities / event, limited to the authorized scope and workflow state. | P1/P2* |
| activities.event.approve | Approve for activities / event, limited to the authorized scope and workflow state. | P3 |
| activities.participants.manage | Manage for activities / participants, limited to the authorized scope and workflow state. | P2 |
| student_unions.membership.manage | Manage for student unions / membership, limited to the authorized scope and workflow state. | P2 |
| student_unions.elections.record | Record for student unions / elections, limited to the authorized scope and workflow state. | P2 |
| library.catalog.view | View for library / catalog, limited to the authorized scope and workflow state. | P1/P2* |
| library.items.borrow | Borrow for library / items, limited to the authorized scope and workflow state. | P2 |
| library.items.return | Return for library / items, limited to the authorized scope and workflow state. | P2 |
| library.catalog.update | Update for library / catalog, limited to the authorized scope and workflow state. | P2 |
| library.loans.manage | Manage for library / loans, limited to the authorized scope and workflow state. | P2 |


### 25 Complaints Appeals (19)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| complaints.submit | Submit for complaints, limited to the authorized scope and workflow state. | P2 |
| complaints.view_own | View own for complaints, limited to the authorized scope and workflow state. | P1/P2* |
| complaints.intake | Intake for complaints, limited to the authorized scope and workflow state. | P2 |
| complaints.classify | Classify for complaints, limited to the authorized scope and workflow state. | P2 |
| complaints.assign | Assign for complaints, limited to the authorized scope and workflow state. | P3 |
| complaints.investigate | Investigate for complaints, limited to the authorized scope and workflow state. | P2 |
| complaints.respond | Respond for complaints, limited to the authorized scope and workflow state. | P2 |
| complaints.close | Close for complaints, limited to the authorized scope and workflow state. | P2 |
| appeals.submit | Submit for appeals, limited to the authorized scope and workflow state. | P2 |
| appeals.review | Review for appeals, limited to the authorized scope and workflow state. | P1/P2* |
| appeals.recommend | Recommend for appeals, limited to the authorized scope and workflow state. | P2 |
| appeals.decide | Decide assigned case under qualified impartial committee/authority. | P4 |
| disciplinary.case.open | Open for disciplinary / case, limited to the authorized scope and workflow state. | P2 |
| disciplinary.evidence.record | Record for disciplinary / evidence, limited to the authorized scope and workflow state. | P2 |
| disciplinary.hearing.record | Record for disciplinary / hearing, limited to the authorized scope and workflow state. | P2 |
| disciplinary.decision.approve | Approve for disciplinary / decision, limited to the authorized scope and workflow state. | P4 |
| disciplinary.decision.notify | Notify for disciplinary / decision, limited to the authorized scope and workflow state. | P2 |
| disciplinary.appeal.process | Process for disciplinary / appeal, limited to the authorized scope and workflow state. | P2 |
| disciplinary.case.close | Close for disciplinary / case, limited to the authorized scope and workflow state. | P2 |


### 26 Councils Committees (14)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| councils.meetings.schedule | Schedule for councils / meetings, limited to the authorized scope and workflow state. | P2 |
| councils.agenda.create | Create for councils / agenda, limited to the authorized scope and workflow state. | P2 |
| councils.agenda.submit | Submit for councils / agenda, limited to the authorized scope and workflow state. | P2 |
| councils.agenda.approve | Approve for councils / agenda, limited to the authorized scope and workflow state. | P3 |
| councils.minutes.record | Record for councils / minutes, limited to the authorized scope and workflow state. | P2 |
| councils.minutes.review | Review for councils / minutes, limited to the authorized scope and workflow state. | P1/P2* |
| councils.minutes.confirm | Confirm for councils / minutes, limited to the authorized scope and workflow state. | P2 |
| councils.vote.cast | Require active seat, eligibility, quorum and no conflict; do not infer from title. | P2 |
| councils.resolution.propose | Propose for councils / resolution, limited to the authorized scope and workflow state. | P2 |
| councils.resolution.adopt | Record actual council adoption after voting and quorum verification. | P5 (authority verified) |
| councils.resolution.publish | Publish for councils / resolution, limited to the authorized scope and workflow state. | P3 |
| committees.case.assign | Assign for committees / case, limited to the authorized scope and workflow state. | P3 |
| committees.recommendation.submit | Submit for committees / recommendation, limited to the authorized scope and workflow state. | P2 |
| committees.decision.record | Record for committees / decision, limited to the authorized scope and workflow state. | P2 |


### 27 Access Governance (15)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| access.members.view | View for access / members, limited to the authorized scope and workflow state. | P1/P2* |
| access.permissions.view | View for access / permissions, limited to the authorized scope and workflow state. | P1/P2* |
| access.grants.view | View for access / grants, limited to the authorized scope and workflow state. | P3 |
| access.grants.request | Request for access / grants, limited to the authorized scope and workflow state. | P3 |
| access.grants.review | Review for access / grants, limited to the authorized scope and workflow state. | P3 |
| access.grants.grant | Issue only a grant within the actor's grantable capability set and scope. | P4 |
| access.grants.revoke | Revoke grants only within legitimate revocation authority. | P3 |
| access.grants.extend | Extend for access / grants, limited to the authorized scope and workflow state. | P3 |
| access.grants.suspend | Suspend for access / grants, limited to the authorized scope and workflow state. | P3 |
| access.delegations.create | Create bounded delegation with independent provenance and max bounds. | P4 |
| access.delegations.revoke | Revoke for access / delegations, limited to the authorized scope and workflow state. | P4 |
| access.delegations.view | View for access / delegations, limited to the authorized scope and workflow state. | P4 |
| access.approvals.request | Request for access / approvals, limited to the authorized scope and workflow state. | P1/P2* |
| access.approvals.decide | Decide for access / approvals, limited to the authorized scope and workflow state. | P2 |
| access.history.view | View for access / history, limited to the authorized scope and workflow state. | P1/P2* |


### 28 Reports Analytics (12)

| Permission key | Authorized operation / constraint | Draft risk |
|---|---|---|
| reports.personal.view | View for reports / personal, limited to the authorized scope and workflow state. | P1/P2* |
| reports.course.view | View for reports / course, limited to the authorized scope and workflow state. | P1/P2* |
| reports.department.view | View for reports / department, limited to the authorized scope and workflow state. | P1/P2* |
| reports.faculty.view | View for reports / faculty, limited to the authorized scope and workflow state. | P1/P2* |
| reports.university.view | View for reports / university, limited to the authorized scope and workflow state. | P1/P2* |
| reports.academic.generate | Generate for reports / academic, limited to the authorized scope and workflow state. | P2 |
| reports.administrative.generate | Generate for reports / administrative, limited to the authorized scope and workflow state. | P2 |
| reports.financial.generate | Generate for reports / financial, limited to the authorized scope and workflow state. | P4 |
| reports.export | Export only fields and rows authorized by separate export policy. | P2 |
| reports.share | Share for reports, limited to the authorized scope and workflow state. | P2 |
| reports.aggregate.view | View for reports / aggregate, limited to the authorized scope and workflow state. | P1/P2* |
| reports.sensitive.view | Require separate sensitive-data authority and audit. | P4 |


### Permission catalog operational rules

- The canonical permission key is immutable once published; introduce migration aliases if renaming.
- Permission definitions do not grant access by themselves. Permissions issued to users are scoped records with auditable provenance.
- Group headings provide navigational categorization only. `faculty` is NOT a universal root privilege.
- Any edit, approve, execute, publish, and revoke verbs must be enforced separately at the database boundary.
- Distinguish `course_catalog` from a particular `course_offering`, and `section` from a whole department.
- For own-record and participant resources: use documented relationship policies, revoke memberships promptly, and never broaden through a nominal title.
- `P4`/`P5` must have verified authority, reason/decision reference, and appropriate second-person approval; adapt details to binding regulations.
- Mark nonimplemented features `inactive` in catalog, do not fabricate working endpoints just to claim completeness.


## 5. Official authority matrix and required provenance

Codex must build a versioned **authority registry** (not merely a yes/no `role_id -> permission`). Each record documents the competent body that may: propose, review, recommend, approve, execute, publish, revoke, and delegate a specific class of operation. Appointment authority and delegated operational authority are separate registries.

| Case family | Originator | Reviewer | Legal/academic approval authority | Executor | Hard guard |
|---|---|---|---|---|---|
| University regulation amendment | Department/program/faculty | Qualified councils/legal office | Competent university/government body per binding regulation | Authorized records office | Faculty grant alone cannot approve |
| Faculty operational permissions | Authorized Dean/nominee | Delegation policy | Dean within formally delegated scope | Atomic access RPC | No self-grant; scope restriction |
| Department operational permissions | Department Head | Dean grant bounds | Head ONLY if delegated by Dean | Atomic access RPC | Parent delegation must remain valid |
| Course staffing | Department/course coordinator | Academic affairs | Formal appointment/assignment authority | Assignment registrar | Appointment alone not grade access |
| Exam calendar | Exam officer | Exam committee/Vice Dean | Faculty competent body | Authorized scheduler | Approved semester and venue |
| Final grade publication | Grader/control | Independent reviewer | Faculty/university competent results body | Results publishing service | No self-approval; frozen versions |
| Published grade correction | Course/affected party | Exam control / results committee | Appropriate academic authority | Authorized records official | Immutable correction history |
| Student enrollment exception | Student/advisor | Registration officer | Authorized academic exception body | Registrar | No bypass of law or regulations |
| Student scholarship/refund | Student/financial officer | Independent financial reviewer | Approved financial authority | Authorized office | Beneficiary conflict check |
| Appointment/promotion | Department/faculty | Qualified personnel/council | Appointing body under law/regulations | Personnel record officer | No software-created appointment power |
| Council/committee decision | Eligible member/chair | Secretary records / chair verifies | Voting body when quorum/majority met | Designated officer | Chair != council vote |
| Discipline/appeals | Complainant/referral | Impartial committee | Competent authority | Authorized case officer | Impartiality and confidentiality |
| Restricted question bank | Exam designer | Named assessor | Designated exam authority | Named question-bank custodian | Need-to-know/time-window, no Dean bypass |

**Decision register fields:** `decision_type`, `authority_entity`, `legal_source_uri_or_record`, `source_revision`, `effective_from`, `effective_to`, `requires_quorum`, `requires_second_approval`, `approver_separation_rule`, `delegable`, `scope_limit`, `status`, `reviewed_by`, `approved_by`. Unverified source -> `blocked` not `allowed`.

### Functional action categories (not a hierarchy)

The verbs `view`, `create`, `edit`, `submit`, `review`, `recommend`, `approve`, `execute`, `publish`, `revoke`, `delegate`, `audit` are independent. For example `grades.enter` does not imply `grades.approve`, and `access.grants.grant` does not imply that its holder may grant `access.grants.grant` to others.

### Dean / faculty authority hard limits

- Dean manages faculty-scoped **delegable** access only when an approved authority record explicitly allows it.
- Dean cannot independently appoint leadership, approve reserved regulations, alter officially approved results without workflow, publish grades without the competent decision, access private chats/notes, or administer other faculties.
- VP / President actions crossing faculties must be explicitly authorized and scoped, not derived from senior title.
- Council Chair is not the council's collective authority; enforce valid meeting, membership, quorum, voting and abstention.
- Department Head controls no grants by nominal title. Grantable set must be enumerated and bounded by Dean delegation and legal policy.


## 6. Explicit grant templates (proposals, never inherited roles)

A **template** is a versioned set of **candidate** canonical permission keys, allowed resource scopes, constraints, and approver requirements. It must not be bound to a title automatically. An appointment alone never materializes the template into active grants. A templated grant requires an independently authorized assignment event, a scope/resource selection, and any required approval.

| Template ID | Candidate permissions (illustrative subset of complete catalog) | Maximum proposed scope / use |
|---|---|---|
| `student_self_service` | `students.profile.view_own`, `grades.view_own`, `attendance.view_own`, `assignments.submission.submit`, `quizzes.attempt`, `complaints.submit`, `appeals.submit`, `certificates.request` | Self/own enrollment, governed by ownership policy; no administrative grant |
| `course_lecturer` | `courses.materials.create`, `courses.materials.update`, `courses.materials.publish`, `courses.lectures.create`, `assignments.create`, `assignments.publish`, `grades.enter`, `grades.submit` | Assigned course offering(s), active term |
| `section_assistant` | `courses.sections.manage`, `attendance.mark`, `assignments.view_submissions`, `assignments.grade`, `assignments.feedback.write` | Assigned section(s) only |
| `course_coordinator` | `courses.dashboard.manage`, `courses.materials.publish`, `courses.staff.assign` (only if specifically approved), `schedule.draft.update`, `assignments.publish` | Assigned course offering, explicit delegation for staffing |
| `academic_advisor` | `advising.students.view`, `advising.notes.create`, `advising.recommendation.submit`, `advising.academic_plan.propose` | Assigned advisees only |
| `department_operator` | `department.staff.view`, `department.courses.coordinate`, `department.workload.propose`, `department.plan.create`, `department.reports.view` | One department |
| `faculty_operator` | `faculty.members.view`, `faculty.plan.create`, `faculty.statistics.view`, `faculty.reports.export` | One faculty, no reserved decisions |
| `exam_officer` | `exams.plan.create`, `exams.plan.review`, `exams.invigilation.assign`, `schedule.review` | Named examination session/cycle |
| `exam_controller` | `grades.review`, `grades.verify`, `exams.absence.record`, `grades.correction.review` | Named exam/committee scope, not arbitrary publication |
| `registrar_operator` | `admissions.applications.review`, `admissions.documents.verify`, `registration.enroll`, `registration.drop`, `students.records.update` | Assigned applicants and approved enrollment processes |
| `results_publisher` | `grades.publish` | Approved result batches only, independent approver proof |
| `research_supervisor` | `research.progress.review`, `research.project.manage`, `postgraduate.thesis.review` | Assigned research and postgraduate students |
| `quality_officer` | `quality.evidence.submit`, `quality.indicators.record`, `assessment.report.generate` | Approved QA unit/program |
| `project_supervisor` | `projects.deliverables.review`, `projects.feedback.write`, `projects.tasks.assign` | Assigned projects |
| `faculty_announcement_publisher` | `announcements.review`, `announcements.publish`, `announcements.pin` | One faculty; approved audience/content |
| `department_permission_delegate` | `access.grants.view`, `access.grants.grant`, `access.grants.revoke` | ONLY the explicit allowlisted grantable keys within a department |
| `committee_participant` | `councils.agenda.submit`, `councils.vote.cast`, `committees.recommendation.submit` | Named active committee and individual agenda items |
| `campus_services_operator` | `housing.application.review`, `library.loans.manage`, `activities.participants.manage` | Particular service/unit; split templates in implementation |
| `financial_case_operator` | `finance.fees.view_assigned`, `finance.payment.verify`, `scholarships.review` | Assigned cases; exclude own/related finances |
| `clinical_supervisor` | `clinical.logbook.review`, `clinical.evaluation.enter`, `clinical.attendance.record` | Named placements/trainees, not patient records |

**Coverage requirement:** For each of the 140 proposed catalog rows, Codex must create a `role_title -> eligible template candidates` documentation mapping OR mark that row as a *nonpermission-bearing attribute* (student phase, academic rank, employment status). There must be no implicit grant. Use these candidate maps by classification:

- `BT`, `CM`, council-oriented `EX`: council/committee membership with meeting/agenda/vote conditions; collective approvals only when authority registry allows.
- `LD`: faculty/department/program management templates restricted to active appointment scope and delegated authority; no cross-faculty or blanket student data.
- `AR`: **no default grant**; eligibility for teaching/research templates depends on a separate accepted assignment.
- `AS`: teaching/advising/scheduling/exam/project templates selected by actual assignment type and resource.
- `AD`: administrative workflow templates separated by office and assigned case; no cross-office blanket access.
- `ST`: self-service policies tied to enrollment, status and ownership; student-union/team tasks as explicitly approved assignments.
- `SP`: clinical/lab templates with strict trainee/placement bounds; no hospital/patient permissions by default.
- Other `EX`: office, assessment, committee and specialty templates according to exact approved appointment and unit.

When a title is inactive/unofficial, template selection must remain unavailable. Each grant request must show differences from the current grant set (additions, removals, scope widening and risk).


## 7. Authorization evaluation algorithm and precedence

### Required request context

Each protected request needs a server-identified actor, immutable target resource ID/type, action key, authenticated session, associated scope identifiers, active appointments/memberships, and any relevant workflow/case state. Never accept the actor ID, Dean flag, or effective permission list as client-authoritative parameters.

### Normative decision steps (deny-safe)

1. Validate session and resolve server-side authenticated actor (`auth.uid()` where applicable). If missing: `DENY_UNAUTHENTICATED`.
2. Resolve resource using **trusted DB identifiers**, including true faculty/department/program ancestry. Never trust user-supplied parent faculty ID or infer hierarchy from string prefix.
3. Check hard statutory/academic restrictions, protected data class, suspensions, non-delegable reserved authority, and conflicts of interest. Hard deny takes precedence over any positive grant.
4. For self/participant/student-owned operations: verify actual owner, active enrollment, appointed reviewer, message membership, project membership or committee seat; enforce visibility and lifecycle rules. A relationship policy never implies broader administrative access.
5. Look up current grants for actor/action and matching resource scope, valid time window, active grant status and source authority. For a delegated grant, ensure source delegation and all ancestors remain valid and encompass key/scope/time. No cycles or privilege widening.
6. Check resource state (draft/locked/published), workload/term, audience, exam time, necessary approvals, quorum, and separation of duties.
7. For sensitive changes: validate decision ID, prior workflow transitions, independent required reviewers, immutable decision version and idempotency token.
8. Write the operation and its audit record atomically; emit relevant event only after successful commit. Do not expose failure details that reveal other users' data.
9. If any check fails, `DENY` with a stable machine-readable reason and safe user-facing wording. Logs must not store secrets or unnecessary private content.

**Policy precedence:** statutory/reserved restrictions > explicit contextual deny > lack of prerequisite/approval > valid relationship-based allow or scoped grant > default deny. This is not a numeric rank precedence.

**Scope matching:** Allowlisted action determines which ancestor scopes may authorize it; broad faculty grants must *only* apply to explicitly designated child resources. Fine-grained section/case/individual limits cannot be expanded by supplying a different scope ID. Support multi-faculty and cross-faculty assignments by distinct records, not a merged 'super scope'.

**Revocation:** Admin actions must no longer rely on revoked grants for subsequent requests. Keep published results and historic decisions as immutable records; do not rewrite history when permissions change.


## 8. Business workflows and integrity conditions

### 8.1 Grade state machine

`draft -> submitted -> under_review -> verified -> approved -> published -> locked`; correction: `correction_requested -> correction_review -> correction_approved -> correction_applied -> version_published`. Disallow direct jump from `draft` to `published`, and from `published` to `draft`. Store versioned individual grade mutations and decision references. GPA is derived from approved grade records and effective regulation version. A `grades.enter` user may not self-approve their own high-risk grade corrections.

### 8.2 Appointment state machine

`proposed -> under_review -> approved -> active -> suspended|ended -> archived`, with renewals and acting appointments. Appointment `approved` is a verified competent decision, not arbitrary entry in a screen. Ended appointments immediately stop new operating authority but preserve historic decisions. Replacement officers should receive new appointments, not use previous officer's credentials.

### 8.3 Delegation/grant state machine

`requested -> reviewed -> approved -> active -> suspended|expired|revoked`. A grant remains only as long as at least one independently valid provenance chain authorizes it; grant source changes are auditable. Disallow creation of cyclic or unbounded re-delegation. Sensitive grants require separation of requester/approver/beneficiary.

### 8.4 Council / committee resolution

Meeting has agenda, members, eligibility, quorum, abstentions/conflicts, ballots, majority rule and signed minutes. Voting operates on eligible active seats, not nominal chair title. The Council Chair may manage agenda but cannot single-handedly adopt council resolutions. Preserve outcome after membership expires.

### 8.5 Admissions and registration

Rules depend on program, cohort, term, catalog version, prerequisite, credit load, seats, dates, refunds and approved exceptions. `registration.override_*` requires specific decision source/record and cannot silently rewrite catalog requirements.

### 8.6 Exam/question-bank access

Question bank access is separately scoped, time-bound, and reviewable. Instructors cannot view future confidential exam papers simply because they have `courses.dashboard.manage`. Question leak-sensitive operations need extra controls, minimal disclosure and no bulk export by default.

### 8.7 Privacy/messaging

Only direct conversation participants, team/project members or narrowly defined moderators have access as documented. Dean/VP/President has **no** global private-message access. Private notes and sealed case records have separate data-visibility policies. Any academic message broadcast must use publisher authorization and approved audience, not group-admin tricks.

### 8.8 Support/complaints/discipline

Case roles are per-case, not full-faculty. Protect identity, visibility, evidence and attachments. Disallow deciding own case or accessing unrelated complaints. Appeals must not be reviewed by the original conflicted decision-maker when independent review is required.

### 8.9 Financial services

Refunds, manual adjustment, scholarships and payment verification require financial authority, independent approval where appropriate, and an auditable source. `payment.record` is NOT permission to generate a paid status without external verified evidence. Keep financial case roles separate from academic grade powers.

### 8.10 Cross-faculty special cases

- Faculty A-owned course teaching Faculty B students: a separately approved cross-faculty enrollment/teaching relationship authorizes teaching and learning access, not administrative ownership of Faculty B.
- Joint academic program: explicit program owner, participating units, approval authority and student-scope rules.
- A lecturer teaching in two faculties: separate grants per course offering and faculty.
- University-level committee: committee membership authorizes committee case access only.
- Alumni, visiting, suspended, deferred, exchange students: defined self-service visibility and status-appropriate restrictions without creating administrator roles.

### 8.11 Required event transitions and idempotency

Use transaction boundary on `grant`, `revoke`, `decision.approve`, `grades.publish`, `results.correction.apply`, `student.status.approve_change`, `finance.refund.approve`, `certificates.issue`. Each operation takes a unique idempotency key/version and must not execute twice after retry. Audit records must record actor, subject, scope, action, before/after allowed metadata, authority reference, reason, timestamp, correlation ID.


## 9. Data model and database boundaries

### 9.1 Tables and ownership

| Domain | Required relation(s) | Key fields / guarantees |
|---|---|---|
| Directory | `identity_profiles`, existing `auth.users` reference | One canonical user UUID; no raw privileged credentials |
| Academic ranks | `academic_rank_definitions`, `user_academic_ranks` | Canonical base rank, dates, current employment status |
| Appointments | `appointment_definitions`, `user_appointments` | Appointment scope, authority decision, beginning/end, acting/seconded |
| Assignments | `functional_assignment_definitions`, `user_functional_assignments` | Course/section/project/committee case, active term |
| Student statuses | `student_academic_statuses`, `student_program_enrollments` | Phase/type/status separately; transitions documented |
| Organizational units | Reuse `universities`, `faculties`, `departments`, `programs`, courses | Existing canonical IDs, valid parent relationships |
| Permission definitions | `permission_definitions` | Unique immutable permission key, risk, delegable, authority status |
| Scope policy | `permission_scope_rules` | Allowed resource scopes for each key, optional ancestor coverage |
| Explicit grants | `permission_grants` | Subject, key, scope, start/end, provenance, status, version |
| Delegations | `permission_delegations`, `delegation_allowed_permissions` | Grantor, grantee, scopes, allowlisted keys, validity, redelegation cap |
| Source authority | `authority_decisions` / `authority_sources` | External document source, competent body, effectivity |
| Templates | `permission_templates`, `permission_template_items` | Versioned *suggestions*, not active grants |
| Approval | `approval_requests`, `approval_steps`, `approval_decisions` | Requester, approver, distinct duties, decision proof |
| Meetings | `councils`, `council_memberships`, `council_meetings`, `council_votes`, `council_resolutions` | Quorum, eligibility, conflict, signed minutes |
| Operational changes | `authorization_audit_log`, `academic_decision_log` | Append-only history and request correlation IDs |
| Existing features | Reuse course, grades, messages, documents and other tables | Add relations/constraints, avoid parallel duplicate features |

**Names are target suggestions.** Adapt to current conventions; never create duplicate tables if existing canonical models can be extended safely. `permission_definitions` and `permission_grants` must not be renamed to “roles” and conflated with labels. Use UUID/validated FK typed IDs and indexes. `external authority source` may be a protected document record, not necessarily a public URL.

### 9.2 Example logical grant representation (not a drop-in migration)

```sql
-- Reference schema; reconcile names, existing FKs and policies first.
create table public.permission_grants (
  id uuid primary key default gen_random_uuid(),
  subject_user_id uuid not null references auth.users(id),
  permission_key text not null references public.permission_definitions(key),
  scope_type text not null,
  scope_id uuid not null,
  source_authority_id uuid not null,
  parent_delegation_id uuid null,
  valid_from timestamptz not null,
  valid_until timestamptz not null,
  status text not null check (status in ('pending','active','suspended','revoked','expired')),
  granted_by uuid not null references auth.users(id),
  reason text not null,
  decision_reference uuid null,
  revoked_at timestamptz null,
  revoked_by uuid null references auth.users(id),
  revision bigint not null default 1,
  created_at timestamptz not null default now(),
  check (valid_until > valid_from)
);
-- The application MUST additionally enforce through atomic authenticated server-side
-- operations: real resource scope FK/ancestry, valid source_authority_id,
-- grantability, nonself grant, time bounds, no cycles, separation of duties,
-- and authorized transition history. A generic scope_id alone is not a valid scope proof.
```

Design constraints:

- Prefer a typed scope relationship or verified `scope_type + scope_id` resolver backed by FK/resource checks and relevant indexes. Do not treat arbitrary UUIDs as valid scopes.
- `permission_definitions.key` unique; restrict unknown keys by FK; catalog metadata versioned.
- Use deterministic IDs for catalog seeding and ensure idempotent migrations; do not recreate unrelated data.
- Avoid overlapping duplicate active grants where they cause ambiguous provenance; if multiple sources are legitimate, store distinct provenance and evaluate independently.
- Do not trust `raw_user_meta_data`, editable JWT fields or Flutter caches for administrative authority. Claims may be stale or user-controlled; authoritative grants reside in database.
- Define rollback and read-only shadow evaluation before replacing legacy policy checks.
- Use indexes on `(subject_user_id, permission_key, status, valid_until)` plus resource-specific membership links; profile under real workloads.

### 9.3 Required bounded delegation checks

A `grant_permission` transaction must verify: `actor != beneficiary`, authenticated actor, active approver authority, requested key is within **grantable** set, exact scope is contained in authority scope for that key, requested validity within authority lifetime, target eligibility, required independent approval, nondelegability constraints, no forbidden case/financial conflicts, and unique idempotency. Use transactionally consistent isolation/concurrency controls to avoid a revoke/grant race.

`revoke_permission` validates revocation authority and suspends/invalidates dependent grants appropriately; a revoked parent must not leave orphan effective grants. Keep an immutable human-auditable chain.

### 9.4 Mandatory server functions / access services

The concrete signatures should follow the actual repository models, but provide semantically equivalent operations:

```text
can_access(actor-from-session, permission_key, resource_type, resource_id, context) -> decision
list_effective_permissions(actor-from-session, context) -> minimal UI capabilities
request_permission_grant(subject_id, key, resource, reason, duration) -> pending request
approve_permission_request(request_id, decision, reason) -> approved/rejected
issue_permission_grant(approved_request_id, idempotency_key) -> grant
revoke_permission_grant(grant_id, reason, idempotency_key) -> transition
create_bounded_delegation(grantee_id, keys, scope, validity, reason) -> delegation
end_delegation(delegation_id, reason) -> transition
simulate_permission_change(target, proposed_keys/scopes) -> allowed differences and blockers
read_own_or_authorized_case(case_id) -> only authorized case fields
```

These API method names are *interfaces*, not permission bypass mechanisms. `actor` is always resolved from authenticated session, never trusted from a client field.

### 9.5 RLS/RPC policy enforcement in Supabase

- Enable RLS for exposed user and administrative domain tables. Default deny, with separate SELECT/INSERT/UPDATE/DELETE and `WITH CHECK` constraints, plus appropriate membership and scope predicates.
- Do not expose grant/delegation table direct client writes. Grant and revoke via thoroughly validated server-side transactions only; audit within same transaction.
- Separate read-only UI capability projection from authoritative action authorization. Frontend controls are guidance, not security.
- Prefer `SECURITY INVOKER` functions. For unavoidable elevated `SECURITY DEFINER` helpers: keep them in a **non-exposed** schema, explicitly `SET search_path = ''`, schema-qualify all objects, revoke default execute grants from `PUBLIC`/`anon`, grant only necessary authenticated/approved caller privileges, and manually enforce row ownership/scope. Reconcile database function ownership and bypass-RLS behavior.
- Avoid recursive RLS policies by using well-reviewed private authorization helpers; benchmark query costs and indexes.
- Do not embed the `service_role` key in Flutter, mobile/web builds, client assets or user messages. Never treat a service client as an all-powerful substitute for authorization.
- For Storage: authorize object visibility using same resource relationship and current permissions, with signed URLs restricted to authorized recipients and short lifetimes as appropriate.
- For Realtime: check channel membership and avoid cross-faculty / unauthorized private-message updates.
- Readiness of identity from Auth is not proof of academic appointment. Resolve fresh authority at the server on each sensitive write.

**Official implementation references (check current versions before coding):**
- Supabase Row Level Security: https://supabase.com/docs/guides/database/postgres/row-level-security
- Supabase Database Functions: https://supabase.com/docs/guides/database/functions
- Egypt private/university governance law reference (formal legal review required): https://mksegypt.org/ar/laws/24537


## 10. Flutter app integration — BLoC/Cubit, GoRouter and Slang

### 10.1 Feature modules

Organize by existing project conventions, e.g.:

```text
lib/
  core/
    authorization/              # typed actions, capability state, scope resolution
    routing/                    # permission-aware navigation guards
    errors/                     # safe authorization error mapping
  features/
    academic_directory/         # nominal labels, profiles, appointments
    faculty_access/             # grants, bounded delegations, reviews
    approval_inbox/             # workflow requests, approvals and history
    councils_committees/        # agenda, seats, minutes, quorum
    courses/ ...                # existing features, permission integrations
    grades/ ...
    messaging/ ...
    student_affairs/ ...
    reports/ ...
```

Do not rename/rebuild the entire app for this task if existing feature boundaries are already stable. The canonical domain model must be separate from persistence/API DTOs and UI state. Keep repositories typed and injected. Prefer `flutter_bloc` for newly migrated authorization/capability state per active plan; avoid two competing permission caches if Riverpod is still used elsewhere. Full Riverpod->BLoC conversion remains tracked separately unless project architecture instructions have integrated the two work streams.

### 10.2 UI and route behavior

- Show accessible screens based on capability projections; unauthorized routes produce coherent access-denied/not-found states without leaking resource metadata.
- Always recheck server authorization for actions. No route guard, button hide, `Bloc` state or Slang locale state can grant backend access.
- Faculty-level `Access Management`: members, appointments, scoped grants, delegation, approvals, history, grant preview, duration and revocation reason.
- Department Heads see only the grantable allowlist and their active department.
- Reserved `P5` decisions must not appear in a Dean's regular grants picker.
- Every grant picker must display its exact source authority, beneficiary, resource, duration, sensitivity, approval requirement, risk of scope widening, and reason.
- Enrollment, course, exam, results, projects, messages, documents, cases and announcements must use consistent capabilities and localized access-denied states.
- Build accessible Material 3 adaptive mobile/tablet/desktop layouts. Avoid duplicate navigation routes and dead-end screens; full-screen chat stays as previously requested. Preserve RTL/LTR and responsive layout behavior.
- Localize all display labels, approval statuses, grant messages and audit reason codes using Slang `ar`/`en`; prefer the official Arabic university terminology where validated.
- On account switch, logout, faculty switch, appointment expiry, grant/revoke, or stale permission version, invalidate capability caches and query fresh state. Do not show capabilities from previous account.
- No administrative data should be kept permanently in unencrypted, unscoped client caches; apply existing secure-storage and session lifecycle standards.

### 10.3 Suggested screens and permission gates

| Screen | View capability | Sensitive action gates |
|---|---|---|
| Faculty dashboard | `faculty.view`, `faculty.statistics.view` | `faculty.plan.approve`, `faculty.reports.export` |
| Faculty access manager | `access.grants.view` | `access.grants.grant`, `access.delegations.create` |
| Department office | `department.view` | `department.staff.assign`, `department.workload.approve` |
| Course dashboard | enrolled / assigned or `courses.dashboard.manage` | `courses.materials.publish`, `courses.staff.assign` |
| Grades and results | own or `grades.view_assigned` | `grades.approve`, `grades.publish`, `grades.correction.apply` |
| Exam office | assigned exam access | `exams.paper.approve`, `exams.question_bank.access` |
| Student records | own or `students.records.view_assigned` | `students.status.approve_change` |
| Announcements | scoped `announcements.view` | `announcements.publish`, `announcements.moderate_comments` |
| Messaging | participant policy | `messages.group.moderate` scoped to group |
| Council workspace | active council seat / agenda visibility | `councils.vote.cast`, `councils.resolution.adopt` |
| Appeals | own case or assigned case | `appeals.decide` separate authority |
| Financial workflow | own case or `finance.fees.view_assigned` | `finance.refund.approve`, `finance.adjustment.approve` |
| Quality and research | assignment or scoped read | `research.ethics.approve`, `assessment.report.approve` |
| Reporting | selected `reports.*.view` | `reports.export`, `reports.sensitive.view` |

### 10.4 Notifications and task inbox

Permission-related notifications must name the action and scope, e.g. "Permission request for course CS301 awaiting faculty approval", never reveal private contents. Calendar/lecture alerts should preserve existing Horus requirement to include course, lecture/section type, time, and location for authorized recipients; do not turn this refactor into a notification UI redesign.


## 11. Migration from legacy hierarchical authorization

### 11.1 Phased approach

| Phase | Work | Required proof / exit |
|---|---|---|
| M00 Baseline | Inspect old role inheritance, RLS, RPCs, screens and tests | Legacy authorization inventory + negative tests |
| M01 Catalog | Normalize official title definitions; seed proposed/inactive unknown labels | 140 display rows mapped; duplicates documented |
| M02 Permission keys | Seed all 28 domains, add aliases for old action names | No duplicate keys; explicit action mapping |
| M03 Institutional authority | Record competent approval/delegation bodies and source documents | Reserved authority not guessable from title |
| M04 Schema | Add appointments, grants, scopes, approvals, audit and delegation models | Local migration/up/down and integrity constraints |
| M05 Policy engine | Implement server authoritative decisions and scope resolver | Positive/negative scope tests, no client trust |
| M06 RLS | Rework protected table policies with private permission helpers | Cross-user/faculty denial and proper membership |
| M07 Workflow | Apply transitions to grades, exams, registration, approvals, cases | No illegal state jump; no self-approval |
| M08 Legacy backfill | Convert legacy *effective* permissions into candidate grants | Every dangerous grant requires verification/approval |
| M09 UI integrations | Permission-aware routes, BLoC/Cubit, access manager, Slang | Widget/integration tests, RTL, no duplicate nav |
| M10 Dual evaluator | Compare old vs new in local/controlled environment; shadow only | Diff report, reviewed all privilege widening |
| M11 Controlled cutover | Disable inheritance behind feature flag with approved cohort | Monitor, safe rollback gate, no unauthorized access |
| M12 Full validation | Audit and test every actor/scope/resource variant | QA evidence and authoritative sign-off |
| M13 Cleanup | Remove old checks only when safe | No `role_is_higher` logic or dead ACL code |

### 11.2 Legacy-to-target conversion decision tree

- Existing **title** -> nominal appointment/rank/status only, with historical record.
- Existing **permission** -> one or more canonical keys with exact matching resource/action; if ambiguous, mark unmapped; do NOT issue the broadest key.
- Existing **implicit inherited permission** -> **candidate** only; require qualified authority approval and scope assignment, not automatic active grant.
- Existing **owner/self-service** -> explicit relationship-based policy verified against resource ID, not a broad grant.
- Existing **cross-faculty admin** -> blocked until legitimate university-level authority verified.
- Existing **message read-all** or unrestricted exports -> reject; redesign narrowly scoped business need.
- Existing **reserved legal authority** -> map to appropriate council/competent body and document source.
- Existing **unknown source** -> deny/quarantine and report; do not remove historical records.
- Existing **redundant UI permission paths** -> preserve functional destination, consolidate link without altering backend rights.

### 11.3 Rollback requirements

Additive DB migration first. Keep old logic available only as a controlled fallback during compatibility testing; do not fall back from *new-deny to old-allow* for sensitive actions in production. Define rollback to a verified secure state: freeze sensitive writes, preserve evidence, recover compatible app/server version, and reconcile events already committed. Never roll back by granting everyone elevated legacy roles.

### 11.4 Migration data correctness

For every existing active user and assignment, report: old role, old effective rights, verified nominal label, target appointments, requested grants, approved grants, rejected/unmapped grants, target scopes, source authority, end dates, visible feature changes. Sample-check faculty/dean, head, professor, lecturer, assistant, student, staff, postgraduate, project member, committee member, dual faculty, suspended and alumni identities.


## 12. Tests and acceptance strategy

### 12.1 Mandatory automated test layers

1. **Domain unit tests:** scope containment, no rank implication, grant expiry, individual resource predicates, delegation ancestry, privacy block, denial precedence, concurrent update and workflow transitions.
2. **Database pgTAP/SQL tests:** anonymous, authenticated owner, assigned staff, unassigned staff, Dean, Head with/without delegation, cross-faculty cases, RLS SELECT/INSERT/UPDATE/DELETE and `WITH CHECK`, direct RPC calls, function privileges, restricted storage and realtime membership.
3. **Application tests:** BLoC/Cubit states, repository typed mapping, GoRouter route guards, forbidden resource flows, account switch cache invalidation, RTL and localization, adaptive layouts, empty/error states.
4. **Integration/E2E:** realistic student course enrollment, attendance, grades, exams, corrections, announcements, faculty delegation, department grant, student appeal, council vote, membership change, termination and reactivation.
5. **Migration/regression:** compare legacy rights to new expected access, baseline tests; audit every widening and every unexpected loss, preserve historic decisions.
6. **Security-negative tests:** simulate forged resource IDs, direct REST/RPC calls, tampered JWT metadata, own-grant, delegated scope escalation, simultaneous grant/revoke, stale caches, cross-user private messages and records.
7. **Performance tests:** auth checks on paginated queries, list screens, multiple role assignments, nested scopes, index usage, realtime; check performance without weakening policy.

### 12.2 Minimum negative scenarios (MUST automate)

| ID | Scenario | Expected |
|---|---|---|
| SEC-01 | Set display title to Dean without appointment/grant | Denied administration |
| SEC-02 | Promote Lecturer to Professor | No automatic additional permissions |
| SEC-03 | Dean in AI modifies Engineering faculty grant | Denied without explicit competent cross-faculty delegation |
| SEC-04 | Department Head attempts grant without valid delegated key | Denied |
| SEC-05 | Department Head expands scope from section to faculty | Denied |
| SEC-06 | User attempts to grant self | Denied |
| SEC-07 | User uses expired appointment | Denied for appointment-dependent action |
| SEC-08 | Parent delegation revoked | Dependent effective grants invalidated |
| SEC-09 | Teacher edits colleague's course | Denied |
| SEC-10 | TA marks attendance outside assigned section | Denied |
| SEC-11 | Grader approves own published-grade correction | Denied under SoD |
| SEC-12 | Faculty Dean requests unrelated private chat messages | Denied |
| SEC-13 | User accesses another student's GPA | Denied |
| SEC-14 | Committee member votes after membership expiry | Denied |
| SEC-15 | Council chair records resolution without quorum/vote | Denied |
| SEC-16 | Applicant attempts admissions approval | Denied |
| SEC-17 | Employee approves own financial refund | Denied |
| SEC-18 | Unit operator accesses unrelated complaints | Denied |
| SEC-19 | Lecturer reads secret future exam question bank | Denied unless specific grant, schedule and purpose |
| SEC-20 | Student accesses enrolled cross-faculty course | Allowed only to permitted learning resources |
| SEC-21 | Lecturer assigned to two faculties | Distinct scope-separated actions |
| SEC-22 | Student status changes to suspended | Only status-permitted access; historical data preserved |
| SEC-23 | User loses permission while logged in | New privileged action denied immediately |
| SEC-24 | User changes account/faculty in UI | No stale old-account capabilities |
| SEC-25 | Tamper `user_metadata.role` or UI-provided permission key | No privilege escalation |
| SEC-26 | Replay grant operation with same idempotency key | Exactly one grant, one authorization event |
| SEC-27 | Direct update protected grant table via client | Denied |
| SEC-28 | Direct call to elevated helper from `anon` | Denied |
| SEC-29 | Direct storage download of unrelated sensitive material | Denied |
| SEC-30 | Attempt bulk report export with only view permission | Denied |
| SEC-31 | Template definition widened after grants issued | Existing grants unchanged without reapproval |
| SEC-32 | Approval workflow skipped or version stale | Denied |
| SEC-33 | Change past approved grade by deleting historic row | Denied; correction process required |
| SEC-34 | Announcement publisher sends to wider audience | Denied |
| SEC-35 | Project team leader accesses another team's files | Denied |
| SEC-36 | Advisor reads an unassigned student's private notes | Denied |
| SEC-37 | User holds multiple appointments, one suspended | Only other independently valid authority remains |
| SEC-38 | Official title marked `inactive` | No template activation from it |
| SEC-39 | Cross-faculty council member accesses unrelated faculty records | Denied |
| SEC-40 | Resource scope ID differs from its DB-recorded parent | Server uses DB parent, blocks spoofed scope |
| SEC-41 | Invalid staff assignment before start date / after end date | Denied |
| SEC-42 | Revoked grant still present in cached UI | Server denies write; UI refreshes |
| SEC-43 | User changes approved decision record directly | Denied; use correction workflow |
| SEC-44 | Attempt to insert audit row as arbitrary user | Denied |
| SEC-45 | Repeated delegation chain reaches forbidden depth | Denied |
| SEC-46 | Viewer sees restricted student fields via report aggregation | Mask or deny per data classification |
| SEC-47 | RLS helper cycles via related table policies | No recursive-policy error; tested |
| SEC-48 | Underlying function with `SECURITY DEFINER` exposed to anon | Execution denied; function not in exposed schema |

### 12.3 Domain-level behavior coverage

For EACH of the 28 domains, supply at least: one positive authorized user, one negative unauthenticated user, one negative other-faculty user, one negative wrong-resource user, one expired/revoked case where applicable, one direct-RPC/REST bypass attempt, and an approval test for high-risk action. For EACH of the 140 labels, verify correct display/classification and absence of automatic role inheritance. For EVERY canonical permission key, test catalog uniqueness, nonempty scope/risk metadata, correct disabled state for unverified authority, and an authorization route to enforcement or an explicit documented `not_implemented` status.

### 12.4 Quality gates

- All changed Flutter tests pass; all changed SQL/pgTAP assertions pass; analyzer, format, lint, and applicable Android/Web build validations pass.
- No critical/high confidentiality, integrity, privilege escalation, or data loss regression.
- No direct client privilege bypass on protected tables/functions.
- No read access to another user's private messages or records by nominal seniority.
- No unapproved P5 powers, no all-access faculty administrator role.
- Every migration reversible or recoverable with tested procedure; historical academic/audit integrity intact.
- The app remains functional on phone, tablet and desktop with clean navigation and proper back behavior, per existing project constraints.
- If a domain is not fully operational, report its status honestly with blocked test IDs and dependency; never claim 100% completion by catalog count alone.

**Demo objective:** User previously requested at least 70% *working* capability for key role demonstrations. That is a **minimum prototype target**, never a relaxation of access checks or acceptance for a production release. P0 access safety must reach full coverage before any sensitive rollout.


## 13. Implementation checklist — ordered, executable work packages

> **Status convention:** `[ ]` means NOT YET VERIFIED/EXECUTED. Check items only after the implementation and its tests pass. Keep this file as a specification; update the pre-existing canonical task register rather than creating a second source of task truth.

### WP-00 Baseline & reconciliation
- [ ] Read and follow the repository's root architecture instructions and canonical task register.
- [ ] Inventory all legacy roles, inheritance, RLS rules, RPCs, views, Edge Functions, Storage rules, UI gates, tests and duplicated routes.
- [ ] Record approved institutional sources, authority decisions, formal titles and uncertain cases.
- [ ] Build traceability `old permission -> canonical key -> resource -> enforcement -> tests`.
- [ ] Capture current tests, CI and build baseline; preserve unrelated work.

### WP-01 Catalog and normalization
- [ ] Create the 140 display-label catalog with correct 9 groups and translations, marking unofficial entries inactive.
- [ ] Normalize academic ranks, appointment portfolios, student status/phase, assignments, councils and employment qualifiers.
- [ ] Validate no overlap between `Lecturer`, `Assistant Lecturer`, `Demonstrator` and aliases.
- [ ] Create 28 permission domains and all canonical keys (no duplicates).
- [ ] Add permission scope, risk, legal-source, delegability, and lifecycle metadata.
- [ ] Document title-to-template-candidate mappings with **no auto-grants**.

### WP-02 Database/domain foundation
- [ ] Introduce additive versioned migrations, FKs, indexes, unique constraints and transition checks.
- [ ] Implement faculty/department/course/case scope resolver from trusted DB data.
- [ ] Add appointment, grant, delegation, source-authority, approvals and decision/audit domain models.
- [ ] Add typed repository interfaces and test-friendly injection.
- [ ] Implement atomic grant/revoke and immutable history.

### WP-03 Authorization engine
- [ ] Enforce server-derived identity and deny-by-default.
- [ ] Implement contextual resource relationship policies (self, enrollment, membership, assignment).
- [ ] Implement scoped active grants with provenance, expiry, revocation and proper ancestry.
- [ ] Implement non-delegable P5 gates, P4 reviews and separation of duties.
- [ ] Prevent self-grants, cycles and scope/time/key privilege expansion.
- [ ] Integrate RLS, RPC, Storage and Realtime authorization for affected features.

### WP-04 Approval + academic domain workflows
- [ ] Support full requests/approvals/rejections/revisions and traceable decisions.
- [ ] Integrate course/section/lecturer and academic term scope into existing features.
- [ ] Protect exam banks, exam schedules and exam access windows.
- [ ] Enforce separate grade entry, review, approval, publication and post-publication correction.
- [ ] Enforce university admission, registration exceptions and program regulation versions.
- [ ] Integrate personnel, councils, complaints, finance, scholarships and research approvals with their own authorities.
- [ ] Keep personal notes and private conversations exclusively within owner/participant policies.

### WP-05 UI/client integration
- [ ] Add faculty-scoped access manager, bounded delegation view, approval inbox and grant history screens.
- [ ] Integrate typed authorization use cases/repositories into existing Flutter state conventions; prefer planned BLoC/Cubit architecture.
- [ ] Gate every protected route/action by relevant effective permission; keep server enforcement mandatory.
- [ ] Support Slang `ar`/`en` labels, RTL/LTR, adaptive layouts, loading/error states and clear scope picker.
- [ ] Clear or refresh permission cache on user/faculty switch, grant/revoke, and appointment changes.
- [ ] Remove redundant navigation entries and disallow unrelated technical admin screens.

### WP-06 Migration, rollout and quality
- [ ] Backfill labels and assignments without generating unauthorized grants.
- [ ] Classify legacy grants and obtain authority decisions for ambiguous P3/P4/P5 rights.
- [ ] Run dual-evaluation tests and triage every unexpected widening or loss.
- [ ] Automate SQL/unit/widget/E2E negative/positive tests including 48 critical scenarios.
- [ ] Review platform and performance consequences.
- [ ] Produce migration/rollback instructions and a complete evidence report.
- [ ] Only after approval, perform controlled cutover; remove legacy inheritance and dead checks.

### Completion conditions

A work package is complete only after code + tests + source-of-authority evidence + documented behavior in each applicable client. Catalog rows alone are NOT implementation. Mark blocked tasks explicitly if formal institutional policy is missing.


## 14. Implementation report to emit after each Codex run

Use this exact reporting outline, kept concise and English-only for source/dev artifacts:

```text
HORUS Authorization Transformation — Implementation Report
Repository/Branch/Commit:
Baseline state:
Changed modules and migrations:
Catalog coverage: [X/140 labels, X/28 domains, X/P canonical permission keys]
Legacy inheritance removed / remaining:
Decisions reviewed (authority source IDs):
Grant/delegation/approval behavior:
RLS/RPC/Storage/Realtime coverage:
Flutter routes/screens/localization coverage:
Automated tests passed/failed/skipped:
Cross-faculty / privacy negative tests:
Security and data-integrity findings:
Unverified official authority dependencies:
Unmapped legacy permissions:
Hosted/production changes: NONE unless explicitly authorized
Commits/deployments/releases: NONE unless explicitly authorized
Next ordered tasks (with canonical task IDs):
```

### Decision and issue log schema

| ID | Subject | Proposed behavior | Actual authority / source | Status | Owner/action |
|---|---|---|---|---|---|
| ADR-001 | Dean faculty operational delegation | Faculty-scoped only | Verify Horus formal mandate | Open | Institution owner |
| ADR-002 | Department Head delegation | Explicit Dean-bound delegation | Verify approval route | Open | Institution owner |
| ADR-003 | Final-grade approval | Independent competent body | Verify faculty regulations | Open | Academic affairs |
| ADR-004 | Appointment of leadership | Reserved to legally competent body | Verify law and internal rules | Open | University governance |
| ADR-005 | Private message access | Participant-only | Confirm privacy policy | Open | Messaging owner |
| ADR-006 | Question bank and paper release | Separate sensitive controls | Verify exam policy | Open | Examination office |
| ADR-007 | Financial refund/adjustment | Independent approval and cap | Verify financial bylaws | Open | Financial office |
| ADR-008 | Proposed/nonofficial catalog titles | Inactive by default | Confirm organizational chart | Open | Personnel office |
| ADR-009 | Identity with two faculty appointments | Distinct scope records | Verify actual case data | Open | Registrar/faculty |

### Relevant institutional-policy dependency

This is a comprehensive **technical/business target** but cannot prove every title/office is officially present, nor substitute for the university's authenticated bylaws and appointment decisions. If governance documents are unavailable, Codex can implement the schema and safe denied-by-default framework, but must NOT activate unverified reserved permissions or fabricate approvals. University Law No. 12/2009 and subsequent amendments may be relevant; validate actual effective text and the university's approved regulations with the competent legal/academic office.

---

## 15. Final execution instruction (paste into Codex if needed)

> Implement the updated `HORUS_ACADEMIC_AUTHORIZATION_V1_3_IMPLEMENTATION_READY.md` specification in the existing Horus project end to end, including ALL AUTH-12.01–AUTH-12.11 additions in Section 0.20, in the dependency order above. Reconcile it against the original `HORUS_ACADEMIC_ADMIN_AUTHORIZATION_IMPLEMENTATION_MASTER.md` baseline and the current repository; do not silently overwrite the canonical task register. First reconcile actual source files, the canonical 37-phase task plan, university regulations, live role assignments, and Supabase policies. Separate all titles and employment/appointment states from permissions, completely remove hierarchical permission inheritance only after a secure, tested migration, and introduce explicit scoped grants, bounded Dean-led faculty delegation, independent university reserved authorities, approval workflows, complete RLS/RPC enforcement and BLoC-compatible responsive UI. Preserve every functioning feature, all user and academic data, and historical decisions. Never grant privileges solely from a title; do not include any technical/system/security administration application or platform-root roles. Write tests for all authorized/denied scenarios, maintain canonical task checkboxes, and report exact evidence and unresolved decisions. **Never deploy, commit, modify hosted resources, or migrate production without explicit authorization.**

---

**End of preserved Revision 1.2 content; the normative Revision 1.3 implementation contract follows.**

---

# 16. REVISION 1.3 — NORMATIVE, IMPLEMENTATION-READY CONTRACT

**Interpretation.** This section is the controlling implementation contract for the retained Sections 0–15. All of the original 140 labels and 443 baseline permissions remain intact. Revision 1.1's 10 candidate post/group keys remain candidates until reconciled, so **do not claim that the production catalog has 453 active permissions**. This package provides a deterministic technical implementation path; it cannot create or certify Horus University's official academic delegations, statutory authorities, appointment records, policies or legal approvals. Such powers must remain **disabled by default** until independently evidenced and signed off by the competent university office.

**Normative keywords:** MUST is a tested condition; MUST NOT is a safety condition; SHOULD is a recommended implementation strategy subject to project conventions; CANDIDATE is not activated. All requirements in this section apply to current and future clients and cannot be bypassed by hiding buttons. An existing secured feature must remain functional until its replacement has proven equivalent or stricter enforcement.

## 16.1 Package contents and source of truth

The distributable bundle contains the complete preserved master (this file), plus:

| File | Purpose | Status at handoff |
|---|---|---|
| `PERMISSION_POLICY_MATRIX_443.csv` | Every one of the 443 baseline keys with source risk hint, scope candidate, conservative default, four mandatory test IDs and unverified authority | Complete **inventory**, NOT approved policies |
| `TITLE_NORMALIZATION_MATRIX_140.csv` | Every proposed English/Arabic title mapped to a non-security model dimension; no automatic grants | Complete **inventory**, official validity unverified |
| `LEGACY_PERMISSION_CROSSWALK_30.csv` | Thirty existing Supabase permission codes crosswalked to split/keep/verify actions | Candidate mapping, not a destructive migration |
| `PERMISSION_TEMPLATE_PROPOSALS.csv` | Existing templates plus three feature templates, versions, eligible key check | Inactive candidates |
| `AUTHORITY_DECISION_REGISTER.csv` | Named authority-dependent decisions, required evidence, responsible reviewer and safe fallback | All external approval cases OPEN |
| `PERMISSION_TEST_REQUIREMENTS_1772.csv` | Each baseline key tested for cross-scope, revoked, unverified authority and validated authorization | All tests NOT EXECUTED |
| `CODEX_EXECUTION_PROMPT.md` | Direct instructions for Codex and work-package evidence requirements | Ready for controlled implementation |
| `MANIFEST.json`, `SHA256SUMS.txt` | Audit-friendly counts and bundle integrity | Generated by script and verified |

For task status, use the **existing repository's canonical task register** as the only live tracker. These CSVs are policy **source data** and acceptance requirements, not competing task-status trackers. Keep immutable keys and IDs stable; do not generate a new role hierarchy from title labels. Files in this package are not authoritative live database rows merely because they exist.

### Fixed design decisions versus external institutional approvals

- **Fixed technical decisions (immediately implementable in local/dev):** server-derived actor identity, no title inheritance, exact resource membership, deny-by-default for unknown/new grants, account-scoped draft encryption, versioned templates, bound delegation, nonself-approval, audit history, read-only simulation and risk-checked workflows.
- **Requires external evidence before permission activation:** which university body approves academic regulations, final results, leadership appointments, grade corrections, examinations, council actions, finances, special data disclosures, and the full set of powers a Dean may legally delegate. Register this evidence through `AUTHORITY_DECISION_REGISTER.csv` and a protected authority registry.
- **Current reality:** Flutter still uses legacy Riverpod auth and 30 broad permissions through `role_permissions`; no claim is made that the new grant tables, BLoC migration, Dean UI, draft repository or secure audience workflows are already operational. PR #24 contains a *proposed* router-restoration patch, not a device-verified fix.

## 16.2 Normative account/appointment/authority vocabulary

| Concept | Normative definition | Cannot do |
|---|---|---|
| Identity | Active Supabase-authenticated user, with server-resolved user ID and account status | Claim another `user_id`, faculty or identity in API payload |
| Academic rank | Professor, associate professor, lecturer, assistant lecturer, demonstrator and verified local variants | Grant a capability merely by rank |
| Appointment | Office/mandate for an institutionally verified scope and effective interval | Inherit a superior's unrelated permissions |
| Functional assignment | User assigned to a particular course, section, advising case, committee or project for a specific term/window | Read or write unrelated resources |
| Membership/ownership | Current verified relationship to a record, group, conversation or own record | Expand to parent faculty without explicit permission |
| Permission definition | Independently named action with resource/field, scope, risk, approval and data-classification policy | Inherit rights from similarly named action |
| Policy-eligible action | Narrow action justified by specific active relationship under independently approved policy | Bypass sensitive decision approval |
| Explicit grant | Audited scope-bound capability with independent provenance and validity interval | Outlive parent authority or widen scope |
| Delegation | Allowlisted power to issue a subset of operational grants with time/scope bounds | Delegate the very authority to delegate without express right |
| Reserved decision | Formal power proven by authorized council, board, regulation or delegated legal instrument | Be issued via generic Dean button |
| Template | Immutable-version proposal of permissions and conditions | Automatically grant because of user title |
| Conflict rule | Independent case-sensitive restriction that can negate otherwise eligible rights | Be overridden with a second appointment |
| Audience | Explicit content visibility/delivery policy resolved by server membership | Reuse `posts.create` to send official university bulletin |
| Draft | Unsubmitted device-local user-owned content | Become a published record or authorization source |

An individual can have concurrent appointments in different faculties, but each authorization must carry **one independently validated source path**. Do not merge their scopes into a synthetic university-wide credential.

## 16.3 Default authorization policy and per-key normalization

The `PERMISSION_POLICY_MATRIX_443.csv` includes all initial entries. Every row starts:

`activation=DISABLED_UNTIL_RECONCILED`, `delegable=FALSE`, `max_grant_seconds=0`, `allow_ancestor_scopes=FALSE`, `default_decision=DENY`, `authority_source=NOT_VERIFIED`.

**This is an explicit secure engineering bootstrap, not an instruction to revoke currently used 30 legacy permissions immediately.** Legacy enforcement remains operative for existing behavior while the new evaluator runs in read-only/shadow mode; the application must not enable a new policy row until its authority, risk, resource, data-class and tests are approved and mapped. No principal may receive a new effective privilege simply because a CSV row is seeded.

Approval procedure for **each** key (automate the completeness check):

1. Verify exact canonical action, stable key and relevant existing feature, or mark `FEATURE_NOT_BUILT` while keeping it disabled.
2. Identify current object table / resource type / database parent chain / field classification; require a real FK-backed identity.
3. Resolve P1/P2 source ambiguity against ownership and sensitivity (126 baseline keys need this); if unsure, keep disabled and use stricter data-class controls.
4. Confirm an actual authority/provenance record and exact eligible assignment or owner/membership predicate.
5. Configure allowed scope types, allowed scope ancestors, duration and `delegable`; default none until explicitly defined.
6. Define whether independent approval/quorum/SoD is required; record the actual competent office, not a generic administrator.
7. Bind relevant read/write action to a protected RPC/RLS/storage/realtime predicate and a client feature gate.
8. Run allow, nonmember, cross-scope, expired/revoked and forged-context tests and record evidence.
9. Approve change as a *new version* of the policy; old grants cannot silently widen.
10. Activate through an explicit environment-specific feature flag and rollback plan after shadow comparison.

**Suggested safety floors, never a claim of university policy:** P5 remains nondelegable and blocked pending reserved-authority proof; P4 requires independent review for high-impact writes; P3 requires verified bounded delegator or office policy; P1/P2 ownership and membership must prove the exact record, not mere login. Classification alone never grants access. Preserve explicit earlier high-impact corrections, especially `governance.resolution.revoke`, `faculty.members.remove`, `quizzes.attempt.reset`, `students.records.update`, `councils.resolution.adopt` and `access.history.view`, for compulsory human policy review before enablement.

## 16.4 Real-role authorization matrix for main journeys

Values: `REL` = eligible only through verified relationship/assignment policy; `GRANT` = separate scoped grant possible if its institutional authority is verified; `OFFICE` = reserved/nondelegable verified office/committee competence; `OWN` = owner/member action; `—` = no eligibility under this default proposal. `REL`/`GRANT` do **not** imply active rights today.

| Action | Faculty Dean | Instructor | Teaching Assistant | Student | Other office / council |
|---|---|---|---|---|---|
| View own profile, timetable and personal notes | OWN | OWN | OWN | OWN | OWN |
| View assigned teaching roster | REL | REL | REL (section only) | — | REL by named case |
| Create institutional course offering | GRANT / verified office | GRANT | GRANT with narrow limit | — | OFFICE/GRANT per registrar |
| Edit offered course details | GRANT / verified office | REL for permitted course fields | GRANT within section | — | GRANT by appointment |
| Publish lecture or section materials | GRANT / active teaching assignment | REL for named course | REL for named section | — | GRANT by assignment |
| Mark attendance | REL if explicitly teaching | REL named class | REL named section | OWN view only | REL on assigned case |
| Enter assessment grades | REL if explicitly examiner | REL named assessment | GRANT for allocated marking task | — | REL named examiner |
| Verify/review grades | OFFICE or REL assigned examiner | REL only if independently assigned | — | — | OFFICE/REL |
| Approve final grade batch | OFFICE only by competent regulation | OFFICE only if independently authorized | — | — | OFFICE reserved |
| Request correction/appeal | OWN/REL subject | OWN/REL subject | OWN/REL subject | OWN student record | REL case |
| Publish official results | OFFICE with evidence | OFFICE if independently appointed | — | — | OFFICE reserved |
| Create ordinary social post | GRANT or permitted own context | GRANT / permitted course context | GRANT / permitted course context | OWN in member channels if policy allows | GRANT exact audience |
| Comment/react to accessible posts | OWN membership | OWN membership | OWN membership | OWN membership | OWN membership |
| Create official faculty announcement | OFFICE/GRANT verified publisher | GRANT | GRANT | — | OFFICE/GRANT verified publisher |
| Approve official publication revision | OFFICE if authority and independence | OFFICE if separately assigned | — | — | OFFICE assigned communications |
| Create official course group | GRANT or teaching assignment | REL/GRANT named offering | REL/GRANT named offering | — | GRANT eligible course admin |
| Create personal study/project group | OWN if policy permits | OWN if policy permits | OWN if policy permits | OWN if policy permits | OWN if policy permits |
| Read private direct message | OWN participant only | OWN participant only | OWN participant only | OWN participant only | OWN participant only |
| Request scoped permission | OWN eligible | OWN eligible | OWN eligible | OWN only where relevant | OWN eligible |
| Grant faculty operational capability | GRANT ONLY verified dean mandate | GRANT ONLY separate verified delegate | GRANT ONLY separate verified delegate | — | OFFICE/GRANT specific |
| Approve own grant or reserved decision | — | — | — | — | — (same-actor prohibition) |
| Read confidential financial/HR/appeal case | REL if independently case-assigned | REL if independently case-assigned | REL if independently case-assigned | OWN appropriate own data | REL independently assigned |
| Resolve council agenda and votes | OFFICE if active member and valid meeting | OFFICE if separately a member | OFFICE if separately a member | OFFICE if properly elected member | OFFICE competent body |

**Other 140 labels:** `TITLE_NORMALIZATION_MATRIX_140.csv` covers each title's classification and mapping. The matrix above applies to official appointment/assignment *evidence*, not title equality. For each of 140 labels Codex must attach an approved policy eligibility mapping or mark it nonpermission-bearing/inactive. The independent technical-security administration product remains excluded. Broad categories such as `securityOfficer` in the current legacy enum must be assessed for retirement/migration to the separate future app, without deleting existing accounts or breaking support flows.

### Dean's exact grant flow and prohibited pathways

`Faculty > Permission Management > People > Eligible Member > Template/Action > Verified Scope > Time > Purpose > Preview > Approval (if required) > Server Issue > Receipt`.

A Dean's **eligible grant pool** is the intersection of (a) active verified faculty mandate, (b) explicit delegable action allowlist, (c) verified target assignment, (d) approved resource scope/ancestor rule, (e) active source authority and (f) nonconflicting rule. Never display every one of the 443 permissions as freely grantable. The Dean may not grant themselves, issue a university-wide action from faculty scope, transfer reserved council powers, inspect another user's private chats, approve self-created conflicts, or evade approval by editing a template.

**Example (conditional policy, not live):** Dean with competent faculty mandate issues an instructor a seven-day `posts.create` faculty-bound grant. The instructor may create ordinary scoped social posts during that window, but may not publish `announcements.publish`, change group membership, alter grades, or post to another faculty without independent verified rights.

## 16.5 Reference relational schema and constraints (for adaptation to existing Supabase)

**Architecture freeze:** do not assume `public.permission_grants` or new object names are free. Reconcile `auth.users`, `profiles`, `role_definitions`, `user_roles`, `permissions`, `role_permissions`, existing `colleges`/`departments`/`courses`, posts, messages, files and grades from actual migrations. Prefer additive, lossless changes to existing models. New audit/authority relations should reside in a **non-API-exposed schema**, e.g. `academic_authz`, with only vetted RPC exposure. Avoid direct client mutation.

The following are required **logical tables** and invariants, not a blind executable migration of the existing production database:

| Logical entity | Required fields | Constraint/invariant |
|---|---|---|
| `authority_sources` | id, issuer_body, verified_document, approved_by, effective_from/to, scope_id, status, document_hash | Only verified active sources can underwrite grants; protected records, no self-certification |
| `official_appointments` | id, user_id FK, appointment_type_id, scope_type/id, valid_from/to, source_id, status, version | No overlap of mutually exclusive office seats; actual faculty FK validated |
| `functional_assignments` | id, user_id FK, assignment_type, course/section/case FK, term_id, dates, source_id, status | Strict resource relationship, inactive after assignment expiry |
| `permission_definitions` | key unique, data_class, action_kind, risk, delegable, required_approvals, scope policy, status, version | Immutable key, explicit authority gate, no role hierarchy |
| `scope_policy_rules` | key, allowed_resource_types, verified ancestor matcher, field mask, max_ttl, required_case_status | Immutable policy revision, every grant matched to a real resource |
| `permission_template_versions` | id, code, version, eligible_assignments, status, source_id | Versions immutable after approval; template alone never effective |
| `permission_template_items` | template_version_id FK, permission_key FK, scope pattern, required review | Parent version valid, only registered eligible keys |
| `permission_requests` | id, actor_user_id, subject_user_id, key(s), scope, reason, window, status, version, idempotency_key | Exact mutable state machine, unique submit/retry idempotency |
| `permission_request_decisions` | request_id, reviewer_user_id, action, reason, server_time, version, authority_source_id | Reviewer independent, immutable decision, version match |
| `permission_grants` | id, subject_user_id, permission_key FK, resource_type/id, source_id, parent_delegation_id, start/end, state, grantor, reason, approval_ref, revision | End > start, no scope expansion, no direct client writes, revoke chain |
| `permission_delegations` | id, grantor, grantee, source_id, allowlisted_keys, scope, valid window, parent_id, max_depth, state | Entire ancestor chain live, no cycles, no unconditional redelegation |
| `conflict_rule_versions` | id, action_key, case_type, incompatible duties, decision_body, version, active dates | Current rule version applied at write commit, sensitive evidence private |
| `conflict_decisions` | id, case_id, rule_version, actor, result, reason_code, immutable_evidence_ref | Proof of independent reviewer and no self-benefit |
| `publication_revisions` | id, content_revision_hash, audience_revision_hash, source_scope, classification, author, reviewer, status | Approval invalid after content/audience changes, preserve history |
| `publication_audience` | publication_revision_id, audience_kind, resource_id, inclusion rules | Current membership verified for reads, no permanent snapshot leak |
| `office_handover_events` | id, predecessor_appointment_id, successor_appointment_id, items, source_id, status, audit_ref | Personal grants/chats/drafts not transferrable |
| `authorization_audit_events` | event_id, request_id, actor, subject, action, source, scope, before/after digest, server_timestamp | Append-only, protected; no private message bodies or raw sensitive secrets |
| `outbox_events` | event_id, action_ref, kind, limited payload, state, attempt_counter | Transactional outbox, consumer idempotency, no privileged bypass |

**Scope encoding:** enforce real FK/resource chain (`course_section -> offering -> department -> faculty`, `post -> audience -> parent`, `student -> enrollment`, `conversation -> participant`). A generic `(scope_type, scope_id)` needs a private verified resolver; do not pretend its UUID alone proves scope. Prefer typed join tables or CHECK+FK strategy for each supported scope. Ensure indexes for subject/key/status/expiry, active appointment, assigned resource, case reviewer, audit/event correlation and unique idempotency keys. Constraints must prevent duplicate active decisions where policy forbids them. Require transactionally consistent lock/advisory lock or serializable retry for grant-review-revoke race cases.

**Public API surfaces:** do not expose internal tables or definer helpers in the Data API. Exposed views on Postgres 15+ should be security-invoker or remain unexposed. For privileged functions, revoke default PUBLIC and anon EXECUTE, keep definer helpers in private schemas, set a safe search_path, schema-qualify relations and verify the actor's live session/resource permissions inside the function. Never embed a service_role key in Flutter. Do not base privilege on user-editable JWT `user_metadata`; JWT/app_metadata freshness must not be the only check for sensitive operations.

## 16.6 Authorization evaluator: exact decision order

Implement a single **server-authoritative evaluator**, called by every sensitive RPC/trigger and mirrored for safe projections. The evaluator receives an action key, a real resource identifier, and purpose/context; actor identity comes from the authenticated database session. It MUST execute the same policy for interactive and scheduled jobs (a worker identity may execute mechanically but cannot create a human institutional decision).

```text
function can_execute(action_key, resource_type, resource_id, purpose, request_id):
    actor = current_authenticated_user_from_session()
    if actor is null or suspended/inactive/banned: DENY(AUTH_REQUIRED_OR_INACTIVE)
    definition = load_unique_active_approved_definition(action_key)
    if missing/disabled/unverified/reserved_unproven: DENY(POLICY_NOT_ACTIVE)
    resource = load_real_resource_and_parent_chain(resource_type, resource_id)
    if missing: DENY(RESOURCE_UNAVAILABLE)
    if actor is unauthorized to learn resource exists: DENY(RESOURCE_UNAVAILABLE)
    if record_state disallows action or policy's data_class/purpose: DENY(STATE_OR_DATA_CLASS)
    if independent hard statutory/privacy prohibitions: DENY(RESERVED_OR_PRIVATE)
    if actor is subject/reviewer of own protected case or SoD rule matches: DENY(CONFLICT)
    if required appointment, assignment, enrollment or independent approval missing: DENY(PREREQUISITE)
    if action is reserved: verify exact competent body, decision, quorum, date, scope; else DENY
    otherwise find at least one independently valid policy-relationship OR scoped explicit grant:
        require same actor, exact allowed action/resource scope, valid server-time window,
        current parent delegation/authority/appointment chain, no suspended ancestors,
        correct approval revision and task-specific field mask
    if none: DENY(NO_AUTHORIZATION)
    return ALLOW(only minimal scope-limited fields + safe decision code)
```

**Important:** A hard prohibition cannot be overwritten by finding another grant. For multi-appointment cases evaluate sources independently and combine only when they satisfy all restrictions. Do not accept client-supplied actor IDs or effective permission arrays. For a write, repeat permission and conflict checks *inside the same transactional operation* just before mutation. Policy evaluation of a request to manage grants MUST itself enforce bounded grantability rather than recursively trusting its own `access.grants.grant` token.

### API contract: vetted server operations

| Action contract | Actor and payload | Success and security condition |
|---|---|---|
| `list_my_effective_capabilities(context)` | actor from session, optional resource context | Returns sanitized capabilities, expiry, reason category, no unowned data |
| `list_managed_faculty_members(faculty_id, page)` | verified dean/delegate actor | Only staff assignments in authorized faculty, safe directory projection |
| `list_eligible_templates(target_id, resource)` | authorized issuer | Approved eligible candidate templates only, never an issued grant |
| `simulate_permission_change(target_id, scope, action_keys, window)` | dean/delegate or self-preview | Read-only BEFORE/AFTER; no writes, no bearer capability, safe redaction |
| `submit_permission_request(action_keys, resource, window, reason, idempotency)` | eligible requester | Pending request, never grant or activation |
| `review_permission_request(request_id, revision, decision, reason)` | independent verified reviewer | Immutable decision, correct revision, no self-approval |
| `issue_approved_grants(request_id, idempotency)` | competent issuer/transaction | Recheck source, target, scope, duration, conflict, decision; atomic grants + audit + outbox |
| `revoke_permission_grant(grant_id, expected_revision, reason, idempotency)` | source issuer/authorized successor | Immediate effective denial, cascade parent-chain invalidity, audit |
| `create_bounded_delegation(grantee, allowed_keys, scope, window, reason)` | proven delegator | Child does not exceed action, scope, duration, depth or nondelegability |
| `submit_publication_revision(content_hash, audience_hash, scope)` | author or assignee | Versioned pending revision, no automatic send |
| `approve_publication_revision(revision, expected_version)` | independent competent reviewer | Approves exactly current content and audience hashes |
| `publish_revision(revision, idempotency)` | authorized publisher | Revalidate signatures, audience and live authority before write/outbox |
| `preview_office_handover(appointment_id)` | verified office actor | Safe lists of only transferrable cases; no private drafts/messages |
| `approve_office_handover(preview_id, successor_id, revision)` | verified competent authority | Fresh acting appointment and newly bounded grants; predecessor inactivated |
| `list_my_drafts()` | only account user through client draft repository | Cannot enumerate another account's local encrypted drafts |

**Error vocabulary:** `AUTH_REQUIRED`, `ACCOUNT_INACTIVE`, `NOT_PERMITTED`, `RESOURCE_UNAVAILABLE`, `SCOPE_MISMATCH`, `POLICY_UNVERIFIED`, `APPROVAL_REQUIRED`, `CONFLICT_OF_INTEREST`, `EXPIRED`, `REVOKED`, `VERSION_CONFLICT`, `RATE_LIMITED`, `OPERATION_DUPLICATE`, `UNSUPPORTED_FEATURE`, `SECURE_STORAGE_UNAVAILABLE`. Public error texts should not disclose another user's private resource existence; telemetry must avoid sensitive payloads.

## 16.7 Workflow state machines and idempotency

- **Grant:** Proposed -> Approved (administrative decision only) -> Active on successful issue -> Suspended/Revoked/Expired. Validity cannot become active prior to the server's UTC start and verified source activation. Revoked/expired cannot be reactivated by editing a stale row; require a new approved grant.
- **Permission request:** Draft -> Submitted -> UnderReview/NeedsInformation -> Approved or Rejected/Withdrawn/Expired. `Approved` must not imply grant until an issuance transaction succeeds.
- **Template:** Draft -> UnderReview -> Approved immutable version -> Retired. Retiring stops new issuance; already-issued grants retain their recorded key/terms and remain limited by live authority/source validity.
- **Official post:** Draft -> Submitted -> Reviewed -> ApprovedRevision -> Scheduled/Published -> AmendedRevision/Archived. Audience expansion/content change produces a NEW reviewable revision; old approval invalid for the changed version.
- **Council resolution:** Proposed -> Agenda -> QuorumVerified -> Ballot/Abstention -> AdoptedByBody -> Signed/Recorded -> Published/Archived. No chair-only shortcut.
- **Temporary substitution:** Proposed -> VerifiedAuthority -> ActiveActingAppointment -> ExplicitScopedCaseHandover -> Terminated/Returned; prior personal access does not follow case.
- **Draft:** Dirty -> LocallyPersisted -> RestoredOrEdited -> ExplicitSubmitPending -> ServerAcknowledged -> LocalDeletion. A network failure stays in LocallyPersisted; never auto-send after restart.

Every mutating API MUST take a random opaque idempotency key scoped by actor + action + resource; repeat calls return the original result only to the same authorized caller after rechecking identity. Use version/ETag checks for races, and a transactional outbox for notifications. Notification delivery never controls authorization expiry. App/worker retries must not create duplicate posts, grants, grade updates, outbox events or group membership changes.

## 16.8 Template library, time windows, requests and conflict rules

**Template seed:** `PERMISSION_TEMPLATE_PROPOSALS.csv` holds existing proposal IDs and three additional feature templates. Treat template action keys that do not match the current 443+10 catalog as **invalid draft items**, not silently created permissions. Review all missing keys before template approval. Approved templates require a versioned permission-definition snapshot, eligible assignment types and allowed scope. Seed with `status=proposal`, no auto-grant and no global faculty access by default.

**Temporary access:** real validity is `[valid_from, valid_until)` UTC, checked at server time. Presets in UI (1 day, 7 days, term end) are proposals bounded by the authority policy; unverified keys have `max_ttl=0`. Parent delegation cessation invalidates descendants even if cleanup worker has not run. Extension is a new approved audit event; a new grant replaces an expired one.

**Requests:** requester chooses specific key(s), genuine resource, reason and proposed validity; review queue resolves competent approver from verified authority, not from user-supplied `dean_id`. Staff and student request eligibility is a policy. Approval and issuance separated transactionally, with no self-approval and no direct permission-row insert from Flutter. Notify only intended participants and redact sensitive justifications from push previews.

**Conflicts/SoD:** enforce at request, preview and write commit. Explicit high-risk examples: grant requester cannot approve/issue own request; grader cannot unilaterally verify and approve own grade batch; refund payee cannot approve their refund; appeals panel member with a proven conflict must abstain; council chair cannot replace quorum. A person with both teaching and administration appointments must not use them to bypass the case-specific rule. Conflict evidence must be private and decisions minimally descriptive.

## 16.9 Official announcements, posts, groups and messaging

1. Define **post type** separately from publication **identity** and audience. `posts.create` only permits an ordinary post to allowed scopes; `announcements.create`, `announcements.review`, `announcements.publish` and specialized faculty/department publication are distinct rights.
2. Official sender is a verified entity/revision signed by competent office, never an arbitrary label from a client field. Approved announcement content hash + approved audience hash + scope + validity window must all still match at publish time.
3. Audience choices: own permitted channel, private study group, named members, assigned course/section, department, faculty or university (last requires expressly verified authority). Server resolves and revalidates recipients; delivery snapshots don't grant indefinite future reads. Storage and realtime subscriptions follow current membership and data class.
4. Groups separate private study/project membership owner policies from official course groups and moderation. `groups.manage` broad legacy permission must not silently become rights over every group. Member-removal invalidates later message reads and downloads according to retention/legal policy; never retroactively wipe immutable institutional audit.
5. Student course-post commenting and reacting should depend on accessible audience/membership, not a discretionary Dean grant. Accounts formerly allowed to publish in the demo must be reconciled with actual verified assignment; no hardcoded `roy`, `test` or `dev` super-user exceptions.
6. User-visible permission removal must propagate to feed composer, group buttons and navigation; stale UI cannot bypass server operations.

## 16.10 Secure, crash-safe unsent drafts

**DraftRepository interface:** `loadOwnedDraft(key)`, `upsertOwnedDraft(key, revision, ciphertext)`, `listOwnedDrafts(account)`, `deleteOwnedDraft(key)`, `purgeAccountPrivateDrafts(account)`, `rotateEncryptionKeys(account)`, each with explicit result/error handling. The key includes authenticated account UUID, domain, real resource UUID, composer ID and format version. Client may maintain in-memory dirty content while writing encrypted local snapshots with debounce and background flush. `SharedPreferences` is **not** acceptable as private-chat/academic-draft storage.

Use platform secure key material + a vetted encrypted database/container supported on target platforms (Android/iOS/desktop; web requires its own explicit security posture and may **not** promise persistent sensitive draft recovery until tested). Never put raw message bodies in logs or analytics. Account A must never see account B's saved data. On logout remove private drafts by the documented policy and clear in-memory caches. If stored resource access has been revoked, do not display or send a forbidden confidential draft; handle through a privacy-safe blocked/delete flow. `Saved locally` != `Sent` or `Saved to cloud`.

On restart/background return: restore verified route -> authenticate -> check current resource membership and revision -> offer restore/discard (or conflict compare) -> user explicitly submits -> server confirms idempotent commit -> delete corresponding draft. On offline failure keep draft; attachments from stale temporary paths/signed URLs must be reselected/re-signed. Device process termination cannot guarantee the last keystroke unless durably committed; test realistic debounce/flush behavior rather than promise perfect persistence.

## 16.11 App resume, process death and navigation restoration

1. Diagnose whether app **resumes**, Android destroys **activity**, OS kills **process**, or app **crashes**. Capture `adb logcat`, Flutter errors, auth state transitions, routing metrics and device RAM. Do not declare root cause from initial splash alone.
2. Preserve existing `MaterialApp.router`, `GoRouter`, `StatefulShellRoute` and each `StatefulShellBranch` restoration IDs; `ShellRoute` with restoration must use `pageBuilder` with restorable `Page`. Use serializable route paths, not necessary `extra` objects, for course/conversation identity. Restore independent tab stacks after OS recreation.
3. Do not initialize Supabase, reset ProviderScope or run `runApp` again on ordinary resume. Suppress redirect-to-splash during signed-in temporary identity refresh while **blocking protected content** until verification. On revoked/expired session, redirect to a safe entry and dispose prior account caches.
4. Maintain on-screen scroll/filter context and unsent draft state where warranted; never restore privileged content before fresh authorization. Force-close vs process death tests must be distinguished, and Android 'Don't keep activities' is a development test scenario, not a production setting.
5. Real-device acceptance paths: feed->course->materials->background 5s/2m->resume; chat reply draft->OS process recreation->restore; identity switch; revoke grant during background; deep-link entry; expired token; offline resume; RTL, accessible keyboard and tab stacks. No assertion of full correctness without device evidence.

**Current code check:** `lib/core/auth/auth_provider.dart` obtains broad grants from `role_permissions` and current `lib/core/router/route_guard.dart` gates UI by RolePermission codes. Replacing that client projection before scoped server policies are stable risks regressions; introduce the new repository behind a controlled feature flag, then move screens incrementally. The app still uses Riverpod in the checked branch, while the agreed destination is BLoC/Cubit. Migrate in coherent feature units while retaining ONE canonical authorization repository and avoiding parallel authority engines. Router restoration work in PR #24 requires tests before claiming this issue fixed.

## 16.12 UI information architecture and behavior contracts

**Keep five product destinations:** Feed, Messages, Courses, University, More. Place faculty access management under University / Faculty workspace, not a sixth bottom tab. Other official appointments use purpose-appropriate screens without displaying unauthorized buttons. Navigation, empty-state hiding, Back, adaptive phone/tablet/desktop, Slang Arabic RTL and English LTR, light/dark, error and loading patterns must reuse approved design tokens.

| Surface | Requires verified policy | Visible operations |
|---|---|---|
| Faculty Access Manager | Verified Dean mandate or bounded delegate | Members, Templates, Grants, Requests Inbox, Approvals, Simulate, Audit, Handover |
| Member detail | Exact faculty membership and privacy projection | Current eligible appointments, scoped permissions, expiry, request, renew, revoke |
| Grant wizard | Verified grantable set | Key/template, scope, duration, purpose, simulation and approval |
| Staff request inbox | Reviewer assignment | Review evidence, ask clarification, approve/deny, ensure independent reviewer |
| Staff request form | Eligible authenticated actor | Request exact missing scope/action; see own status |
| Post composer | Permitted channel audience and current grant | Ordinary posting, preview audience, draft restore; no forged official sender |
| Official announcement composer | Approved publishing mandate | Review content+audience hash, schedule, revise, publish, audit |
| Group composer | Own study group or named official course right | Create, invite, moderate with current membership safeguards |
| Course workspace | Enrollment/teaching assignment | Materials, lecture, attendance, assignments, graded actions within scope |
| Student workspace | Own approved records/participation | Enrollment, grades view, tasks, projects, comments, allowed groups |
| My access page | Active authenticated user | Own capabilities/expiry, request, safe explanation of unavailable actions |
| My drafts | Current account only | Restore, discard, retention and status; no preview for other accounts |

Rendering rules: hide unavailable actions only after capability projection arrives; use disabled + explanatory text where a user can request permission; don't display confidential resource names in denied states. `Denied` is not a generic 500 error. Atomic server approval controls final success even if UI previously said allowed.

## 16.13 Work-package DAG: exact implementation order

Each item is **not done** until corresponding code and evidence exist. Sync IDs to repository's canonical task register; do not maintain a second competing `done` ledger.

| ID | Prerequisite | Engineering deliverable | Verification/gate |
|---|---|---|---|
| H13-00 | None | Read AGENTS.md, canonical task plan, branch/status, relevant DB migrations and current tests | Baseline report and unaffected-file list |
| H13-01 | H13-00 | Inventory 140 labels, 443 keys, 10 candidates and 30 legacy codes; resolve target data sources | CSV validation, uniqueness, recorded blocked actions |
| H13-02 | H13-01 | Source authority registry with protected documents, institutional decision review/approval workflow | P5 and unknown sources deny absent verified evidence |
| H13-03 | H13-01 | Normalize rank/status/appointment/assignment/council/recipient scope | No title inheritance, verified active relation test |
| H13-04 | H13-02,H13-03 | Additive permission definitions, grants, delegations, expiry, audit, idempotency schema | Fresh local migrations and SQL constraints |
| H13-05 | H13-04 | Single authoritative evaluator, scope resolver, self/assigned data policies | Cross-faculty/owner/foreign ID deny tests |
| H13-06 | H13-05 | Explicit policy map for each key; shadow compare with legacy | 443 rows resolved or blocked, no privilege widening |
| H13-07 | H13-06 | Templates and versioned proposals | Missing keys blocked, no template auto-grant |
| H13-08 | H13-06 | Temporary grants, expiry, revoke, ancestor invalidation | Revoked/expired direct RPC deny |
| H13-09 | H13-07,H13-08 | Requests/reviewer inbox/independent approvals/issue transaction | Self-approval, replay and race deny |
| H13-10 | H13-05,H13-09 | Dean Access Manager UI backed by real RPCs | Phone/tablet/desktop, faculty isolation, actions work |
| H13-11 | H13-06,H13-09 | Social posts, announcements, audience revisions, notifications | Cannot forge sender/widen audience/reuse old approval |
| H13-12 | H13-06,H13-08 | Course offering, lectures, materials, attendance, assessments, grades and groups | Domain tests for lecturer/TA/student real scopes |
| H13-13 | H13-09,H13-12 | Conflict/SoD matrix for grades, councils, appeals and financial cases | Same actor cannot pass incompatible decisions |
| H13-14 | H13-05,H13-09 | Acting/handover operational continuity and assigned-case transfer | Predecessor unauthorized, no private data transfer |
| H13-15 | H13-05,H13-08,H13-09 | Read-only access simulation via same engine | Preview has zero side-effects, stale replay denies |
| H13-16 | H13-00 | Route restoration and lifecycle crash diagnosis, tests | Actual Android tests, no false crash fix claim |
| H13-17 | H13-05,H13-16 | Encrypted, account-scoped draft persistence and recovery | Multi-account privacy and process death tests |
| H13-18 | H13-10..H13-17 | Internationalized responsive UI and single capability repository across five domains | All affected Flutter/widget/routing tests |
| H13-19 | H13-06,H13-18 | Controlled legacy grant migration + permission shadow comparison and feature flags | Local pgTAP, compatibility, zero widening, rollback drill |
| H13-20 | H13-19 | Domain privacy, authorization regression, security review and evidence | All 48 prior negatives + 1,772 generated key cases |
| H13-21 | H13-20 | Release candidate artifacts, deployment runbook, human sign-off | NO production deploy without explicit separate authorization |

**Parallelism:** H13-16 can run alongside H13-01-15; domain screen work can proceed after its server contract exists. Never enable a UI feature flag ahead of its RPC/RLS coverage. BLoC migration should be tracked in the existing architecture milestone and synchronized with these feature boundaries, not rushed as an implicit secondary refactor.

## 16.14 CI, tests, and acceptance contract

- **Inventory integrity:** Exactly 140 distinct title codes, 443 distinct baseline keys, 28 domain sections, 30 inventoried legacy keys and 10 distinct candidate additions. Any discrepancy fails the build until reconciled, with an explicit migration plan. A proposal-only key never becomes active from seeding alone.
- **Catalog tests:** Each 443 row has risk/status/scope/test IDs; no blank key; no known active grants to undefined action; 126 unresolved `P1/P2*` entries remain disabled until individually classified; no P5 activation without approved authority evidence.
- **Authorization tests:** Every key must have cross-scope, expired/revoked, unverified-source and permitted-context tests (**1,772 generated requirements**, not passing assertions), plus specialized negative tests from Section 12.2, 48 prior SEC cases and all 11 AUTH-12 package scenarios.
- **Integrity:** Concurrent approve and revoke, duplicate idempotency keys, forged target/resource, tampered audience hashes, stale approvals, temporal boundary, expired acting Dean, cyclic delegation and wrong-faculty cross-read all fail safely.
- **Role demos:** Demonstrate real work for Dean, Instructor, TA, Student and targeted remaining offices without relaxing security; at least 70% of agreed demo flows may be an intermediate demo milestone, but 100% of critical access protections is mandatory for even a pilot.
- **Client:** `flutter analyze`, format, lint, tests, relevant Android/Web builds; tests of logged-in navigation, identity switch, restored routes, draft security, offline retries, source-backed notifications and localization/accessibility. Do not claim success for commands not executed.
- **Backend:** apply migrations **only to local test Supabase**, validate RLS and RPC via pgTAP and authenticated sample users, cover read/insert/update/delete, Storage and Realtime separately. Inspect security advisors and run database rollback/replay, not production SQL experiments.
- **Security-specific:** deny `anon` access to definer RPCs; verify `SELECT` policies alongside `UPDATE`, both `USING` and `WITH CHECK`, safe view mode, least-privilege EXECUTE grants, correct data masking and direct-API bypass attempts.
- **Stability:** precise real device evidence for background resume, process recreation, sign-out, memory pressure, app crash; no remote production alteration during tests.
- **Definition of done:** Policy decision evidence, implementation file/commit, DB migration reference, positive and negative tests, UI demonstration and rollback/monitoring note all linked to same task ID. Unbuilt feature -> `BLOCKED / NOT_IMPLEMENTED` rather than unchecked passing claim.

## 16.15 Deployment and rollback gates

1. **Local preparation:** immutable snapshot of legacy role/permission distribution (without sensitive values), export of schema/catalog checksums, local branch and clean worktree; test database backup for migration recovery.
2. **Additive schema:** create new data and APIs, default disabled; do not drop old columns/tables or replace production grants.
3. **Shadow evaluation:** log safe `(actor, action, resource class, old_decision, new_decision, reason_code)` with redacted IDs; investigate all new-allow decisions as security regressions, all new-deny decisions as compatibility risk.
4. **Pilot flag:** enable only exact verified low-risk features for test accounts and test faculty **in local/staging**, with approved fixtures; reserved decisions still blocked.
5. **Migration:** transactionally convert only verified legacy assignments to specific scoped target privileges; do not extrapolate a broad role permission into all its candidate children. Require owner sign-off for ambiguous mapping.
6. **Rollout:** staged per-domain, per-faculty enablement with documented emergency disable path; monitored error rates, authorization denies, stale-identity and grant-expiry behavior, with secure support escalation.
7. **Rollback:** disable newly exposed operations via server-side flags, preserve all audit/academic records and issued grants for investigation, restore legacy decisions only if that route remains demonstrably secure. Database rollback for destructive schema operations requires a separate tested forward-fix plan.
8. **Production:** no hosted Supabase modification, app distribution, secrets operation, merge-to-main, or store release by this document. These require their own explicit authorized procedure; passing CI alone is not sufficient.

## 16.16 Specific reconciliation findings from repository (2026-11-01 snapshot)

The following are **source observations**, not new policy approvals. Recheck branch and files when coding:

- `lib/core/auth/roles.dart` has 21 current named role enum cases, including legacy `securityOfficer` outside the future academic/security split; and `RolePermission` has 30 broad cases. Their existence does not validate the 140 display catalog as live roles.
- `supabase/migrations/20260928160000_rbac_profile_security.sql` seeds existing 30 broad permission codes, grants by role in `role_permissions`, and establishes related RLS policies. The mapping is NOT one-to-one with the 443 target keys; refer to `LEGACY_PERMISSION_CROSSWALK_30.csv`.
- `lib/core/auth/auth_provider.dart` loads roles and permissions from `user_roles` and `role_permissions`; `lib/core/router/route_guard.dart` checks client permission codes for navigation. DB policies still decide actual writes.
- `lib/core/router/app_router.dart` starts at `/splash`; state-restoration enhancement exists in the separate draft PR #24 but has not been verified on the physical Android device. `lib/core/navigation/horus_router_shell.dart` and `lib/core/router/routes/primary_routes.dart` define five destinations.
- `docs/DATABASE_CONTRACT.md` describes exact existing course/department relationships, `posts.college_id` / `posts.department_id`, and existing restricted RPC names. Do not assume generic course fields or a support ticket schema from the new spec.
- Root `AGENTS.md` requires targeted inspection, preserve working behavior and explicitly restrict hosted database changes. The current Flutter app still uses Riverpod and GoRouter; a planned BLoC/Cubit migration must follow its independent approved scope.

**Current source version caveat:** these observations were taken from accessible GitHub repo files on 2026-11-01; active branch and hosted Supabase may differ. Any differences must become logged reconciliation findings, not silently overridden by this document.

## 16.17 Final Codex operating rules

Use this full master plus all CSVs as implementation inputs, but **read root `AGENTS.md` first**. Inspect only relevant paths, log the current branch/commit, and preserve unrelated modifications. Implement the dependency work packages with secure fallback states, not wholesale one-shot replacement. Never mistake `APPROVED IN PRODUCT SPEC` for `VERIFIED LEGALLY AUTHORIZED`, never auto-issue grants from rank or templates, and never claim a partial backend/UI as complete. Keep the existing canonical task register as the live source, mark progress only after evidence, and provide an English end-of-run report stating done/blocked/tests/artifacts and remaining authority sources. Local code modifications and development migrations can be implemented, but **no production/hosted Supabase changes, app deployment, merge or release without separate explicit approval**.

---

**Revision 1.3 completion meaning:** This is a final **implementation package**, with no unbounded behavior for missing institutional decisions because those paths fail closed. It is **not** an institutional law certification or evidence that all features have already been implemented. A fully activated university deployment requires formal source approvals, migration validation and passing end-to-end tests.


---

# HORUS — Authorization v1.3.1 Resource Roles & Completeness Addendum

**Status:** DRAFT / PROPOSED FOR USER AND INSTITUTIONAL APPROVAL — NOT DEPLOYED OR ACTIVATED.  
**Input references:** The preserved v1.3 master (140 nominal academic/administrative titles; 443 canonical candidate permissions in 28 domains; 10 additional candidate post/group keys) and the previous default-role matrix.  
**Engineering decision:** Flutter + **Riverpod 3 ONLY**. Any historical BLoC/Cubit directions within the earlier preserved specification are superseded.  
**Separation:** Technical/IT/security administrator titles are **excluded** from academic resource roles.  

## 1. Decision and counts

- **Keep the existing 140 institutional titles unchanged**; no new academic hierarchy is created. The 48 entries below are **resource-local appointments / relationship labels**, not 48 additional university ranks. Their assigned permission keys are proposed baseline grants **only after** explicit policy approval, verified resource membership/appointment, real resource ID and server-enforced scope.
- Reuse existing v1.3 **443** catalog keys wherever semantics match. Keep the **10 existing additions** proposed/inactive. Do not assert 453+N live permission keys; proposed new actions must be reconciled and approved first.
- One user may simultaneously be a student, a group leader in Group A, a moderator in Group B, a project deputy in Project C and a club secretary in Club D. Evaluations remain strictly resource-specific.
- Student-owned study groups and institution-owned official course groups must **not** share unrestricted ownership powers. Their creation, visibility, transfer, retention and removal policies differ.
- Neither a Dean nor President automatically becomes a member, owner or moderator of private messages, study groups or research collaboration; moderation requires a legitimate named assignment and does not grant unrelated private chat access.

## 2. Proposed local roles — complete inventory (48)

**Canonical key cells:** existing keys only; **they are candidate assignments, not granted rights**. A blank key means the operation lacks a confirmed compatible key in the 443 catalog and must remain denied until reconciled. Even matching keys require separate scope and policy authorization.

### A. Study, team and messaging groups

| ID | Resource role (Arabic / English) | Candidate baseline activities | Reusable existing v1.3 keys | Restriction |
|---|---|---|---|---|
| GR01 | مالك المجموعة / Group Owner | إدارة الملكية والحوكمة وتحديد من يدير المجموعة؛ نقل الملكية بتأكيد خاص | `messages.group.edit_settings`, `messages.group.invite`, `messages.group.remove_member` | في المجموعة الدراسية المنشأة ذاتيًا فقط، وإلا مالك مؤسسي معين؛ لا حق مطلق |
| GR02 | رئيس المجموعة / Group Leader | تنظيم النقاشات والأنشطة والأعضاء والتثبيت وفق السياسة | `messages.group.edit_settings`, `messages.group.invite` | لا يمنح صلاحيات الجهة الأكاديمية |
| GR03 | نائب رئيس المجموعة / Deputy Group Leader | تنفيذ الأعمال التي يحددها التكليف أو التفويض؛ نيابة مؤقتة | `messages.group.invite` | ليس نسخًا تلقائيًا لكل صلاحيات الرئيس |
| GR04 | مدير المجموعة / Group Administrator | إدارة الدعوات والعضوية وإعدادات معينة | `messages.group.invite`, `messages.group.remove_member`, `messages.group.edit_settings` | لا يستطيع تعيين نفسه مالكًا أو تجاوز السياسة |
| GR05 | مشرف المجموعة / Group Moderator | الإشراف على المحتوى والبلاغات داخل المجموعة | `messages.group.moderate` | لا يمتلك قراءة أي محادثة خاصة أخرى |
| GR06 | مساعد مشرف / Assistant Moderator | فرز البلاغات والإنذارات المسموحة والتصعيد | `messages.group.moderate` | وظائف محدودة مقارنة بالمشرف |
| GR07 | مسؤول العضوية / Membership Officer | مراجعة طلبات الانضمام والدعوات وإزالات العضوية ضمن التفويض | `messages.group.invite`, `messages.group.remove_member` | طلبات الانضمام تحتاج إجراءًا مستقلًا إن لم يوجد |
| GR08 | مسؤول المحتوى / Content Coordinator | تنظيم المحتوى والتثبيت والتصنيف والإبلاغ | `messages.group.moderate` | حذف محتوى الآخرين يتطلب حدودًا مستقلة |
| GR09 | مسؤول أنشطة المجموعة / Group Activities Coordinator | تنظيم أنشطة المجموعة والمشاركين | `events.create` | حدث داخل المجموعة فقط |
| GR10 | عضو المجموعة / Group Member | قراءة المحتوى المتاح والمشاركة وفق حالة العضوية | `messages.send`, `messages.reply`, `messages.react`, `messages.attach` | حقوق المشاركة تتطلب علاقة عضوية ونوع محتوى صالح |
| GR11 | ضيف المجموعة / Group Guest | مشاهدة محدودة لموارد منشورة له صراحة | **No verified exact key** | لا يمنح الوصول إلى الرسائل السابقة الخاصة افتراضيًا |
| GR12 | مشرف مجموعات متعددة محددة / Named Multi-Group Moderator | الإشراف على قائمة مجموعات محددة بالمعرف لا على مجموعات الجامعة | `messages.group.moderate` | كل مجموعة رابطة تكليف منفصلة؛ لا نطاق عالمي |

### B. Channels and official publication

| ID | Resource role (Arabic / English) | Candidate baseline activities | Reusable existing v1.3 keys | Restriction |
|---|---|---|---|---|
| CH01 | مالك القناة / Channel Owner | إدارة ملكية القناة والتسليم المنضبط لها | `announcements.create` | الملكية ليست تخويلًا بالنشر الرسمي |
| CH02 | مدير القناة / Channel Administrator | تنظيم إعدادات القناة والمشتركين والأدوار المسموح بها | `announcements.create` | إدارة القناة منفصلة عن صلاحية النشر |
| CH03 | نائب مدير القناة / Deputy Channel Administrator | المهام المفوضة خلال فترة التكليف | `announcements.create` | صلاحيات مقيدة وليست وراثة كاملة |
| CH04 | محرر القناة / Channel Editor | إعداد وتعديل مسودات القناة | `announcements.create`, `announcements.edit_own` | لا نشر رسمي افتراضي |
| CH05 | مراجع القناة / Channel Reviewer | مراجعة المسودات وإعادتها للتعديل | `announcements.review` | لا موافقة نهائية دون سلطة |
| CH06 | ناشر القناة المعتمد / Authorized Channel Publisher | نشر ما تم اعتماده وفي الجمهور الموافق عليه | `announcements.publish` | صلاحية حساسة مع موافقة مؤسسية ونطاق جمهور مستقل |
| CH07 | مشرف تعليقات القناة / Channel Comment Moderator | إشراف على تعليقات منشورات القناة المخصصة | `announcements.moderate_comments` | لا اطلاع على الرسائل الخاصة |

### C. Project-team roles (extend existing ST17/ST18)

| ID | Resource role (Arabic / English) | Candidate baseline activities | Reusable existing v1.3 keys | Restriction |
|---|---|---|---|---|
| PJ01 | نائب قائد فريق المشروع / Deputy Project Leader | متابعة الأعمال والأعضاء بحسب التفويض | `projects.tasks.assign`, `projects.tasks.update` | لا صلاحيات اعتماد أكاديمية |
| PJ02 | منسق المهام / Project Task Coordinator | إنشاء المهام وإسنادها وتتبع تقدمها | `projects.tasks.create`, `projects.tasks.assign`, `projects.tasks.update` | فريق واحد أو مشاريع مسماة |
| PJ03 | مسؤول التسليمات / Project Deliverables Coordinator | تجهيز الملفات وتنظيم وتسليم المخرجات | `projects.deliverables.submit` | لا اعتماد نيابة عن المشرف |
| PJ04 | مراجع الفريق / Project Peer Reviewer | مراجعة التسليمات داخليًا وطلب الإصلاح | `projects.deliverables.review`, `projects.feedback.write` | فرق بين المراجعة الداخلية والتقييم الأكاديمي |
| PJ05 | مساهم خارجي / Project External Contributor | تعديل مخرجات أو مهام محددة فقط | `projects.tasks.update` | دون عضوية عامة أو صلاحية قراءة بيانات أخرى |

### D. Student clubs / activities

| ID | Resource role (Arabic / English) | Candidate baseline activities | Reusable existing v1.3 keys | Restriction |
|---|---|---|---|---|
| CL01 | رئيس النادي الطلابي / Student Club President | تنظيم أنشطة النادي ومقترحاته وإدارته | `events.create` | ليس صلاحية لاتحاد الطلاب أو الجامعة تلقائيًا |
| CL02 | نائب رئيس النادي / Student Club Vice President | متابعة الأعمال الموكلة | `events.create` | لا امتيازات الرئيس تلقائيًا |
| CL03 | المشرف الأكاديمي للنادي / Club Academic Advisor | مراجعة أنشطة النادي وإرشاد أعضائه | `events.review` | الاعتماد الرسمي غير ضمني |
| CL04 | أمين سر النادي / Club Secretary | تدوين محاضر النادي وقراراته | `councils.minutes.record` | الاستفادة من مفتاح محاضر المجلس فقط إن ثبت توافق العقد؛ وإلا مفتاح نادي جديد |
| CL05 | أمين صندوق النادي / Club Treasurer | إعداد طلبات الميزانية والمصروفات | **No verified exact key** | ليس اعتمادًا ماليًا ولا وصولًا إلى حسابات الجامعة |
| CL06 | منسق فعاليات النادي / Club Events Coordinator | تنظيم الفعاليات وتسجيل المشاركين | `events.create`, `events.attendance.manage` | النادي المعين فقط |
| CL07 | مسؤول عضوية النادي / Club Membership Officer | إدارة العضويات وطلبات الانضمام | `student_unions.membership.manage` | لا تعاد الاستفادة من صلاحية اتحاد الطلاب بلا مراجعة رسمية |
| CL08 | عضو النادي / Club Member | التسجيل والمشاركة في الأنشطة المتاحة | **No verified exact key** | عضوية علاقة وصول وليست سلطة إدارية |

### E. Official course groups, study and research collaboration

| ID | Resource role (Arabic / English) | Candidate baseline activities | Reusable existing v1.3 keys | Restriction |
|---|---|---|---|---|
| AG01 | مدير جروب المقرر الرسمي / Official Course Group Administrator | إدارة جروب مقرر رسمي وأعضائه | `messages.group.invite`, `messages.group.edit_settings` | مقرر واحد وتكليف أكاديمي فعّال |
| AG02 | مشرف مناقشات المقرر / Course Discussion Moderator | إشراف على مناقشات المقرر فقط | `courses.discussions.moderate` | لا وصول إلى درجات/تسليمات بلا تفويض آخر |
| AG03 | ممثل طلاب المقرر / Course Student Representative | تنسيق استفسارات الطلاب داخل المقرر | `messages.send` | لا نشر إعلانات رسمية باسم الكلية |
| AG04 | قائد مجموعة دراسية / Study Group Leader | تنظيم مجموعة دراسة خاصة ودعواتها | `messages.group.invite` | وفق سياسة مجموعات الدراسة المرخصة |
| AG05 | مرشد طلابي دراسي / Peer Academic Mentor | مساعدة الأعضاء وتنظيم المذاكرة | `messages.send` | لا اطلاع على GPA أو بيانات طالب آخر |
| AG06 | رئيس فريق بحث / Research Team Lead | تنظيم فريق بحث معين ومهامه | `research.project.manage` | خاضع لتكليف مشروع البحث |
| AG07 | نائب رئيس فريق بحث / Deputy Research Team Lead | المتابعة بالتفويض | `research.project.manage` | لا صلاحية لجنة أخلاقيات البحث |
| AG08 | منسق البحث / Research Coordinator | تنسيق التقدم والمواعيد والمخرجات | `research.progress.submit` | لا تعديل بيانات محجوزة لمشرف علمي |
| AG09 | باحث مشارك / Research Contributor | المساهمة في ملفات ومخرجات الأبحاث المسندة | `research.progress.submit` | مساهم محدود النطاق |

### F. Events and committee operational roles

| ID | Resource role (Arabic / English) | Candidate baseline activities | Reusable existing v1.3 keys | Restriction |
|---|---|---|---|---|
| EC01 | منظم الفعالية / Event Organizer | تنظيم فعالية واحدة والمشاركين والحضور | `events.create`, `events.attendance.manage` | لا اعتماد الميزانية أو النشر الرسمي |
| EC02 | نائب منظم الفعالية / Deputy Event Organizer | تنفيذ الأعمال المفوضة خلال فعالية معينة | `events.attendance.manage` | تحت رقابة المنظم المعتمد |
| EC03 | مسؤول التسجيل للفعالية / Event Registration Officer | مراجعة طلبات التسجيل للفعالية المحددة | **No verified exact key** | يتطلب مفتاح أو علاقة تحكم مناسبة منفصلة |
| EC04 | مسؤول حضور الفعالية / Event Attendance Officer | إثبات حضور المشاركين في فعالية معينة | `events.attendance.manage` | دون الوصول إلى الحضور الأكاديمي |
| EC05 | نائب رئيس لجنة / Deputy Committee Chair | جدولة مهام محددة حسب التفويض | `councils.agenda.create` | لا يمتلك صلاحية تصويت تلقائية |
| EC06 | مقرر لجنة / Committee Secretary / Rapporteur | محاضر ومتابعة القرارات دون اتخاذها | `councils.minutes.record` | العضوية والتصويت منفصلان |
| EC07 | عضو لجنة غير مصوت / Non-Voting Committee Participant | المشاركة في جلسات مختارة دون صوت | `councils.minutes.review` | لا صلاحية councils.vote.cast |

## 3. Scope, authority and role-assignment protocol

Every resource-role assignment **MUST** be identified by `(subject_user_id, resource_type, resource_id, resource_role_code, issued_by, authority_reference, approved_policy_version, valid_from, valid_until, status)`, plus optional restricted parent assignment/delegation. Use a backend-generated immutable assignment ID. Resource type must be an approved finite enum (study_group, official_course_group, messaging_group, channel, project, student_club, research_team, event, committee). Canonical institutional/academic **title** remains separate from resource role; direct individual **grants** remain a third separate source.

- An `invited`, `requested`, `pending`, `suspended`, `banned`, `expired`, `revoked` or `removed` person **never** inherits active member/manager permissions merely from a saved label or stale token. Only independently verified `active` relationships are effective, with content-level restrictions and no general access to past content by default.
- Grant/rescind authority depends on group type: a user-created study group may allow self-service owner and narrowly scoped delegated moderators under approved policy; an official faculty/course group derives authority from a real academic course assignment and a competent issuer, not from whoever created a UI record.
- Support bounded ownership transfer, deputy substitution and recovery from owner departure; prevent self-promotion, hostile takeovers, assignment of a role above grantor's permitted grantable set, removal of the last accountable administrator and silent replacement of an institutional owner.
- The effective permission decision checks **specific key + actor + resource + current membership + context + record state + audience + time + any hard denial** at the server immediately before each action. Revocation and membership changes take effect on subsequent protected requests immediately; caches/realtime/notifications update, but server enforcement never waits for propagation.
- Do not infer membership from a notification, leaked link, group display title, student cohort, department, university-wide title, forwarded message, admin role in another resource or UI `role` claim.
- Official announcements, grade approvals, financial actions, confidential exams and disciplinary outcomes keep their **independent higher-order institutional authorization** even for an owner, leader or publisher of a group/channel.
- Roles are composable only in their **intersection with each key's valid exact resource**, never by promotion to a broader organizational level. Independence of direct individual grants is retained but hard denials cannot be overridden.
- Users holding multiple roles must be able to inspect where each right came from; if two roles confer the same action, revoke only the affected source and retain another independently valid scoped source.

## 4. Existing keys versus proposed missing operation keys

**Do not automatically add these as active keys.** The following are `NEW_CANDIDATE` operation identifiers only if no equivalent current key/relationship policy satisfies the precise contract. Verify all 443 existing keys, the 10 older proposed keys, and current live migrations before inclusion. No silent key reuse with broader meaning.

| Candidate key or capability | Why not automatically satisfied by prior broad key | Scope / review requirement |
|---|---|---|
| `groups.roles.assign` | Assigning a named role is more sensitive than `messages.group.invite` | Issuer grantable set, active membership, group ID, independent approval when needed |
| `groups.roles.revoke` | Removing role is separate from removing a participant | No role revocation beyond issuer; audit and immediate deny |
| `groups.ownership.transfer` | Ownership-transfer dual confirmation / higher-risk action | Mutual acceptance, no ownerless official group, policy-approved recovery |
| `groups.join_requests.review` | Distinct from sending invitations | Real pending requests; bounded admit/deny |
| `groups.members.restrict` | Mute/time-out/limited participation independent of full removal | Named member, reason, duration, appeal option |
| `groups.content.pin` | Pin without full group-wide moderation | Named resource, no announcement publish |
| `groups.reports.review` | Review user reports and decide narrow moderation action | Named group only; auditable, no unrestricted private chat visibility |
| `groups.moderation.appeal.review` | Appeals must be separated from original moderation decision | Independent reviewer, limited case access |
| `channels.manage` | Channel manager not necessarily official announcer | Named channel, participant settings only |
| `channels.roles.assign` | Editorial assignment independent from content writing | Channel authority + restricted delegable roles |
| `channels.members.manage` | Subscriber invitations/removals may differ from group membership | Named channel, approved audience |
| `channels.editorial.review` | Explicit editorial flow distinct from publication approval | Can map to `announcements.review` only where contract matches |
| `clubs.members.manage` | Student club != student union; do not reuse union ACL blindly | Named club, registered membership |
| `clubs.budget.propose` | Propose club spending; NO purchase/refund/approve | Restricted club account; separate finance approval |
| `events.registrations.manage` | Event registration not academic enrollment or attendance | Single event and only permitted applicant fields |
| `projects.members.assign_role` | A team role is not invitation or grant over faculty | Named project and bounded grantable set |
| `research.team.members.manage` | Research role is distinct from committee ethics authority | Named project, consent, confidentiality restrictions |
| `committees.secretariat.manage` | Committee recorder/secretary is not a voting seat | Only agenda/minutes tasks; no decision/adoption |

**Catalog discipline:** all new keys start disabled with authority approval `PENDING`. Recalculate exact unique counts after deduplicating semantics; the current **443 + 10** numbers remain preserved as original source and candidates. No claim that the 18 illustrative candidates are all required; some should be collapsed into existing keys or relation predicates after review.

## 5. Further gaps found (beyond naming additional roles)

| Severity | Missing/underspecified capability | Minimum implementation contract |
|---|---|---|
| P0 | Group/category ownership policies | Separate study-owned, official course, university, club, channel, research, committee policies; no all-resource owner |
| P0 | Resource-specific role assignment/revoke | Server-validated issuer, grantable set, concrete resource ID, audit provenance, dates; deny self-promotion |
| P0 | Member lifecycle and access history | Pending/invited/active/muted/suspended/removed/banned, previous-message visibility, audit and immediate revocation |
| P0 | Visibility and private data isolation | Per-resource RLS, Storage signed URL checks, realtime authorization, search, inbox counters and attachment access |
| P0 | Deletion/archival/transfer | Prevent hostile takeover, official content purge, missing last owner and unauthorized archiving |
| P0 | Official publications versus social conversation | Separate create/review/approve/publish/broadcast; immutable approved audience, recheck on scheduled send |
| P0 | Permission scopes and precedence | Rank/assignment + named-person grants + local resource roles + self/participant predicates; explicit restrictions prevail |
| P1 | Moderation and appeals | Report/triage/warn/mute/restrict/remove, independent appeal route, reason codes, anti-abuse safeguards |
| P1 | Delegation and absence | Bounded deputy capabilities, dates, recall; owner departure and temporary succession |
| P1 | Concurrent updates | Optimistic revision, unique role assignments, idempotency, atomic grant + audit, concurrent leave/join/transfer |
| P1 | Bulk operations | No implicit bulk-access; request-specific authorization, rate limits, export restrictions and anti-enumeration |
| P1 | Existing+new UI parity | Role management, requests, member row action, badges and safe empty states; deep-links/shortcuts/keyboard actions guarded |
| P1 | Cache and offline behavior | Cross-account reset, server revalidation for queued actions, revoked content purge, notification eligibility |
| P1 | Content retention/legal hold | Prevent destructive deletion of official evidence, preserve legally required audit and use versioned redaction where appropriate |
| P1 | Member privacy and minors | Redact roster/phone/email, avoid showing hidden participants; age-specific rules if actual product includes minors |
| P2 | Operational controls and policy UX | Role template diff/preview, standardized approval forms, localization, RTL and accessibility |
| P2 | Recovery and controlled rollout | Existing users/permissions backfill comparison, shadow evaluator, versioned cutover, safe rollback without elevating access |

## 6. UI screens and controls (new plus existing)

Implement inside existing Horus domains, not an extra sixth app primary destination. One screen can host multiple keys; do not build one page per permission or duplicate navigation.

1. **Groups / Channel / Club / Project / Research detail:** Members & Roles tab; named roles, member status, scope and reason; invitation + join request + assign/revoke role + remove member controls **only** for authorized actors.
2. **Role assignment dialog:** select eligible member and role → show effective action preview → validate grantable set + group context + date → approve/confirm when required → server transaction → audit + restricted notification. Never trust client-provided role display labels as authority.
3. **Moderation panel:** reports, evidence restricted to the relevant resource, review, action, appeal, revocation and audit; private direct conversations never included.
4. **Channel editorial inbox:** draft → review → approve → publish to verified audience. A moderator/admin cannot publish official announcements unless granted the separate approved publication key.
5. **Project workspace:** deputy, task coordinators, reviewers and external contributors with per-task/deliverable permissions. Academic grading/approval separated from peer review.
6. **Student clubs & events:** member roles, registration, attendance and budget proposal, not finance approval.
7. **My Access:** show institutional titles, appointment scope, direct person grants, local resource roles, active/expired status and relevant issuer (privacy permitting), without exposing other users' protected scope.
8. **Reuse all current screens:** Audit every route, child tab, menu, overflow, long press, toolbar button, field, bulk action, background operation, direct API/RPC/Storage/Realtime path; if permission absent, show only the safe permitted UI and block backend action.

## 7. Test matrix (must run in local/dev, not hosted production)

- Direct URL and direct RPC attempts by nonmember, removed member, guest, out-of-scope Dean, unrelated group moderator and anonymous user must deny.
- Study group creator may manage only that group under approved policy; course group manager may not manage an unrelated course group or access faculty grades.
- Group Owner/Leader/Deputy/Admin/Moderator/Member/Guest each tested for allow, missing capability, expired delegation, invalid audience and prohibited storage/realtime access.
- Role assignment self-escalation, assign-above-authority, cross-group assignment, change resource ID, duplicate replay, actor spoof, suspended membership and transfer while last owner leaves must deny.
- Revoked moderator cannot receive new messages/events/notifications or use search/download/queued moderation after revocation; preserve lawful historical audit.
- Channel editor cannot publish official announcement; reviewer cannot approve own content where separation of duties is mandated; publisher cannot widen approved audience.
- Project deputy cannot approve academic deliverables; club treasurer cannot approve a transaction; event attendance officer cannot modify course attendance.
- Conflicted committee member cannot vote; non-voting committee participant cannot call `councils.vote.cast` directly.
- User acting simultaneously as leader of A and member of B retains strictly different privileges; revoking A does not disable independent B membership.
- Cross-account login, background/resume, offline/reconnect, signed URLs, push/realtime subscriptions and RLS denial verified.
- Riverpod 3 provider lifecycle, GoRouter guards, Slang parity, Light/Dark, phone/tablet/desktop, Arabic RTL/English LTR and accessibility tests.
- Verify regressions against existing academic authorization and messaging receipts; do not regress search, conversation history, course enrollment or grade privacy.

## 8. Approval and implementation order

1. Finish/verify earlier project architecture work under `AGENTS.md` and current `docs/ai/`, **Riverpod 3 only**.
2. Inventory every existing group/channel/club/research/event resource and current 140 nominal title roles + 443 baseline keys + 10 inactive candidates.
3. Map the 48 resource-local roles to existing keys and relation predicates; reject redundant candidate keys.
4. Prepare additive local migrations, versioned policy templates, scoped role assignments, RLS/RPC/Storage/Realtime checks and audit; keep unapproved privileges inactive.
5. Implement role-assignment UI and existing/new screen/action enforcement with GoRouter and Riverpod 3.
6. Validate local RLS tests, negative tests, race/idempotency, full regression, accessibility and responsive scenarios.
7. Obtain formal approvals for authority-dependent roles and sensitive actions; activate approved grant policies only in a separately authorized rollout.
8. Reconcile canonical tracker and provide evidence-based status, never claim official authority from proposed docs.

**Strict boundary:** Do not make technical/IT/security ranks part of the university academic authorization hierarchy. Do not perform hosted Supabase mutations, commits, pushes, merges or deployments without explicit user approval.
