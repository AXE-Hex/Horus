# S2 Implementation Sequence

Status: S2-1 and S2-2 implemented. S2-3 through S2-6 remain gated by the open decisions below. S2-7 closes only after all authorized S2 phases.

R2-D0 approved HA-03/05/06 OPTION A on 2026-10-04; all three are APPROVED_FOR_IMPLEMENTATION and **NOT_IMPLEMENTED**, not CLOSED. The next separately authorized repair is R2, enforcing [canonical membership/eligibility](S2_GRADES_TRANSCRIPT_GPA_SPEC.md#31-r2-approved-enrollment-eligibility-and-submitted-membership) and [final structure](S2_GRADES_TRANSCRIPT_GPA_SPEC.md#4-component-structure) with regression validation. Decision recording starts no phase. Future Dean Return/Publish must obey the approved reconciliation/Publish-hold contract; they are not implemented as part of this decision closure.

| Phase | Scope | Gate / exit condition |
|---|---|---|
| S2-1 | Database, authorization, course-term grade context, policy configuration, audit/history foundation | **Implemented.** See `docs/S2_1_DATABASE_IMPLEMENTATION.md` and S2-1 test/security reports. |
| S2-2 | Professor structure and mark entry; scoped TA component entry | **Implemented through SUBMITTED.** See `docs/S2_2_IMPLEMENTATION.md`; DRAFT/RETURNED editing and Lead Submit/Resubmit are server checked. |
| S2-3 | Dean review, return, publish | Complete R2 repair/regression gate; resolve S2D-06 and validate Dean action scope; preserve approved S2D-04/05; transactional idempotent transitions; reconciled submitted membership; audit; immutable published state. |
| S2-4 | Student Subject Result and Transcript | Complete R2 repair gate and resolve S2D-06; preserve approved S2D-04/05 and historical snapshots/policy; enforce own-published-only RLS and retain every attempt. |
| S2-5 | GPA, retakes, Academic Progress, S1 GPA integration | Resolve S2D-07/08/09; use approved historical attempt credits; approve formula and sources; preserve S1 snapshots and 2.00 boundary; progress only with real requirement data. |
| S2-6 | Academic Advisor Action Plan | Resolve S2D-10; assigned-advisee authorization, eligibility and closure/history behavior. |
| S2-7 | Runtime, security, concurrency and regression closure | S2 phases complete; local/staging authorization approved; full security/S1/ARCH regression; device/runtime limits stated honestly. |

Ordering may be revised only when an evidenced repository dependency requires it and the business rules remain unchanged. S2-SPEC authorizes no phase execution.
