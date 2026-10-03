# S2 Implementation Sequence

Status: planning only. No S2 phase is started.

| Phase | Scope | Gate / exit condition |
|---|---|---|
| S2-1 | Database, authorization, course-term grade context, policy configuration, audit/history foundation | **Decision gate clear.** Implement the resolved shared structure, global/College policy resolver, explicit Lead Professor, Lead-granted revocable TA component grants, historical attempt snapshots, one-result-per-enrollment binding, and no-Parent-read policy. Approve detailed schema/RLS/RPC design; migration safety/review; no production operation without separate authorization. |
| S2-2 | Professor structure and mark entry; scoped TA component entry | Resolve S2D-04/05; use the resolved ownership, component grant and enrollment-cardinality rules; server validates components and marks; test concurrent edits and unauthorized scopes. |
| S2-3 | Dean review, return, publish | Resolve Dean action scope and S2D-04/05/06; transactional idempotent transitions; audit; immutable published state. |
| S2-4 | Student Subject Result and Transcript | Resolve S2D-04/05/06 result derivation details; use approved historical snapshots and policy reference; enforce own-published-only RLS and retain every attempt. |
| S2-5 | GPA, retakes, Academic Progress, S1 GPA integration | Resolve S2D-07/08/09; use approved historical attempt credits; approve formula and sources; preserve S1 snapshots and 2.00 boundary; progress only with real requirement data. |
| S2-6 | Academic Advisor Action Plan | Resolve S2D-10; assigned-advisee authorization, eligibility and closure/history behavior. |
| S2-7 | Runtime, security, concurrency and regression closure | S2 phases complete; local/staging authorization approved; full security/S1/ARCH regression; device/runtime limits stated honestly. |

Ordering may be revised only when an evidenced repository dependency requires it and the business rules remain unchanged. S2-SPEC authorizes no phase execution.
