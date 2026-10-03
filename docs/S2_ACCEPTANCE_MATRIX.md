# S2 Acceptance Matrix

Each row is a future implementation acceptance gate. Widget tests do not count as runtime end-to-end evidence.

| Capability | Business acceptance | Security acceptance | Data acceptance | UI acceptance | Test acceptance | Runtime acceptance |
|---|---|---|---|---|---|---|
| Grade config | Exact approved bands/ratio active under approved scope and version | Only config owner changes it; server validates all ranges | Historical result resolves published version | Truthful current configuration/status | boundary/gap/overlap/permission tests | local/staging config and result smoke |
| Components | Maxima >0, <=100, total exactly100; custom course structure | Professor assignment scoped; TA cannot edit structure | Stable identities/version and correct course term | Course Workspace Grades, no dashboard | component sum/bounds/duplicate tests | authorized staff flow |
| Professor/TA marks | Marks within max, complete at submit | Professor course assignment; TA explicit component grant | Approved enrolled students only | Sending/errors/locked states honest | authorized/denied, concurrent edit, submit validation | local/staging mark entry |
| Workflow | DRAFT/SUBMITTED/RETURNED/PUBLISHED; no edit after publication | Dean college scope; actor-specific transitions | Audit once; publish immutable | Clear state and return/publish confirmation | allowed/illegal/duplicate/race tests | Dean/professor flow |
| Subject Result | Published result derivation matches approved special precedence | own student only; scoped staff as approved | Server-derived total/letter/points | No unpublished state or fake component maxima | RLS and result boundary tests | local published/unpublished access |
| Transcript | All attempts retained; latest only counts GPA after retake | own-only student history | immutable published history and attempt order | history vs GPA inclusion clear | multi-attempt F/FR/ABS cases | student sees own complete history |
| Semester/Cumulative GPA | Exact formula, repeat rule, precision and exclusions | server authority; student self; staff scope | persisted official result reproducible | null/no-credit state truthful | formula, boundaries, retake, S1 threshold tests | independently reconciled sample records |
| Academic Progress | Values from authoritative program requirements and academic data | own-only, staff scope as approved | required totals and course equivalence traceable | unknown sections never fabricated | completion/credit/status tests | representative real program data |
| Action Plan | GPA<2 trigger; advisor owner; closure at >=2; history remains | assigned advisee only; student read-only | plan/item lifecycle and actor audit | no fake plan; active/closed clear | threshold, advisor denial, closure/history tests | advisor/student local flow |
| S1 integration | 12 below 2.00, 18 at/above including exactly 2.00; stable snapshot | no client GPA authority | official semester_gpa source and snapshot linkage | registration uses server response | S1 full regression and transition tests | local registration after S2 GPA publish |

Full S2 acceptance requires every row to pass on production code without modifying approved S1 semantics. Runtime verification must use an authorized non-production environment; widget tests alone are not E2E evidence.
