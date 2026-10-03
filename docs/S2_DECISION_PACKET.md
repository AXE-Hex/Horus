# S2-D0 Final Decision Receipt

**Status:** all S2-1 business decisions are resolved. S2 remains `NOT_STARTED`.

The user approved:

- **S2D-01 = A:** one shared grading structure per canonical Course + Academic Term, shared across sections; results remain tied to approved student enrollments/attempts.
- **S2D-02 = B:** University-global grading baseline with active College override and global fallback, including numeric bands, GPA points and `final_exam_minimum_ratio`; policy versions are immutable and retained by results.
- **S2D-03 = B:** one explicitly designated Lead Professor owns structure edits and Submit/Resubmit; others receive only explicit mark-entry rights. Lead assignment is server-enforced and auditable; reassignment preserves history.
- **S2D-11 = A:** the Lead Professor grants a TA a revocable explicit component subset for an assigned academic context; the server validates each grant and write.
- **S2D-12 = A:** each attempt retains stable course identity, historical credit hours, historical transcript interpretation values and an immutable grading-policy reference; retakes create new attempts.

Previously resolved contracts remain:

- **S2D-13:** one result per approved enrollment/academic attempt.
- **S2D-14:** no Parent academic access until a trusted parent-student relationship model and server verification exist.

No options remain pending for S2-1. Later-phase decisions S2D-04 through S2D-10 remain open as recorded in `docs/S2_BLOCKING_DECISIONS.md` and the canonical S2 contract.
