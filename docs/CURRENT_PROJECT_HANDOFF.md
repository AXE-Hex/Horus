# HORUS — Current Project Handoff

Snapshot prepared from the current checkout on 2026-10-04. The branch is at S2-2 implementation with S2D-06 still awaiting the user's choice. Read this file together with `AGENTS.md`; the handoff does not supersede project contracts.

# 1. PROJECT GOAL

Horus is the HUE university platform being built to bring student, teaching-staff, and institutional workflows into one product: academic registration, course workspaces, institutional services and records, communication, and personal settings. The long-term goal is to complete these capabilities in safe, audited phases without splitting the product by role or weakening academic data integrity.

The approved product architecture is:

```text
HORUS
├── Feed
├── Messages
├── Courses
├── University
└── Profile / More
```

There is no Dashboard architecture and no separate Admin/Management primary domain. All roles use the same application shell; permissions and scope change the actions available inside it, not the user's product identity.

- **S1** is student registration and the University Schedule Builder. It is complete; its credit, priority, prerequisite, capacity, enrollment, and conflict rules are frozen.
- **S2** is grading and academic records: grade structure/entry, Dean review/publication, student results/Transcript, GPA/Academic Progress, and Academic Action Plan.
- **S3** is future attendance enforcement and institutional exam workflows.
- **Current active phase:** S2-D2, a documentation-only decision-resolution step. It asks the user to settle S2D-06 result precedence before any S2-3 Dean Review/Return/Publish implementation.

# 2. FAILED OR BLOCKED ATTEMPTS

## Retired dashboard product architecture

**Attempt:** Earlier role-specific Student, Professor, and Control dashboards and a legacy Home widget served as product entry points.

**Result:** REPLACED.

**Why:** The approved architecture requires one Horus shell and five primary domains; permissions determine capabilities inside those domains.

**What was learned:** Do not recreate dashboards or a sixth management/admin domain to expose staff work.

**Current resolution:** ARCH-7 removed dashboard source and active navigation. `/dashboard`, `/professor-dashboard`, `/control`, and `/home` remain guarded compatibility redirects. See `docs/ARCH7_MANAGEMENT_IMPLEMENTATION.md` and `docs/ARCH7_ROUTE_CLEANUP_REPORT.md`.

## U-POLISH first pass did not close University debt

**Attempt:** The first University polish pass addressed part of the high-debt surface set.

**Result:** INCOMPLETE; required a closure pass.

**Why:** Two of four major findings were fully fixed, and University remained `MAJOR_DEBT` after that pass.

**What was learned:** A file/style count is not evidence that migrated screens are consistent; directory/detail, academic, responsive, theme, and direction behavior needed separate review.

**Current resolution:** U-POLISH closure closed all four major findings and moved University to `MINOR_DEBT`; three medium findings remain bounded debt. Device visual certification remains blocked. See `docs/U_POLISH_CLOSURE_REPORT.md`.

## S1 last-seat race visual response not runtime-certified

**Attempt:** Manually verify the losing client's visible response in a synchronized last-seat registration race.

**Result:** BLOCKED / NOT VERIFIED.

**Why:** The local environment did not provide the required second live client/device interaction.

**What was learned:** This specific UX response is not proven by transaction tests alone.

**Current resolution:** Deterministic local transaction/concurrency tests passed (one winner, one `SectionFull`, final capacity 1/1); S1 remains `COMPLETE` with this exact runtime evidence limitation preserved in `docs/S1_REGISTRATION_CONTRACT.md` and `AGENTS.md`.

## S2 phase starts were gated by business decisions

**Attempt:** S2 specification and implementation were held until ambiguous grading and GPA rules were resolved.

**Result:** S2-SPEC completed with later decisions; S2-1 and S2-2 are now implemented. S2-3 remains BLOCKED.

**Why:** Grade precision, explicit ABS authority, and final-result precedence cannot safely be guessed in client or server code.

**What was learned:** Resolve the canonical decision IDs before implementing the affected phase. S2D-04 and S2D-05 were approved and S2-2 implements them. S2D-06 remains unanswered; S2-2 deliberately returns `RESULT_PRECEDENCE_REQUIRED` for overlapping `FR` and numeric `F` conditions.

**Current resolution:** The current decision packet `docs/S2_3_DECISION_PACKET.md` offers Option A and Option B and recommends A, but records the user answer as `PENDING`. Do not treat the recommendation as approval.

## S2-2 runtime device verification

**Attempt:** Run representative Lead/TA Grades flows on an Android device using local Supabase.

**Result:** BLOCKED.

**Why:** `adb devices` returned no attached device.

**What was learned:** Flutter widget tests, SQL/RLS tests, and platform builds do not certify device runtime, assistive technology, physical keyboard traversal, or real cohort performance.

**Current resolution:** Report device/runtime verification as `BLOCKED`; no production environment was used. See `docs/S2_2_TEST_REPORT.md` and `docs/S2_2_REMAINING_DEBT.md`.

# 3. CURRENT STATE

## Repository

- **Branch:** `feat/s1-student-registration`
- **HEAD:** `a60f5c31c19c86e7f7c1a845feab8bcce0ac21d8` — `feat(s2): implement grade structure and mark entry`
- **Push status:** No push is recorded for this work. The local branch has no upstream tracking ref, so remote publication is not established from this checkout.
- **Production accessed:** NO, per current S2-1/S2-2 test reports and implementation history.
- **Production database modified:** NO.
- **Commits:** S2-2 is committed. Current S2-D2 packet/ledger changes are uncommitted; this handoff will also be untracked. See Worktree inventory below.

## Major Phase Status

| Phase | Current status | Evidence / note |
|---|---|---|
| S1 | COMPLETE | Frozen registration/Schedule Builder contract; specific last-seat UI runtime observation remains unverified. |
| UI-A0C | COMPLETE | Forensic source audit and migration evidence. |
| UI-A1 | COMPLETE | Approved final information architecture and migration maps. |
| DS1 | COMPLETE | Canonical v2 specification: `docs/DESIGN_SYSTEM.md`. |
| ARCH-1 | COMPLETE | Unified app shell and navigation. |
| ARCH-2 | COMPLETE_WITH_DOCUMENTED_DEBT | Profile / More migration. |
| ARCH-3 | COMPLETE_WITH_DOCUMENTED_DEBT | Feed migration. |
| ARCH-4 | COMPLETE_WITH_DOCUMENTED_DEBT | Messages migration. |
| ARCH-5 | COMPLETE_WITH_DOCUMENTED_DEBT | Courses / Course Workspace migration. |
| ARCH-6 | COMPLETE_WITH_DOCUMENTED_DEBT | University migration. |
| ARCH-7 | COMPLETE_WITH_DOCUMENTED_DEBT | Management workflows assigned to Courses/University; dashboards removed. |
| POST-ARCH | COMPLETE_WITH_DOCUMENTED_DEBT | Global consistency and cleanup baseline. |
| U-POLISH | COMPLETE_WITH_DOCUMENTED_DEBT | University is `MINOR_DEBT`, not major debt. |
| MASTER AGENTS | COMPLETE | `AGENTS.md` is the permanent project execution contract. |
| S2-SPEC | COMPLETE_WITH_LATER_PHASE_DECISIONS | Canonical S2 contract exists; open phase gates remain. |
| S2-1 | COMPLETE | Database, authorization, policy configuration foundation. |
| S2-2 | COMPLETE_WITH_DOCUMENTED_DEBT | Teaching Grades through `SUBMITTED`; no Dean review/publication. |
| S2-3 | NOT_STARTED — BLOCKED | One user decision: S2D-06. |
| S2-4 | NOT_STARTED — BLOCKED | S2D-06 also blocks final student results/Transcript. |
| S2-5 | NOT_STARTED — BLOCKED | S2D-07, S2D-08, S2D-09. |
| S2-6 | NOT_STARTED — BLOCKED | S2D-10. |
| S3 | NOT_STARTED | Attendance enforcement and exam operations remain future work. |

## Current Active Work

**Current phase:** S2-D2, decision resolution for Dean Review / Return / Publish. This is documentation only; S2-3 implementation has not started.

**Already implemented:** S2-1 provides versioned global/College grading policies and shared Course + Term contexts. S2-2 implements Lead structure management, component marks, TA-granted mark entry, explicit audited Lead-only final ABS, exact decimal validation, teaching preview, and Lead Submit/Resubmit through `SUBMITTED`. Student unpublished grade reads remain denied.

**Not implemented:** S2-3 Dean queue/Return/Publish; S2-4 student Subject Result/Transcript; S2-5 GPA and Academic Progress; S2-6 Action Plan; all S3 workflows.

**Current decision — S2D-06:** Which code wins when result conditions overlap?

- **Option A (recommended, not approved):** `ABS → FR → F → normal letter grade`.
- **Option B:** `ABS → F → FR → normal letter grade`.
- **User approval:** NO; packet says `PENDING`.
- **S2-3 blockers:** 1 (S2D-06).
- **Other blockers:** S2-4: 1 (S2D-06); S2-5: 3 (S2D-07/08/09); S2-6: 1 (S2D-10).

The current S2D-05 model makes `ABS` and `FR` mutually exclusive for one attempt: ABS is an explicit absence with no final mark, while FR requires a numeric final mark for a final the student sat. Real overlap choices are ABS versus an otherwise-failing `F`, and FR versus numeric/deprivation `F`. The decision packet contains worked cases. Dean Publish must derive the result server-side from the context's pinned immutable policy version.

**Exact next safe action:** obtain an explicit user choice of Option A or Option B. Do not begin S2-3, alter the canonical S2 spec, or mark S2D-06 resolved until the user approves.

### Current documentation/source mismatches

- `docs/S2_IMPLEMENTATION_SEQUENCE.md` still lists S2D-04 and S2D-05 as S2-3/S2-4 gates. Those decisions were resolved in S2-D1. The current `docs/S2_BLOCKING_DECISIONS.md`, S2 canonical phase gate, and S2-2 reports show that only S2D-06 remains for S2-3/S2-4. Do not re-open D04/D05 based on that stale sequence row.
- `docs/S2_1_DATABASE_IMPLEMENTATION.md` and `docs/S2_1_TEST_REPORT.md` are historical S2-1 snapshots; they predate S2-2 and contain pre-D1 blocker/status language. Current S2-2 state and test totals are in the S2-2 reports and current blocker ledger.
- `docs/AGENTS_RULE_AUDIT.md` describes the pre-S2 implementation baseline. Its architecture/governance audit remains useful, but its then-current S2/S3 status is historical.

## Current Validation Baseline

Latest completed phase evidence is from S2-2 (`docs/S2_2_TEST_REPORT.md`):

| Check | Latest result |
|---|---|
| Flutter tests | 226/226 PASS (216 prior baseline + 10 S2-2 tests) |
| pgTAP / SQL suite | 479/479 PASS across 11 files, including S1, S2-1, and S2-2 |
| Fresh isolated local DB reset / migration replay | PASS |
| Local DB lint (`--fail-on-warning`) | PASS |
| `dart format --output=none --set-exit-if-changed .` | PASS |
| `dart analyze` | PASS |
| `dart run custom_lint` | PASS |
| Android Debug APK | PASS |
| Android Release APK | PASS |
| Android App Bundle | PASS |
| Web | PASS |
| Linux Debug | PASS |
| Linux Release | PASS |
| Device runtime | BLOCKED — no attached Android device |

The current S2-D2 documentation validation also passed decision-ID/count checks, JSON parsing of canonical S2 evidence, reference checks, credential-value scan, and `git diff --check`. No Flutter tests/builds are required for that documentation-only decision task.

# 4. ACTIVE FILES

## A. Current Worktree Files

There are no staged files. The following entries were present before creating this handoff; the handoff file itself becomes untracked as part of this task.

| Git state | Path | Relation to current decision | Preserve? |
|---|---|---|---|
| MODIFIED | `docs/S2_BLOCKING_DECISIONS.md` | Yes — adds factual S2D-06 detail; uncommitted from decision work. | YES |
| MODIFIED | `lib/core/auth/auth_provider.g.dart` | No — generated hash-only difference unrelated to S2-D2. | YES; do not stage for this work. |
| UNTRACKED | `docs/S2_3_DECISION_PACKET.md` | Yes — current S2D-06 options, recommendation, examples, answer pending. | YES |
| UNTRACKED | `docs/CURRENT_PROJECT_HANDOFF.md` | Yes — this handoff file. | YES |
| UNTRACKED | `assets/images/Logo.png` | No — unrelated user asset. | YES |
| UNTRACKED | `assets/images/Logo_dark_1.png` | No — unrelated user asset. | YES |
| UNTRACKED | `assets/images/Logo_light_1.png` | No — unrelated user asset. | YES |
| UNTRACKED | `docs/USER_ADMIN_SECTION_FORENSIC_INVENTORY.md` | No — unrelated forensic evidence. | YES |
| UNTRACKED | `docs/evidence/user_admin_inventory/actions.json` | No — unrelated forensic evidence. | YES |
| UNTRACKED | `docs/evidence/user_admin_inventory/backend_objects.json` | No — unrelated forensic evidence. | YES |
| UNTRACKED | `docs/evidence/user_admin_inventory/files.json` | No — unrelated forensic evidence. | YES |
| UNTRACKED | `flutter run.md` | No — unrelated run note. | YES |

Do not reset, clean, discard, or stage unrelated worktree changes.

## B. Current Phase Files

| Path | Purpose | Why it matters |
|---|---|---|
| `AGENTS.md` | Permanent project contract. | Read first in every session; defines safety, architecture, security, validation, and phase boundaries. |
| `docs/S2_3_DECISION_PACKET.md` | Current pending S2D-06 choice. | Contains the two viable policies, examples, implications, and recommended Option A. |
| `docs/S2_BLOCKING_DECISIONS.md` | Current decision graph and blocker counts. | S2-3/S2-4 remain blocked by D06; later counts are D07-D10. This file currently has uncommitted factual clarification. |
| `docs/S2_GRADES_TRANSCRIPT_GPA_SPEC.md` | Canonical detailed S2 business contract. | Result meanings, S2/S3 boundaries, publication, security, and open decision IDs. |
| `docs/S2_GRADE_WORKFLOW_STATE_MACHINE.md` | Canonical workflow transitions and editability. | Dean Return/Publish must conform; S2-2 ends at Submitted. |
| `docs/S2_SECURITY_AUTHORIZATION_PLAN.md` | S2 authorization contract. | Future Dean actions require explicit college scope and server enforcement. |
| `docs/S2_ACCEPTANCE_MATRIX.md` | Acceptance criteria by capability. | Use when implementing a later S2 phase. |
| `docs/S2_IMPLEMENTATION_SEQUENCE.md` | Phase sequencing. | Useful but its S2-3/S2-4 D04/D05 gate text is stale; follow the current blocker ledger and note above. |
| `docs/S2_2_IMPLEMENTATION.md` | What S2-2 actually delivered. | Establishes server path, actors, UI/save behavior, and explicit S2-3 deferrals. |
| `docs/S2_2_MARK_ENTRY_CONTRACT.md` | S2-2 mark/ABS/Submit details. | Confirms exact marks, NULL/zero/ABS, and current result preview behavior. |
| `docs/S2_2_SECURITY_REPORT.md` | Tested S2-2 authorization. | Lead/Professor/TA/student/Parent/Dean boundaries and device limitation. |
| `docs/S2_2_TEST_REPORT.md` | Latest validation. | 479 SQL assertions, 226 Flutter tests, builds, and blocked device runtime. |
| `docs/S2_2_REMAINING_DEBT.md` | Known S2-2/later-phase debt. | Keeps deferred decisions and runtime limitations explicit. |
| `docs/evidence/s2_spec/s2_contract.json` | Machine-readable S2 contract and blockers. | Authoritative structured decision graph: D06 blocks S2-3/S2-4; D07-D10 block later phases. |
| `supabase/migrations/20261003225939_s2_2_grade_entry.sql` | S2-2 backend implementation. | `private.s2_grade_context_preview` returns `RESULT_PRECEDENCE_REQUIRED`; do not alter until decision and phase authorization. |
| `supabase/tests/s2_2_grade_entry.test.sql` | S2-2 pgTAP coverage. | Protects mark, ABS, Submit, scope, and RLS behavior. |
| `lib/features/academic/presentation/screens/course_grades_screen.dart` | Grades workspace UI. | Current teaching-staff entry point inside Course Workspace; no student results. |
| `lib/features/academic/presentation/screens/course_workspace_screen.dart` | Course Workspace shell. | Owns the existing Grades destination. |
| `lib/features/academic/data/repositories/s2_grading_repository.dart` | S2-2 RPC access. | Critical writes pass through repository, not presentation-layer direct table writes. |
| `lib/features/academic/presentation/providers/s2_grading_provider.dart` | Grades state provider. | Current provider boundary for the screen. |
| `lib/features/academic/data/models/s2_grade_workspace.dart` | Grades workspace models. | Maps server workspace/preview data. |
| `test/features/academic/s2_grades_workspace_test.dart` | Grades widget tests. | Covers Lead/TA/students, statuses, widths, theme, and RTL behavior. |
| `test/core/router/route_guard_test.dart` | Course route permission coverage. | Preserves access by authorized staff capabilities. |

## C. Canonical Reference Files

### P0 — MUST READ

- `AGENTS.md`
- `docs/CURRENT_PROJECT_HANDOFF.md` (this snapshot; re-check Git before relying on it)
- `docs/S2_GRADES_TRANSCRIPT_GPA_SPEC.md`
- `docs/S2_BLOCKING_DECISIONS.md`
- `docs/S2_3_DECISION_PACKET.md`
- `docs/S2_GRADE_WORKFLOW_STATE_MACHINE.md`

### P1 — READ IF TOUCHING S2

- `docs/S2_SECURITY_AUTHORIZATION_PLAN.md`
- `docs/S2_ACCEPTANCE_MATRIX.md`
- `docs/S2_2_IMPLEMENTATION.md`
- `docs/S2_2_MARK_ENTRY_CONTRACT.md`
- `docs/S2_2_SECURITY_REPORT.md`
- `docs/S2_2_TEST_REPORT.md`
- `docs/S2_2_REMAINING_DEBT.md`
- `docs/evidence/s2_spec/s2_contract.json`
- S2-1/S2-2 migrations and matching `supabase/tests/s2_1_grading_foundation.test.sql` and `supabase/tests/s2_2_grade_entry.test.sql` files.

### P2 — HISTORICAL / SUPPORTING

- `docs/S2_1_DATABASE_IMPLEMENTATION.md` and `docs/S2_1_TEST_REPORT.md` — useful for S2-1 design, but predate S2-2 and later decision resolutions.
- `docs/S2_IMPLEMENTATION_SEQUENCE.md` — historical sequencing reference with stale D04/D05 gates for S2-3/S2-4.
- `docs/U_POLISH_CLOSURE_REPORT.md` — current University visual classification.
- `docs/AGENTS_RULE_AUDIT.md` — governance audit from before S2 implementation; use for architecture/source cross-checks, not current S2 status.
- ARCH and POST-ARCH implementation reports — history and domain-specific boundaries.

# 5. CHANGES MADE

## UI-A0C / UI-A1 / DS1 — source audit, architecture, and design foundation

**Phase / commits:** `580eb750c566983679ef50827ec60f23cd4172c8` forensic audit; `5cb64714bacaca9eb7fb20a0807576205a084f92` Design System v2; `3f924f01bd524d6f4e735e00b4c0617f430d50d6` token/theme implementation; UI-A1 architecture documented in `docs/UI_A1_FINAL_INFORMATION_ARCHITECTURE.md` and `docs/UI_A1_SCREEN_MIGRATION_MAP.md`.

**Changed:** Established the information architecture and canonical Design System with Horus semantic themes, typography, spacing, component, responsive, motion, RTL, and Light/Dark contracts.

**Important decisions:** `docs/DESIGN_SYSTEM.md` is authoritative; design fixes extend it instead of adding another system.

**Files / areas:** `docs/`, `lib/core/theme/`, `lib/shared/`.

**Validation:** See DS1/UI-A1 evidence. Later ARCH and U-POLISH suites validate the evolved shell.

## S1 — registration and Schedule Builder

**Phase / commits:** S1 implementation and closure reports are in `docs/S1_REGISTRATION_CONTRACT.md`, `docs/S1_PRIORITY_REGISTRATION_CONTRACT.md`, and `docs/S1_SCHEDULE_BUILDER_CONTRACT.md`; closure evidence includes `cee13575b276bc39ee142d8e6b5395267348dd9c`, `c0c91550f05f47641f81eaf3532a0836b073badd`, `0099470d56d29f39763c1cc6cd7b9a09272194d0`.

**Changed:** Student registration, group/section selection, transactional capacity/enrollment, priority snapshot, prerequisites, timetable conflict validation, and scoped Schedule Builder.

**Important decisions:** Minimum 9 credits; GPA `<2.00` maximum 12, `>=2.00` maximum 18; exactly 2.00 gets 18; credit totals not course count; server-authoritative policy and transaction; one logical Main Group + Section; no post-confirm edits; overlap rule allows touching endpoints.

**Files / areas:** enrollment repositories/domain/screens, academic Schedule Builder, S1 migrations and tests.

**Validation:** S1 closure reports local transactional and regression coverage PASS; one additional losing-client UI response was not manually runtime-certified.

## ARCH-1 through ARCH-7 — unified five-domain architecture

**Phase / commits:** shell `4f2c1d374eece722ec2e322fc972fa02369827f1`; Feed `30be0ad7bad1b5ebeb76ba594f016729549ba4d4`; Messages `f19a418ee22dce7366cb73c139e73649c06da45e`; Courses `e79798161990b34f64be9dd63876310f69f0fcd0`; University `dd969f79db1aee124ec8b21412462124be8ff646`; ARCH-7 `56d54c57530f8f904f2a6aa077b9a0914f89cc7c`.

**Changed:** One adaptive app shell and migrated domain entry points for Feed, Messages, Courses, University, and Profile / More. ARCH-7 moved scoped management tasks into Courses or University and removed Dashboard/Control/Professor Dashboard source.

**Important decisions:** No role-specific shell, Dashboard, or sixth domain. Legacy URLs are guarded redirects. User-account administration UI was not reintroduced.

**Files / areas:** `lib/core/navigation/`, `lib/core/router/`, the `lib/features/feed/`, `lib/features/messaging/`, `lib/features/academic/`, `lib/features/university/`, and `lib/features/profiles/` domains, `docs/ARCH1_APP_SHELL_IMPLEMENTATION.md`, `docs/ARCH5_COURSE_WORKSPACE_CONTRACT.md`, `docs/ARCH6_UNIVERSITY_ARCHITECTURE.md`, and `docs/ARCH7_MANAGEMENT_IMPLEMENTATION.md`.

**Validation:** ARCH reports document 59/59 screens, 274/274 actions, and 36/36 Dashboard capabilities reconciled; dashboard architecture absent.

## POST-ARCH and U-POLISH — consistency and University closure

**Phase / commits:** POST-ARCH `25d7b27b1781fc18a6d20671f69d8b141ea4e356`; U-POLISH closure `ff3bce9148d6a27ca20d3d7687e2a6e548ddda00` (University fixes include `13f62bb06a40e0c792d86075f67a52862981d801`).

**Changed:** Shared interaction/style cleanup and the University directory, academic-detail, finance, operations, forms, responsive, RTL/LTR, and theme closure pass.

**Important decisions:** No information architecture or Design System redesign; academic S2/S3 content remains truthful and does not fabricate values.

**Files / areas:** `lib/features/university/`, shared DS components, POST-ARCH/U-POLISH reports/evidence.

**Validation:** Latest U-POLISH closure is `COMPLETE_WITH_DOCUMENTED_DEBT`; University `MINOR_DEBT`, all four prior major findings closed; 216 Flutter tests and recorded builds passed at that historical point. Device runtime remains blocked.

## MASTER AGENTS — permanent project contract

**Phase / commit:** `96da25e79c8c02cc7ab1a58e9ef0561460be93a4`.

**Changed:** Updated root `AGENTS.md` to encode the five-domain architecture, workflow, impact levels, security/DB/phase boundaries, stop conditions, and standard completion report.

**Important decisions:** Root-only guidance; no nested AGENTS files; no dashboard/admin UI; preserve S1 and require explicit authorization for future S2/S3.

**Files / areas:** `AGENTS.md`, `docs/AGENTS_RULE_AUDIT.md`, `docs/evidence/agents/`.

**Validation:** Documentation/reference audit and JSON validation passed; no application source was changed in that phase.

## S2-SPEC and S2-D0/D1 — grading contract and resolved decisions

**Phase / commits:** canonical spec `92d8f961ee86cf0169102cf29c83d9e7c6ffadc3`; D0 decisions `590a20dabc0f12a76f78cd6946a8d72839c231a8`; D1 decisions `041e16315289d60385ede4ea36434da32f7e1a7f`.

**Changed:** Authored the current S2 specification, data-model/security plans, state machine, GPA/Action Plan specs, implementation sequence, and acceptance matrix.

**Important decisions:** S2D-01/02/03/11/12/13/14 resolved; S2D-04 = exact two-decimal marks/total, excess precision rejected; S2D-05 = explicit audited Lead-only final-exam ABS. S2D-06 remains result precedence; S2D-07/08/09 block GPA/progress; S2D-10 blocks Action Plan lifecycle.

**Files / areas:** the specific S2 contracts listed in Active Files below, `docs/evidence/s2_spec/s2_contract.json`, minimal S2 governance reference in `AGENTS.md`.

**Validation:** Decision and grade-scale machine evidence validated at specification/decision phases.

## S2-1 — database and authorization foundation

**Phase / commits:** migration `67fd179b23e88746e600630368416b8886d2067f`; test commit `fedc5cba89533a30d344e9981e1fc6376ba1bd5f`; report `0543867b092d45b90ad23849b611cb6c640cfdfb`.

**Changed:** Added versioned University-global/College grading policies, shared Course + Term grading contexts, explicit Lead assignment, TA component-grant foundation, historical attempt snapshots, and one result identity per attempt.

**Important decisions:** Forced RLS and denied direct client writes; parent and student draft access denied; policy/history references are server controlled.

**Files / schema:** `supabase/migrations/20261003192709_s2_1_grading_foundation.sql`, S2 policy/context/attempt/result entities and tests.

**Validation:** At S2-1 completion, fresh isolated reset, DB lint, and 387/387 pgTAP passed. This is historical; the latest combined suite after S2-2 is 479/479.

## S2-2 — Professor/TA structure and marks

**Phase / commit:** `a60f5c31c19c86e7f7c1a845feab8bcce0ac21d8`.

**Changed:** Added Course Workspace Grades teaching UI, server-controlled component/mark/TA grant/ABS operations, draft preview, and Lead Submit/Resubmit through `SUBMITTED`.

**Important decisions:** One shared course-term structure; exact NUMERIC two-decimal rules; NULL/zero/ABS remain distinct; TA access is exact-component and revocable; ABS is explicit, audited, Lead-only; no partial batch success; Submit validates the whole context atomically and locks it.

**Files / schema:** `supabase/migrations/20261003225939_s2_2_grade_entry.sql`, `supabase/tests/s2_2_grade_entry.test.sql`, `lib/features/academic/` S2 Grades model/repository/provider/screen and Course Workspace wiring; localized translations/generated localization; focused tests; the listed S2-2 reports and machine evidence and `docs/evidence/s2_2/`.

**Validation:** Fresh local DB replay/lint and 479/479 SQL assertions; 226/226 Flutter tests; analyze, custom lint, format, Android Debug/Release/AAB, Web, Linux Debug/Release PASS. Device runtime BLOCKED. No production access.

**Current D2 documentation work:** `docs/S2_3_DECISION_PACKET.md` recommends Option A but user has not selected A or B. `docs/S2_BLOCKING_DECISIONS.md` contains an uncommitted clarification. Neither change is committed; this handoff does not resolve the decision.

# DO NOT BREAK

- Keep exactly the five primary domains; do not restore Dashboard or create Admin/Management as a primary domain.
- Follow `AGENTS.md` before any change.
- Never put Supabase `service_role` credentials in Flutter or test/client assets.
- Do not test against production or modify production without explicit authorization and the approved process.
- Preserve frozen S1 registration and Schedule Builder rules.
- Do not invent or silently resolve S2/S3 decisions; S2D-06 is still unapproved.
- Do not add fake runtime data or claim future/read-only surfaces are implemented.
- RLS/RPC and server scope checks, not UI visibility, are the security authority.
- Preserve all unrelated modified/untracked worktree files; no destructive Git cleanup.
- Do not push unless explicitly requested.

# NEXT ACTION

1. **Current next task:** get the user's explicit S2D-06 selection and, if approved, update canonical decision/evidence docs with the chosen precedence.
2. **Prerequisite decision:** Option A (`ABS → FR → F → normal letter grade`, recommended) or Option B (`ABS → F → FR → normal letter grade`). Current user answer is pending. Do not implement S2-3 before it is approved.
3. **Read first:** `AGENTS.md`, `docs/S2_3_DECISION_PACKET.md`, `docs/S2_BLOCKING_DECISIONS.md`, `docs/S2_GRADES_TRANSCRIPT_GPA_SPEC.md`, `docs/S2_GRADE_WORKFLOW_STATE_MACHINE.md`, and `docs/S2_2_IMPLEMENTATION.md`.
4. **Do not start yet:** Dean Review/Return/Publish implementation, S2-4 student results/Transcript, S2-5 GPA/Progress, S2-6 Action Plan, or S3.

# HANDOFF SOURCES

- `AGENTS.md` (read in full).
- `git status --short --untracked-files=all`, branch, HEAD, `git status -sb`, branch tracking, and `git log -30 --oneline --decorate`.
- `docs/S2_GRADES_TRANSCRIPT_GPA_SPEC.md`, `docs/S2_BLOCKING_DECISIONS.md`, `docs/S2_3_DECISION_PACKET.md`, `docs/S2_GRADE_WORKFLOW_STATE_MACHINE.md`, and `docs/evidence/s2_spec/s2_contract.json`.
- `docs/S2_1_DATABASE_IMPLEMENTATION.md`, `docs/S2_1_TEST_REPORT.md`, and `docs/S2_1_SECURITY_REPORT.md` (treated as historical S2-1 snapshots).
- `docs/S2_2_IMPLEMENTATION.md`, `docs/S2_2_MARK_ENTRY_CONTRACT.md`, `docs/S2_2_SECURITY_REPORT.md`, `docs/S2_2_TEST_REPORT.md`, `docs/S2_2_REMAINING_DEBT.md`, and `docs/evidence/s2_2/`.
- S2-1/S2-2 migrations, S2-2 pgTAP tests, current Grades screen/repository/provider, and focused widget/route tests.
- `docs/U_POLISH_CLOSURE_REPORT.md`, `docs/AGENTS_RULE_AUDIT.md`, and the latest ARCH/POST-ARCH reports for architecture and debt history.
