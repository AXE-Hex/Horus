# U-POLISH University Source Audit

## Baseline and method

- Branch: `feat/s1-student-registration`
- HEAD before source edits: `7db8980849687fcc47a139ff032871b891b55e5f`
- Product owner: existing University domain; UI-A1/ARCH-6 route and service hierarchy retained.
- Scope: the 22 University-owned UI-A1 screens plus the ARCH-6 University root, with their `part` files: 23 screen classes and 42 Dart files. The 11 University management migrations from ARCH-7 map to those already included workflow screens; Courses and Messages workflow files were excluded.
- Source review covers data presentation, states, themes, layouts, controls, interaction handlers, and current widget/regression tests. There is no attached Android device, so this is not runtime visual certification.
- Supabase source search confirms the sole presentation-layer Supabase RPC/storage file remains `lib/features/settings/presentation/screens/profile_editing_sections.dart` in Profile / More. No University UI calls Supabase directly. No Supabase/database access was used during this audit.

## Current reachable University surfaces

| Surface | Route | Source | Source audit |
|---|---|---|---|
| University root | `/university` | `university_home_screen.dart` | DS1 hierarchy and permission-filtered entries already in place; no major root defect found. |
| Academic Progress | `/progress` | `academic_progress_screen.dart` | Legacy fixed white/bright palette and custom glass/card hierarchy; requirement totals are future-S2 placeholders. |
| Degree Action Plan | `/action-plan` | `action_plan_screen.dart` | Fixed white/indigo/green palette; existing semantics remain S2-bounded. |
| Semester Timetable | `/schedule` | `daily_schedule_screen.dart` | Fixed highlights and local spacing; custom timeline/card treatment needs theme-aware status and constrained width. |
| Exam Schedule | `/exam-schedule` | `exam_schedule_screen.dart` + parts | Read-only surface; hardcoded palette and hierarchy, with exam operation semantics retained as future S3. |
| Grades / Results | `/grades` | `grades_screen.dart` | Fixed white/indigo treatment and custom cards; no S2 semantics may be inferred. |
| Schedule Builder | `/schedule-builder` | `schedule_builder_screen.dart` | S1 institutional workflow; large, dense, mostly custom form/list surface. Business logic is excluded from edits. |
| Specialization Projects | `/specialization-projects` | `specialization_projects_screen.dart` | Prior phase already fixed safe states and disabled the no-op Details action; legacy palette remains. |
| Subject Analysis | `/subject-result` | `subject_results_screen.dart` + parts | Multiple presentation variants use legacy color/font choices; current grading interpretation stays unchanged. |
| Transcript | `/transcript` | `transcript_screen.dart` | Fixed white/indigo and glass assumptions; existing transformation remains documented S2 debt. |
| Registration Review | `/advisor-approval` | `advisor_approval_screen.dart` | Management form/list uses fixed white text, indigo/purple selected filters, bespoke controls, and generic no-retry loading/error states. |
| Advisor Assignments | `/dean-assignment` | `dean_advisor_assignment_screen.dart` | Management search/filter/list uses fixed white/dark assumptions and local form styling; current scope and provider behavior are retained. |
| Invoices | `/invoices` | `invoices_screen.dart` + parts | Finance uses a green hero, hardcoded status colors, custom summary/card hierarchy, and mixed state primitives; payment/export debt remains visible. |
| Payment presentation | `/payment` | `payment_screen.dart` | Existing presentation only; fixed colors and legacy Glass widget family; no provider integration or payment semantics added. |
| College Portal | `/college-portal` | `college_portal_screen.dart` + parts | Dense legacy hero/stat/section presentation, fixed text colors, style switch branches; preserve actual directory fields and routes. |
| Academic Staff | `/academic-staff` | `academic_staff_screen.dart` | Local staff-card and college accent styling; theme-aware surfaces and readable staff metadata need consistency. |
| Departments | `/college-departments` | `college_departments_screen.dart` | Loading/retry state was normalized in POST-ARCH; card details still have bespoke style and widths. |
| College Details | `/college-details` | `college_details_screen.dart` + parts | College accent is valid, but multiple glass/mesh decorative panels and local style branches exceed DS1's restrained glass use. |
| Colleges | `/colleges-selection` | `colleges_screen.dart` | Legacy selection cards and custom colors; preserve static catalog vs backend directory distinction. |
| Department Details | `/department-detail` | `department_detail_screen.dart` | Large identity/hero panel with local typography, color and decorative painter; needs reduced decoration and responsive readable content. |
| Staff Profile | `/staff-rating-detail` | `staff_rating_detail_screen.dart` | Fixed styling and glass surfaces around real profile data; rating status/content remains as implemented. |
| Submit Rating | `/submit-rating` | `submit_rating_screen.dart` | Local form styling and English literal hint; submission remains intentionally disabled/documented product debt. |

## Findings recorded before implementation

| ID | Severity | Source/problem | DS1/UX issue | Safe correction |
|---|---|---|---|---|
| UP-01 | HIGH | Grades, transcript, progress, action plan, exam details, and directory identity screens use fixed white, indigo, green, or gray values in surfaces whose backgrounds are theme-driven. | Light/Dark contrast and status color drift; inconsistent with DS1 semantic palette. | Replace only presentation colors with `ColorScheme`/`HorusSemanticColors`; keep source values, labels, and all S2/S3 behavior unchanged. |
| UP-02 | HIGH | Advisor approval and assignment workflows use bespoke text fields, fixed light text, and gradient filter states. | Management views have inconsistent hierarchy and low contrast in Light mode; interaction target/selected state is not consistently semantic. | Use theme surfaces, Material/DS1 field and button treatment, and semantic status cues; preserve provider calls, filters, and scope. |
| UP-03 | HIGH | Invoice summary and invoice rows use emerald branding, multiple hardcoded semantic colors, and nested custom cards. | Finance looks like a separate portal style; success/warning/danger do not consistently use DS1 semantics. | Use Navy/neutral structural surfaces and semantic status extension; retain the existing summary values and disabled/incomplete actions. |
| UP-04 | HIGH | College and staff detail routes use repeated Glass widgets, large decorative hero artwork, custom fonts, and local palette branches. | Glass is overused beyond identity/hero use; reading content and metadata have uneven density. | Keep only a restrained college identity accent, use themed content surfaces and max widths, reduce decorative overlays without changing directory data. |
| UP-05 | MEDIUM | Advisor approval still uses a raw page spinner and a generic non-retry error; some Finance states are custom widgets rather than shared states. | Loading/error behavior varies across service routes and error recovery is weak. | Adopt shared states with safe localized copy and provider invalidation only where the current provider supports retry. |
| UP-06 | MEDIUM | Staff rating form, advisor actions, and schedule/registration management forms include local field/button decoration. | Labels, focus/error treatment, touch targets and action hierarchy vary. | Align touched forms with Material component themes / shared DS1 controls while preserving validators and actions. |
| UP-07 | MEDIUM | Several content routes lack explicit readable-width constraints or narrow-layout tests; management action rows and legacy college sections rely on hand-built rows. | Tablet/desktop may stretch reading surfaces; narrow widths can crowd actions. | Constrain reading content and add targeted breakpoint tests for representative root, finance, and operations surfaces. |
| UP-08 | MEDIUM | Genuine English UI literals remain in University forms and operation labels, including rating hints and Schedule Builder fields/actions. | Arabic/RTL UI can contain English chrome. | Localize only user-facing UI copy in the touched University workflows; do not translate IDs, course codes, URLs, or backend content. |
| UP-09 | LOW | Academic/detail screens repeat custom section/card headers and route-specific app-bar styling. | Visual hierarchy differs across routes, despite shared Material 3 and Horus tokens. | Prefer shared section headers and theme text roles during bounded screen edits; avoid a broad route rewrite. |

## Baseline measurements

The reproducible scope script is `docs/evidence/u_polish/measure_style_debt.py`. It derives the screen classes from ARCH-6 migration evidence, follows declared part files, and scans all 42 production Dart files, including the University root. Counts are lexical occurrences, not a quality score.

| Raw style pattern | Before U-POLISH |
|---|---:|
| `Color(0x...)` | 64 |
| `Colors.*` | 511 |
| `EdgeInsets(...)` | 188 |
| `BorderRadius...(...)` | 139 |
| `BoxShadow(...)` | 25 |
| `TextStyle(...)` | 23 |

The `Colors.*` / `TextStyle` counts are five / one below the historical ARCH-6 41-file totals because POST-ARCH had already corrected University-owned presentation surfaces. The measurement here includes the new root, so `EdgeInsets`, `BorderRadius` use the current 42-file scope.

## Boundaries

Registration and Schedule Builder may receive presentation-only corrections. No repository/provider behavior, eligibility, priority, capacity, Realtime, atomic confirmation, selection rule, conflict validation, authorization, or scope check may change. Academic records stay within current S2 debt; exam operations stay within current S3 debt. No direct Supabase UI boundary exists in this domain to extract.
