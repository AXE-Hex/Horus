# S2 GPA and Retake Specification

## Approved rules

- Numeric grade points come from the continuous S2 table in S2_GRADES_TRANSCRIPT_GPA_SPEC.md.
- F, FR and ABS carry 0.00 grade points.
- Preserve every published course attempt in Transcript.
- After a retake, latest attempt only counts toward GPA, even if latest result is F, FR or ABS.
- Earlier attempts remain visible and are excluded from current cumulative GPA after the later attempt is active.
- S1 consumes official cumulative GPA and uses <2.00 → 12 credits, >=2.00 → 18 credits.

## Current source facts

- grades has course_id, semester text, optional semester_id, marks, total, letter, points, publication fields; unique student/course/semester.
- semester_gpa stores quality_points, total/earned credits, semester GPA and cumulative GPA, but no calculation procedure was found.
- AcademicSummary derives a client-side weighted mean from currently joined course credit_hours and grade points. It is presentation logic, not an approved formula.
- courses.credit_hours is mutable catalog data and the grade row does not snapshot credit hours.
- No attempt sequence, latest-attempt flag or stable semester ordering for all legacy rows was found.
- Approved history rule (S2D-12): each academic attempt retains its historical credit hours and course/transcript interpretation values; catalog changes cannot alter them. Results reference the immutable grading-policy version used.

## Blocking decisions before GPA implementation

- GPA_FORMULA_DECISION_REQUIRED: approve numerator, denominator and treatment of pass/fail/special grades and enrollment statuses. Do not silently assume generic weighted GPA.
- GPA_PRECISION_ROUNDING_DECISION_REQUIRED: specify stored precision, display precision, rounding mode, point at which rounding occurs and its interaction with score-band selection.
- ATTEMPT_IDENTITY_ORDER_DECISION_REQUIRED: confirm courses.id is repeat equivalence across catalog revisions and define attempt chronology where term_id is absent.
- NO_GPA_CREDITS_DECISION_REQUIRED: define whether no GPA-counted credits yields null, zero, or another explicit state.
- PROGRESS_REQUIREMENTS_DECISION_REQUIRED: completion percentage requires authoritative student program and required-credit/course equivalence source; current UI placeholders cannot serve as inputs.

## Operational constraints

Do not calculate/publish GPA until the remaining formula, precision, attempt-order, no-counted-credit and program-requirement decisions are approved. GPA uses the approved historical credit snapshot for each attempt, but that does not settle the GPA formula. GPA recomputation and retake activation must be transactional with result publication. The official cumulative GPA supplied to S1 must be updated without replacing an active registration_priority_snapshot or changing S1 thresholds. Any correction to already PUBLISHED result is outside S2 and requires a new explicit policy; it cannot be used as an implicit GPA repair.
