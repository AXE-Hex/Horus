# S2-1 Database Implementation

Status: implemented as a backend foundation only. S2-2 through S2-6 workflows remain unimplemented; S3 remains unstarted.

## Reused entities

The implementation follows [the pre-migration reuse map](S2_1_REUSE_MAP.md). It reuses `courses.id`, `semesters.id`, `departments.college_id`, `enrollments.id`, `student_course_registrations`, `schedules`, `profiles`, and the existing RBAC tables and permission helpers. Legacy `grades`, `grade_scales`, and `semester_gpa` remain compatibility data and are not reinterpreted.

## Additive schema

The forward-only migration `supabase/migrations/20261003192709_s2_1_grading_foundation.sql` adds:

- `s2_grade_workflow_state` and `s2_grade_component_kind` enums.
- Policy scopes, immutable policy versions, numeric bands, special results, and College + term policy pins.
- One `s2_grading_contexts` row per canonical Course + Term, shared across sections, with an explicit current Lead Professor and four canonical workflow state values.
- Lead assignment event history, versioned component structures, and explicit revocable TA component grants.
- Immutable `s2_academic_attempts`, uniquely bound to approved canonical-semester enrollments, and an empty `s2_grade_results` identity foundation, unique per attempt.
- An enrollment approval trigger that snapshots eligible approvals. Legacy approved enrollments without canonical `semester_id` are intentionally skipped.

History-sensitive course, term, credit, section, and policy values are snapshotted or pinned. Catalog updates do not rewrite snapshots. `LEGACY_CATALOG_BACKFILL` identifies pre-existing rows whose values were necessarily read from the current catalog at migration time.

## Server operations

The migration adds narrow `SECURITY DEFINER` operations with an empty pinned `search_path`: policy version creation/activation, grading-context resolution/creation, explicit Lead reassignment, TA component grant/revocation, current structure total validation, and read predicates for scoped table policies. Authorization uses active-account checks, existing permission codes, canonical College/course scope, and term-scoped schedule assignments. Critical creation and resolution operations use unique constraints, row locks, or transaction advisory locks.

All authenticated clients are denied direct writes to the new tables. There is no mark-entry RPC, Dean review/publish operation, GPA operation, Action Plan operation, new S2 permission grant, or UI route in S2-1.

## Validation boundaries

Numeric policy validation is server-side: exact code set, unique bands, continuous coverage, bounds, GPA point bounds, required FR/ABS records, and a ratio in `[0,1]`. A multi-row component sum is validated atomically by `validate_s2_grade_structure`; intermediate drafts may total less or more than 100. Components are bounded to `(0,100]`, and at most one `FINAL_EXAM` component is allowed per structure. Aggregate student marks are deferred to S2-2.

The database defaults to deny for attempt/result reads. No parent academic read policy exists. Existing students, instructors, and scoped managers can see only the foundation information allowed by the S2-1 read predicates. Future published student result reads require a later explicit policy.

## Later-phase deferrals

S2D-04/05 (score precision and ABS trigger) remain for S2-2 onward; S2D-06 (special-result precedence) remains for S2-3/4; S2D-07/08/09 remain for S2-5; S2D-10 remains for S2-6. The foundation does not calculate marks, final codes, GPA, progress, or Action Plan state. See [the S2 specification](S2_GRADES_TRANSCRIPT_GPA_SPEC.md) and [decision ledger](S2_BLOCKING_DECISIONS.md).

Remaining phase blockers are unchanged: S2-2 = 2 (S2D-04/05), S2-3 = 3 (S2D-04/05/06), S2-4 = 3 (S2D-04/05/06), S2-5 = 3 (S2D-07/08/09), S2-6 = 1 (S2D-10). The unique unresolved later-phase decision set remains seven; S2-1 has zero blockers.
