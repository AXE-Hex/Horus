# S2 Implementation Sequence

Status: planning only. No S2 phase is started.

| Phase | Scope | Gate / exit condition |
|---|---|---|
| S2-1 | Database, authorization, offering/enrollment attachment, scale and ratio configuration, audit/history foundation, permission model | Resolve S2D-01/02/03/11/12/13/14; approve schema/RLS/RPC design; migration safety/review; no production operation without separate authorization. |
| S2-2 | Professor structure and mark entry; scoped TA component entry | Resolve S2D-03/04/05/11/13; server validates components, enrollment and marks; tests for concurrent edits and unauthorized scopes. |
| S2-3 | Dean review, return, publish | Resolve Dean action scope, S2D-04/05/06/12; transactional idempotent transitions; audit; immutable published state. |
| S2-4 | Student Subject Result and Transcript | Resolve ABS/result precedence, precision and history requirements; own-published-only RLS; every attempt visible. |
| S2-5 | GPA, retakes, Academic Progress, S1 GPA integration | Resolve S2D-07/08/09/12; authoritative formula and sources approved; preserve S1 snapshots and 2.00 boundary; progress only with real requirement data. |
| S2-6 | Academic Advisor Action Plan | Resolve S2D-10; assigned-advisee authorization, eligibility and closure/history behavior. |
| S2-7 | Runtime, security, concurrency and regression closure | S2 phases complete; local/staging authorization approved; full security/S1/ARCH regression; device/runtime limits stated honestly. |

Ordering may be revised only when an evidenced repository dependency requires it and the business rules remain unchanged. S2-SPEC authorizes no phase execution.
