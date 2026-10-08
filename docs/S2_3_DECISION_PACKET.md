# S2-D2 — Dean Review / Publish Result Precedence Decision

**Status:** READY_FOR_USER_DECISION  
**S2-3:** NOT_STARTED  
**Decision:** S2D-06 — BLOCKING_S2_3  
**S2-4:** also blocked by S2D-06; this packet does not resolve that phase.

## Exact question

When more than one final-result condition is true for the same approved academic attempt, which result code takes precedence among explicit final-exam absence (`ABS`), failure to meet the configured final-exam minimum (`FR`), and numeric/coursework failure (`F`)? Dean Publish must freeze one deterministic result code. The server, not Flutter, must derive and validate it using the grading context's pinned immutable policy version.

### Why S2-3 is blocked

S2-3 publishes the final result. Existing rules define each condition but do not fully order overlapping conditions. In particular, when a student sat the final, scored below the configured ratio, and has a total below 50, both `FR` and numeric `F` apply. The S2-2 migration's `private.s2_grade_context_preview` returns `RESULT_PRECEDENCE_REQUIRED` for that case rather than selecting one. An explicit `ABS` event can also coexist with a low total from the other entered components because the final mark is absent; its precedence against `F` is not yet an approved final-result rule. The current contract says S2D-06 decides precedence if these conditions overlap.

Coursework deprivation currently has no S2 authoritative data field. It must not be fabricated in S2-3. If/when an approved deprivation outcome is supplied by a future source, its `F` interaction must follow the selected precedence rule without implementing S3 attendance here.

Under the already-approved S2D-05 model, `ABS` and `FR` cannot both apply to the same attempt: `ABS` requires an active absence event and no numeric final mark, while `FR` requires a numeric final mark for a final the student sat. Thus the decision is not asking the user to order an impossible `ABS` + `FR` pair. The real overlapping cases are explicit `ABS` with an otherwise-failing numeric/coursework outcome, and `FR` with numeric/deprivation `F`.

## Options

### Option A — special-result precedence (recommended)

Order: **`ABS` → `FR` → `F` → normal letter grade**.

- An explicit final-exam absence event produces `ABS`.
- Otherwise, a sat final below its configured minimum produces `FR`, even if the exact numeric total is below 50 or a future approved deprivation outcome also yields `F`.
- Otherwise, numeric total below 50 or an approved deprivation outcome produces `F`.
- Otherwise, the exact numeric total maps to the pinned configured grade band.

**Advantages:** gives the specific final-exam conditions distinct transcript meaning; preserves the distinction between `FR` and generic numeric/coursework `F`; is deterministic and straightforward to explain.  
**Disadvantages:** a low total does not take precedence over the specific `FR` condition; a future deprivation `F` also yields to `FR`.  
**Security impact:** no access changes. The derivation and Publish validation must be server-authoritative and scoped to the submitted grading context.  
**Data/API impact:** store the resulting code from the pinned policy/context inputs in the immutable published result; no new input is authorized by this choice.  
**UX/transcript impact:** present the specific reason (`Absent` or `Final Exam Minimum Not Met`) alongside the code where the approved data supports it; do not imply `FR` is a numeric-total band.

### Option B — numeric failure before FR

Order: **`ABS` → `F` → `FR` → normal letter grade**.

- An explicit final-exam absence event produces `ABS`.
- Otherwise, numeric total below 50 or an approved deprivation outcome produces `F`, including when the final score is also below its minimum.
- Otherwise, a sat final below its configured minimum produces `FR`.
- Otherwise, the exact numeric total maps to the pinned configured grade band.

**Advantages:** prioritizes overall course failure or deprivation when the overall result is failing.  
**Disadvantages:** hides the distinct `FR` final-threshold condition whenever total is below 50; students with different final-exam outcomes may receive the same `F` code.  
**Security impact:** same server-side scope and publication controls as Option A; no access changes.  
**Data/API impact:** same persisted inputs, but different deterministic result code for overlapping cases.  
**UX/transcript impact:** `F` needs a supported explanation to distinguish total failure from final-exam threshold failure; do not invent reason data.

No third materially distinct policy is established by current canonical evidence. `ABS` cannot be inferred from NULL, missing marks, zero, low total, course attendance, or S3 deprivation under either option.

## Example matrix

Assume all required non-final marks are present, except where explicit ABS is stated. “Normal band” means the configured band for the exact total under the pinned policy.

| Case | Conditions | Option A | Option B |
|---|---|---|---|
| A | Explicit ABS event; no final mark | `ABS` | `ABS` |
| B | Final was taken; final below minimum; total ≥ 50 | `FR` | `FR` |
| C | Final was taken; final below minimum; total < 50 | `FR` | `F` |
| D | Final meets minimum; total < 50 | `F` | `F` |
| E | Final meets minimum; total ≥ 50 | Normal band | Normal band |
| F | No ABS; final meets minimum; all required marks valid; total ≥ 50 | Normal band | Normal band |
| G | Future approved coursework-deprivation outcome (`F`) and final below minimum | `FR` | `F` |
| H | Explicit ABS event and future approved coursework-deprivation outcome (`F`) | `ABS` | `ABS` |

Case A assumes the absence event is the authorized, attempt-scoped event defined by S2D-05. A missing mark without that event remains incomplete and is not `ABS`. Case G/H describe only how a future authoritative input would interact; they do not authorize attendance/deprivation implementation in S2-3.

## Recommendation

**TECHNICAL_RECOMMENDATION: OPTION A.** It gives the two specific final-exam outcomes (`ABS` and `FR`) precedence over the generic `F`, which makes the result easier to interpret, retains the existing distinctions, and supports deterministic server derivation with the pinned policy. It also avoids representing a known final-threshold failure only as a generic `F`. This recommendation is not approval; the user must choose.

## Answer and status

**User answer:** PENDING  
**Status:** OPEN — BLOCKING_S2_3  
**Selected option:** NONE
