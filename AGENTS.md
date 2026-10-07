# HORUS ENGINEERING CONSTITUTION

This file defines the mandatory engineering rules for every AI coding agent, Codex session, developer, refactor, feature implementation, bug fix, database change, UI modification, and architectural change performed inside the Horus repository.

These rules are not optional.

Every task must follow this document unless the user explicitly overrides a specific rule.

---

# 1. PRIMARY OBJECTIVE

Horus must be engineered toward production-grade quality.

Production-grade discipline does not mean unnecessary complexity. Changes must be proportional to the task: secure, correct, maintainable, and appropriately designed without introducing abstractions, infrastructure, or architectural complexity merely to appear production-grade.

All changes must prioritize:

1. Correctness
2. Security and privacy
3. Data integrity
4. Authorization correctness
5. Reliability
6. Maintainability
7. Clear architecture
8. Testability
9. User experience
10. Accessibility
11. Performance
12. Observability
13. Long-term scalability

When priorities conflict, correctness, security, privacy, authorization correctness, and data integrity take precedence over convenience, visual polish, or delivery speed.

Never optimize for implementation speed at the expense of security, privacy, data integrity, correctness, maintainability, or architectural integrity.

Do not introduce unnecessary abstractions, services, dependencies, layers, or infrastructure merely to make a change appear more sophisticated or production-grade.

---

# 2. AGENT OPERATING RULES

Use targeted context, not broad repository-wide inspection.

Before modifying anything:

1. Read this `AGENTS.md`.
2. Inspect the exact file or files requested by the task.
3. Inspect only directly related dependencies needed to understand the current execution path.
4. Identify the existing implementation pattern in the same feature or the nearest comparable implementation.
5. Preserve the current feature flow, coding style, naming, folder structure, state-management pattern, repository pattern, error-handling style, localization approach, and navigation conventions unless the task explicitly requires changing them.
6. When data is involved, inspect only the migrations, schema contracts, RLS policies, RPCs/views, storage policies, repositories, and models directly related to the affected data path.
7. Inspect only the tests directly related to the requested behavior unless failures show a wider impact.
8. Determine the minimum necessary blast radius before implementation.

Prefer the smallest context set that is sufficient to make the change safely and consistently.

Do not perform a full-project audit, broad file scan, or unrelated architecture review unless the task explicitly requires it or evidence from the affected code shows that the change has a wider dependency.

Before introducing a new pattern, abstraction, file, dependency, layer, service, or architectural concept, first determine whether the existing local implementation pattern can solve the task correctly.

Do not add unrelated functionality, refactors, cleanup, abstractions, files, dependencies, or architectural changes that were not required by the task.

Before editing, identify the current execution path of the affected feature and preserve that path unless the requested task explicitly requires changing it.

Expand the investigation scope only when necessary, such as when:
- a direct dependency requires it;
- a schema or contract mismatch is discovered;
- authorization, RLS, database schema, or migration behavior is affected;
- a relevant test failure proves a wider impact;
- the user explicitly requests architectural refactoring or broader review.

Do not blindly edit files based only on filenames.

Do not assume database columns, relationships, permissions, or API contracts.

Verify only the contracts that are relevant to the requested change.

This section may be refined later if repeated real project work shows a clearer, safer, or lower-context operating rule, but any refinement must preserve the principles of targeted context, local consistency, minimal scope, and protection against unrelated changes.

---

# 3. SCOPE BOUNDARY AND CHANGE DISCIPLINE

Every change must have a direct, explainable relationship to the requested task.

Each modified file must have a concrete reason to be part of the change.

Do not combine unrelated feature work, refactoring, cleanup, dependency upgrades, broad formatting, or architectural changes unless the user explicitly requests them together.

Do not perform opportunistic cleanup while working on an unrelated task.

If another issue is discovered:

- do not fix it automatically when it is not required for the current task;
- record it as a follow-up when it is worth surfacing;
- fix only the minimum necessary part when it directly blocks correct completion of the requested task.

Do not redesign, rename, move, restructure, or rewrite working code merely because another approach appears cleaner.

If a change cannot be directly justified by the requested task or by a blocking dependency of that task, it should not be included.

---

# 4. PRESERVE WORKING BEHAVIOR

Refactoring must preserve externally observable behavior and existing contracts unless the task explicitly requires a behavior change.

When performing structural refactoring:

- do not change UI appearance;
- do not change navigation behavior;
- do not change database behavior;
- do not alter business rules;
- do not change user-visible copy;
- do not change permissions;
- do not silently remove functionality;
- do not change public method signatures, provider contracts, repository outputs, route parameters, or model semantics unless explicitly required;
- preserve relevant state transitions, side effects, execution order, and request/write timing unless explicitly required to change.

Existing relevant tests should be treated as behavior contracts unless the requested task intentionally changes that behavior.

If behavior changes, do not describe the work as refactoring only. The behavior change must be explicit, intentional, and reflected in the relevant tests and documentation when applicable.

Structural refactoring and behavioral changes must remain separate whenever reasonably possible.

---

# 5. FILE SIZE POLICY

Prefer small, cohesive, maintainable source files, but optimize for clear responsibility boundaries rather than arbitrary line counts.

Line counts are review thresholds, not automatic refactoring triggers.

Guidelines:

- below 400 lines is generally comfortable when the file has a clear responsibility;
- 400–600 lines is acceptable when the file remains cohesive, understandable, and testable;
- more than 600 lines should trigger an architectural review, not an automatic split.

When reviewing a large file, evaluate whether:

- it has more than one meaningful responsibility;
- business logic is mixed into UI code;
- reusable sections can be extracted cleanly;
- validation, formatting, transformation, or state logic is mixed together;
- testing is difficult because responsibilities are coupled;
- navigation, lifecycle, or state behavior is becoming hard to follow;
- the file contains excessive private methods or repeated patterns.

Never split a cohesive file only to satisfy a line-count target.

Any extraction must create a meaningful responsibility boundary, not merely move lines into another file.

Do not expand a focused task into a large-file refactor solely because the touched file exceeds these guidelines.

Evaluate both:

- the complexity already present in the file; and
- the complexity introduced by the requested change.

Avoid making an already oversized file materially harder to maintain, but do not treat legacy file size as permission to broaden the scope of a focused task.

Split by responsibility when there is a clear technical reason.

Examples:

```text
screen/
├── student_dashboard_screen.dart
├── widgets/
│   ├── dashboard_header.dart
│   ├── upcoming_classes.dart
│   ├── attendance_summary.dart
│   └── quick_actions.dart
├── controller/
├── state/
└── models/
```

A file should represent one clear responsibility or one tightly cohesive concern.

Exceptions may include:

- generated files;
- localization-generated files;
- generated serialization code;
- generated API clients;
- code-generation output;
- machine-maintained files;
- database migration files where splitting would break migration integrity;
- highly declarative configuration where extraction would reduce clarity.

Never manually edit generated files unless the generation system explicitly requires it.

---

# 6. LARGE SCREEN POLICY

Large Flutter screens should coordinate feature sections, not own the entire feature implementation.

A screen should primarily:

- compose layout and feature sections;
- connect presentation state to the UI;
- pass clear inputs and callbacks;
- coordinate screen-level navigation and interaction.

Do not keep business rules, raw data access, DTO mapping, permission resolution, complex validation, or heavy data transformation inside screen widgets when those responsibilities belong elsewhere in the existing architecture.

Extract code when doing so improves at least one of:

- ownership clarity;
- readability;
- testability;
- reuse;
- state isolation;
- rebuild boundaries.

Do not extract code merely to reduce line count.

Avoid oversized private widget methods such as:

```dart
Widget _buildEverything(...)
```

Prefer dedicated widgets or sections with clear inputs when the extracted unit has a meaningful responsibility.

Do not perform fake refactors by moving a large screen into one equally large helper or `widgets.dart` file.

Do not over-fragment simple one-off UI into excessive tiny files when keeping it local is clearer.

Keep state ownership as close as practical to the behavior that uses it, while following the project's approved state-management pattern.

When performance matters, prefer smaller rebuild scopes and focused listeners, but do not introduce complexity for premature optimization.

Large-screen decomposition must preserve behavior, styling, navigation, state flow, and feature contracts unless the task explicitly requires changing them.

---

# 7. ARCHITECTURE RULE

Horus uses feature-oriented architecture.

Code should live with the feature that owns the behavior.

Prefer clear ownership over architectural ceremony.

Do not create random global folders for feature-specific code.

Feature boundaries are more important than making every feature folder look identical.

Use layers only when they provide real value. Do not create empty or ceremonial `data`, `domain`, `usecases`, `services`, or other layers solely to imitate a pattern.

Preferred conceptual structure when the feature complexity justifies it:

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

Dependency direction should remain clear:

```text
Presentation
    ↓
Application / Domain
    ↓
Repository Contract
    ↓
Data / Supabase
```

Presentation code must not depend directly on raw database implementation details when an existing repository/application boundary exists.

Data-layer code must not depend on presentation code.

Domain logic should remain independent from Flutter widgets and concrete Supabase implementation details whenever practical.

Cross-feature dependencies must use clear, minimal contracts rather than importing another feature's internal presentation or implementation details.

Features must not form circular dependencies.

Each feature should expose only the minimum contract required by other parts of the application.

Any architectural migration to a different pattern must be explicit, planned, and performed as a dedicated or clearly scoped migration rather than emerging accidentally during unrelated work.

The exact internal structure may adapt to the existing codebase, but ownership, dependency direction, and responsibility boundaries must remain clear.

---

# 8. SHARED CODE RULE

Code belongs in shared/core only when it represents genuinely shared behavior, contracts, or foundations.

Do not move feature-specific logic into `core` or `shared` merely to reduce duplication.

Similarity alone is not enough reason to create shared code.

Before extracting shared code, verify that the consumers share the same responsibility and contract rather than only similar syntax or UI structure.

When two features have similar code but different behavior, ownership, lifecycle, permissions, or future evolution, prefer keeping the implementations local.

Shared code may include:

- networking;
- Supabase setup;
- authentication infrastructure;
- common error types;
- localization foundations;
- reusable UI foundations;
- app-wide configuration;
- shared domain primitives;
- permissions infrastructure;
- stable cross-feature contracts.

Feature-specific business rules must stay inside the owning feature.

Avoid turning `core`, `shared`, `utils`, or `common` into catch-all directories for code with unclear ownership.

Do not generalize code prematurely. Prefer duplication over a bad abstraction when the shared contract is not yet clear.

When shared code is introduced, keep its public API minimal and avoid leaking feature-specific assumptions into it.

---

# 9. FUTURE MULTI-APPLICATION ARCHITECTURE

Horus is expected to evolve toward multiple clients:

```text
Horus Platform
├── Horus Campus
└── Horus Control
```

This is a strategic direction, not an instruction to split the repository during unrelated work.

The current application remains the authoritative implementation until the user explicitly requests a migration phase.

## Horus Campus

`Horus Campus` serves academic and day-to-day university users such as:

- students;
- professors;
- lecturers;
- teaching assistants;
- academic advisors.

Typical Campus-owned experiences include:

- courses and course workspaces;
- registration;
- grades and academic records;
- attendance;
- schedules;
- messaging;
- Digital ID;
- student-facing library services;
- scholarships and student services.

## Horus Control

`Horus Control` serves management and operational roles such as:

- rector;
- dean;
- department head;
- assistant department head;
- academic coordinator;
- registrar;
- finance;
- library administration;
- dormitory administration;
- security administration.

Typical Control-owned capabilities include:

- administrative workflows;
- user and role management;
- academic management;
- financial operations;
- library administration;
- operational dashboards;
- audit and system administration.

## Domain Ownership

Every capability should be classified as one of:

- Campus-owned;
- Control-owned;
- shared foundation;
- backend-only.

Examples:

```text
Messaging              -> Campus
Student registration   -> Campus
Role administration    -> Control
Payment settlement     -> Backend / Control
Authentication         -> Shared foundation
Permission contracts   -> Shared foundation
Audit infrastructure   -> Backend / Control
```

Shared does not mean unrestricted.

Shared packages should contain only genuinely shared contracts, primitives, and foundations.

Do not place administrative-only capabilities into packages shipped unnecessarily to Campus.

Application separation is not a security boundary by itself.

RLS, permissions, and trusted backend authorization must continue to enforce access independently of which client exposes a screen.

## No Premature Split

AI agents must not create `apps/campus`, `apps/control`, shared packages, duplicate clients, or a monorepo migration unless the user explicitly requests that migration phase.

Do not prepare for the split through speculative duplication or unrelated architectural changes.

## Migration Preconditions

A future split should begin only as an explicit migration task with:

1. defined domain boundaries;
2. dependency inventory;
3. shared-package ownership;
4. build and release strategy;
5. environment and configuration strategy;
6. migration order;
7. behavior and security validation;
8. rollback or recovery planning where appropriate.

Prefer incremental extraction with a working application at every stage rather than a single big-bang migration.

Share contracts deliberately; separate capabilities aggressively.

The future split must improve ownership, security, deployment independence, and maintainability. If a proposed split increases coupling, duplicates sensitive logic, or adds complexity without clear operational benefit, do not perform it.

---

# 10. ONE BACKEND — MULTIPLE CLIENTS

Horus Campus and Horus Control must use the same authoritative backend where appropriate.

They may share:

- Supabase Auth;
- database;
- domain contracts;
- common models;
- localization foundations;
- design primitives.

They must not share unrestricted administrative capabilities.

Administrative operations must remain protected server-side.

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

The long-term authorization source of truth is:

```text
role_definitions
user_roles
permissions
role_permissions
```

Legacy role fields must not become a second security authority.

UI role information may be cached or denormalized for presentation, but security decisions must use the canonical authorization system.

---

# 16. PERMISSIONS OVER ROLE CHECKS

For sensitive operations prefer permission checks such as:

```text
students.read
students.update
grades.publish
attendance.manage
courses.manage
finance.read
finance.manage
users.manage_roles
```

instead of hardcoding:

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

- deleting users;
- assigning privileged roles;
- banning users;
- financial settlement;
- changing payment status;
- administrative bulk actions.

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

Widgets must not contain raw Supabase queries unless there is an exceptional documented reason.

Prefer:

```text
UI
↓
Controller / State
↓
Use Case / Application Logic
↓
Repository
↓
Supabase / API
```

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

Use the shared design system.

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

Avoid fixed dimensions where responsive constraints are more appropriate.

Administrative dashboards should prioritize desktop and large-screen usability.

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
dart format .
flutter analyze
flutter test
```

When the affected platform requires it, also run an appropriate build.

Examples:

```bash
flutter build web
flutter build apk --debug
```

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
professor_dashboard_screen.dart
student_dashboard_screen.dart
```

Exact current paths and sizes must be verified before modification.

Do not assume this list is exhaustive.

Search the repository for additional oversized source files.

---

# 50. CURRENT DATABASE REMEDIATION PRIORITIES

After structural cleanup, high-priority backend work includes:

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

# 53. ADMINISTRATION SECURITY

Horus Control must use least privilege.

An administrative user should receive only capabilities required by their permissions.

Being able to access the Control application does not automatically grant unrestricted database access.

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

# 55. FUTURE MONOREPO DIRECTION

When Horus is split into separate clients, the preferred direction is:

```text
horus/
├── apps/
│   ├── campus/
│   └── control/
│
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

Do not migrate to this structure casually during unrelated tasks.

The migration must be performed as a dedicated verified phase.

---

# 56. DO NOT DUPLICATE CAMPUS AND CONTROL LOGIC

When splitting applications:

Do not copy common source files into both apps.

Move genuinely shared functionality into packages.

However, do not put administrative-only functionality in packages shipped unnecessarily to Campus.

Maintain clear security and domain boundaries.

---

# 57. DEFINITION OF DONE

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

# 58. FINAL REPORT REQUIREMENT

After completing any substantial task, provide a concise engineering report containing:

## Completed
What was actually changed.

## Files Changed
Important files created, modified, moved, or deleted.

## Architecture
Any structural decisions made.

## Database
Migrations, policies, functions, tables, or contracts affected.

## Security
Security implications and authorization changes.

## Validation
Commands and tests actually executed, including results.

## Remaining Issues
Known relevant issues that were intentionally not included in the task.

Never hide failures or incomplete work.

---

# 59. WHEN UNCERTAIN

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

# 60. CORE PRINCIPLE

Every change must leave Horus easier to understand, safer to operate, and easier to extend than it was before.

Do not trade long-term project integrity for short-term convenience.