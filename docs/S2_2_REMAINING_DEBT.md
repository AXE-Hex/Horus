# S2-2 Remaining Debt

## Later S2 decisions and phase boundary

| Phase | Open decisions | Count | Status |
|---|---|---:|---|
| S2-3 | S2D-06 result precedence | 1 | Not implemented; blocks Dean Review/Return/Publish and final result visibility |
| S2-4 | S2D-06 result precedence | 1 | Not implemented; blocks student results/Transcript |
| S2-5 | S2D-07 GPA formula/precision; S2D-08 repeat identity/ordering; S2D-09 program requirements | 3 | Not implemented |
| S2-6 | S2D-10 Action Plan lifecycle | 1 | Not implemented |

## Operational and verification debt

- S2-1's database context and explicit Lead must be provisioned through its authorized backend path before a teaching user sees a configured Grades workspace. S2-2 does not add a separate context/Lead assignment screen.
- Course-level bulk save is atomic up to 500 mark cells per RPC. Larger dirty sets must be saved using per-student row actions; drafts remain in the editor when the global batch cap is exceeded. This avoids partial success but can require additional user actions in unusually large cohorts.
- Device runtime with local Supabase and real Lead/TA fixture identities was not available/verified. No production was used.
- Runtime assistive technology, physical keyboard traversal, and empirical large-cohort performance remain unverified. Source/widget checks and local SQL tests do not certify those runtime conditions.
- S2D-06 overlap is reported as `RESULT_PRECEDENCE_REQUIRED` in teaching preview. S2-2 does not choose ABS/FR/F precedence or expose a student final result.

S2-2 does not add fake data, GPA, final student results, Dean workflow, Action Plan, or S3 functionality.
