# S2-2 Security Report

## Enforcement

The S2-2 migration forces RLS on mark and event tables, revokes direct client table access, and exposes only narrow server functions. The functions use authenticated identity, scope checks, transaction state checks, and schema-qualified references with a fixed empty `search_path` for `SECURITY DEFINER` routines. The database suite tests both function outcomes and table visibility; UI visibility is not treated as authorization.

| Actor | Read | Mutate | Denied cases verified |
|---|---|---|---|
| Lead Professor | Assigned Course + Term workspace | Components, scoped marks, TA grants, final ABS, Submit/Resubmit | Wrong context, wrong assignment, locked context |
| Other assigned Professor | Assigned workspace | Marks only with `grades.manage` plus assignment | Structure, ABS, Submit, unrelated context |
| TA | Assigned context and granted component/student work | Marks for an active exact component grant | Ungranted/revoked component, structure, ABS, Submit |
| Student | No teaching draft/submitted workspace | None | Own unpublished, other student, all teaching writes |
| Parent | No S2 academic data | None | All S2-2 access |
| Advisor | No blanket S2-2 data | None | Access without later authorized advisee contract |
| Dean | No S2-2 teaching mutation | None in this phase | S2-3 review/publish is not implemented |
| Unrelated authenticated user | None | None | Direct table and RPC access |

## Assignment and capability checks

Lead authority is the explicit current S2-1 Lead identity, not a role label. Other Professors require the existing `grades.manage` permission and an actual academic assignment. Course Workspace visibility for scheduled Professors is added to `can_access_course` only when an active current-term schedule assignment and `grades.manage` both match. The existing Courses route admits the established `grades.manage` and `attendance.manage` capabilities so authorized teaching staff can reach their scoped course list. TA mutations require an actual teaching assignment and an active component grant. Grant changes are Lead-only, scoped, and atomic. Parent academic grants remain disabled. No role mapping or production authorization was broadened.

## Evidence and limitation

Fresh local migration replay, DB lint, and the full pgTAP suite pass; the S2-2 tests include cross-actor, cross-context, grant, parent, student, and workflow-lock cases. Runtime verification against institutional identities was not performed. The S2-3 Dean authorization contract remains separate and unresolved as recorded in the canonical decision graph.
