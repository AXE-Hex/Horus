# S2 Data Model Gap Analysis

S2-1 database foundation is implemented. This gap inventory describes the remaining S2-2 through S2-6 work; no additional migration is authorized by this specification update.

| Concept | Current support | Classification | S2 implication |
|---|---|---|---|
| Grade configuration | S2-1 provides versioned University-global and College policy configuration, baseline bands/ratio, fallback resolver and immutable references | REUSE_EXISTING, EXTEND_EXISTING | S2-2 consumes the resolved immutable policy; do not hardcode policy or add another configuration model. |
| Grade components | S2-1 provides shared course-term structure/component foundation; mark-entry rows and workflow are not implemented | REUSE_EXISTING, EXTEND_EXISTING | S2-2 adds mark-entry behavior. Maxima and marks use exact two-decimal numeric semantics; reject excess precision and validate totals server-side. |
| Grade entries | S2-1 provides approved attempt snapshots and one result foundation per attempt; per-component mark entries are not implemented | EXTEND_EXISTING | S2-2 binds marks to the approved attempt and component, preserves section as enrollment context, and distinguishes missing mark from numeric zero and explicit ABS. |
| Workflow state | S2-1 provides the canonical four-state foundation; S2-2/S2-3 transitions are not implemented | REUSE_EXISTING, EXTEND_EXISTING | Implement authorized editing/submission and later review transitions against the existing state foundation; preserve legacy compatibility. |
| Submit / return / publish | No grade transition function/RPC | NEW_RPC_REQUIRED | Transactional, idempotent transitions with assignment/scope checks. |
| Student visibility | Existing RLS publication check for student self-read; staff policies use current permissions/scopes | REUSE_EXISTING, EXTEND_EXISTING, NEW_POLICY_REQUIRED | Keep own-published-only reads; Parent academic access remains disabled until trusted relationship model and server validation exist. |
| Result derivation | S2-1 policy/configuration foundation exists; complete result derivation is later workflow work | NEW_RPC_REQUIRED, EXTEND_EXISTING | S2-2 uses exact two-decimal totals and an explicit audited, Lead-Professor-controlled final-exam absence event; D06 special-result precedence remains open for S2-3/4. |
| Grade scale / final ratio | S2-1 stores the approved baseline and supports versioned global/College policy resolution and immutable result references | REUSE_EXISTING | Resolve policy server-side for the course term; apply exact two-decimal numeric totals without extra rounding. |
| Course-term structure / enrollment binding | courses is catalog; enrollments identifies course + term; S1 registration attaches one selected section/subsection; grade row omits enrollment/section/structure | EXTEND_EXISTING | Shared one-structure-per-course-term rule is approved. One result per approved enrollment is resolved. Do not add a parallel offering entity. |
| Attempts / retakes | No attempt sequence or active GPA attempt; one row per student/course/semester | NEW_ENTITY_REQUIRED, EXTEND_EXISTING | Preserve every attempt with the approved historical course/credit/config snapshots; attempt chronology and GPA selection still require S2D-08. |
| GPA | semester_gpa stores aggregate values and official flag; no formula/recalculation RPC found | EXTEND_EXISTING, NEW_RPC_REQUIRED | Formula, precision and attempt ordering/inclusion still need approval; use the approved historical credit snapshot per attempt. |
| Academic Progress | No verified program requirement/degree audit source; current UI contains placeholders | NEW_ENTITY_REQUIRED, NEW_RPC_REQUIRED | A program/requirement source is a schema or product requirement; do not calculate completion percent until authoritative requirements exist. |
| Action Plan | action_plan_items stores legacy plan-like rows, no plan aggregate/status/trigger/closure | EXTEND_EXISTING, NEW_ENTITY_REQUIRED | Decide plan lifecycle and historical retention; item status is not plan status. |
| Audit metadata and Lead assignment | S2-1 provides explicit Lead assignment and reassignment history; later grade-event audit remains to implement | EXTEND_EXISTING | S2-2 must attribute mark/absence operations; Submit/Resubmit/Return/Publish attribution remains in later workflow implementation. |
| TA component permission | Teaching assignments have no component grant | NEW_POLICY_REQUIRED, EXTEND_EXISTING | Lead Professor creates/revokes a grant bound to grading context + TA + component; server checks legitimate teaching assignment and enrollment on each write. |
| Dean grade-review scope | Generic college/department review helpers exist; no grade transition permission or publication RPC | NEW_POLICY_REQUIRED, NEW_RPC_REQUIRED | Explicit college-scoped Dean review/publish operation. |
| Advisor advisee scope | profiles.advisor_id and students.advise/can_review_student exist | REUSE_EXISTING, EXTEND_EXISTING | Preserve assigned advisee check and refine for Action Plan lifecycle operations. |

## Approved S2-1 model requirements and remaining phase gates

1. Implement one shared grade structure per canonical course + academic term. Do not duplicate it by section; bind each result to its approved enrollment/attempt.
2. Implement an explicit, auditable Lead Professor assignment for that shared grading context and revocable Lead-created TA component grants.
3. Implement the approved global/College configuration resolver and immutable configuration references on results.
4. Capture the approved historical course identity, credit hours, transcript interpretation fields, and workflow attribution without changing prior attempts after catalog edits.
5. Later GPA implementation still needs S2D-07/08/09; Action Plan lifecycle remains S2D-10. These are later-phase decisions, not S2-1 blockers.

S2D-04 and S2D-05 are resolved by user approval. Remaining decision gates: S2-3/4 require S2D-06; S2-5 requires S2D-07/08/09; S2-6 requires S2D-10. This document update changes no application behavior.
