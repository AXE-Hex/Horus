# S2-1 Security Report

## Enforcement model

All new public tables have RLS enabled and forced. Authenticated direct writes are revoked. Private helper functions are not executable by client roles. Exposed security-definer functions pin `search_path` to empty, use qualified object names, validate active identity, and constrain scope before mutation. The database continues to use existing permission infrastructure; no role grants were added.

| Actor | Scope and allowed foundation access | Denied | Authority / evidence |
|---|---|---|---|
| Student | No new attempt/result read in S2-1. Future own published-result read is deferred. | Draft and other-student data | RLS default deny; pgTAP student assertions |
| Lead Professor | Course-management capability plus actual term assignment; explicit Lead owns reassignment/grant operations. | Unassigned course/context and direct writes | `can_manage_course`, `grades.manage`, schedule assignment checks; pgTAP |
| Other Professor | May be an assigned instructor, but has no implicit Lead authority. | Lead reassignment and structure/grant writes unless later explicitly authorized | Lead ID check and closed table writes; pgTAP |
| Teaching Assistant | Actual term assignment required before Lead may grant a component. | Structure ownership, workflow changes, direct writes; no grant means no access | `s2_is_assigned_ta`, explicit grant RPC, RLS; pgTAP assigned/unassigned cases |
| Dean | Existing College-scoped management permission can configure only own College policy. | Different College or global policy without global scope | Existing `departments.manage` + profile College; pgTAP wrong-scope check |
| Advisor | No blanket attempt access is enabled. | Unscoped academic records | RLS default deny; pgTAP |
| Parent | No academic access. | Grades, transcript, GPA, progress, Action Plan | No Parent policy/grant; pgTAP |
| Unrelated authenticated user | No foundation rows absent a matching permitted scope. | Direct mutation and unrelated reads | RLS and revoked table privileges; pgTAP |
| Anonymous | No access. | All S2 foundation tables and RPCs | Default privileges revoked; migration privilege review |

Policy configuration uses existing `colleges.manage` for the global scope and matching College-scoped `departments.manage` for an override. Configuration remains backend-only in this phase. A UI role label does not authorize access.

## Test evidence

Fresh local migration replay and the full database suite passed: 387 assertions in 10 files, including 48 S2-1 assertions, existing RBAC/RLS suites, and S1 registration regression. See [test report](S2_1_TEST_REPORT.md) and machine-readable security matrix under `docs/evidence/s2_1/`.


## R1 authorization repair — 2026-10-04

The historical audit found weaker S2-1 permission and retained grant/revoke paths (HA-01/02/04). Forward migration `20261004043811_s2_r1_canonical_grading_authorization.sql` now shares canonical RBAC permission evaluation and applies the S2-2 current assigned-Lead/editable-state contract to those compatibility RPCs. Public signatures and existing history remain intact.

See [R1 repair evidence](audits/HORUS_REPAIR_R1_2026-10-04.md) and the [S2-2 security addendum](S2_2_SECURITY_REPORT.md#r1-authorization-repair--2026-10-04) for the 22 new regressions and current 501-assertion suite. The earlier 387-assertion evidence remains historical. Only HA-01/02/04 close; other audit findings and later S2 decisions remain unresolved.
