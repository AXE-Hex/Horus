# S2 Grades, Transcript, GPA, Academic Progress and Action Plan Specification

Status: SPECIFICATION COMPLETE WITH BLOCKING DECISIONS
Implementation: NOT_STARTED
This is the canonical detailed S2 contract. AGENTS.md remains the permanent project contract. S1 is complete; S3 remains NOT_STARTED.

## 1. Product placement

Keep the five domains: Feed, Messages, Courses, University, Profile / More.

- Course-specific grading and teaching work: Courses → Course Workspace → Grades.
- Student Subject Results, Transcript, GPA, Academic Progress and Action Plan: University → Academic Records.
- Institutional Dean review/publish entry: University → Operations, using existing scoped navigation.
- No role-specific dashboard or new primary domain. Placement grants no permission.

## 2. Approved contract

1. Authorized Professor owns the mark distribution in the applicable course teaching context; no fixed university-wide component percentages.
2. Component maximum is > 0 and <= 100; maxima sum exactly 100. Each mark is >= 0 and <= its maximum.
3. Professor defines structure, edits marks while editable, and submits.
4. TA writes only explicitly granted components. TA cannot define structure, change maxima, submit, return, or publish.
5. Submit requires valid structure and complete, authorized, enrollment-consistent data, enforced server-side.
6. States: DRAFT, SUBMITTED, RETURNED, PUBLISHED. Submit: DRAFT/RETURNED → SUBMITTED. Dean may RETURN or PUBLISH from SUBMITTED. RETURNED is editable by authorized Professor and permitted TA.
7. Ordinary edit is locked in SUBMITTED. PUBLISHED is final and immutable in S2. No edit, rollback, Dean override, or correction flow. Correction requires a new product decision.
8. Student access is own PUBLISHED results only. Backend authorization must deny Draft/Submitted/Returned data.
9. Baseline grade bands and final-exam ratio below are approved business values; configuration resolution and score precision remain implementation decisions.
10. Every attempt remains visible in Transcript. After retake only the latest attempt counts in GPA, including latest F, FR or ABS.
11. Action Plan trigger is authoritative cumulative GPA < 2.00. Academic Advisor owns creation. Student cannot create. When later authoritative GPA >= 2.00, active plan becomes closed/completed and remains in history. Status naming is open.
12. S1 registration behavior remains unchanged. S2 ultimately supplies authoritative cumulative GPA using a safe compatibility transition.

No schema, RLS, RPC, UI, GPA calculation, Action Plan logic or S3 behavior is implemented by S2-SPEC.

## 3. Course/term/enrollment attachment

The stable current catalog identifier is courses.id, not course name. Term uses semesters.id when present, with legacy semester text retained. Matching approved enrollment is the source for eligibility. S1 registration rows retain group/section context, but grades does not reference enrollment, offering, group or section.

There is no course_offering entity. S2 must resolve grade-set binding to existing course + term + approved enrollment and decide whether section/group is necessary. Current UNIQUE(student_id, course_id, semester) cannot express same-term multiple delivery or attempt history. Do not introduce a parallel offering model by assumption. S2-1 must approve the minimal attachment model. For retake recognition, courses.id is the current candidate identity; confirm it remains stable across catalog revisions before GPA coding. Do not use display name or silently substitute a changeable code.

## 4. Component structure

Component labels such as Assignments, Quiz, Midterm, Practical, Project and Final are examples only. Each structure uses distinct stable component identities, labels and maxima. Server enforces positive maxima <=100; sum exactly100; marks in [0,max]; uniqueness within structure/version; correct course/term scope; student/enrollment binding; component grant; server-derived or server-validated total/grade. S2-1 must decide versioning and scope. Legacy fixed columns need not dictate the new model.

## 5. Actor and scope contract

- Professor/Lecturer only where current permission allows: assigned course scope; owns structure; enters marks; submits.
- TA: explicit active course/offering/student and component grant, server-checked. Current TA assignment has no component/term/section dimension, and no default grade-entry grant was found. Do not infer entitlement from role.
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

Legacy grade_scales has nullable college_id (global/college-shaped), letter, min_score, max_score, gpa_points, is_passing and uniqueness by (college_id, letter). It does not establish active-scope precedence, effective dates, versioning, history, or a configuration owner workflow. Thus the current source suggests row scopes but does not authoritatively establish configuration resolution.

S2-1 is blocked on grade-scale/final-ratio scope, precedence, history/version and who can configure them. Do not silently select global, college, department, program or term precedence. Historical results must point to the actual scale version or an approved immutable snapshot.

## 8. Total and final threshold

Total = sum of authorized component marks, maximum 100; server derives or validates it. Legacy columns are NUMERIC(5,2), but S2 mark precision and whether band selection uses raw or rounded total are undecided.

Baseline final_exam_minimum_ratio = 0.40. For a student who sat the relevant final, earned final marks / final component maximum strictly below the configured ratio yields FR, even if total otherwise passes. Exactly 0.40 is not below. Example: maximum 30, minimum 12. Configuration is server-side business data, not Flutter constant. Ratio scope/owner is part of S2-1.

## 9. Result codes and precedence

- ABS: authoritative record says the student was absent for the required result condition.
- FR: student sat the relevant final and earned below the configured minimum ratio.
- F: total below 50, or approved coursework-deprivation outcome produces F.
- Otherwise: numeric result maps to the configured band.

Current grades has no exam-sitting/absence or coursework-deprivation field. Do not infer ABS from null marks, attendance rows, or the exam timetable. S3 owns attendance absence calculation and the 20% rule; S2 may consume only a later authoritative S3 deprivation outcome. Exact ABS trigger and deterministic precedence where ABS/FR/deprivation overlap are open decisions S2D-05/06.

## 10. Workflow and visibility

DRAFT: Professor structure/marks; TA allowed component marks; student sees nothing.
SUBMITTED: edits locked; Dean review in scope; student sees nothing.
RETURNED: authorized Professor/TA may edit under ordinary restrictions; a return reason is optional UX metadata only if existing workflow infrastructure supports it.
PUBLISHED: student-visible final result, immutable in S2.

Allowed transitions: DRAFT→SUBMITTED; RETURNED→SUBMITTED; SUBMITTED→RETURNED; SUBMITTED→PUBLISHED. Reject TA transitions, student writes, SUBMITTED→DRAFT and any transition from PUBLISHED. Duplicate requests must be idempotent or return stable already-transitioned conflict without duplicate effects. Publication state is backend/RLS/RPC authoritative, never client-hidden only.

## 11. Subject Result and Transcript

Subject Result may show the course identity, term, total, final code/letter and points from PUBLISHED data. Component details may appear only if policy allows and the model stores real maxima/history. It never reveals Draft, Submitted or Returned rows.

Transcript is University → Academic Records → Transcript. Preserve all published attempts; a retake adds history and never overwrites/deletes old attempts. Displayed history is distinct from current GPA inclusion: latest attempt counts after retake; prior attempts remain visible but are excluded from current cumulative GPA under the approved rule.

Current grades lacks immutable course name/code/credit/scale snapshots, attempt identity, workflow attribution/history and scale version. S2-1 must decide minimal history-safe references/snapshots and how legacy published rows remain truthful. No new snapshot columns are chosen here.

## 12. GPA and Academic Progress

No authoritative GPA formula exists in current source/docs. The AcademicSummary client helper computes a weighted mean using currently joined course credit_hours and published gpa_points; it is not policy. semester_gpa stores aggregate fields, and S1 consumes official snapshots, but neither establishes formula or rounding.

Before implementing GPA decide formula, included result/enrollment states, treatment of special codes, credit source/history, repeat identity/order, precision and rounding, no-counted-credit behavior. Do not infer generic points-times-credits arithmetic.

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

Use the existing domains and shared components. Professor workflow hierarchy: structure → student marks → validation → workflow state → Submit. TA sees only permitted mark controls. Dean sees scoped submitted review queue with Return/Publish. Student sees published Subject Result and Academic Records. Advisor sees scoped Action Plan operations. These are information/action hierarchies, not pixel specs.

Localize Draft, Submitted, Returned, Published, Subject Result, Transcript, Semester GPA, Cumulative GPA, Academic Progress, Action Plan, ABS and FR. Technical codes remain stable with localized explanations. Do not force backend content into UI locale direction.

## 17. Open / blocking decisions

A business decision gap is not a source contradiction. These named decisions block only the listed phases.

| ID | Question and evidence | Safe constraint | Blocks |
|---|---|---|---|
| S2D-01 | Grade-set offering attachment: current grades has course + optional term, no offering/enrollment/section FK. | Approve course/term/enrollment binding and decide section cardinality; no parallel offering by assumption. | S2-1 |
| S2D-02 | Configuration scope, active precedence, version/history and authorized owner; legacy college_id nullable but no resolver. | Approve scope and owner; align scale and final ratio. | S2-1 |
| S2D-03 | Co-teaching ownership; courses.professor_id is singular and course-level. | Confirm one owner or define multi-owner/conflict rule. | S2-1, S2-2 |
| S2D-04 | Mark/total decimal scale and raw-vs-rounded band comparison; legacy numeric is (5,2). | Approve precision and one deterministic comparison rule. | S2-2, S2-3, S2-4 |
| S2D-05 | Exact ABS trigger; no result absence/sitting field found. | Identify authoritative S2 event; never infer from null or S3 attendance. | S2-2, S2-3, S2-4 |
| S2D-06 | Precedence if ABS, FR, and coursework deprivation overlap. | Define mutually exclusive rules or priority. | S2-3, S2-4 |
| S2D-07 | GPA formula, included attempt/result states, credits, precision, rounding and no-credit behavior. | Academic owner approves; do not assume generic formula. | S2-5 |
| S2D-08 | Stable repeat identity and chronological ordering; course_id candidate, but no attempt sequence or reliable term on every row. | Confirm identity and ordering source; no display-name matching. | S2-5 |
| S2D-09 | Authoritative program requirements/completion denominator and course equivalence. | Identify curriculum source or defer unsupported progress metric. | S2-5 |
| S2D-10 | Action Plan lifecycle/status, reactivation and plan-vs-item relation; current item status is not closure. | Approve lifecycle while preserving history. | S2-6 |
| S2D-11 | TA exact scope and component grant; current TA relation lacks term/section/component grant. | Define server-side component ACL; no role-only permission. | S2-1, S2-2 |
| S2D-12 | Immutable historic course/credit/scale and transition attribution needs; grades lacks snapshots/version/audit. | Prove existing stable reference or approve minimal history fields. | S2-1, S2-4, S2-5 |
| S2D-13 | One grade result or multiple where same student has multiple sections for same course/term; current key omits section. | Decide enrollment-to-grade cardinality. | S2-1, S2-2 |
| S2D-14 | Should the existing parent grants grades.read and students.progress.read permit S2 access to a linked student record, and what authoritative relationship/scope proves that link? Current migration grants these permissions, but no dedicated S2 parent visibility rule was found. | Preserve no student-to-student reads; approve any parent access only with an authoritative linked-student scope and backend policy. | S2-1, S2-4, S2-5 |

## 18. Phase gates

S2-1 resolves offering attachment, configuration, ownership, TA scope, audit/history and enrollment cardinality before schema/security/config work. S2-2 resolves structure/entry ownership, TA grants, completeness and precision. S2-3 resolves Dean scope, attribution, concurrency and outcome precedence. S2-4 resolves ABS, precedence, historical data and score precision. S2-5 resolves GPA formula, credit/history source, repeat ordering and program requirements. S2-6 resolves Action Plan lifecycle and advisee audit/scope. S2-7 closes runtime/security/concurrency/regression validation. No phase may silently invent a listed rule.

## 19. Contract contradiction check

AGENTS.md and this approved S2 specification now agree on phase status, component total, workflow, grade-point scale, final-exam ratio, special results, retakes, Academic Progress, Action Plan and the S1 boundary. UI-A1 and ARCH-5/6 place teaching grades in Course Workspace and student records in University Academic Records; this specification follows that split. The older AGENTS sentence requiring a future approved numeric table was updated because the user supplied the exact baseline in this specification. Differences between the approved future contract and legacy schema are recorded as model gaps or named implementation decisions, not silently resolved. No material contradiction remains.

UNRESOLVED_MATERIAL_CONTRADICTIONS: 0

S2 remains NOT_STARTED. S3 remains NOT_STARTED.
