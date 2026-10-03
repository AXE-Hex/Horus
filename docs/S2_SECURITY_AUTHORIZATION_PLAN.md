# S2 Security and Authorization Plan

Status: design contract only; no RLS, grants or RPCs changed.

## Authority

Flutter visibility is a usability layer. RLS and SECURITY DEFINER RPCs with fixed search_path and restricted execute grants remain authoritative. Every write and transition revalidates auth.uid(), active/non-banned identity, permission, scope, row ownership and current state at transaction time. Do not accept actor/student/college/department identity from client payload as authority.

Current source includes permission catalog codes grades.manage, grades.read, students.advise and students.progress.read; scoped helpers include can_teach_course and can_review_student. Existing grade RLS is legacy; it does not implement S2 workflow transitions or component ACLs.

## Operation plan

| Operation | Required server validation |
|---|---|
| Read student Subject Result / Transcript / GPA | auth.uid() is the student, grades.read, published result only; advisor/staff reads are separate scoped endpoints and cannot broaden student self-read. |
| Professor structure/marks | grades-specific permission plus active assigned professor for the exact offering; student in approved matching enrollment; editable state; component identity/version valid. |
| TA mark entry | active TA assignment plus explicit component grant for exact course/offering and student enrollment; state editable. Deny structure, max-mark, submit, return, publish writes. Existing TA attendance permission does not imply grade permission. |
| Submit | Server verifies structure total, score bounds, mark completeness/authorization, matching enrollment/cardinality and current DRAFT/RETURNED state; atomically locks edits and records actor/time. |
| Dean review/return/publish | Explicit grade-review/publish permission; college scope resolved from actual course → department → college; submitted state; only RETURN or PUBLISH; Dean cannot edit marks. No Department Head step. |
| Academic Progress / Action Plan | Self-read for student; advisor operation requires students.advise and an explicitly assigned/permitted advisee. No role-only or broad department visibility for Action Plan. |
| Config changes | Dedicated configuration permission and approved scope/precedence. Professor structure ownership does not imply authority to change grade scale or final ratio. |

## Scope and role findings

- Professor write scope is current course assignment (courses.professor_id), which is course-level and singular; future S2 needs term/offering binding.
- can_teach_course includes active TA relation but does not authorize any particular component by itself.
- Current dean role has scoped institution-management grants, but no grade-specific publish contract. Existing can_review_student is a general review helper, not a replacement for the S2 grade-review action.
- Current advisor scope is represented by profile advisor_id, students.advise and can_review_student; future Action Plan operations must remain limited to that assigned/permitted student.
- The current role seed grants parent grades.read and students.progress.read. No S2 parent-to-student visibility contract or explicit linked-student authorization was established here; resolve S2D-14 before exposing S2 records to that role.
- Student queries must never rely only on provider filtering. RLS must filter unpublished rows before data reaches the client.
- Other roles receive no new grades powers by virtue of role names.

## RPC / RLS design requirements for S2-1+

1. Revoke broad direct client mutation paths that could bypass the state machine.
2. Keep student SELECT constrained to own PUBLISHED records and active authorized identity.
3. Provide narrow, atomic RPCs for structural changes, mark writes where needed, submit, return, publish, and GPA publication; use row locks/version checks as justified by concurrency tests.
4. Validate final grade/write rows against approved enrollment and resolved course offering, not just client IDs.
5. Enforce configured-scale selection and component grant in database transaction.
6. Validate Dean college scope on server; validate Professor/TA course assignment each write.
7. Keep advisor plan access advisee-scoped and student self-read-only.
8. Use idempotency or stable already-transitioned responses for duplicate transitions; audit once.
9. Do not grant client direct update of is_published, workflow state, derived GPA or grade points.
10. Preserve S1 registration snapshots and official GPA source compatibility.

## Security acceptance

Tests must prove authorized and unauthorized access by role plus concrete scope: cross-college Dean denied, unassigned Professor denied, TA with unrelated course/component denied, student cross-read denied, student unpublished read denied, unassigned advisor denied, inactive/banned/expired identity denied, and direct route/RPC calls cannot bypass policy. These are planned S2 tests, not existing certification.
