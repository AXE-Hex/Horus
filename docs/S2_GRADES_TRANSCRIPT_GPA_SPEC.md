# S2 Grades, Transcript, GPA, Academic Progress and Action Plan Specification

Status: SPECIFICATION COMPLETE WITH LATER-PHASE DECISIONS
Implementation: S2-1 FOUNDATION AND S2-2 TEACHING GRADE STRUCTURE/MARK ENTRY COMPLETE; S2-3 THROUGH S2-6 NOT_STARTED
This is the canonical detailed S2 contract. AGENTS.md remains the permanent project contract. S1 is complete; S3 remains NOT_STARTED.

R2-D0 decision closure (2026-10-04): HA-03/05/06 are **APPROVED_FOR_IMPLEMENTATION — OPTION A**, with implementation **NOT_IMPLEMENTED**. The rules below are required business contracts, not claims of current enforcement. The historical audit findings remain OPEN until repair and regression validation; this documentation does not authorize R2 implementation or S2-3.

## 1. Product placement

Keep the five domains: Feed, Messages, Courses, University, Profile / More.

- Course-specific grading and teaching work: Courses → Course Workspace → Grades.
- Student Subject Results, Transcript, GPA, Academic Progress and Action Plan: University → Academic Records.
- Institutional Dean review/publish entry: University → Operations, using existing scoped navigation.
- No role-specific dashboard or new primary domain. Placement grants no permission.

## 2. Approved contract

1. Exactly one authorized Lead Professor owns the mark distribution for the shared canonical course-term grading context; no fixed university-wide component percentages.
2. Component maximum is > 0 and <= 100; maxima sum exactly 100. Each mark is >= 0 and <= its maximum.
3. The Lead Professor defines/edits structure while editable and Submits/Resubmits. Other assigned Professors gain only explicitly authorized mark-entry permissions.
4. The Lead Professor grants TAs an explicit, revocable component subset. TA cannot define structure, change maxima/policy, submit/resubmit, return, or publish.
5. Submit requires valid structure and complete, authorized, enrollment-consistent data, enforced server-side.
6. States: DRAFT, SUBMITTED, RETURNED, PUBLISHED. Submit: DRAFT/RETURNED → SUBMITTED by the Lead Professor. Dean may RETURN or PUBLISH from SUBMITTED. RETURNED is editable by the Lead Professor, explicitly permitted mark-entry Professors, and permitted TAs within their component grants.
7. Ordinary edit is locked in SUBMITTED. PUBLISHED is final and immutable in S2. No edit, rollback, Dean override, or correction flow. Correction requires a new product decision.
8. Student access is own PUBLISHED results only. Backend authorization must deny Draft/Submitted/Returned data.
9. Baseline grade bands and final-exam ratio below are approved business values. Configuration resolution is approved as University-global baseline with active College override/fallback and immutable policy versions. Component maxima, marks and numeric totals use two decimal places; excess precision is rejected, and the exact total is compared directly with thresholds without extra rounding. This does not define GPA precision.
10. Every attempt remains visible in Transcript. After retake only the latest attempt counts in GPA, including latest F, FR or ABS.
11. Action Plan trigger is authoritative cumulative GPA < 2.00. Academic Advisor owns creation. Student cannot create. When later authoritative GPA >= 2.00, active plan becomes closed/completed and remains in history. Status naming is open.
12. S1 registration behavior remains unchanged. S2 ultimately supplies authoritative cumulative GPA using a safe compatibility transition.

No schema, RLS, RPC, UI, GPA calculation, Action Plan logic or S3 behavior is implemented by S2-SPEC.

## 3. Course/term/enrollment attachment

The stable current catalog identifier is courses.id, not course name. Term uses semesters.id when present, with legacy semester text retained. Matching approved enrollment is the source for eligibility. S1 registration rows retain group/section context, but grades does not reference enrollment, offering, group or section.

There is no course_offering entity. The canonical grade structure is uniquely scoped by canonical course identity + academic term (`courses.id` + `semesters.id`) and is shared across all sections/subsections of that course-term. Do not duplicate a grading structure because sections differ. Each student's marks/result attach to that student's approved enrollment/academic attempt; the enrollment retains section context. New S2 records use the stable semester ID; legacy semester text is compatibility/migration evidence, not the authority for new grading scope. Do not introduce a parallel offering model. For repeat recognition, `courses.id` is the current stable catalog identity candidate; the separate attempt-equivalence/order decision S2D-08 remains open. Do not use display name or silently substitute a changeable code.

One course-term grading structure is shared across all sections/subsections. S2D-13 resolves one result per unique approved enrollment/attempt. S1 schedules may assign staff per subsection, but grading ownership is governed by an explicit Lead Professor for the shared course-term context, not inferred from `courses.professor_id`, schedule order, or first-created assignment.

### 3.1 R2 approved enrollment eligibility and submitted membership

**HA-05 — A:** Current enrollment eligibility is authoritative for current grading operations. Mark editing and membership in the next Submit set require the exact originating enrollment to currently be `approved`. `pending`, `rejected`, `withdrawn` and `cancelled` are not currently gradable and are excluded from that next set unless legitimately restored to approved through the existing institutional process. An immutable Academic Attempt is historical identity, not permanent grading entitlement. Preserve historical attempt/result identities and audit evidence; do not delete academic history when eligibility changes. Existing actor, assignment, component and editable-state authorization still applies; no student post-confirm add/drop is introduced.

**HA-03 — A:** Submit freezes the eligible grading membership for that submitted version of the Course + Term context. A legitimate approval after Submit may capture/preserve its historical Academic Attempt, but must remain pending grading reconciliation: it must not silently join the submitted set or create an incomplete submitted result set. Before inclusion, an authorized in-scope Dean must Return the context, the current authorized Lead must reconcile eligible membership and complete required marks/results, and the Lead must Resubmit. No automatic Return, dedicated late-add workflow or Lead bypass of Dean Return is permitted.

Eligibility changes after Submit must be recorded/detected without rewriting that submitted historical set. **Future Publish must be blocked while any membership/eligibility discrepancy is unreconciled.** Reconcile through Dean Return → Lead correction → Resubmit. Preserve earlier submitted evidence and immutable published history. Published correction remains outside S2 and requires a separate decision.

Enrollment eligibility changes, attempt capture, grading-context membership, relevant policy/context creation and Submit must share one Course + Term serialization/locking model. Submit must validate and commit the same authoritative set; it cannot validate X while a concurrent transaction changes membership to X+1. Include absent-context creation/policy pinning and insertion races, not only locks on existing attempts. A Grade Result foundation may predate Submit; its existence alone is not evidence of membership in a submitted version. No specific schema or locking implementation is selected by this contract clarification.

Dean Return/Publish remain future S2-3 implementation. Their required reconciliation contract does not imply an existing callable Dean flow or authorize starting that phase. Decision receipt and trade-offs: [R2 decision packet](audits/HORUS_R2_DECISION_PACKET_2026-10-04.md). Implementation status for HA-03/05: **NOT_IMPLEMENTED**.

## 4. Component structure

**HA-06 — A (approved 2026-10-04, NOT_IMPLEMENTED):** Every S2 grading structure must contain **exactly one typed `FINAL_EXAM` component before Submit**, and the full structure must total exactly `100.00`. Zero finals is invalid for Submit; one is valid subject to all other structure rules; more than one is invalid. Incomplete editable drafts are not an exemption from Submit validation. ABS, FR and `final_exam_minimum_ratio` therefore always have a defined final component target. No no-final course exception flag is authorized in R2; any future exception requires a separate explicit policy change. This decides final applicability only, not S2D-06 result precedence.

Component labels such as Assignments, Quiz, Midterm, Practical, Project and Final are examples only. Each structure uses distinct stable component identities, labels and maxima. There is exactly one structure per canonical course + academic term, shared across sections/subsections. The explicitly designated Lead Professor owns it. Server enforces positive maxima <=100; sum exactly100; marks in [0,max]; two-decimal maxima and marks with excess precision rejected; uniqueness within structure/version; correct course/term scope; student/enrollment binding; component grant; and server-derived or server-validated total/grade. Total is the exact sum of validated marks and is compared directly with configured thresholds without an additional rounding stage. Flutter is not numeric authority. Implement immutable structure/component versions as required for safe edits and history. Legacy fixed columns need not dictate the new model.

## 5. Actor and scope contract

- Lead Professor: one explicitly designated, authorized Professor owns the course-term grading structure, creates/edits it while editable, and submits/resubmits. Lead designation is server-enforced, auditable, and never inferred from list order or first-created assignment. Reassignment preserves ownership history.
- Lead Professor: may explicitly record or clear an audited final-exam ABS event for an approved attempt in the Lead's grading context while that workflow is editable. The event is server-scoped to the attempt and required final-exam component/context.
- Other assigned Professors: assignment alone gives no structure or submission authority. They may enter marks only if the final server authorization explicitly grants that capability for the shared grading context.
- TA: the Lead Professor grants an explicit, revocable subset of components for the grading context. The TA must also have a legitimate teaching assignment in the relevant academic context. The server binds each grant to grading context, TA and component, and checks enrollment and editable state. TAs cannot define structure, change maxima, change policy, submit/resubmit, return, or publish. Current default TA role has no `grades.manage` grant.
- Dean: return/publish within authorized college scope, no direct mark edits, no Department Head approval. Current general review/course helpers are not the grade-review contract; S2 needs explicit transition permission and scope.
- Student: own PUBLISHED results and own authorized derived records only.
- Academic Advisor: assigned/permitted advisees only; owns Action Plan lifecycle. Role label alone is insufficient.
- No new grade rights for Department Head, Registrar, Coordinator, Rector or others. Reconcile current generic permissions with this action contract before S2 security changes.

## 6. Canonical continuous numeric scale

| Code | Continuous score interval | GPA points |
|---|---|---:|
| A+ | 96.00 <= score <= 100.00 | 4.00 |
| A | 92.00 <= score < 96.00 | 3.80 |
| A- | 88.00 <= score < 92.00 | 3.60 |
| B+ | 84.00 <= score < 88.00 | 3.30 |
| B | 80.00 <= score < 84.00 | 3.00 |
| B- | 76.00 <= score < 80.00 | 2.70 |
| C+ | 72.00 <= score < 76.00 | 2.40 |
| C | 68.00 <= score < 72.00 | 2.00 |
| C- | 64.00 <= score < 68.00 | 1.70 |
| D+ | 60.00 <= score < 64.00 | 1.40 |
| D | 55.00 <= score < 60.00 | 1.00 |
| D- | 50.00 <= score < 55.00 | 0.70 |
| F | 0.00 <= score < 50.00 | 0.00 |

FR and ABS are special non-numeric codes with 0.00 points, excluded from normal band matching. Score domain is 0–100. Intervals use inclusive lower and exclusive upper bounds, except A+ includes 100.00. The scale is configurable business data, never Dart-only constants. Validate ordering, continuity, non-overlap, unique codes and GPA bounds server-side.

## 7. Configuration

Canonical S2 configuration uses a University-global baseline with an authorized College override. Resolution for a course's College is: applicable active College policy, falling back to the University-global policy when no applicable College policy exists. This applies together to numeric bands, GPA-point mapping, and `final_exam_minimum_ratio`. Do not add program, department, or other scope without a new product decision.

Policies are versioned and history-safe. A grading context selects the active policy applicable to its academic term; the server must ensure there is at most one applicable active version per scope and term and fail safely on conflicting configuration. Each result retains an immutable reference to the exact policy version used. Later policy changes must not reinterpret published results. Configuration writes are server-authorized using the existing permission/scope model or an explicitly equivalent scoped permission, and are presented under University → Operations. No Admin Dashboard or client-side business authority is introduced. Current `grade_scales` is only a legacy partial model: its nullable college key has no version/effective resolver, and final-ratio configuration is absent. S2-1 must implement the approved resolver/version contract; this is no longer an open business decision.

## 8. Total and final threshold

Component maxima and marks have exactly two decimal places; inputs with more than two fractional decimal places are rejected. Server/database arithmetic uses exact numeric semantics, not floating point. Total is the exact sum of validated component marks, maximum 100. Compare that exact two-decimal total directly against configured thresholds with no extra rounding before band selection. `91.99` maps to A- and `92.00` maps to A. UI classification must use the same authoritative total and cannot rely on a differently rounded display value. This mark/total rule does not define GPA calculation or display precision, which remains S2D-07.

Baseline final_exam_minimum_ratio = 0.40. For a student who sat the relevant final, earned final marks / final component maximum strictly below the configured ratio yields FR, even if total otherwise passes. Exactly 0.40 is not below. Example: maximum 30, minimum 12. Ratio follows the approved University-global baseline + active College override/fallback and immutable version. Configuration is server-side business data, not a Flutter constant; writes require scoped server authorization.

## 9. Result codes and precedence

- ABS: only an explicit authoritative final-exam absence event associated with the approved academic attempt and grading context. Before a trusted institutional exam-attendance subsystem exists, only the currently authorized Lead Professor may record or clear it. Record/clear actor and time using existing audit conventions. Scope it to the required final-exam component/context and correct student attempt. TA and other assigned Professors cannot record or clear it automatically.
- FR: student sat the relevant final and earned below the configured minimum ratio.
- F: total below 50, or approved coursework-deprivation outcome produces F.
- Otherwise: numeric result maps to the configured band.

Current grades has no exam-sitting/absence or coursework-deprivation field. NULL/missing/incomplete marks remain NOT_ENTERED or equivalent incomplete state; `0.00` is a numeric mark. Neither produces ABS. Never infer exam ABS from missing marks, zero, online exam-attempt absence, normal course attendance, the exam timetable, or S3's future 20% deprivation rule. A future trusted institutional exam-attendance source may supersede/feed this authority only through an explicitly designed future integration. S2D-06 still defines precedence if ABS, FR, and coursework deprivation overlap.

## 10. Workflow and visibility

DRAFT: Lead Professor owns structure and may enter marks; other assigned Professors may enter marks only with explicit permission; TA may enter only granted component marks; student sees nothing.
SUBMITTED: edits locked; Dean review in scope; student sees nothing.
RETURNED: Lead Professor may edit structure and marks; explicitly permitted Professors and TAs may edit only their allowed marks. Lead Professor Resubmits. A return reason is optional UX metadata only if existing workflow infrastructure supports it.
PUBLISHED: student-visible final result, immutable in S2.

Allowed transitions: DRAFT→SUBMITTED; RETURNED→SUBMITTED; SUBMITTED→RETURNED; SUBMITTED→PUBLISHED. Reject TA transitions, student writes, SUBMITTED→DRAFT and any transition from PUBLISHED. Duplicate requests must be idempotent or return stable already-transitioned conflict without duplicate effects. Publication state is backend/RLS/RPC authoritative, never client-hidden only.

## 11. Subject Result and Transcript

Subject Result may show the course identity, term, total, final code/letter and points from PUBLISHED data. Component details may appear only if policy allows and the model stores real maxima/history. It never reveals Draft, Submitted or Returned rows.

Transcript is University → Academic Records → Transcript. Preserve all published attempts; a retake adds history and never overwrites/deletes old attempts. Displayed history is distinct from current GPA inclusion: latest attempt counts after retake; prior attempts remain visible but are excluded from current cumulative GPA under the approved rule.

Current grades lacks immutable course name/code/credit/scale snapshots, attempt identity, workflow attribution/history and scale version. S2-1 must implement S2D-12: preserve stable course identity, historical credit hours and transcript interpretation values per approved attempt; reference the immutable grading-policy version; and retain workflow actors/timestamps. Legacy published rows without snapshots must remain truthfully identified as legacy data rather than being presented as if the missing historical values were known.

## 12. GPA and Academic Progress

No authoritative GPA formula exists in current source/docs. The AcademicSummary client helper computes a weighted mean using currently joined course credit_hours and published gpa_points; it is not policy. semester_gpa stores aggregate fields, and S1 consumes official snapshots, but neither establishes formula or rounding.

Before implementing GPA decide formula, included result/enrollment states, treatment of special codes, repeat identity/order, precision and rounding, and no-counted-credit behavior. Historical course identity, attempt credit hours, transcript interpretation fields, and grading-policy version are retained per S2D-12; this does not decide the GPA formula. Do not infer generic points-times-credits arithmetic.

Academic Progress may report completed, registered, remaining credits, semester/cumulative GPA, passed/failed courses and completion percentage only from authoritative data. Current course credit and enrollment/grade data exist, but no canonical program-requirements denominator was verified. Do not derive requirements from an arbitrary catalog list.

## 13. Action Plan

Trigger: authoritative cumulative GPA <2.00. Owner: authorized Academic Advisor. Student cannot create a plan. Reads are student-self and scoped advisor/advisee only. Keep closed plans/items visible historically. When authoritative GPA becomes >=2.00, active plan moves to a closed/completed historical state.

Existing action_plan_items is item storage, not plan lifecycle: student, optional course, term, year, status planned/enrolled/passed/failed/withdrawn, optional grade_letter/notes and timestamps. It lacks plan-level status, advisor_id, trigger GPA, closed timestamp/reason, and canonical required-content definition. S2-6 must choose lifecycle representation; do not invent mandatory content, check-ins, or advisor note workflows.

## 14. S1 integration

S1 reads an official cumulative GPA in semester_gpa and records it in registration_priority_snapshots. Active registration windows keep their GPA/tier snapshot; confirmation is server-authoritative and applies <2.00→12 credits, >=2.00→18 credits. Exactly 2.00 allows 18.

S2 must preserve this source contract during migration, update/provide the official value without Flutter fallback, and not rewrite published registration snapshots. S2-1/S2-5 must prove transition compatibility.

## 15. Server authority, concurrency and audit

Server guarantees are required for structure validity, mark bounds, course/term/enrollment binding, staff assignment/scope, component grants, transitions, edit locks, publication visibility, result derivation, final threshold, attempt selection, GPA and Action Plan transitions, plus S1 handoff.

Transaction/RPC protection is required for Professor/TA concurrent marks, structure changes racing with marks/submit, submit racing with TA write, Dean return/publish races, duplicate transitions, publication/read races, retake/GPA/S1 snapshot races, and Action Plan eligibility/closure races.

Reuse existing audit patterns where adequate. Attribute at least submitted_by/at, returned_by/at, published_by/at. grades has published_at but lacks actors and transition history. If existing audit cannot represent grade transitions safely, note schema requirement in S2-1. Published result cannot silently mutate.

## 16. UI and localized terms

Use the existing domains and shared components. The Lead Professor workflow hierarchy is: shared course-term structure → student marks → validation → workflow state → Submit/Resubmit. Other Professors and TAs see only explicitly permitted mark controls. Dean sees scoped submitted review queue with Return/Publish. Student sees published Subject Result and Academic Records. Advisor sees scoped Action Plan operations. These are information/action hierarchies, not pixel specs.

Localize Draft, Submitted, Returned, Published, Subject Result, Transcript, Semester GPA, Cumulative GPA, Academic Progress, Action Plan, ABS and FR. Technical codes remain stable with localized explanations. Do not force backend content into UI locale direction.

## 17. Open / blocking decisions

A business decision gap is not a source contradiction. These named decisions block only the listed phases.

| ID | Question and evidence | Safe constraint | Blocks |
|---|---|---|---|
| S2D-06 | Precedence if ABS, FR, and coursework deprivation overlap. | Define mutually exclusive rules or priority. | S2-3, S2-4 |
| S2D-07 | GPA formula, included attempt/result states, precision/rounding and no-counted-credit behavior. Historical attempt credits are fixed by S2D-12. | Academic owner approves; do not assume generic formula. | S2-5 |
| S2D-08 | Stable repeat identity and chronological ordering; course_id candidate, but no attempt sequence or reliable term on every row. | Confirm identity and ordering source; no display-name matching. | S2-5 |
| S2D-09 | Authoritative program requirements/completion denominator and course equivalence. | Identify curriculum source or defer unsupported progress metric. | S2-5 |
| S2D-10 | Action Plan lifecycle/status, reactivation and plan-vs-item relation; current item status is not closure. | Approve lifecycle while preserving history. | S2-6 |

S2D-01, S2D-02, S2D-03, S2D-11, and S2D-12 are resolved by the user's approved decisions recorded in the sections above. S2D-13 is resolved by the existing unique approved enrollment contract: one result per student/course/semester enrollment, retaining its selected section context. S2D-14 is resolved by the later security contract: Parent academic-read permissions remain disabled until a trusted parent/student relationship is modeled and verified server-side. Preserve no Parent S2 access. These decisions do not change application/database behavior in this specification phase.

## 18. Phase gates

S2-1 foundation and S2-2 teaching-staff grade structure/mark entry are implemented; S2-2 ends at `SUBMITTED`. S2D-04 and S2D-05 were resolved by explicit user approval: mark precision is exactly two decimals with excess precision rejected and exact total comparison; ABS requires an explicit audited final-exam absence event recorded/cleared by the authorized Lead Professor. R2 HA-03/05/06 decisions are approved, but their implementation/regression gate remains open. S2-3 and S2-4 retain S2D-06 as their unresolved result-precedence decision and must also respect the R2 repair gate; S2-5 retains S2D-07/08/09; S2-6 retains S2D-10. No phase may silently invent an unresolved rule, and decision approval authorizes no implementation by itself.

## 19. Contract contradiction check

AGENTS.md and this approved S2 specification now agree on phase status, component total, workflow, grade-point scale, final-exam ratio, special results, retakes, Academic Progress, Action Plan and the S1 boundary. UI-A1 and ARCH-5/6 place teaching grades in Course Workspace and student records in University Academic Records; this specification follows that split. The older AGENTS sentence requiring a future approved numeric table was updated because the user supplied the exact baseline in this specification. Differences between the approved future contract and legacy schema are recorded as model gaps or named implementation decisions, not silently resolved. No material contradiction remains.

UNRESOLVED_MATERIAL_CONTRADICTIONS: 0

S2-1 foundation and S2-2 teaching staff grade structure/mark entry are implemented; S2-3 through S2-6 remain NOT_STARTED. S3 remains NOT_STARTED.
