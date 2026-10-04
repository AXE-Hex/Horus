# S2-2 Implementation

**Status:** Implemented locally; S2-2 ends at `SUBMITTED`. S2-3 and later phases remain out of scope.

## Scope and existing foundation

The implementation extends the S2-1 Course + Term context, current grade structure/components, Lead assignment, component grants, approved academic attempts, and one-result-per-attempt foundation. It does not create a parallel attempt, grading-context, result, dashboard, or route architecture. The Grades destination stays in the existing Course Workspace. Student access stays on the truthful FUTURE_S2 surface.

## Database

Migration: `20261003225939_s2_2_grade_entry.sql` (forward-only).

- Adds exact-NUMERIC component marks keyed by approved attempt + component, with one row per pair and same-context foreign-key enforcement.
- Adds append-only attribution events for mark, component, explicit final-exam ABS, and workflow changes.
- Adds controlled create/update/delete component, grant-set, mark/batch, ABS record/clear, workspace read, preview, and submit functions.
- Structure, marks, grants, ABS, and Submit verify current authenticated identity, actual assignment/Lead status or active TA component grant, context, and editable workflow state server-side.
- Batch mark writes validate the whole payload and run atomically (1–500 entries per RPC). Desktop also supports per-student atomic saves for larger classes. Dirty values remain visible if an input is rejected or a save fails.
- Submit locks the Course + Term context, validates the current structure total as exactly 100.00, all required component marks for all approved attempts, explicit ABS consistency, and pinned policy references, then creates result foundations and transitions once to `SUBMITTED` in the same transaction.
- Context-level row locking serializes structural changes, mark mutations, ABS mutations, and Submit against the workflow state. Existing uniqueness constraints protect context/result/mark identity.
- Existing Course Workspace access and the Courses list now include Professors with an actual current-term schedule assignment plus the existing `grades.manage` permission. The server `can_access_course` check remains scoped; this closes the staff-entry gap without role-only access.
- New sensitive tables use enabled and forced RLS. Direct client table reads/writes are revoked; clients use narrowly granted functions. Public definer functions pin `search_path` to the empty path and qualify referenced objects.

The schema stores no student-visible published result. Student Subject Result/Transcript remain S2-4. GPA, Academic Progress, Action Plan, Dean Return/Publish, and S3 are not implemented.

## Actors

- **Lead Professor:** structure, marks, TA component grants, explicit final-exam ABS, Submit/Resubmit, inside the assigned context.
- **Other assigned Professor:** mark entry only with the existing `grades.manage` capability plus the actual assignment check. No structure, ABS, or Submit authority is inferred.
- **TA:** mark entry only for actively granted components and with an actual teaching assignment. No structure, ABS, or workflow authority.
- **Student, Parent, Advisor, Dean, unrelated staff:** no S2-2 write access. No unpublished result read access. Dean workflow belongs to S2-3.

## Save and display behavior

The UI sends base-10 decimal strings; server NUMERIC arithmetic is authoritative. Client-side parsing uses integer cents solely for immediate input validation/display and never rounds excess precision. Save is explicit: compact editing saves one student's dirty cells together; expanded row actions save one student, and the overall save submits the dirty set atomically up to 500 cells. A larger dirty set is retained in the editor with a clear limit message so it can be saved by student rows. Submit first saves the dirty set, then calls the separate server Submit transaction. Errors do not clear drafts or claim success.

The preview is a non-student, non-persisted teaching view derived from the context's pinned policy. Missing marks remain incomplete; `0.00` is numeric; ABS requires the explicit event. The unresolved S2D-06 overlap is returned as `RESULT_PRECEDENCE_REQUIRED`; no precedence is guessed. Such preview does not create a final/published classification.

## Deliberate boundary

No Dean queue/Return/Publish, student final result, Transcript, GPA, repeated-attempt GPA selection, Academic Progress calculations, S1 GPA-source transition, Action Plan, course attendance deprivation, institutional exam-attendance, or exam operations were added.
