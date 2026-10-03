# S2 Academic Action Plan Specification

Status: future S2; no lifecycle logic implemented.

## Canonical contract

- Trigger eligibility when authoritative cumulative GPA is strictly below 2.00.
- The Academic Advisor owns plan creation and management for an authorized advisee.
- Student cannot create or edit a plan; student may read own permitted plan information.
- Parent academic access remains disabled until a trusted parent/student relationship exists and is verified server-side; S2D-14 is resolved by the current security contract.
- Advisor role alone is insufficient: server checks assignment/permitted advisee scope on each action.
- When later authoritative cumulative GPA is >=2.00, the active plan becomes a closed/completed historical plan.
- Closed plan and its items remain historically visible; do not delete the plan or rewrite transcript history.
- If GPA later drops below 2.00 again, lifecycle/reopening versus a new plan is an unresolved product decision. Do not silently reopen or create duplicates.
- No mandatory content fields, milestones, advisor note process, student commitments or check-in cadence are established by this specification.

## Existing model inventory

action_plan_items currently stores student_id, optional course_id, semester text/optional semester_id, year, item status planned/enrolled/passed/failed/withdrawn, optional grade_letter/notes and created/updated timestamps. It has no parent plan identity, advisor_id, trigger GPA, plan-level state, closure timestamp/reason, or lifecycle attribution. Current UI displays these rows and counts passed items; that count is not the S2 trigger or official progress calculation.

| Field/surface | Classification | S2 treatment |
|---|---|---|
| student_id, course_id, semester, semester_id, year, status | OPTIONAL_EXISTING | Existing legacy item shape only; S2 has not approved all as mandatory plan content. |
| grade_letter, notes | OPTIONAL_EXISTING | Existing optional item fields; do not make new mandatory semantics. |
| Current passed-row count/progress display | PLACEHOLDER | Presentation-only summary; not eligibility, completion or official progress. |
| S2 plan identity, trigger GPA, lifecycle state, advisor attribution, close time/history | MISSING_REQUIRED_MODEL | Decide minimum model before S2-6. |
| Canonical required Action Plan content fields | MISSING_REQUIRED_MODEL | No mandatory content fields approved. |

No field is classified CANONICAL_EXISTING for the S2 plan aggregate: the current table represents legacy items, not the approved S2 lifecycle.

## Required S2-6 decisions

Approve plan aggregate versus item-only extension; canonical active/closed statuses; historical ownership after advisor reassignment; behavior on a later GPA drop below 2.00; minimum audit attribution; and whether existing item statuses/grade_letter are retained as legacy-compatible item data. Preserve advisor/advisee scope and student self-read. Do not expose records to an arbitrary advisor or management role.
