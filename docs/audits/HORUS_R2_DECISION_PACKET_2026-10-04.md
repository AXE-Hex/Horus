# R2 Decision Packet

Status: **DECISION_CLOSURE_COMPLETE — HA-03/05/06 APPROVED_FOR_IMPLEMENTATION, OPTION A; implementation NOT_IMPLEMENTED.**

The user explicitly approved A/A/A in HORUS — R2-D0 FINAL DECISION CLOSURE on 2026-10-04. This records the business decisions only; R2 implementation remains unauthorized in this task. Detailed rules now live in [canonical S2 spec §3.1](../S2_GRADES_TRANSCRIPT_GPA_SPEC.md#31-r2-approved-enrollment-eligibility-and-submitted-membership) and [§4](../S2_GRADES_TRANSCRIPT_GPA_SPEC.md#4-component-structure); this packet is their decision receipt and historical rationale.

Date: 2026-10-04. Branch: `feat/s1-student-registration`. HEAD: `3a076e3ab9e4ac2525f3fc865e4ead5c574e6609`.

R1 closed HA-01/02/04. Its reported validation was 501/501 pgTAP and 226/226 Flutter tests; those are historical R1 results, not tests rerun for this documentation task. **HA-03/05/06 remain OPEN.** Approval of a decision will not close an audit finding without implementation and regression validation.

Authority: current user instruction → AGENTS → canonical Horus contracts → approved decisions → skill guidance → implementation. Initial exploration applied grill-with-docs through grilling and domain-modeling, with read-only delegated fact discovery. That task's single-document rule and Horus governance overrode the skill's glossary/ADR creation guidance; this closure explicitly authorizes the necessary canonical S2 doc updates and applies docs-guard. This is LEVEL 0 documentation in Courses' grading domain and shared enrollment infrastructure; no visual, route or architecture change.

## Domain language and evidence

| Term | Meaning in this packet |
|---|---|
| Enrollment | Current institutional registration/eligibility record, with its own status. |
| Academic Attempt | Historical academic identity captured from a valid approved enrollment. Preserve identity/snapshots even if current eligibility changes. |
| Grading Context | One canonical Course + Term workflow shared across sections. |
| Grade Result | Immutable result identity/foundation for an Academic Attempt; its existence does not establish submission membership or publication. |
| SUBMITTED | Teaching staff has completed and locked a definite grading set for Dean review. |
| Submitted set | Attempts included in a particular Submit/Resubmit version, distinct from every historical attempt sharing Course + Term. Its frozen-membership policy is approved under HA-03 A. |

Initial exploration read AGENTS first, both audit/repair reports, and all twelve S2 sources requested in R2-D0. This closure reread the required authority/decision sources and inspected the affected SQL. The references distinguish existing behavior from approved requirements. SQL/test/audit line locations refer to the inspected checkout. Canonical documents are referenced by section because this closure updates their text. The unrelated dirty S2D-06 clarification remains preserved and excluded from this commit.

- **E1:** [Canonical S2 spec](../S2_GRADES_TRANSCRIPT_GPA_SPEC.md), §2: “Submit requires valid structure and complete, authorized, enrollment-consistent data”; ordinary edits locked in SUBMITTED, publication immutable. §3: matching approved enrollment is eligibility source; unique result per approved enrollment/attempt.
- **E2:** Same spec, §4/5/8/9: component labels are examples; ABS is scoped to the “required final-exam component/context”; final ratio baseline 0.40; FR applies to a student who sat the relevant final; missing/zero never imply ABS.
- **E3:** [Workflow state machine](../S2_GRADE_WORKFLOW_STATE_MACHINE.md), Allowed transitions, Forbidden transitions, and Transaction and visibility rules: Lead Submit/Resubmit, in-scope Dean Return/Publish, no SUBMITTED→DRAFT, no partial/out-of-scope publication, atomic transitions. Its opening phase status is synchronized in this closure: Submit/Resubmit implemented; Dean Return/Publish NOT_STARTED; R2 enforcement NOT_IMPLEMENTED.
- **E4:** [Security plan](../S2_SECURITY_AUTHORIZATION_PLAN.md), Operation plan: validate approved enrollment on marks, enrollment/cardinality on Submit, college-scoped Dean actions. Its enrollment/write validation requirement now uses canonical Course + Term, consistent with spec §3; no offering model is introduced.
- **E5:** [Mark-entry contract](../S2_2_MARK_ENTRY_CONTRACT.md), lines 17, 21, 25: editable DRAFT/RETURNED, context-locked marks, complete component data for every approved attempt at Submit.
- **E6:** [S2-1 migration](../../supabase/migrations/20261003192709_s2_1_grading_foundation.sql), lines 174–234, 385–439: unique enrollment-bound attempt and attempt-bound result, immutable history. Lines 441–510: capture approved canonical-term enrollment, plain context-policy lookup, insert attempt, no submission-membership/state guard.
- **E7:** [S2-2 migration](../../supabase/migrations/20261003225939_s2_2_grade_entry.sql), lines 230–237: mark/ABS validation checks attempt context/policy, not originating enrollment status. Lines 517–521: mark entry already creates result identity. Lines 895–957: Submit context/structure locks, all matching attempts enumerated, result foundations inserted, state/event committed.
- **E8:** [Enrollment enum](../../supabase/migrations/003_types.sql), line 83; [enrollment schema](../../supabase/migrations/007_registration.sql), lines 82–103: five statuses, pending default, nullable approval timestamp, unique student/course/semester. No S2 status-transition meaning is specified there.
- **E9:** [Enrollment authorization](../../supabase/migrations/20260928222244_close_audit_authorization_findings.sql), lines 108–116: institutional `registration.manage`, student-review scope and course/prerequisite checks. [S1 confirmation](../../supabase/migrations/20261001221538_s1_student_registration_and_schedule_builder.sql), lines 1307–1310: approved enrollment insertion. AGENTS §57 forbids student post-confirm add/drop.
- **E10:** S2-1 migration lines 9–10, 23–28, 152–154, 839–853, 1010–1012: STANDARD/FINAL_EXAM kinds, versioned ratio, at most one final, total-100 validation, baseline ratio. [Courses schema](../../supabase/migrations/006_academic.sql), lines 12–27: no course-type/final-required flag. No later migration or policy flag establishing an academic no-final exception was found.
- **E11:** S2-2 migration lines 579–581, 736–775: ABS requires typed final; preview tests final ratio only when final mark/maximum exist, otherwise uses numeric bands. [S2-2 tests](../../supabase/tests/s2_2_grade_entry.test.sql), lines 377–378, 530–577: second-final denial, unresolved precedence preview, Submit and locked edits. No persistent regression for the three R2 incidents or their concurrency boundary was found.
- **E12:** [Original audit](HORUS_RECENT_CHANGE_AUDIT_2026-10-04.md), lines 357–362, 417–459: reproduced late capture, rejected-enrollment grading, STANDARD100/no-final Submit. Evidence is historical local rollback probes, not a new runtime replay.
- **E13:** [R1 report](HORUS_REPAIR_R1_2026-10-04.md), remaining-findings section; [S2-2 security report](../S2_2_SECURITY_REPORT.md), R1 addendum: HA-03/05/06 and S2D-06 remain unresolved.
- **E14:** [Decision ledger](../S2_BLOCKING_DECISIONS.md), S2D-06 detail; [GPA/retake spec](../S2_GPA_RETAKE_SPEC.md); [acceptance matrix](../S2_ACCEPTANCE_MATRIX.md); [implementation sequence](../S2_IMPLEMENTATION_SEQUENCE.md): precedence and later-phase gates remain open, no GPA policy inferred.
- **E15:** [S2-1 implementation](../S2_1_DATABASE_IMPLEMENTATION.md), [schema map](../S2_1_SCHEMA_MAP.md), [S2-2 implementation](../S2_2_IMPLEMENTATION.md): history and Course + Term foundation reused. Older S2-1 deferral/count prose is historical, not authority to reopen approved S2D-04/05 or claim later phases implemented.

## HA-03 — Submitted Attempt Set

### Current defect

An approved enrollment inserted after Submit produces an Academic Attempt with the same Course + Term; the context remains SUBMITTED and no corresponding result exists. Capture also does not share Submit's lock, so validation may see set X while another transaction makes the implicit roster X+1. E6/E7/E12 establish the gap.

### Canonical evidence

Before closure, E1/E3/E5 required completeness, an atomic transition, locked teaching edits and no partial publication, but did not settle late admission or enrollment-status changes. The approved clarification is now canonical in spec §3.1; those rules are not yet enforced by R2 implementation.

### Resolved by existing contract?

Initially USER_DECISION_REQUIRED: stability/atomicity was already required, but late admission was ambiguous. **Now APPROVED — OPTION A, by explicit user decision.** Historical attempts or result rows alone must not be treated as submitted membership.

### Historical options considered

| Option | Policy, authority and operational consequences |
|---|---|
| **A — Freeze; explicit canonical Return/Resubmit** | Submit freezes exactly the eligible attempts validated in that transaction, with policy/structure interpretation. A late approved enrollment still captures its historical attempt, but does not enter the existing submitted set and receives no fabricated complete result. Pending inclusion is explicit. Future Publish is held until the discrepancy is reconciled. Only an authorized in-scope Dean Returns SUBMITTED→RETURNED; the current assigned/capable Lead completes all newly eligible marks/ABS and Resubmits a fresh set. Enrollment approval retains institutional registration authority, not Lead authority. Dean does not edit marks. No automatic state change. |
| **B — Automatic Return on late approval** | Capture still preserves history, but late approval atomically invalidates the submission and moves it to RETURNED with attributable cause; Lead completes and Resubmits. This changes the existing Dean-only Return actor contract and requires explicit amendment/authorization. Risks: a registration writer can disrupt review; repeated arrivals may prevent completion. Not currently canonical. |
| **C — Dedicated late-add workflow** | Keep old submitted review intact and authorize an audited supplement/admission process with its own complete-set/publication guarantees. Approval actor, versioning and relation to the one context must be designed before implementation. No such mechanism exists. A supplement after Publish would require a new correction decision because S2 publication is immutable; this option is broader than a narrow R2 repair. |

Rejecting every legitimate approval after Submit is not the recommendation: it could roll back institutional enrollment/S1 confirmation and lose the intended capture. Treat registration validity and submitted inclusion separately. Permanently ignoring a pending eligible student and publishing the old set without explicit disposition risks the canonical no-partial-publication rule.

### Recommendation accepted

**APPROVED — OPTION A**, including the publication hold. At each Submit/Resubmit, the approved authoritative set is all Course + Term attempts whose exact originating enrollment is currently approved under HA-05 A, within scope and policy, with complete validated component data. The set is immutable for that submitted revision, not forever across a legitimate Return/Resubmit. Previously submitted evidence remains historical.

After late approval, preserve the attempt and pinned policy identity; quarantine it from the locked teaching roster and represent pending reconciliation. Once Returned, include it only if still eligible; use the current valid shared structure, revalidate all membership and completeness, then Resubmit. Same Course + Term is not permission to silently insert a new result into an already reviewed submission.

Future Return/Publish does not exist yet. R2 may establish integrity/eligibility guards only after approval; it must not implement those Dean actions. A temporary operational block pending a later authorized Dean workflow is preferable to a hidden bypass. Approval alone does not start S2-3.

If arrival is after **PUBLISHED**, preserve history without modifying published membership/results or assigning a false grade. It is an unresolved institutional correction case; no new term/context, retake or supplemental publication is invented. A correction workflow would need separate authorization.

### User decision

**APPROVED — OPTION A.** The user explicitly requires stable submitted-version membership, preservation of late attempt history as pending reconciliation, authorized Dean Return → Lead completion → Resubmit before inclusion, and blocked future Publish while any discrepancy is unreconciled. Common Course + Term serialization is required. No automatic Return, late-add workflow or Lead bypass is approved.

### Status

**APPROVED_FOR_IMPLEMENTATION; HA-03 OPEN; implementation NOT_IMPLEMENTED.** Closure requires implementation and regression validation.

## HA-05 — Grading Eligibility

### Current defect

The audit changed an enrollment from approved to rejected. The immutable Academic Attempt correctly survived, but the authenticated Lead could still enter marks and Submit. Current validation treats captured identity as eligibility; E7/E12 demonstrate this. Historical preservation and current permission are separate concerns.

### Actual enrollment statuses

| DB status | Verified meaning / limitation |
|---|---|
| `pending` | Default status, prior to approval. Returning an approved enrollment to pending has no separately defined institutional correction semantics. |
| `approved` | Status used by S1 confirmation and S2 attempt capture. Canonical docs name matching approved enrollment as eligibility source. |
| `rejected` | Distinct negative status. No approved→rejected grading/correction policy is implemented. |
| `withdrawn` | Distinct withdrawal status; a retained repository method writes it. This is not authorization for student drop after S1 confirmation. |
| `cancelled` | Distinct cancellation status. No automatic grade code, refund, credit or transcript outcome is specified. |

E8/E9 verify the five enum values. There is no DB enrollment transition state machine assigning different S2 grading effects to the four non-approved states. `approved_at` is nullable and not a substitute for status. Flutter `unknown` is decoder-only and cannot be written as an enrollment enum value; ambiguous/unmatched identity must fail closed, not become a sixth eligibility status.

### Status-transition matrix

The following records **the approved consequences under A**, not implemented enforcement. It covers every same-status and cross-status pair among the five statuses through grouped rows. Institutional permission to perform a transition remains independently required; this matrix grants no new registration action.

| Transition / state | Attempt/history | New mark/ABS edits while DRAFT/RETURNED | Next Submit/Resubmit | Already SUBMITTED / PUBLISHED |
|---|---|---|---|---|
| First valid approval, including pending/rejected/withdrawn/cancelled→approved | Capture once for exact enrollment and canonical term; retain snapshots | Allowed only with existing staff authority and active context membership | Include; require complete validated data | After Submit: pending reconciliation, no silent inclusion. After Publish: correction case outside S2. |
| approved→approved | Existing identity unchanged | Allowed when otherwise authorized | Include once | Submitted set stays locked; published history unchanged. |
| approved→pending | Keep attempt/result/marks/audit; read-only historical for grading mutation | Denied | Exclude; require explicit institutional resolution of why approval was removed | Submitted discrepancy blocks future Publish pending Return/reconciliation; published result cannot change. |
| approved→rejected | Same preservation; no automatic F/ABS | Denied | Exclude | Same hold/correction boundaries. |
| approved→withdrawn | Same preservation; no assumed withdrawal grade or GPA effect | Denied | Exclude | Same hold/correction boundaries. |
| approved→cancelled | Same preservation; no assumed cancellation grade or GPA effect | Denied | Exclude | Same hold/correction boundaries. |
| Any non-approved→same or another non-approved | No new capture; preserve earlier capture if it exists | Denied | Exclude | No mutation of old submitted evidence; any material discrepancy remains for reconciliation. |
| Earlier captured enrollment reapproved | Reuse immutable attempt, not a new retake; preserve old marks/events | Eligible again only in editable, reconciled context | Revalidate membership and all marks; no assumption prior values are still complete/current | Cannot unlock SUBMITTED or PUBLISHED merely by reapproval. |

Institutional meanings of rejection, withdrawal and cancellation remain distinct even where the approved grading consequence is identical. Retaining an attempt is not a promise to expose an unpublished row to the student. Existing staff read scope and student published-only restrictions remain unchanged.

### Historical options considered

| Dimension | **A — Current eligibility authoritative** | **B — Captured eligibility authoritative** |
|---|---|---|
| History | Preserve attempts, marks, events and result identities regardless of status. | Same preservation. |
| Mark entry / ABS | Exact originating enrollment must remain approved; staff assignment/grant and editable-state checks still apply. No edit of non-approved attempts. | Approval at capture suffices; later pending/rejected/withdrawn/cancelled status does not remove grading permission. Staff/state checks still apply. |
| Submit | Only currently approved, exact-bound attempts are active membership; preserve excluded historical identities without pretending they were submitted. | Every valid captured attempt remains eligible even after institutional approval is removed. |
| Future publication | Recheck current eligibility and pending inclusions against frozen submitted evidence; mismatch holds Publish for Return/reconciliation. Do not silently shrink/grow the reviewed set. Published history stays immutable thereafter. | Later enrollment status does not block publishing that captured set; still enforce HA-03 membership stability and complete derivation. |
| Correction | Institution resolves enrollment status through existing authority; Dean Return and Lead reconciliation precede changed submission. No silent history deletion. Published correction outside S2. | Removing mistaken capture from active grading needs a new explicit institutional exclusion/correction mechanism; current model has none. Published correction still outside S2. |
| Security | Prevents stale approval from authorizing new academic mutations. Status changes and Submit must serialize; guard against unauthorized review disruption. | Avoids accidental status edits dropping students, but may grade cancelled/mistaken registrations. Would deliberately revise canonical current approved-enrollment wording. |
| Operational risk | Status mistakes can stall grading; excluded existing result identities need explicit membership evidence, not deletion. No withdrawn-code/GPA policy supplied. | Teaching roster diverges from current registration; no existing revocation channel for wrongly captured eligibility. Immutable identity becomes an irreversible grading entitlement. |

No Option C is evidenced: the repository supplies distinct status names but no approved status-dependent grading outcome model. Creating one would be a new business design.

### Recommendation accepted

**APPROVED — OPTION A**, allowed active status **approved only**. Explicit user approval settles the former historical-versus-current eligibility ambiguity; spec §3.1 is the canonical detailed rule. Apply the rule consistently to mark entry, ABS record/clear, editable roster/preview and Submit membership, retaining authorized historical read/audit evidence. Do not erase marks or convert exclusion to zero, ABS, FR or F. Course/student/term must match the immutable originating attempt; status alone cannot authorize a changed enrollment identity.

If approval is removed after Submit, retain that submitted revision intact; future Publish must detect the discrepancy rather than publishing stale eligibility or auto-deleting a result. Canonical Dean Return is the permitted route to reconcile and Resubmit. If status changes after Publish, preserve published interpretation; institutional correction is separate and no GPA effect is decided here.

### User decision

**APPROVED — OPTION A.** Current originating enrollment status must be approved for grading edits and next-Submit membership. Pending/rejected/withdrawn/cancelled are not gradable unless legitimately restored to approved. Preserve attempt/result identity; post-Submit eligibility changes require discrepancy detection and Publish hold until Dean Return → Lead correction → Resubmit. No new status-specific grade/GPA outcome is approved.

### Status

**APPROVED_FOR_IMPLEMENTATION; HA-05 OPEN; implementation NOT_IMPLEMENTED.** Closure requires implementation and regression validation.

## HA-06 — Final Exam Requirement

### Current defect

STANDARD100 with complete numeric marks successfully Submits without FINAL_EXAM. The validator checks nonempty components and sum100; a partial unique index only rejects a second final. Preview skips FR without a final. E10/E11/E12 establish accepted implementation behavior, not an approved academic exception.

### Canonical evidence

Before this closure, E2 said “required final-exam component/context” and specified ratio/FR/ABS, but did not uniformly quantify final cardinality. The explicit user decision now requires exactly one FINAL_EXAM before Submit in canonical spec §4. AGENTS §58 preserves FR/ABS/ratio but does not define an exception model. No course-type/final-required flag, policy exception or authoritative no-final seed was found. Legacy fixed `grades.final_exam` values and test fixtures are not academic exemption policy.

### Historical options considered

| Option | Structure and result consequences |
|---|---|
| **A — Final required** | Exactly one typed FINAL_EXAM in every current S2 grading structure before Submit. Zero and multiple finals invalid; positive maximum and total100 rules remain. No prescribed percentage beyond those rules. ABS/FR always have a component target; non-final components still require complete numeric marks, and explicit final ABS remains distinct from zero/missing. Draft structures can be incomplete while being edited; enforce completeness at validation/Submit. |
| **B — Final optional** | Zero or one FINAL_EXAM allowed. For zero-final courses, final ratio is inapplicable, final ABS/FR cannot be recorded/derived and complete numeric marks govern results. Server validation/result interpretation and later publication must explicitly support that branch; no silent reliance on current preview behavior. Lead choice of no final must be understood as authority to bypass FR/ABS, with its academic risk. |

A course/policy-controlled requirement could be a different model, but **it does not exist**. It would require a new approved configuration scope, authority, version/history rule and implementation phase. It is not offered as an already-supported third option, and no schema is proposed here.

### Recommendation accepted

**APPROVED — OPTION A: exactly one FINAL_EXAM before Submit**, giving ABS/FR/ratio a defined target without inventing exemptions. Zero and multiple finals are invalid; exactly one remains subject to full total100.00 and all other rules. A later institutional need for courses without finals requires a separate explicit policy change; no R2 exception flag is authorized.

### User decision

**APPROVED — OPTION A.** Every S2 structure requires exactly one FINAL_EXAM before Submit and total100.00. No no-final exception is approved. This does not resolve ABS/FR/F/normal-result precedence; S2D-06 remains UNRESOLVED.

### Status

**APPROVED_FOR_IMPLEMENTATION; HA-06 OPEN; implementation NOT_IMPLEMENTED.** Closure requires implementation and regression validation.

## Cross-Decision Matrix

| Interaction / scenario | Consequence under approved A/A/A | Remaining boundary |
|---|---|---|
| HA-03 × HA-05: late approval after Submit, then rejected | Capture retained; never enters frozen set. At Return/reconciliation exclude if no longer approved; document disposition, do not lose historical attempt. | Publication hold resolves through attributable reconciliation, not merely unnoticed status reversal. |
| HA-03 × HA-05: included at Submit, later withdrawn | Submitted evidence unchanged; cannot Publish unchanged eligibility assumptions. Return, preserve old evidence, exclude from new active set and Resubmit. | Enrollment changes alone cannot perform Dean Return. |
| HA-03 × HA-06: late approved attempt with locked structure | No locked marks/structure mutation. On Return, use legitimate shared structure and require complete marks/final event before fresh Submit. | No per-student structure, duplicate context or automatic ABS. |
| HA-05 × future Publish: eligibility differs from Submit | Publish must compare frozen membership with current approved eligibility/pending dispositions atomically; hold and require reconciliation on discrepancy. | Defines a future precondition; does not authorize implementing Publish now. |
| HA-06 × S2D-06 | Approved exactly-one-final policy removes the no-final applicability ambiguity for FR/ABS; it selects no precedence. | HA-06 applicability is settled; S2D-06 must still be resolved separately before deterministic final-result publication. |
| HA-03 × PUBLISHED arrival | Preserve new captured history without changing published results/set. | No S2 correction/supplemental publish mechanism; separate product decision if needed. |
| HA-03 B × canonical Dean authority | Automatic Return would contradict the current actor rule. | Requires explicit contract change; not a permissible silent implementation. |
| HA-05 B × approved-enrollment wording | Permanent captured entitlement differs from the strongest reading of current eligibility wording. | Requires deliberate contract revision, not treating today's code as authority. |

**Cross-decision contradictions introduced: 0 for approved A/A/A.** The three decisions are canonical, but enforcement remains NOT_IMPLEMENTED. Rejected alternatives are retained as historical trade-offs. Empty-set/all-excluded-context disposition is not a new outcome approved by this closure; implementation planning must not invent automatic success, cancellation or a new grade. This does not reopen the approved A/A/A decisions.

### Decision closure and implementation boundary

Round 1 Q1/Q2/Q3 is closed by explicit user approval A/A/A. No further approval of those business choices is pending. Representation of submission versions, discrepancy evidence and consistent lock order remains implementation design, not a schema selected by this receipt. R2 requires a separate implementation instruction. The canonical Dean Return contract remains future S2-3 functionality; without that implementation, reconciliation may be operationally blocked, and no bypass is allowed.

## Required Atomic Invariants

These are required integrity boundaries, not lock implementation instructions or an approved schema.

1. **One serialization authority per canonical Course + Term.** Enrollment approval/eligibility-changing transitions, attempt capture, active-membership admission, context creation/policy pinning and Submit must participate. Future Return/Publish must participate too. Existing context-row locks alone are insufficient if capture ignores them or the context does not exist yet. Locking only existing attempt rows does not exclude insertion phantoms.
2. **One definite set per submission.** Let E be the set bound to currently approved originating enrollments under HA-05 A, S the submission membership and R the matching result foundations for members. Validate one stable E; atomically commit S=E, member completeness, policy/structure interpretation, required result identities, state and actor/event. For each member exactly one correctly bound result exists. Historical foundations outside S can survive; neither all Course + Term attempts nor all result identities can substitute for S.
3. **Capture-before versus Submit-before has a deterministic outcome.** If approval commits before Submit's boundary, its eligible attempt is seen and must be complete or Submit fails. If Submit commits first, late capture preserves history but does not enlarge S or unlock the context; it remains pending reconciliation under HA-03 A. No validation of X followed by result insertion over X+1.
4. **Current eligibility cannot race a successful write/Submit.** Under A, approval→nonapproval and nonapproval→approval serialize with mark/ABS checks and set formation. Every protected operation sees exact enrollment/attempt identity plus status. A valid read before concurrent revocation is insufficient without serialization/revalidation.
5. **Lock ordering must be consistent across entry points.** Course + Term authority, enrollment rows, context/structure and subordinate marks/results must have one planned acquisition order. An AFTER enrollment trigger runs after the enrollment row has been written; simply adding a context lock there while Submit locks context then enrollment can deadlock. Design the full order, direct authorized enrollment-write path and retry/conflict semantics before repair; do not weaken S1's shared registration integrity lock, capacity or all-or-nothing confirmation.
6. **Absent-context/policy pin race is included.** Capture may initially hold no policy; context creation later pins existing attempts (E6). Coordinate capture with creation so no eligible attempt is missed/unpinned or pinned to another policy. Preserve the existing permitted one-time NULL→policy pin and immutable historical values.
7. **Return creates a new reviewable revision, not history erasure.** Resubmit revalidates eligibility, component set, marks/ABS and policy. Retain evidence of preceding S and its actor/time. No ordinary edit in SUBMITTED and no change to PUBLISHED history.
8. **Future Publish consumes exactly a reconciled submitted revision.** It cannot read an ever-growing Course + Term attempt query and cannot auto-filter a reviewed set using changed current status. New eligible captures or removed eligibility must be detected/disposed through the approved workflow before publication. Publication remains atomic and student visibility remains published-only.

## Implementation Impact After Approval

- The A/A/A business decisions are approved; a separately authorized R2 repair can design a forward-only migration and authenticated/concurrency regressions. No existing migration may be edited.
- Reuse enrollment/attempt/context/result architecture and R1 canonical RBAC/current Lead predicates. Enforce the approved eligibility in all existing mark/ABS/roster/preview/Submit paths consistently. Preserve direct client S2 write denials and RLS/FORCE RLS.
- Representation of submitted membership/revisions/pending reconciliation needs design review: result foundations are already created before Submit and immutable. Excluding an old attempt cannot delete its result; a result row alone is insufficient evidence of inclusion. This packet chooses no new table, column, RPC or trigger design.
- Coordinated capture/context/Submit must preserve approved enrollment and immutable attempts while preventing implicit roster changes in locked contexts. Upstream institutional approval remains independently scoped; no student drop or credit/GPA rule change.
- Implement approved HA-06 A only after separate repair authorization: exactly one final at complete-structure validation/Submit, retaining incomplete draft editing and second-final rejection. Do not implement result precedence or a no-final exemption.
- Required future repair tests: all five statuses and reapproval; retained histories; late captures in editable/Submitted/Published contexts; both approval-versus-Submit and revocation-versus-write/Submit transaction orders; absent-context creation races; stable membership/result cardinality; zero/one/two finals; R1/S1/S2 regression suites. These tests are planned, not added or run here.
- Existing already-Submitted contexts with mismatched identities/membership need a reviewed rollout/reconciliation plan. No destructive backfill or manufactured complete marks/results may hide the original defects.
- R2 approval does not authorize Dean Return/Publish implementations. Until those exist, an approved policy requiring Return may create a truthful operational block; no teaching bypass may be substituted.

## Explicit Non-Decisions

- **S2D-06:** remains separately unresolved; no ABS/FR/F or coursework-deprivation precedence selected.
- **S2-3+:** no Dean queue/Return/Publish, student results/Transcript, GPA, progress or Action Plan implementation started.
- **GPA:** no formula, included-status/credit policy, rounding, retake ordering or S1 GPA-source change. Grading eligibility is not a GPA decision.
- **Action Plan:** no lifecycle, advisor workflow or triggering implementation.
- **S3:** no attendance deprivation or exam scheduling/attendance implementation.
- No published correction workflow, final-exemption model, new offering/domain/RBAC interpretation, enrollment status transitions or student add/drop authorization.
- User approval A/A/A is recorded; the three audit findings are not CLOSED. No published correction or empty-set outcome is inferred from that approval.

## Decision-recording validation and preservation

This closure updates the packet and six necessary canonical S2 docs: specification, decision ledger, workflow state machine, security plan, acceptance matrix and implementation sequence. The specification owns the detailed rules; other surfaces reference it. Historical audit and R1 evidence remain unchanged. No product source, DB migration, test, asset, governance or unrelated dirty file is modified.

Docs-guard checks distinguish approved requirements from actual current source: capture still lacks membership serialization/state protection; mark validation still does not check current enrollment status; Submit still enumerates matching attempts; structure validation still does not require a final. None is represented as repaired. S2D-06 remains unresolved. No new passing test, runtime or production claim is introduced; R1 counts remain historical. No executable example, API, schema or credential is added.

Completion validation: **docs-guard PASS**, changed references/links/anchors and requirement-versus-enforcement claims verified; **git diff --check PASS**; no secret values introduced; cross-decision contradictions **0**. Fingerprints confirm only these seven documentation files changed and the ledger's previous content is preserved exactly. A single focused documentation commit is authorized after those checks. The ledger's earlier unrelated S2D-06 worktree clarification remains unchanged and is excluded from the commit. Application tests, builds and DB reset are NOT RUN for this LEVEL 0 task. No database or production connection is used; no push is authorized.

Next: **R2 IMPLEMENTATION — HA-03 / HA-05 / HA-06**, only after a separate instruction. This decision-recording task performs no implementation.
