# S2 Data Model Gap Analysis

No migration was created or applied. Classification describes repository schema support, not implementation approval.

| Concept | Current support | Classification | S2 implication |
|---|---|---|---|
| Grade configuration | grade_scales has nullable college scope and ranges/points, but no active precedence, version/effective time, or canonical validation | EXTEND_EXISTING, CONFIG_REQUIRED | Resolve scope, version, owner and history before writes. |
| Grade components | Four fixed grade columns; no component identities/maxima | NEW_ENTITY_REQUIRED | Model flexible structure and immutable/version-safe component identity. |
| Grade entries | grades stores student/course/term and fixed marks; no enrollment/section binding | EXTEND_EXISTING | Bind writes to approved enrollment and course delivery context. |
| Workflow state | Only is_published boolean | NEW_ENUM_REQUIRED, EXTEND_EXISTING | Add the four states and transition constraints; preserve legacy compatibility. |
| Submit / return / publish | No grade transition function/RPC | NEW_RPC_REQUIRED | Transactional, idempotent transitions with assignment/scope checks. |
| Student visibility | Existing RLS publication check for student self-read; staff policies use current permissions/scopes | REUSE_EXISTING, EXTEND_EXISTING, NEW_POLICY_REQUIRED | Keep self-only published reads and replace broad legacy write/read affordances with S2-specific authority. |
| Result derivation | grades total/letter/points are persisted but no canonical derivation mechanism | NEW_RPC_REQUIRED, EXTEND_EXISTING | Server derives/validates configured scale, FR/F/ABS and total. |
| Grade scale / final ratio | grade_scales partially represents legacy bounds; no ratio configuration | CONFIG_REQUIRED, EXTEND_EXISTING | Server-side versioned config; no client-only constants. |
| Course offering / enrollment binding | courses is catalog; enrollments identifies course + term; grade row omits enrollment/section/offering | EXTEND_EXISTING, NEW_ENTITY_REQUIRED | Resolve grade-set cardinality, section scope and stable term binding. |
| Attempts / retakes | No attempt sequence or active GPA attempt; one row per student/course/semester | NEW_ENTITY_REQUIRED, EXTEND_EXISTING | Preserve each published attempt and determine latest attempt deterministically. |
| GPA | semester_gpa stores aggregate values and official flag; no formula/recalculation RPC found | EXTEND_EXISTING, NEW_RPC_REQUIRED | Formula, credit source, precision and attempt policy must be approved first. |
| Academic Progress | No verified program requirement/degree audit source; current UI contains placeholders | NEW_ENTITY_REQUIRED, NEW_RPC_REQUIRED | A program/requirement source is a schema or product requirement; do not calculate completion percent until authoritative requirements exist. |
| Action Plan | action_plan_items stores legacy plan-like rows, no plan aggregate/status/trigger/closure | EXTEND_EXISTING, NEW_ENTITY_REQUIRED | Decide plan lifecycle and historical retention; item status is not plan status. |
| Audit metadata | Some workflows stamp created_by/updated_by/published_by, but no reusable grade transition audit log/table was found | EXTEND_EXISTING or NEW_ENTITY_REQUIRED | Attribute submit/return/publish; choose minimal auditable history representation. |
| TA component permission | teaching_assistants has active course assignment but no term, section or component grant | NEW_POLICY_REQUIRED, EXTEND_EXISTING | Server must authorize each component write. |
| Dean grade-review scope | Generic college/department review helpers exist; no grade transition permission or publication RPC | NEW_POLICY_REQUIRED, NEW_RPC_REQUIRED | Explicit college-scoped Dean review/publish operation. |
| Advisor advisee scope | profiles.advisor_id and students.advise/can_review_student exist | REUSE_EXISTING, EXTEND_EXISTING | Preserve assigned advisee check and refine for Action Plan lifecycle operations. |

## Key blocking schema questions

1. The course catalog does not represent a term-specific offering. Current grade identity omits section/group and enrollment.
2. Existing grade uniqueness conflicts with explicit attempt history within a term.
3. Historical published results join current course fields and lack scale/version and transition attribution.
4. TA grants are not component-specific.
5. Program requirements needed for completion percentage were not verified.
6. Action Plan storage has items but no parent lifecycle.

Current repository migration files are source evidence only. No local or production database was inspected or changed in this specification phase.
