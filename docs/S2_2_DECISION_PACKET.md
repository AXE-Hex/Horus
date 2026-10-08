# S2-D1 — Final Decision Receipt

**Decision status:** Both S2-2 decisions were resolved by explicit user approval. This is the decision receipt; implementation and validation are recorded in `docs/S2_2_IMPLEMENTATION.md` and `docs/S2_2_TEST_REPORT.md`.

## S2D-04 — Two-decimal marks and exact total

**Resolution:** `RESOLVED — OPTION A`

- Component maximums, component marks, and numeric total use exactly two decimal places.
- Inputs with more than two fractional decimal places are rejected, not rounded or silently coerced. Whole values such as `10`, `10.0`, and `10.00` are valid representations of the same two-decimal value.
- Server/database arithmetic uses exact decimal/numeric semantics. Flutter is not the grading authority.
- Total is the exact sum of validated component marks. Compare that exact two-decimal total directly with configured grade thresholds; add no rounding stage before band selection.
- Example: `91.99 → A-`; `92.00 → A`. UI classification must use the same authoritative total and cannot classify from a differently rounded display value.
- This rule does not set GPA calculation or display precision; those remain under S2D-07.

## S2D-05 — Audited final-exam absence event

**Resolution:** `RESOLVED — OPTION A`

- ABS is produced only by an explicit absence event tied to the student's approved attempt, grading context, and required final-exam component/context.
- Before a trusted institutional exam-attendance subsystem exists, only the explicitly assigned, currently authorized Lead Professor may record or clear the event. A TA or another assigned Professor cannot do so automatically by virtue of assignment.
- The server enforces context, attempt, actor, permission, and editable workflow state. Record actor/time and clearing/replacement attribution using existing audit conventions; do not create a generic audit framework.
- NULL/missing/incomplete marks remain `NOT_ENTERED` or the equivalent incomplete state. Zero (`0.00`) is a numeric mark. Neither implies ABS.
- ABS is distinct from FR (sat the final but scored below the configured minimum), F, and future S3 course-attendance deprivation. Do not infer exam ABS from course attendance or the S3 20% rule.
- A future trusted institutional exam-attendance source may replace or feed this authority only through an explicitly designed future integration/migration.

## Decision graph after S2-D1

| Phase | Remaining open decisions | Count |
|---|---|---:|
| S2-1 | None | 0 |
| S2-2 | None | 0 |
| S2-3 | S2D-06 | 1 |
| S2-4 | S2D-06 | 1 |
| S2-5 | S2D-07, S2D-08, S2D-09 | 3 |
| S2-6 | S2D-10 | 1 |

At decision closure, no database, RLS, RPC, Flutter, S2-2 workflow, GPA, Action Plan, or S3 behavior was implemented. The subsequent authorized S2-2 implementation is documented separately. No GPA, Action Plan, or S3 behavior was added in S2-2.
