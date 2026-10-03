# S2 Data Model Gap Analysis

No migration was created or applied. Classification describes repository schema support, not implementation approval.

| Concept | Current support | Classification | S2 implication |
|---|---|---|---|
| Grade configuration | grade_scales has nullable college scope and ranges/points, but no active resolver/version or ratio storage | EXTEND_EXISTING, CONFIG_REQUIRED | Implement the approved University-global baseline + active College override/fallback for bands, points and ratio; result references immutable policy version. Preserve server-scoped writer permissions. |
| Grade components | Four fixed grade columns; no component identities/maxima | NEW_ENTITY_REQUIRED | One versioned structure per canonical course + term, shared across sections and owned by the explicit Lead Professor. |
| Grade entries | grades stores student/course/term and fixed marks; no enrollment/section binding or attempt snapshot | EXTEND_EXISTING | Bind each student's marks/result to the unique approved enrollment/attempt; preserve section as enrollment context. |
| Workflow state | Only is_published boolean | NEW_ENUM_REQUIRED, EXTEND_EXISTING | Add the four states and transition constraints; preserve legacy compatibility. |
| Submit / return / publish | No grade transition function/RPC | NEW_RPC_REQUIRED | Transactional, idempotent transitions with assignment/scope checks. |
| Student visibility | Existing RLS publication check for student self-read; staff policies use current permissions/scopes | REUSE_EXISTING, EXTEND_EXISTING, NEW_POLICY_REQUIRED | Keep own-published-only reads; Parent academic access remains disabled until trusted relationship model and server validation exist. |
| Result derivation | grades total/letter/points are persisted but no canonical derivation mechanism | NEW_RPC_REQUIRED, EXTEND_EXISTING | Server derives/validates configured scale, FR/F/ABS and total. |
| Grade scale / final ratio | grade_scales partially represents legacy bounds; no ratio configuration or immutable version | CONFIG_REQUIRED, EXTEND_EXISTING | Server-side versioned global baseline + College override/fallback; each result references its effective policy. Do not hardcode business rules in Flutter. |
| Course-term structure / enrollment binding | courses is catalog; enrollments identifies course + term; S1 registration attaches one selected section/subsection; grade row omits enrollment/section/structure | EXTEND_EXISTING | Shared one-structure-per-course-term rule is approved. One result per approved enrollment is resolved. Do not add a parallel offering entity. |
| Attempts / retakes | No attempt sequence or active GPA attempt; one row per student/course/semester | NEW_ENTITY_REQUIRED, EXTEND_EXISTING | Preserve every attempt with the approved historical course/credit/config snapshots; attempt chronology and GPA selection still require S2D-08. |
| GPA | semester_gpa stores aggregate values and official flag; no formula/recalculation RPC found | EXTEND_EXISTING, NEW_RPC_REQUIRED | Formula, precision and attempt ordering/inclusion still need approval; use the approved historical credit snapshot per attempt. |
| Academic Progress | No verified program requirement/degree audit source; current UI contains placeholders | NEW_ENTITY_REQUIRED, NEW_RPC_REQUIRED | A program/requirement source is a schema or product requirement; do not calculate completion percent until authoritative requirements exist. |
| Action Plan | action_plan_items stores legacy plan-like rows, no plan aggregate/status/trigger/closure | EXTEND_EXISTING, NEW_ENTITY_REQUIRED | Decide plan lifecycle and historical retention; item status is not plan status. |
| Audit metadata and Lead assignment | No grade-context Lead Professor, ownership history, or complete transition audit exists | EXTEND_EXISTING or NEW_ENTITY_REQUIRED | Persist explicit Lead assignment and history; attribute Submit/Resubmit/Return/Publish actor and time. |
| TA component permission | Teaching assignments have no component grant | NEW_POLICY_REQUIRED, EXTEND_EXISTING | Lead Professor creates/revokes a grant bound to grading context + TA + component; server checks legitimate teaching assignment and enrollment on each write. |
| Dean grade-review scope | Generic college/department review helpers exist; no grade transition permission or publication RPC | NEW_POLICY_REQUIRED, NEW_RPC_REQUIRED | Explicit college-scoped Dean review/publish operation. |
| Advisor advisee scope | profiles.advisor_id and students.advise/can_review_student exist | REUSE_EXISTING, EXTEND_EXISTING | Preserve assigned advisee check and refine for Action Plan lifecycle operations. |

## Approved S2-1 model requirements and remaining phase gates

1. Implement one shared grade structure per canonical course + academic term. Do not duplicate it by section; bind each result to its approved enrollment/attempt.
2. Implement an explicit, auditable Lead Professor assignment for that shared grading context and revocable Lead-created TA component grants.
3. Implement the approved global/College configuration resolver and immutable configuration references on results.
4. Capture the approved historical course identity, credit hours, transcript interpretation fields, and workflow attribution without changing prior attempts after catalog edits.
5. Later GPA implementation still needs S2D-07/08/09; Action Plan lifecycle remains S2D-10. These are later-phase decisions, not S2-1 blockers.

Current repository migration files are source evidence only. No local or production database was inspected or changed in this specification phase.
