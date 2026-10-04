# S2 Grade Workflow State Machine

S2-1 foundation and S2-2 Submit/Resubmit are implemented; S2-3 Dean Return/Publish remain NOT_STARTED. This document states the required contract. R2-D0 HA-03/05/06 rules are approved for implementation but **NOT_IMPLEMENTED**, with audit findings still OPEN.

## States

| State | Lead / assigned Professor | Permitted TA | Dean | Student |
|---|---|---|---|---|
| DRAFT | Lead Professor owns structure/marks and may Submit when valid. Other assigned Professors may enter marks only when explicitly authorized. | Edit marks only for explicitly granted components. | No review transition | No result access |
| SUBMITTED | Lead Professor and other teaching staff locked from ordinary edits | Locked | In-scope review; Return or Publish | No result access |
| RETURNED | Lead Professor may edit structure/marks and Resubmit. Other assigned Professors may enter marks only when explicitly authorized. | Edit only granted components | No second action until resubmitted | No result access |
| PUBLISHED | Immutable | Immutable | Immutable; no rollback/correction in S2 | Read own published result |

## Allowed transitions

| From | To | Actor | Preconditions | Postconditions |
|---|---|---|---|---|
| DRAFT | SUBMITTED | Explicit Lead Professor | Shared canonical course-term context; active lead assignment; exactly one FINAL_EXAM and total100.00; currently approved eligible membership and complete valid data; common serialization | Freeze membership for submitted version; record actor/time; lock ordinary edits; Dean queue eligible |
| RETURNED | SUBMITTED | Explicit Lead Professor | Same checks as submit, including returned set; lead assignment still active; fresh data version | Record resubmission; lock edits |
| SUBMITTED | RETURNED | In-scope Dean | Dean review permission and college scope; not already transitioned | Editable by permitted teaching staff; record return actor/time; optional reason only if existing workflow support fits |
| SUBMITTED | PUBLISHED | In-scope Dean | Dean publish permission and college scope; all final derivations pass; no unreconciled membership/eligibility discrepancy | Publish once; record actor/time; student self-read becomes available; immutable |

## Forbidden transitions

- Any transition from PUBLISHED.
- SUBMITTED → DRAFT.
- Professor or TA publishes/returns.
- A non-lead assigned Professor creates/edits structure or submits solely because of course/schedule assignment.
- TA submits or changes workflow state.
- Student writes or sees any non-PUBLISHED row.
- Dean edits marks directly.
- Department Head approval.
- Publishing a partial/out-of-scope student set.
- Automatic Return on enrollment changes, silent changes to submitted membership, or Lead bypass of Dean Return.
- Duplicate requests creating duplicate audit events or second publications.

## Mark precision and final-exam absence event

Component maxima and marks accept exactly two fractional decimal places; inputs with greater precision are rejected. Server/database arithmetic is exact decimal/numeric, and the exact sum is compared with grade bands without an additional rounding stage. GPA precision is outside this rule and remains S2D-07.

A final-exam ABS event is not a workflow transition. Only the currently authorized Lead Professor may record or clear an explicit event scoped to the approved attempt and grading context/component while editable (DRAFT or RETURNED). Attribute record/clear actor and time. TA and other assigned Professors cannot do this by assignment alone. NULL/missing/incomplete is NOT_ENTERED, and 0.00 is numeric; neither means ABS. S2D-06 still determines overlap precedence for S2-3/4.

## Transaction and visibility rules

R2 decision contract: [S2 spec §3.1](S2_GRADES_TRANSCRIPT_GPA_SPEC.md#31-r2-approved-enrollment-eligibility-and-submitted-membership). Preserve late captured attempts and post-Submit eligibility changes as history/pending reconciliation; block future Publish until authorized Dean Return → Lead reconciliation/completion → Resubmit. A new submitted version must not erase the preceding set. Eligibility/capture/context creation and Submit share the Course + Term serialization boundary. These are pending repair requirements, not current enforcement claims; Dean transitions remain future S2-3, and S2D-06 remains unresolved.

Every transition is one server-authoritative atomic operation. It checks the expected current state and relevant data version under concurrency control, commits actor/time metadata once, and returns stable conflict/idempotent semantics. Student visibility changes only after successful publication commit. Return releases edit lock only after the return transaction commits. No client update of workflow/publication fields.

Return reason is optional UX metadata only if an existing general workflow-reason mechanism is verified. The reason is not a required S2 business field.

## Ownership and section contract

- One structure exists for each canonical course + academic term and is shared across that course's sections/subsections.
- Each student's marks/result attach to that student's approved enrollment/attempt; section is enrollment context, not a duplicate structure key.
- Exactly one authorized Lead Professor is explicitly assigned to the grading context. Never infer the lead from list order or first-created assignment.
- Lead reassignment is server-authorized, creates an attributable history event, and does not erase prior ownership history or alter published results.
- TA component grants are made by the Lead Professor, identify the grading context + TA + permitted component, and can be revoked. Server checks an additional legitimate teaching assignment and current workflow state for each mark write.
- Other assigned Professors may mark only if the final permission model explicitly grants the action; they do not receive structure or Submit/Resubmit authority automatically.
