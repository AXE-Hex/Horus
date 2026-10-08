# S2-2 Mark Entry Contract

## Identity and scope

Each mark is attached to one S2-1 approved academic attempt and one component in that attempt's shared Course + Term grading context. The database enforces one mark row per attempt/component and same-context scope. Retakes remain separate attempts; S2-2 never identifies a repeated course by display name or overwrites an earlier attempt.

## Numeric behavior

- Component maximum and entered mark are PostgreSQL `NUMERIC` with no more than two fractional digits. Excess precision is rejected, never rounded.
- Marks are within `0.00..component.maximum_marks`, inclusive. Zero is a numeric mark.
- `NULL` means not entered. Empty client fields submit `NULL` only to clear a prior mark while editable; it never means zero or ABS.
- The exact total is summed from validated NUMERIC values. Grade-band selection adds no rounding stage.
- Component maxima must total exactly `100.00` before Submit.

## Authorization and editability

Every RPC checks the authenticated actor, canonical grading context, approved attempt, component, and current workflow state. A Lead must match the context's current explicit Lead assignment. Another Professor requires both the established `grades.manage` capability and an actual assignment. A TA requires a legitimate assignment plus an active grant for that exact context/component. The Lead alone edits structure, manages grants, records/clears ABS, and submits. DRAFT and RETURNED are editable; SUBMITTED and PUBLISHED are locked.

## Atomicity and audit

`save_s2_grade_mark_batch` validates all 1–500 entries and commits all or none. The UI's expanded row action sends one student's dirty component values as one request; the global dirty set is one request when it fits the RPC cap. Every successful mark change records actor/time and old/new value in the append-only mark-event history while maintaining the current mark row. Structure and workflow changes use their matching append-only event history. Context locking ensures a concurrent Submit cannot race past a late mark update.

## ABS, preview, and Submit

Only the Lead records or clears an explicit attempt-scoped absence for the typed `FINAL_EXAM` component. Record and clear actions retain actor/time history. An active ABS and a numeric mark for that same attempt/final component cannot coexist; conflicting writes are rejected rather than replacing data. Missing final marks do not produce FR. Draft preview uses the pinned policy and distinguishes incomplete, ABS, FR, numeric preview, and unresolved S2D-06 precedence. Submit is one Course + Term transaction, requires complete component marks for every approved attempt except explicit final ABS, requires a valid 100.00 structure and policy pin, and transitions DRAFT/RETURNED to SUBMITTED. No edits succeed afterward.
