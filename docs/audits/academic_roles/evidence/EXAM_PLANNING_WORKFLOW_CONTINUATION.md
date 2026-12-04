# Exam planning workflow — continuation

Status: IMPLEMENTED_NOT_VERIFIED (Flutter); hosted workflow previously deployed and verified through rollback rehearsals.

- Exam planning is opened from the existing exam agenda using `?manage=1` and the established route guard.
- The workspace queries authoritative group/course scopes and registered rooms; no new direct exam table writes are used.
- Teaching staff save and submit drafts; the Dean uses the existing review endpoint. Approval carries the exact server revision.
- Account identity is scoped by the existing authenticated UI scope. The server remains the authorization boundary.
- The exact hosted migration 20261204233606 is archived at `supabase/reconciliation/archive/20261204233606_academic_exam_group_draft_dean_approval_workflow.sql`. Do NOT replay it as a standalone local migration: hosted timetable planning dependencies require reconciliation first.
- Hosted read-only checks: 477 teaching sessions, 44 rooms, 14 hall/classroom exam rooms, zero exam drafts and publications; assigned professor read six course/group rows for the current fall term.
- No new hosted changes or real exam dates were made in this continuation.
- Pending: clean migration replay, Flutter formatting/analyze/test, CI, browser/device acceptance, dedicated permission/delegation reconciliation, authoritative program/department mapping, invigilator scheduling and notifications. The existing save RPC does not yet provide optimistic edit revisions; review uses exact revision.
- Use the canonical tracker, not a separate task register. Do not mark the exam workflow complete on the basis of source delivery.
