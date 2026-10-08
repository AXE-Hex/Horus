# S2 Security and Authorization Plan

Status: S2-1 least-privilege foundation is implemented (see `docs/S2_1_SECURITY_REPORT.md`). This plan governs remaining S2-2 and later workflow authorization; this update changes no security behavior.

## Authority

Flutter visibility is a usability layer. RLS and SECURITY DEFINER RPCs with fixed search_path and restricted execute grants remain authoritative. Every write and transition revalidates auth.uid(), active/non-banned identity, permission, scope, row ownership and current state at transaction time. Do not accept actor/student/college/department identity from client payload as authority.

Current source includes permission catalog codes grades.manage, grades.read, students.advise and students.progress.read; scoped helpers include can_teach_course and can_review_student. Existing grade RLS is legacy; it does not implement S2 workflow transitions or component ACLs.

## Operation plan

R2-D0 approved A/A/A on 2026-10-04. The [canonical eligibility/membership contract](S2_GRADES_TRANSCRIPT_GPA_SPEC.md#31-r2-approved-enrollment-eligibility-and-submitted-membership) and [final-component rule](S2_GRADES_TRANSCRIPT_GPA_SPEC.md#4-component-structure) require current approved enrollment for grading/next Submit, frozen submitted membership, discrepancy detection and future Publish hold, and exactly one FINAL_EXAM with total100.00. Enrollment/capture/context creation/membership/Submit must serialize per Course + Term. These requirements are **NOT_IMPLEMENTED**; HA-03/05/06 remain OPEN. No automatic Return or Lead bypass is permitted; authorized Dean Return → Lead reconciliation → Resubmit is the required route. Dean Return/Publish remains future S2-3, and S2D-06 remains unresolved.

| Operation | Required server validation |
|---|---|
| Read student Subject Result / Transcript / GPA | auth.uid() is the student, grades.read, published result only; advisor/staff reads are separate scoped endpoints and cannot broaden student self-read. |
| Lead Professor structure/submit | S2-specific grade permission plus explicit, active Lead assignment for the shared course-term context; verify current identity, permission, state, and context on each write/submit/resubmit. Lead assignment is never inferred from `courses.professor_id`, schedule order, or first-created assignment. |
| Other assigned Professor marks | Require active assignment to the relevant academic context plus an explicit server permission for mark entry; assignment alone does not grant structure, Submit/Resubmit, or final-exam ABS record/clear rights. Student must belong to the approved enrollment and state must be editable. |
| TA mark entry | TA must have a legitimate teaching assignment in the academic context and an explicit, revocable component grant created by that context's Lead Professor. Bind grant to grading context + TA + component; validate student enrollment and editable state on every write. Marks use exact two-decimal numeric semantics; reject excess precision. Deny structure, maximum, policy, submit/resubmit, return, publish, and ABS record/clear writes. Existing TA attendance permission does not imply grade permission. |
| Final-exam ABS event | Only the currently authorized Lead Professor may record or clear an explicit event scoped to the approved attempt and grading context/component while editable. Server validates actor, scope, attempt and state, and records/clears attribution using existing audit conventions. NULL/missing/incomplete and 0.00 never imply ABS. |
| Submit | Server verifies structure total, exact two-decimal score bounds, mark completeness/authorization, matching enrollment/cardinality and current DRAFT/RETURNED state; atomically locks edits and records actor/time. |
| Dean review/return/publish | Explicit grade-review/publish permission; college scope resolved from actual course → department → college; submitted state; only RETURN or PUBLISH; Dean cannot edit marks. No Department Head step. |
| Academic Progress / Action Plan | Self-read for student; advisor operation requires students.advise and an explicitly assigned/permitted advisee. No role-only or broad department visibility for Action Plan. |
| Config changes | Global baseline with active College override and global fallback applies to grade bands, GPA points, and final-exam ratio. Each result retains the immutable effective version. Preserve existing writer scopes as evidence: global-shaped `grade_scales` rows require `colleges.manage`; college rows require matching profile college plus `departments.manage`, or use an explicitly equivalent scoped server permission. Entry belongs under University → Operations. Professor/Lead ownership does not imply configuration authority. |

## Scope and role findings

- The grading context is shared canonical course + academic term across sections. Its Lead Professor must be explicitly designated and server-enforced; current catalog and schedule assignments do not themselves establish the Lead.
- can_teach_course includes active TA relation but does not authorize any particular component by itself.
- Preserve Lead reassignment history. Reassignment cannot rewrite prior ownership events or alter a published result.
- Current dean role has scoped institution-management grants, but no grade-specific publish contract. Existing can_review_student is a general review helper, not a replacement for the S2 grade-review action.
- Current advisor scope is represented by profile advisor_id, students.advise and can_review_student; future Action Plan operations must remain limited to that assigned/permitted student.
- Parent academic-read permissions remain disabled under `20260928222244_close_audit_authorization_findings.sql` until a trusted parent/student relationship is modeled and verified. Preserve no Parent S2 academic access. Generic scoped review policies are not a parent relationship.
- Student queries must never rely only on provider filtering. RLS must filter unpublished rows before data reaches the client.
- Other roles receive no new grades powers by virtue of role names.

## RPC / RLS design requirements for S2-1+

1. Revoke broad direct client mutation paths that could bypass the state machine.
2. Keep student SELECT constrained to own PUBLISHED records and active authorized identity.
3. Provide narrow, atomic RPCs for structural changes, mark writes where needed, submit, return, publish, and GPA publication; use row locks/version checks as justified by concurrency tests.
4. Validate grading/write rows against the exact originating enrollment currently approved and canonical Course + Term, not just client IDs or captured attempt existence; preserve excluded historical attempt/result identities.
5. Enforce configured-scale selection and component grant in database transaction.
6. Validate Dean college scope on server; validate Professor/TA course assignment each write.
7. Keep advisor plan access advisee-scoped and student self-read-only.
8. Use idempotency or stable already-transitioned responses for duplicate transitions; audit once.
9. Do not grant client direct update of is_published, workflow state, derived GPA or grade points.
10. Preserve S1 registration snapshots and official GPA source compatibility.

## Security acceptance

Tests must prove authorized and unauthorized access by role plus concrete scope: cross-college Dean denied, non-lead Professor structure/submit denied, unassigned Professor denied, TA with unrelated course/component denied, revoked TA component grant denied, student cross-read denied, student unpublished read denied, Parent cross-student academic read denied absent a trusted relationship contract, unassigned advisor denied, inactive/banned/expired identity denied, and direct route/RPC calls cannot bypass policy. These are planned S2 tests, not existing certification.
