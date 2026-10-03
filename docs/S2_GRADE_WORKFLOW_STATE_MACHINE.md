# S2 Grade Workflow State Machine

Implementation status: not implemented. This is the required server state contract.

## States

| State | Professor | Permitted TA | Dean | Student |
|---|---|---|---|---|
| DRAFT | Own structure/marks; Submit when valid | Edit only explicitly granted component marks | No review transition | No result access |
| SUBMITTED | Locked from ordinary edits | Locked | In-scope review; Return or Publish | No result access |
| RETURNED | Edit structure/marks within ownership | Edit only granted components | No second action until resubmitted | No result access |
| PUBLISHED | Immutable | Immutable | Immutable; no rollback/correction in S2 | Read own published result |

## Allowed transitions

| From | To | Actor | Preconditions | Postconditions |
|---|---|---|---|---|
| DRAFT | SUBMITTED | Authorized Professor | Exact course/term scope; valid structure; all required student/component data valid; no concurrent unauthorized write | Record submit actor/time; lock ordinary edits; Dean queue eligible |
| RETURNED | SUBMITTED | Authorized Professor | Same checks as submit, including returned set; fresh data version | Record resubmission; lock edits |
| SUBMITTED | RETURNED | In-scope Dean | Dean review permission and college scope; not already transitioned | Editable by permitted teaching staff; record return actor/time; optional reason only if existing workflow support fits |
| SUBMITTED | PUBLISHED | In-scope Dean | Dean publish permission and college scope; all final derivations pass | Publish once; record actor/time; student self-read becomes available; immutable |

## Forbidden transitions

- Any transition from PUBLISHED.
- SUBMITTED → DRAFT.
- Professor or TA publishes/returns.
- TA submits or changes workflow state.
- Student writes or sees any non-PUBLISHED row.
- Dean edits marks directly.
- Department Head approval.
- Publishing a partial/out-of-scope student set.
- Duplicate requests creating duplicate audit events or second publications.

## Transaction and visibility rules

Every transition is one server-authoritative atomic operation. It checks the expected current state and relevant data version under concurrency control, commits actor/time metadata once, and returns stable conflict/idempotent semantics. Student visibility changes only after successful publication commit. Return releases edit lock only after the return transaction commits. No client update of workflow/publication fields.

Return reason is optional UX metadata only if an existing general workflow-reason mechanism is verified. The reason is not a required S2 business field.
