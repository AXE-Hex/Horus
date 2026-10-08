# HORUS ENGINEERING CONSTITUTION

This file defines the mandatory engineering rules for every AI coding agent, Codex session, developer, refactor, feature implementation, bug fix, database change, UI modification, and architectural change performed inside the Horus repository.

These rules are the repository's default engineering contract. Follow them together with applicable system/developer instructions and the user's requested scope. Higher-priority instructions take precedence; user instructions may override project defaults where allowed, but never bypass security, privacy, or platform requirements.

---

# 1. PRIMARY OBJECTIVE

Horus is a production-grade university platform.

All changes must prioritize:

1. Correctness
2. Security
3. Data integrity
4. Maintainability
5. Clear architecture
6. Testability
7. Performance
8. Accessibility
9. Consistent UX
10. Long-term scalability

Never optimize for speed of implementation at the expense of architecture, security, or maintainability.

---

# 2. AGENT OPERATING RULES

Before modifying anything (BEFORE):

1. Read this `AGENTS.md`.
2. Inspect the relevant existing files.
3. Understand the current architecture.
4. Trace affected dependencies.
5. Inspect relevant Supabase migrations and database contracts when data is involved.
6. Check existing models, repositories, providers/controllers, routes, localization, and tests.
7. Determine the blast radius of the requested change.

Do not blindly edit files based only on filenames.

Do not assume database columns, relationships, permissions, or API contracts.

Verify them from the repository.

## Required task flow

Before implementation, walk this sequence and record the answers in the work plan or task notes when the change is substantial:

```text
New request
  → Read AGENTS.md and inspect repository state
  → Identify the owning product domain
  → Confirm the architecture and migration scope allowed for this request
  → Read and follow the canonical Design System
  → Check permissions, authorization, privacy, and security boundaries
  → Check whether the work touches S1, S2, or S3 contracts
  → Trace the real data source and current backend path
  → Plan Compact/Mobile, Medium/Tablet, and Expanded/Desktop behavior
  → Check RTL/LTR and mixed-language content
  → Check Light/Dark and system theme behavior
  → Check accessibility and performance
  → Identify focused tests and regression coverage
  → Implement within the approved scope
  → Run the requested validation and report actual results
```

Required decisions:

1. **Repository and request:** inspect `git status`, branch, and current changes before editing. Preserve unrelated user work. Read existing project guidance before changing it.
2. **Domain:** assign the change to Feed, Messages, Courses, University, Profile / More, Auth/System, or shared infrastructure using the current information architecture. If ownership is unclear, inspect the authoritative architecture documents; do not decide from a filename alone.
3. **Allowed architecture:** reuse the existing domain, router, shell, state management, and data boundaries. Follow `REUSE → EXTEND → CREATE`. Do not add a primary domain, parallel shell, role-specific product, or cross-domain behavior without explicit architectural authorization.
4. **Design System:** use `docs/DESIGN_SYSTEM.md`, existing DS1 tokens, and shared components. Do not create feature-specific themes or token systems. Preserve approved visual identity and architecture.
5. **Security:** trace route guards, permissions, scope, backend authorization, RLS/RPC, sensitive data, and identity switching affected by the change. UI visibility is not authorization. Keep backend authorization authoritative and fail closed for protected operations.
6. **S1/S2/S3:** identify affected phase contracts before editing. Preserve completed S1 semantics. S2 and S3 are not authorized by implication; implement their business rules only when the user explicitly starts that phase. Keep future/debt states truthful.
7. **Real data:** trace UI → state/controller/provider → repository/service → backend. Use the established real source. Do not invent runtime values or report success before the backend confirms it. Do not change schema or production data without explicit authorization and the required safety process.
8. **Responsive behavior:** account for Compact phone, Medium tablet, and Expanded desktop/web using the existing responsive primitives. Prevent overflow, excessive stretching, and competing navigation.
9. **Direction and language:** preserve localization and verify Arabic RTL, English LTR, and mixed-direction backend content as relevant. Use directional layout APIs and localized UI copy.
10. **Theme:** preserve System as the default and support Light and Dark with semantic theme tokens. Keep intentional media/artwork treatment intact.
11. **Accessibility and performance:** consider semantics, focus/keyboard use, target size, text scaling, contrast, reduced motion, lazy rendering, rebuild scope, image cost, and expensive effects where relevant.
12. **Tests:** identify tests for changed behavior plus the affected security, phase, and domain regressions. Add focused coverage where the task requests implementation/verification and repository conventions support it; do not claim widget tests are runtime E2E.
13. **Implementation:** make the smallest cohesive change that satisfies the request. Do not alter unrelated behavior or silently retire working functionality.
14. **Validation:** run the validations required by the task and feasible for the environment. Report each command's actual result, unrun checks, and remaining limitations; never infer a pass.

If a required database/schema change is discovered where the task forbids it, stop before modifying the database, document the blocker and security/migration impact, and continue only with independent safe work.

## Impact levels and proportional validation

Assign the highest applicable level before implementation. Validation may be expanded when evidence or risk requires it, but must not be reduced below the relevant level:

| Level | Scope | Minimum validation |
|---|---|---|
| **LEVEL 0 — documentation** | Markdown, governance, or evidence only; no executable source changes. | Review the rendered text/diff, validate generated JSON/YAML when present, run `git diff --check`; no application suite is required unless the document defines executable configuration. |
| **LEVEL 1 — local UI** | A screen/component change with no route, data, permission, or business-rule changes. | Format changed Dart, `dart analyze`, `dart run custom_lint`, focused widget tests, and relevant theme/direction/size coverage; run a platform build when the target or build wiring is affected. |
| **LEVEL 2 — domain/navigation** | Domain behavior, route mapping, state flow, or cross-screen interaction. | Level 1 checks plus focused domain/navigation tests, affected domain regression tests, route/back/deep-link checks, and builds for affected targets. |
| **LEVEL 3 — auth/security/data flow** | Authentication, authorization, scope, sensitive data, or repository/backend path. | Level 2 checks plus focused AuthState/RBAC/route/RLS tests, authorized and denied cases, identity-switch coverage where relevant, and local-only backend validation when applicable. Never use production as a test target. |
| **LEVEL 4 — DB/business invariant** | Schema, migration, transaction, RPC, RLS, or critical academic/financial/security invariant. | Level 3 checks plus migration replay/validation, local database/RLS tests, concurrency/invariant tests where relevant, and explicit review of data-loss and rollout risk. No production mutation without explicit authorization and approved procedure. |

## Stop conditions

Stop the dependent change and report the exact blocker when:

- an unauthorized or task-forbidden database/schema change is required;
- a requested implementation would weaken authorization, RLS, privacy, validation, or secret handling;
- production access or production data is unexpectedly required;
- a required backend/data contract is absent or ambiguous;
- a destructive migration or operation is required;
- unrelated user work could be overwritten or cannot be safely preserved;
- an unrelated task would require implementing S2/S3 business behavior;
- an approved product, security, or phase rule materially conflicts with current source and no authorized resolution exists.

Do not guess through a stop condition. Continue independent, safe work only when it does not depend on the blocker.

## During and after implementation

**DURING:** preserve the five-domain architecture, canonical Design System, working permissions/security, and S1/S2/S3 boundary; use source-backed data; keep copy localized; retain RTL/LTR, responsive, Light/Dark, accessibility, and performance behavior appropriate to the change; protect unrelated worktree state; add focused tests for changed behavior when warranted.

**AFTER:** format changed source; run `dart analyze`, `dart run custom_lint`, and focused tests proportional to impact; run affected regression suites and platform builds for higher-impact work; run `git diff --check`; review the complete diff and secret exposure; confirm only task files are staged; report checks not run and remaining debt honestly. For a documentation-only Level 0 task, do not run Flutter suites by default.

---

# 3. NEVER MAKE UNRELATED CHANGES

A task must remain scoped.

Do not:

- redesign unrelated screens;
- rename unrelated classes;
- move unrelated directories;
- change behavior outside the requested feature;
- rewrite working modules without a technical reason;
- perform opportunistic large refactors during a small fix.

If another problem is discovered, document it separately unless fixing it is required for the current task.

---

# 4. PRESERVE WORKING BEHAVIOR

Refactoring must preserve behavior unless behavior change is explicitly required.

When performing structural refactoring:

- do not change UI appearance;
- do not change navigation behavior;
- do not change database behavior;
- do not alter business rules;
- do not change user-visible copy;
- do not change permissions;
- do not silently remove functionality.

Structural refactoring and behavioral changes must be separate whenever reasonably possible.

---

# 5. FILE SIZE POLICY

Source files must remain focused and maintainable.

Target:

- Prefer files below 400 lines.
- 400–600 lines is acceptable only when the file remains cohesive.
- More than 600 lines requires refactoring unless there is a clear technical justification.

Do not split files mechanically only to satisfy line counts.

Split by responsibility.

Examples:

```text
feed/
├── feed_screen.dart
├── widgets/
│   ├── feed_header.dart
│   ├── post_list.dart
│   ├── feed_state.dart
│   └── create_post_entry.dart
├── controller/
├── state/
└── models/
```

A file must represent one clear responsibility.

Exceptions may include:

- generated files;
- localization-generated files;
- generated serialization code;
- database migration files where splitting would break migration integrity;
- highly declarative configuration where extraction would reduce clarity.

Never manually edit generated files unless the generation system explicitly requires it.

---

# 6. LARGE SCREEN POLICY

Large Flutter screens must not contain the entire feature implementation.

A screen should primarily coordinate layout and feature components.

Extract:

- reusable widgets;
- sections;
- dialogs;
- sheets;
- forms;
- controllers;
- state;
- formatters;
- validators;
- data transformations;
- business rules.

Avoid enormous private widget methods such as:

```dart
Widget _buildEverything(...)
```

Prefer dedicated widgets with clear inputs.

---

# 7. ARCHITECTURE RULE

Horus uses feature-oriented architecture.

New functionality must belong to the feature that owns it.

Do not create random global folders for feature-specific code.

Preferred conceptual structure:

```text
feature/
├── data/
│   ├── datasources/
│   ├── dto/
│   ├── repositories/
│   └── services/
│
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
│
└── presentation/
    ├── screens/
    ├── widgets/
    ├── state/
    └── controllers/
```

The exact structure may adapt to the existing codebase, but responsibilities must remain separated.

---

# 8. SHARED CODE RULE

Code belongs in shared/core packages only when it is genuinely reusable.

Do not move feature-specific logic into `core` merely to reduce duplication.

Shared code may include:

- networking;
- Supabase setup;
- authentication infrastructure;
- common error types;
- localization;
- reusable UI foundations;
- app-wide configuration;
- shared domain primitives;
- permissions infrastructure.

Feature-specific rules stay inside the feature.

---

# 9. FINAL HORUS PRODUCT ARCHITECTURE

Horus is one integrated application with exactly five primary product domains:

```text
Feed
Messages
Courses
University
Profile / More
```

Feed is the signed-in default destination when the identity has its route capability. The router resolves a different first permitted domain when Feed is unavailable, or a pending/access state when the identity has no usable grant. Roles and permissions change the capabilities, actions, and data scope available within these domains; they do not create separate student, professor, TA, control, or management applications.

Management is a capability within Courses for course-contextual work and within University for institution-wide operations. Personal identity, preferences, and security belong in Profile / More. No Dashboard, Admin, Control, Portal, or Management primary destination may be added. Compatibility redirects may remain only when documented and required for existing links. Do not reintroduce historical user/account administration UI; existing Auth, RBAC, account-state enforcement, and server-side security remain infrastructure.

The current primary destinations are defined by `HorusPrimaryDestination` in `lib/core/navigation/horus_primary_destination.dart`. GoRouter uses a stateful indexed shell, and `HorusRouterShell` derives nested-route selection from `route_domain_map.dart`. The adaptive `HorusAppShell` uses NavigationBar on Compact, NavigationRail on Medium, and the Horus sidebar on Expanded/Large. Read `docs/UI_A1_FINAL_INFORMATION_ARCHITECTURE.md`, `docs/DESIGN_SYSTEM.md`, `docs/ARCH1_ROUTE_DOMAIN_MAP.md`, and current ARCH reports before changing ownership or routes.

Course Workspace is one course-contextual surface. Its approved section inventory and current/future status are in `docs/ARCH5_COURSE_WORKSPACE_CONTRACT.md`; keep the stable course ID while switching workspace sections. University is service-first and organized as Academic, Academic Records, Finance, Directory, and permission-dependent Operations per `docs/ARCH6_UNIVERSITY_ARCHITECTURE.md`. Do not create role-specific variants or infer that a listed future/read surface is fully implemented.

Legacy dashboard paths remain guarded compatibility redirects: `/dashboard` and `/control` resolve to `/university`, `/professor-dashboard` resolves to `/courses`, and `/home` resolves to `/feed`. Preserve their existing guard behavior when changing redirects; they are not active destinations.

---

# 10. ONE PRODUCT — AUTHORITATIVE BACKEND

All five domains use the current authoritative backend and established contracts. They may share:

- Supabase Auth;
- database;
- domain contracts;
- common models;
- localization foundations;
- design primitives.

Shared infrastructure does not grant shared capabilities. Privileged operations remain independently authorized and scoped server-side; a single product shell does not weaken least privilege.

Authentication is managed through Supabase Auth and the centralized Riverpod `authControllerProvider`. `AuthState` resolves identity phases `initializing`, `signedOut`, `loadingIdentity`, `ready`, `noRole`, `inactive`, `banned`, `missingProfile`, and `failed`. Preserve their route/session behavior and identity clearing on account changes. The router applies `routeCapabilities` and auth-state guards for navigation; those client checks are not a substitute for backend authorization.

---

# 11. DATABASE IS A CONTRACT

Never guess the database schema.

Before writing or modifying code that interacts with Supabase:

1. inspect the relevant migration;
2. verify table names;
3. verify column names;
4. verify column types;
5. verify relationships;
6. verify nullable fields;
7. verify constraints;
8. verify RLS policies;
9. verify expected permissions.

Flutter models, repositories, database migrations, and RLS must agree.

Any mismatch must be corrected explicitly.

---

# 12. DATABASE CHANGES MUST USE MIGRATIONS

Never rely on undocumented manual database modifications.

All schema changes must be represented as versioned migrations.

Do not modify historical migrations that may already have been applied unless the task specifically concerns an unreleased clean schema.

Prefer creating a new migration.

Never use destructive reset commands against a remote or production database.

Never run:

```text
DROP DATABASE
```

or destructive equivalent against production.

Never wipe remote data to make migrations easier.

Use isolated local or explicitly designated test projects for development and validation. Do not use production data as a test fixture or run migrations, seed data, exploratory writes, or regression tests against production. Any exceptional production operation requires explicit authorization, a reviewed runbook, and the appropriate safeguards; it is not part of ordinary validation.

---

# 13. DATABASE SAFETY

Before performing destructive operations such as:

- DROP TABLE;
- DROP COLUMN;
- TRUNCATE;
- mass DELETE;
- destructive type conversion;
- constraint changes capable of deleting data;

first determine whether the operation can cause data loss.

Prefer safe migration patterns:

1. add new structure;
2. migrate data;
3. verify data;
4. switch application reads/writes;
5. remove obsolete structure later.

---

# 14. RLS IS MANDATORY

Client-side permissions are not security.

Every Supabase table exposed to client applications must have appropriate Row Level Security.

Do not solve authorization only with:

```dart
if (user.isAdmin)
```

The database must independently enforce access.

When a client-used table is introduced or modified, verify:

- RLS enabled;
- SELECT rules;
- INSERT rules;
- UPDATE rules;
- DELETE rules;
- ownership rules;
- role/permission rules.

---

# 15. RBAC SOURCE OF TRUTH

Horus must have one canonical authorization system.

Roles and permissions must not diverge across multiple independent representations.

The current canonical authorization records are:

```text
role_definitions
user_roles
permissions
role_permissions
```

Legacy role fields must not become a second security authority.

UI role information may be cached or denormalized for presentation, but security decisions must use the canonical authorization system. The app loads permission codes from these records into authenticated profile state; `RolePermission` codes drive client route/action capability checks while backend policies and RPCs remain authoritative.

---

# 16. PERMISSIONS OVER ROLE CHECKS

For sensitive operations use permissions declared by the current `RolePermission` contract, such as:

```text
RolePermission.manageCourses
RolePermission.manageSchedules
RolePermission.approveEnrollments
RolePermission.manageGrades
RolePermission.manageAttendance
RolePermission.manageEnrollments
RolePermission.adviseStudents
RolePermission.manageTAs
RolePermission.manageGroups
```

instead of hardcoding a role check such as:

```text
role == dean
```

Roles should grant permissions.

Features should depend on permissions whenever practical.

---

# 17. PRIVILEGED OPERATIONS

Never place Supabase `service_role` credentials inside:

- Flutter;
- Android;
- iOS;
- Web;
- Windows;
- Linux;
- macOS clients.

Privileged operations must use secure server-side execution such as:

- Supabase Edge Functions;
- trusted backend services;
- secure database functions with carefully controlled permissions.

Examples include:

- scoped schedule or enrollment operations;
- grade publication when implemented and authorized;
- trusted financial settlement or payment-state changes;
- other approved privileged academic operations.

Historical manual user/account administration UI is excluded from the Horus product. Do not add account deletion, manual role assignment, ban/unban, or user-administration screens under the guise of this server-side security rule.

---

# 18. AUTHENTICATION

Authentication logic must remain centralized.

Do not implement different independent authentication mechanisms for individual features.

Never expose secrets.

Never log:

- passwords;
- access tokens;
- refresh tokens;
- service keys;
- private credentials.

Development authentication shortcuts must never become production behavior.

---

# 19. MOCK DATA POLICY

Do not introduce fake production data.

Mocks are allowed only for:

- tests;
- isolated development fixtures;
- explicitly marked prototypes;
- development-only environments.

Mock authentication accounts and prototype content must be guarded against production use.

---

# 20. STRONG TYPING

Avoid unstructured `dynamic` and raw `Map<String, dynamic>` propagation through the application.

Database rows should be mapped into typed DTOs/models.

Domain code should operate on typed entities.

Prefer:

```text
Supabase response
        ↓
DTO
        ↓
Domain model
        ↓
UI state
```

Do not let database JSON structures leak throughout presentation code.

---

# 21. REPOSITORY RESPONSIBILITY

Repositories handle data operations.

They must not contain UI logic.

Widgets must not contain raw Supabase queries or RPC calls unless there is an exceptional documented reason. Prefer the feature's existing Riverpod provider/controller and repository/service boundary. The current known exception is the two documented Profile editing RPC calls described in the POST-ARCH debt report; do not extend the pattern.

Prefer:

```text
UI
↓
Riverpod Provider / Controller / State
↓
Feature Repository / Service
↓
Supabase / API
```

Use cases belong between state and repository where the feature already uses them or complexity warrants them; the current feature structure is not yet uniform. Profile editing retains two documented presentation-layer RPC calls in `lib/features/settings/presentation/screens/profile_editing_sections.dart`; do not spread this exception, and extract it only when the task can preserve behavior and test the boundary.

---

# 22. BUSINESS LOGIC

Business rules must not be embedded deeply inside UI widgets.

Examples:

- prerequisite validation;
- registration eligibility;
- GPA logic;
- payment eligibility;
- academic standing;
- permissions;
- enrollment limits.

These must live in testable application/domain layers.

---

# 23. STATE MANAGEMENT

Do not introduce a second state-management system casually.

Follow the currently approved project direction.

When migrating state-management architecture, migrate systematically feature by feature.

Do not create a permanent uncontrolled mixture of:

- Riverpod;
- BLoC;
- Provider;
- GetX;
- custom global state.

Any state-management migration must have an explicit plan.

---

# 24. UI CONSISTENCY

`docs/DESIGN_SYSTEM.md` is the exhaustive visual and interaction specification. Use the current DS1 implementation rather than creating parallel tokens or a feature-specific theme.

The enforceable design baseline is:

- Preserve HUE Deep Navy and controlled Horus Gold identity. Gold is an accent, not a warning/error color or the default for every action.
- Use `AppColors`, `HorusSemanticColors`, `AppSpacing`, `AppRadius`, `AppBorders`, `AppTextStyles` / Material `TextTheme`, `AppShadows`, `AppDurations`, `AppCurves`, `AppMotion`, and `AppTheme` from `lib/core/theme/` as appropriate.
- Keep Material 3 as the interaction foundation; extend `ThemeData`, `ColorScheme`, `TextTheme`, and component themes before replacing Material controls.
- Arabic uses Cairo and RTL layout; English uses Inter and LTR layout. Respect system text scaling and localized strings.
- Status must use semantic color plus text/icon/shape; do not rely on color alone.
- Reuse shared buttons, cards, fields, app bars, dialogs, sheets, states, and layout primitives. Apply `REUSE → EXTEND → CREATE`; generic shared components must not absorb feature business logic.
- Use the approved spacing, radius, border, and shadow tokens. Most cards need no shadow; avoid card-within-card nesting and arbitrary raw style values when a token fits.
- Light, Dark, and System theme behavior must use semantic theme roles. Do not hardcode a screen's foreground/background to one brightness.
- Keep glass/blur limited to DS1-approved identity or hero surfaces. Never add expensive blur to repeated/high-frequency list items; use restrained motion and honor reduced-motion/accessibility settings.
- Keep Feed content-first, Messages low-noise, Course Workspace contextual, University service/workflow-first, and Profile / More hierarchical. Digital ID remains the bounded premium identity surface.

Do not hardcode random:

- colors;
- font sizes;
- border radii;
- spacing;
- shadows;
- animation durations.

Reusable design tokens and components should be used.

Pages may have unique layouts while still using common design foundations.

---

# 25. RESPONSIVE DESIGN

Screens must not assume one device size.

Verify layouts for relevant form factors:

- phone;
- tablet;
- desktop;
- web.

Use `ResponsiveHelper.windowClassForWidth` and the current `HorusWindowClass` boundaries in `lib/core/utils/responsive_helper.dart`: Compact `<600`, Medium `600–1023`, Expanded `1024–1439`, Large `>=1440` logical pixels. These breakpoints are the current implementation contract; change them only through an approved shared responsive decision.

Avoid fixed dimensions where responsive constraints are more appropriate. Apply the same product identity across form factors: Compact uses safe-area-aware bottom navigation; Medium uses the navigation rail; Expanded uses the persistent Horus sidebar; Large may add the contextual/detail pane where the shell supports it. Domain layouts must adapt without competing primary navigation, excessive stretching, or a dashboard layout. Use readable max widths and responsive list/detail or table strategies where needed.

---

# 26. LOCALIZATION

User-visible text must use the localization system.

Do not hardcode interface strings into widgets unless explicitly exempted.

Current supported localization infrastructure must remain compatible with:

- Arabic;
- English;
- German;
- Chinese.

Arabic layouts must remain RTL-safe.

---

# 27. ACCESSIBILITY

Interactive controls must remain understandable and usable.

Where relevant:

- provide semantic labels;
- preserve readable contrast;
- support keyboard navigation on desktop/web;
- avoid tiny tap targets;
- handle text scaling;
- avoid conveying status only through color.

---

# 28. NAVIGATION

Routes must be intentional and permission-aware.

Sensitive routes should use deny-by-default principles.

Do not rely only on hiding navigation buttons.

A user manually navigating to a restricted route must still be denied.

Unknown sensitive routes must not automatically become accessible.

---

# 29. ERROR HANDLING

Do not silently swallow exceptions.

Avoid:

```dart
catch (_) {}
```

unless silence is explicitly intentional and documented.

Translate infrastructure failures into controlled application errors.

The UI should receive meaningful states such as:

```text
loading
success
empty
permissionDenied
validationError
networkError
serverError
```

instead of raw Supabase exceptions.

---

# 30. LOGGING

Logging should help debugging without leaking sensitive data.

Never log:

- tokens;
- passwords;
- private keys;
- full national IDs;
- payment credentials;
- sensitive personal records.

Development diagnostics should be disabled or reduced in release builds.

---

# 31. FINANCIAL DATA

Client applications must not be authoritative for payment completion.

A client must never be able to simply set:

```text
invoice.status = paid
```

Payment state must come from trusted backend verification or payment-provider events.

Financial operations require:

- authorization;
- validation;
- auditability;
- idempotency where relevant.

---

# 32. STORAGE

Supabase Storage buckets and policies must be defined and reproducible.

Do not depend on manually configured buckets that are absent from repository infrastructure.

When introducing storage:

- define bucket purpose;
- define ownership;
- define read policy;
- define upload policy;
- define delete policy;
- define size/type restrictions where appropriate.

---

# 33. REALTIME

Realtime subscriptions must have lifecycle management.

Always consider:

- unsubscribe/dispose;
- duplicate subscriptions;
- reconnect behavior;
- filtering;
- authorization;
- unnecessary bandwidth.

Do not subscribe entire large tables when a filtered stream is sufficient.

Add feature-data Realtime only when the feature's backend contract and migration report establish it. Supabase Auth/session events are not feature-data Realtime. Scope subscriptions, avoid duplicates, and preserve documented non-Realtime behavior rather than inventing it.

---

# 34. PERFORMANCE

Avoid premature optimization, but prevent obvious performance problems.

Watch for:

- unnecessary rebuilds;
- repeated database requests;
- N+1 queries;
- oversized realtime subscriptions;
- loading entire tables unnecessarily;
- unbounded lists;
- repeated expensive computations;
- large images without optimization.

Use pagination for potentially large datasets.

---

# 35. SECURITY-SENSITIVE DATA

Personally identifiable and sensitive information must receive special treatment.

Examples:

- national ID;
- phone;
- email;
- academic records;
- warnings;
- payment records;
- authentication information.

Do not expose full profile database rows as a public directory.

Create restricted views/RPCs when public subsets are needed.

---

# 36. TESTING REQUIREMENT

Every meaningful behavior change should include or update tests.

Prioritize tests for:

- authentication;
- permissions;
- route guards;
- registration;
- enrollment;
- grades;
- attendance;
- payments;
- repositories;
- RLS;
- database functions.

Bug fixes should receive regression tests whenever practical.

---

# 37. DATABASE TESTING

RLS and database authorization must be tested as different users.

At minimum consider:

```text
anonymous
student
professor
teaching assistant
department head
dean
registrar
administrator
```

Tests should verify both:

- allowed operations succeed;
- forbidden operations fail.

---

# 38. BUILD VALIDATION

After substantial Flutter changes, run the relevant available checks.

At minimum:

```bash
dart format --output=none --set-exit-if-changed .
dart analyze
dart run custom_lint
flutter test
```

When the affected platform requires it, also run an appropriate build.

Examples:

```bash
flutter build web
flutter build apk --debug
```

The latest U-POLISH closure report records 216/216 Flutter tests, with analyze and custom lint passing. Treat that as a historical baseline, not proof that later changes pass; rerun relevant checks.

Do not claim success if checks were not actually run.

If a check cannot be run, clearly report it.

---

# 39. DATABASE VALIDATION

After changing Supabase migrations or database behavior:

- validate migration syntax;
- run local migration/database tests where available;
- verify RLS;
- verify affected queries;
- ensure migration ordering is correct.

Never claim the database is valid solely because Dart compiles.

---

# 40. NO FALSE SUCCESS

Never report:

```text
completed
fixed
working
verified
```

unless the relevant change has actually been implemented and checked.

Use precise language.

Example:

```text
Implemented and verified with flutter analyze and 42 tests.
```

or:

```text
Implemented, but Android build was not run because the Android SDK is unavailable in this environment.
```

---

# 41. NO SECRET MODIFICATIONS

Do not:

- disable tests to obtain green status;
- delete failing tests without justification;
- weaken security checks;
- remove RLS to make queries work;
- bypass validation;
- suppress analyzer errors broadly;
- replace real functionality with mocks.

Fix the root problem.

---

# 42. COMMENTS

Comments should explain why, not restate obvious code.

Avoid excessive comments.

Document:

- non-obvious business constraints;
- security assumptions;
- architectural decisions;
- unusual workarounds.

---

# 43. NAMING

Names must communicate intent.

Avoid generic names such as:

```text
data
stuff
helper2
temp
newFile
managerThing
```

Prefer domain names.

Examples:

```text
EnrollmentRepository
GradePublishingService
StudentRegistrationState
RolePermissionResolver
```

---

# 44. DEAD CODE

Do not retain obsolete duplicate implementations indefinitely.

After a successful migration:

- remove unused imports;
- remove dead code;
- remove abandoned widgets;
- remove obsolete services;
- update documentation.

But never delete code merely because it appears unused without checking references and runtime usage.

---

# 45. DEPENDENCY POLICY

Do not add packages unnecessarily.

Before introducing a dependency:

1. determine whether current dependencies already solve the problem;
2. check maintenance and compatibility;
3. understand platform impact;
4. avoid packages for trivial utilities.

Large architectural dependencies require strong justification.

---

# 46. DOCUMENTATION

Major architecture changes must update relevant documentation.

Documentation must describe the current system, not an aspirational system that does not yet exist.

If implementation and README disagree, correct the documentation as part of the appropriate task.

---

# 47. GIT CHANGE DISCIPLINE

Keep changes logically grouped.

Avoid formatting the entire repository during an unrelated change.

Do not modify generated lockfiles or platform files unless the change actually requires it.

Review the final diff before considering work complete.

Inspect `git status` before and after work. Preserve unrelated user changes, stage only files in the approved task scope, and do not push unless the user explicitly requests it. Do not use destructive Git commands to clean or reset user work.

Use:

```bash
git diff --check
```

where appropriate.

---

# 48. REFACTORING LARGE FILES

When the task is specifically to split oversized files:

Do not redesign them.

Process each file as follows:

1. understand the file;
2. identify responsibilities;
3. extract cohesive widgets/classes;
4. preserve public API;
5. preserve state behavior;
6. preserve UI appearance;
7. format;
8. analyze;
9. test;
10. compare behavior;
11. continue to the next file.

Do not refactor all files simultaneously without intermediate verification.

---

# 49. CURRENT HIGH-PRIORITY LARGE FILES

The following existing files are known candidates for decomposition:

```text
feed_screen.dart
settings_screen.dart
digital_id_screen.dart
registration_screen.dart
profile_screen.dart
invoices_screen.dart
create_post_screen.dart
```

Exact current paths and sizes must be verified before modification.

Do not assume this list is exhaustive.

Search the repository for additional oversized source files.

---

# 50. DATABASE CONTRACT AUDIT AREAS

The following are historical areas to verify when a task touches them, not a statement that defects currently exist or authorization to change the database:

1. canonical roles and permissions;
2. profile privacy and update restrictions;
3. missing RLS policies;
4. Flutter ↔ SQL schema mismatches;
5. course prerequisite schema;
6. feed schema mismatches;
7. support ticket schema;
8. registration workflow policies;
9. grade write permissions;
10. attendance policies;
11. notification policies;
12. storage buckets and storage RLS;
13. trusted financial workflows;
14. typed repository contracts;
15. database authorization tests.

Do not attempt to hide these problems with client-side workarounds.

---

# 51. KNOWN CONTRACT RISKS

The repository has previously shown schema-contract inconsistencies.

Examples that must be verified before related work:

```text
courses.name vs courses.name_en/name_ar
courses.credits vs courses.credit_hours
course prerequisites
posts.department_id
post_comments.parent_id
shared_files.college_id
support_tickets
department/college name fields
```

Treat these as audit targets, not assumptions.

Check the current repository because they may have been corrected since this file was written.

---

# 52. USER DATA PROTECTION

Never expose sensitive profile fields merely because a user is authenticated.

Public or directory profile interfaces should return only intentionally public fields.

Authorization must distinguish between:

- self;
- public profile;
- teaching staff;
- academic administration;
- privileged administration.

---

# 53. PRIVILEGED OPERATIONS SECURITY

University Operations and any other privileged workflows must use least privilege.

An authorized user should receive only capabilities and data scope required by their permissions. Being able to access the Horus application or a domain does not grant unrestricted database access.

Every privileged action should be independently authorized.

Critical operations should create audit records.

---

# 54. AUDITABILITY

Important administrative and financial operations should produce audit events.

Examples:

- role changes;
- account suspension;
- grade publication;
- enrollment overrides;
- payment state changes;
- sensitive record changes.

Audit information should include appropriate actor, action, target, and timestamp without storing unnecessary secrets.

---

# 55. FUTURE PACKAGE BOUNDARIES

If a future, explicitly authorized architecture phase extracts packages, preserve the one-product, five-domain experience. A possible source organization is:

```text
horus/
├── packages/
│   ├── horus_core/
│   ├── horus_auth/
│   ├── horus_models/
│   ├── horus_api/
│   ├── horus_permissions/
│   ├── horus_design_system/
│   ├── horus_localization/
│   └── horus_utils/
│
├── supabase/
├── docs/
└── tooling/
```

This is a structural option only, not an approved migration plan. Do not split Horus into role-specific clients or migrate the repository to this structure casually. Any package extraction requires a dedicated, verified phase and must retain the five-domain product architecture.

---

# 56. DO NOT DUPLICATE DOMAIN LOGIC

Do not create parallel implementations of the same product capability for different roles. Keep business logic in its owning domain and expose permitted actions through the current permission and scope contracts. Extract genuinely generic infrastructure only when reuse improves clarity; do not move domain behavior into shared code merely to reduce duplication.

---

# 57. FROZEN S1 CONTRACT — COMPLETE

S1 is the completed registration and Schedule Builder phase. Preserve these business and security invariants in all later work:

- Registration has a minimum of 9 **credits**, not a minimum number of courses.
- Use server-authoritative cumulative GPA. GPA `< 2.00` allows at most 12 credits; GPA `>= 2.00` allows at most 18 credits. Exactly `2.00` therefore allows 18 credits.
- Registration priority uses configurable GPA tiers and a published, stable server snapshot. The client displays server-returned GPA/tier/window data and cannot choose or override those values.
- Recheck prerequisites, course status/availability, semester, duplicate enrollment, open window, cohort mapping, capacity, and schedule conflicts during server confirmation; client previews are not authoritative.
- Every selected course uses one logical semester-wide Main Group and Section. Do not mix cohorts, silently change cohorts, or auto-switch a student to another group/section.
- Capacity is reserved transactionally under the shared integrity lock. Confirmation writes the course registrations and semester lock atomically; any validation failure rolls back all writes.
- After confirmation, S1 has no student add/drop or Main Group/Section change operation. Do not add one as part of unrelated work.
- Timetable conflicts block confirmation. The overlap predicate is `new_start < existing_end AND new_end > existing_start`; end-to-start touching boundaries are allowed.
- Schedule Builder remains University → Operations → Scheduling. Dean scope is college-bound, Department Head scope department-bound, and Professor scope assigned-course-bound. The server RPC enforces scope, assignment, and conflict rules; clients cannot write student schedules.

Current project lifecycle status is `COMPLETE`. Preserve the evidence limitation in `docs/S1_REGISTRATION_CONTRACT.md`: deterministic local transaction/concurrency coverage passed, but the additional manual losing-client UI response for a synchronized last-seat race was not verified. Do not claim that specific runtime interaction was visually verified.

---

# 58. S2 CONTRACT — PHASED IMPLEMENTATION

S2-1 database foundation and S2-2 Professor/TA structure and mark entry are implemented. S2-3 Dean review/publication, S2-4 student results/Transcript, S2-5 GPA/Academic Progress, and S2-6 Action Plan remain `NOT_STARTED`. Do not implement a later phase during unrelated work; require explicit phase authorization and resolve that phase's blocking decisions first. The canonical detailed contract is `docs/S2_GRADES_TRANSCRIPT_GPA_SPEC.md`; implementation evidence is in the phase reports under `docs/`.

- Exactly one explicitly designated Lead Professor owns the shared grading structure for each canonical Course + Academic Term and controls structure edits and Submit/Resubmit. Other assigned Professors may enter marks only when explicitly authorized. TAs may enter only the revocable component subset granted by the Lead Professor after a legitimate teaching assignment is verified.
- Grade workflow: `Draft → Submit → Dean Review → Dean Publish`. A Dean may return work before publication. There is no Department Head approval step.
- All sections/subsections of a course-term share that one grading structure; each student's marks/results remain tied to the approved enrollment/attempt. Preserve per-attempt historical course/credit/display values and the immutable grading-policy version used.
- Use the approved 4.0 numeric baseline and continuous bands in `docs/S2_GRADES_TRANSCRIPT_GPA_SPEC.md`. Configuration is a University-global baseline with active College override/fallback for grade bands, GPA points, and final-exam ratio. Store/configure as versioned server-side business data; do not hardcode policy as Flutter authority.
- The final-exam minimum ratio is configurable and starts from baseline `0.40`. A final-exam score below the configured minimum yields `FR` under the approved S2 rules. Preserve no Parent academic access until a trusted parent/student relationship is modeled and verified server-side.
- `F`, `FR`, and `ABS` contribute 0 GPA points.
- Preserve every attempt in the transcript. After a retake, the latest attempt is the one counted by the approved S2 GPA rule; do not erase historical attempts.
- S2 adds authoritative Academic Progress semantics and an Academic Action Plan triggered by cumulative GPA `< 2.00`.
- Dean review/Return/Publish, student final results/Transcript, GPA, Academic Progress, and Action Plan remain future S2 phases. Current legacy read surfaces are not authoritative substitutes. S2D-06/07/08/09/10 remain blocking for their affected later phases as listed in the canonical specification.

---

# 59. FUTURE S3 CONTRACT — NOT STARTED

S3 is `NOT_STARTED`. Do not implement these rules during any unrelated task. Existing read-only attendance/exam surfaces do not authorize S3 mutation or scheduling workflows.

## Attendance

- The recorder is the instructor assigned to that session.
- Attendance status is `Present` or `Absent` only.
- Recording opens at session start and closes 15 minutes before session end; the server clock is authoritative.
- Cancelled sessions are excluded from the attendance denominator.
- The universal absence limit is 20%: exactly 20% is `At Limit`; greater than 20% is `Deprived` and results in `F` under S3.
- Continue to display the actual absence percentage. Do not hide it when the limit is crossed.

## Exams

- Types are Midterm, Final, Practical, and Oral.
- Professors prepare exam data collaboratively; department/dean scheduling is followed by Dean review and publish.
- An exam may use multiple rooms, but each student is assigned to one room.
- A room may be reused only by exams that do not overlap.
- Multiple exams on one day are allowed when they do not overlap.

Attendance timing, deprivation, exam planning, room allocation, publication, and conflict rules remain future S3 behavior until that phase is explicitly authorized.

---

# 60. CURRENT POST-ARCH DEBT SNAPSHOT

Use the latest ARCH, POST-ARCH, and U-POLISH reports for debt status; this snapshot is not a claim that the listed capabilities work:

- University visual status is `MINOR_DEBT` after U-POLISH closure, not `MAJOR_DEBT`. Registration and Schedule Builder retain bounded presentation debt; their S1 rules remain unchanged.
- S2-1 and S2-2 are implemented. S2-3 through S2-6 remain `NOT_STARTED`; S3 remains `NOT_STARTED`. Student final results/Transcript, GPA/Progress/Action Plan remain future S2; attendance enforcement and exam operations remain future S3.
- Feed retains documented search/filter/share and non-author-action debt; no Feed content Realtime is claimed.
- Messages retains unsupported attachment, search, presence, receipt, and course-association capabilities; forums remain read-only pending product semantics.
- Courses retains assignment, file open/download, course-chat, roster/scope, and manager limitations recorded by ARCH-5.
- University retains invoice payment/export, rating, specialization-project detail, and exam-map/calendar control debt recorded by the latest University reports.
- Profile / More retains profile-editing presentation RPC calls, session-revocation limitations, and non-authoritative Digital ID attributes.
- The latest global debt report records 9 source-audited placeholder-value/action surfaces (not synthetic data sets); retain their classifications and do not turn them into fake authoritative data.
- Screen-reader/device accessibility and runtime visual checks are not certified. Performance runtime profiling is not certified; report source/widget evidence separately from device/browser measurements.
- Existing S1 runtime evidence limitation remains as stated in §57.

Before changing any category, re-read `docs/POST_ARCH_FINAL_DEBT.md`, `docs/ARCH7_POST_MIGRATION_DEBT.md`, `docs/U_POLISH_REMAINING_DEBT.md`, and the latest relevant domain report. Keep this snapshot current when a substantial task changes debt status.

---

# 61. DEFINITION OF DONE

A task is not complete merely because code was written.

Before reporting completion:

- requested behavior exists;
- architecture remains coherent;
- no unrelated behavior was changed;
- formatting passes;
- analyzer passes where applicable;
- relevant tests pass;
- database validation passes when applicable;
- security implications were checked;
- no sensitive data was introduced;
- final diff was reviewed;
- documentation was updated when needed.

---

# 62. FINAL REPORT REQUIREMENT

After a substantial task, use this concise report structure. Fill in only facts established by the work; use `NOT RUN`, `NOT APPLICABLE`, `BLOCKED`, or `UNKNOWN` instead of implying success.

```text
STATUS:
Task:
Impact level: LEVEL 0 / 1 / 2 / 3 / 4
Branch:
HEAD before:
HEAD after:
What changed:
Architecture impact:
Design System status:
Security impact:
Database status:
Production status:
Tests:
Analyze:
Lint:
Builds:
Runtime verification level:
Known debt:
Commit:
Push:
```

For Level 0 documentation work, state that application tests/builds were not run when that is the case. Record database and production as unchanged/not accessed only when verified. Do not omit relevant remaining issues or confuse widget/source tests with runtime verification.

---

# 63. WHEN UNCERTAIN

Do not invent behavior.

Inspect the repository.

Prefer existing project conventions unless they violate this constitution or the explicit task.

When several valid implementations exist, choose the one with:

1. clearer ownership;
2. lower coupling;
3. stronger typing;
4. easier testing;
5. safer security boundaries;
6. lower long-term maintenance cost.

---

# 64. CORE PRINCIPLE

Every change must leave Horus easier to understand, safer to operate, and easier to extend than it was before.

Do not trade long-term project integrity for short-term convenience.

## Agent skills

For this repository, follow this priority: explicit current user instruction → this `AGENTS.md` → canonical Horus specifications → installed skill guidance. The installed skills operate under this contract and must preserve its security, architecture, phase, and data rules.

### Issue tracker

New skill-generated issue/spec workflow artifacts use local Markdown under `.scratch/<feature-slug>/`. Existing Horus contracts, decision packets, and project documentation in `docs/` remain canonical; link to them rather than copying or replacing them. See `docs/agents/issue-tracker.md`.

### Triage labels

Use `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, and `wontfix`. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context Horus app. Read this contract and the relevant canonical Horus docs under `docs/`; do not create parallel glossary or ADR governance. See `docs/agents/domain.md`.
