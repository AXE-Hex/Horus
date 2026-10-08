# S2-D0 — S2-1 Blocking Decision Ledger

Status: S2-1 database foundation and S2-2 teaching-staff structure/mark-entry workflow are implemented and locally verified. Later-phase decisions remain as listed below. This ledger records resolved S2-1/S2-2 decisions and the current later-phase decision graph.

The exact seven blockers were extracted from `docs/evidence/s2_spec/s2_contract.json` before applying these final answers. The table preserves that initial set and records the current resolution.

| ID | Type | Initial affected phase(s) | Final resolution | Evidence / implementation constraint | Status |
|---|---|---|---|---|---|
| S2D-01 | DATA_MODEL / BUSINESS_POLICY | S2-1 | **A — Shared course-term grading structure.** Exactly one structure per canonical course + academic term, shared across all sections/subsections. | Each mark/result stays attached to the student's approved enrollment/attempt. Do not duplicate a structure by section. | RESOLVED_BY_USER |
| S2D-02 | BUSINESS_POLICY | S2-1 | **B — University-global baseline with College override.** Active College policy wins; if absent, use University-global policy. Applies to grade bands, GPA points, and final-exam ratio. | Version/history safe; each result references the immutable applicable version. Server-authorized writes; University → Operations entry. Existing global/college RLS scopes remain the permission baseline. | RESOLVED_BY_USER |
| S2D-03 | BUSINESS_POLICY / DATA_MODEL | S2-1, S2-2 | **B — Explicit Lead Professor.** One authorized Professor owns structure creation/editing and Submit/Resubmit. Other assigned Professors gain only explicitly authorized mark-entry actions. | Lead is explicit, server-enforced, auditable, never inferred from list order/first assignment; reassignment preserves history. | RESOLVED_BY_USER |
| S2D-11 | SECURITY_POLICY / DATA_MODEL | S2-1, S2-2 | **A — Lead Professor grants component access to a TA.** | TA must have legitimate teaching assignment. Grant identifies grading context, TA, and component; is revocable and server-enforced. TA cannot change structure/policy or workflow state. | RESOLVED_BY_USER |
| S2D-12 | DATA_MODEL / BUSINESS_POLICY | S2-1, S2-4, S2-5 | **A — Historical attempt snapshots.** | Each attempt retains stable course identity, historical credits, transcript interpretation fields, and immutable grading-policy reference. Later catalog/config edits do not reinterpret prior results. A retake creates a new attempt. | RESOLVED_BY_USER |
| S2D-13 | DATA_MODEL | S2-1, S2-2 | One result per uniquely approved student/course/term enrollment (academic attempt); selected section remains enrollment context. | Existing `UNIQUE(student_id, course_id, semester)` registration/enrollment constraints establish cardinality. | RESOLVED_BY_EXISTING_CONTRACT |
| S2D-14 | SECURITY_POLICY | S2-1, S2-4, S2-5 | Parent academic access remains disabled until a trusted parent/student relationship is modeled and verified server-side. | Later migration `20260928222244_close_audit_authorization_findings.sql` removes Parent academic-read permissions and states this restriction. Do not expand Parent access. | RESOLVED_BY_EXISTING_CONTRACT |

## Decision graph after S2-D1

| Phase | Remaining open decisions | Count |
|---|---|---:|
| S2-1 | None | 0 |
| S2-2 | None | 0 |
| S2-3 | S2D-06 | 1 |
| S2-4 | S2D-06 | 1 |
| S2-5 | S2D-07, S2D-08, S2D-09 | 3 |
| S2-6 | S2D-10 | 1 |

No unrelated later-phase decision was resolved by this pass. These are specification decisions only; implementing any S2 phase requires the user's separate explicit authorization.

### S2D-06 detail — S2-3 remains blocked

S2-3's single blocker is the final-result precedence question: when explicit final-exam `ABS`, below-minimum `FR`, and/or numeric/coursework `F` conditions overlap, which result code is final? The current S2-2 teaching preview returns `RESULT_PRECEDENCE_REQUIRED` for the simultaneous `FR` + total-below-50 case. Dean Publish cannot freeze a deterministic result code until this policy is approved. Decision options and worked cases are in `docs/S2_3_DECISION_PACKET.md`. This clarification does not alter S2-4, S2-5, or S2-6 blocker counts.

## S2-D1 decisions — S2-2 blockers resolved

| ID | User-approved option | Canonical rule | Cleared phases | Status |
|---|---|---|---|---|
| S2D-04 | A | Component maxima, marks, and total use exact two-decimal numeric semantics; reject excess precision; compare exact totals to configured bands with no extra rounding. GPA precision remains S2D-07. | S2-2, S2-3, S2-4 | RESOLVED_BY_USER |
| S2D-05 | A | ABS requires an explicit audited final-exam absence event, attempt/context scoped; only the authorized Lead Professor records or clears it until a future trusted exam-attendance integration is separately approved. NULL/missing/zero do not imply ABS; TA cannot record it. | S2-2, S2-3, S2-4 | RESOLVED_BY_USER |

The S2-2 decision receipt is `docs/S2_2_DECISION_PACKET.md`. The decisions are implemented in `docs/S2_2_IMPLEMENTATION.md`; remaining later-phase decisions still apply only to their listed phases.

## R2-D0 decisions — approved 2026-10-04

The user explicitly approved A/A/A. Detailed canonical rules live in [the S2 specification](S2_GRADES_TRANSCRIPT_GPA_SPEC.md#31-r2-approved-enrollment-eligibility-and-submitted-membership) and [component contract](S2_GRADES_TRANSCRIPT_GPA_SPEC.md#4-component-structure); [the R2 packet](audits/HORUS_R2_DECISION_PACKET_2026-10-04.md) records the receipt and historical alternatives.

| Audit ID | User decision | Contract reference | Repair state | Implementation |
|---|---|---|---|---|
| HA-03 | APPROVED — OPTION A | §3.1: frozen submitted membership, late-attempt reconciliation through Dean Return and Lead Resubmit, Publish hold and common Course + Term serialization | APPROVED_FOR_IMPLEMENTATION; audit finding OPEN | NOT_IMPLEMENTED |
| HA-05 | APPROVED — OPTION A | §3.1: current approved enrollment required for grading/next Submit; retain history and reconcile post-Submit eligibility discrepancies | APPROVED_FOR_IMPLEMENTATION; audit finding OPEN | NOT_IMPLEMENTED |
| HA-06 | APPROVED — OPTION A | §4: exactly one FINAL_EXAM before Submit; total100.00; no R2 exemption flag | APPROVED_FOR_IMPLEMENTATION; audit finding OPEN | NOT_IMPLEMENTED |

Decision approval is not audit closure or authorization to implement. R2 repair requires a separate instruction and implementation/regression validation. S2D-06 remains **UNRESOLVED**; final-component applicability does not select ABS/FR/F/normal-result precedence. S2-3+ remains NOT_STARTED. The phase decision counts above concern S2D decisions, not completion of the R2 repair gate.
