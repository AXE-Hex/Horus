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

## Required task flow — current Horus implementation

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

## Phase-source precedence

When a task touches S1, S2 or S3, consult the current canonical phase specification. The local-branch phase snapshot preserved in `docs/CODEX_LOCAL_PHASE_REFERENCE_20261008.md` is historical merge evidence, not a substitute for current code, approved product decisions, or verified tests. Do not treat the historical status statements as automatically current.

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

# 9. CURRENT APPLICATION AND FUTURE MULTI-APPLICATION ARCHITECTURE

## Current application architecture — five primary domains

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

## Future client separation (not authorized by this merge)

A separately authorized future program may evolve Horus toward multiple clients:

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

Horus Campus and Horus Control must consume one authoritative backend and one coherent set of business contracts.

Clients may expose different workflows, navigation, release cycles, and capabilities, but they must not create separate sources of truth for shared institutional state.

The backend is authoritative for:

- identity;
- authorization;
- academic state;
- financial state;
- shared institutional records;
- audit-sensitive operations.

Shared contracts may include:

- authentication/API contracts (future privileged identities may require an explicitly separate, trusted authentication boundary);
- database schema contracts;
- typed models/DTOs;
- permission vocabulary;
- localization foundations;
- stable API/RPC contracts;
- design primitives where appropriate.

Client separation is not a security boundary.

Security must remain enforced by RLS, permissions, trusted database functions, and secure server-side services.

Do not create client-specific forks of the same business rule or conflicting schema contracts for Campus and Control.

Backend changes that affect multiple clients must consider backward compatibility, migration order, and coordinated rollout when the contract changes.

Privileged capabilities must remain server-authorized even when exposed only in Horus Control.

Shared backend does not require identical UI, state-management structures, or identical user credential stores across clients. A future privileged Control client must honor the approved separate privileged identity/authentication boundary, if adopted by the canonical product specification; do not equate shared data with shared login authority.

## Current application auth and navigation contract

Authentication in the **current** integrated app is managed through Supabase Auth and centralized Riverpod `authControllerProvider`. Its state phases include `initializing`, `signedOut`, `loadingIdentity`, `ready`, `noRole`, `inactive`, `banned`, `missingProfile`, and `failed`. Preserve the established route/session behavior and identity clearing on account changes. Client `routeCapabilities` do not replace backend RLS/RPC authorization.

---

# 11. DATABASE IS A CONTRACT

The database schema and authorization model are executable contracts, not implementation details to guess from UI code.

Before changing code that reads or writes Supabase data, inspect only the directly relevant contract and verify:

1. table/view/RPC name;
2. column names and types;
3. nullability and defaults;
4. primary/foreign keys;
5. relationship direction;
6. constraints and enums;
7. RLS policies;
8. required permissions;
9. expected insert/update/delete behavior;
10. storage or function dependencies when relevant.

Flutter models, DTOs, repositories, database schema, RPCs, and RLS must agree on the same contract.

Do not infer a schema from old documentation, stale generated code, or UI assumptions when the migration/schema source can be verified.

When a mismatch is found, identify which side is authoritative and correct the mismatch explicitly.

Do not silently compensate for schema mistakes with fragile client-side mapping hacks.

Database contract checks must remain targeted to the affected data path unless evidence shows a wider inconsistency.

---

# 12. DATABASE CHANGES MUST USE MIGRATIONS

Every persistent schema or policy change must be reproducible through versioned repository-managed migrations.

Do not rely on undocumented manual changes in Supabase dashboards or direct production edits.

For released or remotely applied schemas:

- prefer a new forward migration;
- do not rewrite historical migrations merely to make local history look cleaner;
- preserve migration ordering;
- make the migration safe to apply once and easy to reason about.

Historical migrations may be edited only when the repository is explicitly treating the schema as unreleased/resettable and the task permits it.

Migration files should describe one coherent change whenever practical.

Never use destructive reset commands against remote or production databases.

Never wipe remote data to resolve migration problems.

Any required manual operational step must be documented explicitly and should be eliminated through automation when practical.

---

# 13. DATABASE SAFETY

Database changes must default to preserving user and institutional data.

Before any destructive or potentially lossy operation, determine:

- what data can be lost;
- who owns that data;
- whether the operation is reversible;
- whether a backup or verification step is required;
- whether dependent clients or constraints will break.

Destructive operations include, but are not limited to:

- DROP TABLE;
- DROP COLUMN;
- TRUNCATE;
- mass DELETE;
- destructive type conversion;
- enum contraction;
- constraint changes that may delete or invalidate rows;
- replacing populated structures without migration.

Prefer expand-and-contract migrations:

1. add new structure;
2. backfill or migrate data;
3. verify migrated data;
4. switch application reads/writes;
5. observe correctness;
6. remove obsolete structure in a later safe step.

When data loss is intentional, it must be explicit in the task and reported clearly.

Do not treat local success as proof that a destructive migration is safe for production data.

---

# 14. RLS IS MANDATORY

Client-side checks are UX controls, not authorization.

Every client-accessible Supabase table, view, storage path, or sensitive RPC must have an explicit server-enforced access model.

For affected client-accessible data, verify:

- RLS is enabled where applicable;
- SELECT behavior;
- INSERT behavior;
- UPDATE behavior;
- DELETE behavior;
- ownership scope;
- institutional scope;
- role/permission conditions;
- anonymous/guest behavior;
- privileged bypass paths;
- storage policies when files are involved.

Deny by default when access is ambiguous.

Do not broaden RLS simply to make a client query succeed.

Do not duplicate authorization only in Dart.

When a feature needs access not currently allowed by RLS, decide whether the correct fix is:

- a new scoped policy;
- a restricted view;
- a secure RPC/database function;
- a trusted backend operation;
- or no client access at all.

Every authorization change should include corresponding database tests where practical.

---

# 15. RBAC SOURCE OF TRUTH

Horus must maintain one canonical authorization model.

The canonical role/permission foundation is:

```text
role_definitions
user_roles
permissions
role_permissions
```

Legacy role fields, UI labels, cached role names, profile metadata, or route-local assumptions must not become independent security authorities.

Roles group permissions.

Permissions authorize capabilities.

Security-sensitive decisions should resolve from the canonical authorization model or trusted backend logic derived from it.

UI may cache or denormalize role information for presentation, but cached values must not override server-side authorization.

When legacy authorization representations exist, treat them as migration/compatibility concerns, not a second source of truth.

Any future authorization redesign must explicitly define migration from the canonical model rather than silently introducing a parallel system.

## Client implementation detail

The integrated app currently resolves `RolePermission` codes into authenticated profile state for route/action affordances; such cached client state is not the database authority.

---

# 16. PERMISSIONS OVER ROLE CHECKS

Authorize sensitive capabilities through permissions whenever practical.

Prefer capability checks such as:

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

instead of hardcoding role identity such as:

```text
role == dean
```

Roles should grant permissions; features should depend on the permissions they require.

Direct role checks are acceptable only when the role identity itself is the domain rule, not merely a shortcut for authorization.

Avoid permission logic scattered across widgets.

Use shared permission-resolution infrastructure and keep permission names stable, documented, and domain-oriented.

When adding a new permission:

- define its exact capability;
- avoid overlapping or vague names;
- wire it into the canonical RBAC model;
- update RLS/backend enforcement where relevant;
- test both allowed and denied behavior.

## Existing client permission examples

The current client-side permission vocabulary includes these `RolePermission` symbols (verify their current definitions before use):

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

---

# 17. PRIVILEGED OPERATIONS

Privileged credentials and privileged authority must never be shipped to client applications.

Never place Supabase `service_role` credentials or equivalent secrets inside Flutter, Android, iOS, Web, Windows, Linux, or macOS clients.

Privileged operations must execute through trusted server-side boundaries such as:

- Supabase Edge Functions;
- trusted backend services;
- carefully scoped SECURITY DEFINER/database functions;
- payment-provider webhooks;
- controlled administrative services.

Examples include:

- deleting or banning users;
- assigning privileged roles;
- financial settlement;
- changing authoritative payment status;
- bulk administrative actions;
- sensitive overrides;
- operations requiring auditability beyond normal client writes.

Server-side execution alone is not sufficient: the operation must still authenticate the caller, authorize the requested capability, validate inputs, and record audit context when appropriate.

Never expose a generic privileged endpoint that accepts arbitrary tables, SQL, roles, or unrestricted mutations.

Use least privilege for every trusted service.

## Scope of current client

The current integrated application does not gain a new manual user/role administration screen merely because the backend has privileged-operation primitives. Treat any such UI as an explicitly scoped product decision, not an implication of these engineering rules. This does not pre-authorize or prohibit the separately approved future Control architecture.

---

# 18. AUTHENTICATION

Authentication must remain centralized and consistent across the platform.

Features must not invent independent login/session mechanisms.

Use the approved authentication infrastructure for:

- sign-in/sign-out;
- session restoration;
- token refresh;
- password reset;
- identity state;
- auth-driven navigation.

Never expose, persist insecurely, print, or log:

- passwords;
- access tokens;
- refresh tokens;
- service keys;
- private credentials;
- authentication secrets.

Development shortcuts, debug accounts, local-domain exceptions, or bypasses must be explicitly environment-scoped and impossible to activate accidentally in production.

Authentication answers who the user is.

Authorization answers what the user may do.

Do not treat successful authentication as permission to access sensitive data.

Auth failures should produce controlled application states without leaking security-sensitive implementation details.

---

# 19. MOCK DATA POLICY

Production behavior must not depend on fake, placeholder, or fabricated data presented as real.

Mocks are allowed only for:

- automated tests;
- isolated development fixtures;
- story/demo environments clearly marked as non-production;
- explicitly approved prototypes.

Mock authentication, fake accounts, sample records, and prototype content must be guarded by environment or test boundaries.

Do not fall back silently from a failed real backend request to mock data.

Do not display decorative values that imply a real backend capability exists when it does not.

If a feature is not implemented, prefer an honest empty/unavailable state or hide the action according to product goals.

Test fixtures should be deterministic, minimal, and owned by tests rather than copied into production code paths.

---

# 20. STRONG TYPING

Typed boundaries are the default for application and domain code.

Avoid propagating unstructured `dynamic`, raw `Map<String, dynamic>`, or database JSON shapes through the application.

Preferred flow:

```text
Supabase / API response
        ↓
DTO / row mapper
        ↓
Domain model
        ↓
Typed state
        ↓
UI
```

Raw maps may exist briefly at external boundaries, but they should be converted as close to the repository/data boundary as practical.

Do not cast blindly to silence type errors.

Model nullability, enums, identifiers, and state variants explicitly when they carry domain meaning.

Prefer immutable typed models where practical.

Do not introduce excessive DTO/entity duplication when one well-defined type is sufficient; strong typing should reduce ambiguity, not create ceremonial layers.

When migrating legacy raw-map code, convert feature by feature and preserve behavior rather than attempting a repository-wide rewrite.

---

# 21. REPOSITORY RESPONSIBILITY

Repositories own data-access behavior and external data contracts.

Repositories may:

- query Supabase or external APIs;
- map transport/database rows into typed DTOs or domain models;
- coordinate data-source calls;
- normalize infrastructure errors into repository/application errors;
- perform data-layer caching when ownership is clear.

Repositories must not:

- contain Flutter UI code;
- own widget state;
- navigate routes;
- show dialogs/snackbars;
- format data purely for a specific screen;
- make presentation decisions.

Prefer the flow:

```text
UI
↓
State / Controller
↓
Application / Domain Logic
↓
Repository
↓
Supabase / API / Storage
```

Widgets must not issue raw Supabase queries when an existing repository boundary owns the data.

Do not create repositories that merely rename a single SDK call without adding a meaningful boundary, contract, mapping, or ownership benefit.

Repository APIs should be typed, intention-revealing, and feature-owned.

## Existing migration exception (verify before use)

Current code may have documented legacy presentation-layer Profile RPC calls in `lib/features/settings/presentation/screens/profile_editing_sections.dart`. Do not copy that exception into new features; verify its continued presence against the current branch before refactoring it. Use-case layers are optional when justified by complexity or the existing feature structure.

---

# 22. BUSINESS LOGIC

Business rules must live outside presentation widgets.

Examples include:

- prerequisite validation;
- registration eligibility;
- GPA calculation and interpretation;
- payment eligibility;
- academic standing;
- enrollment limits;
- permission-dependent actions;
- scheduling constraints;
- policy-driven status transitions.

Place business logic in the narrowest testable layer that owns the rule, such as:

- domain/application services;
- use cases when they add value;
- feature controllers/notifiers for orchestration;
- repositories only when the rule is inseparable from persistence/data access.

Do not duplicate the same business rule across screens.

Do not rely on UI visibility as enforcement for sensitive rules.

Keep pure calculations separate from I/O whenever practical so they can be tested deterministically.

When a rule is authoritative on the backend, the client may mirror it for UX but must not replace backend enforcement.

---

# 23. STATE MANAGEMENT

Riverpod is the approved application state-management system for Horus.

Use:

- `flutter_riverpod` for application and feature state;
- generated Riverpod APIs where they fit the existing local pattern;
- `hooks_riverpod` and `flutter_hooks` for concise widget-local lifecycle/state where they improve clarity.

Do not introduce BLoC, Provider, GetX, Signals, MobX, or another competing application state-management system without an explicit architectural decision.

Hooks are not a replacement for application state management.

Keep state ownership close to the feature or behavior that owns it.

Avoid:

- global providers for feature-local state;
- giant notifiers/controllers that own unrelated concerns;
- duplicating the same state in multiple providers;
- storing derived state when it can be computed safely;
- UI widgets mutating repository internals directly.

Prefer typed state that represents meaningful conditions explicitly.

Async state must expose clear loading, data, empty, and error behavior rather than relying on ad-hoc booleans.

State-management migrations must be performed feature by feature with behavior preservation and tests.

Do not rewrite working state architecture merely to adopt a newer pattern unless the migration has a concrete benefit.

---

# 24. UI CONSISTENCY

Use the shared design system as the default source for visual decisions.

Prefer existing:

- color tokens;
- typography;
- spacing;
- radii;
- shadows;
- motion values;
- reusable components;
- interaction states.

Do not hardcode arbitrary visual values when an existing token or component already represents the intended design.

A unique page layout is allowed; a unique visual language is not.

Before creating a new shared component, verify that an existing component cannot satisfy the need cleanly.

Before modifying a shared component, consider all current consumers and preserve behavior unless the task explicitly changes the contract.

Design-system exceptions must be intentional, local, and justified by a real product requirement rather than personal styling preference.

Avoid one-off styling that creates visual drift across features.

## DS1 visual and interaction implementation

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

Responsive behavior must be designed intentionally for the form factors a feature supports.

Do not assume a single screen width, aspect ratio, pointer type, or input method.

Consider where relevant:

- phone;
- tablet;
- desktop;
- web;
- portrait/landscape;
- mouse/keyboard;
- touch.

Prefer constraints, adaptive layouts, wrapping, flexible sizing, and breakpoints over fragile fixed dimensions.

Do not solve responsiveness with arbitrary per-device magic numbers.

Administrative and data-dense experiences should prioritize large-screen efficiency without making smaller supported layouts unusable.

Responsive changes must preserve information hierarchy and primary actions across form factors.

Test representative widths for the affected screen rather than attempting every possible device size.

When a platform/form factor is intentionally unsupported for a feature, document that limitation instead of pretending it is responsive.

## Existing adaptive shell and breakpoints

- phone;
- tablet;
- desktop;
- web.

Use `ResponsiveHelper.windowClassForWidth` and the current `HorusWindowClass` boundaries in `lib/core/utils/responsive_helper.dart`: Compact `<600`, Medium `600–1023`, Expanded `1024–1439`, Large `>=1440` logical pixels. These breakpoints are the current implementation contract; change them only through an approved shared responsive decision.

Avoid fixed dimensions where responsive constraints are more appropriate. Apply the same product identity across form factors: Compact uses safe-area-aware bottom navigation; Medium uses the navigation rail; Expanded uses the persistent Horus sidebar; Large may add the contextual/detail pane where the shell supports it. Domain layouts must adapt without competing primary navigation, excessive stretching, or a dashboard layout. Use readable max widths and responsive list/detail or table strategies where needed.

---

# 26. LOCALIZATION

All user-visible product text must use the localization system unless explicitly exempted for technical/debug-only output.

Use stable, descriptive localization keys.

Do not hardcode interface copy into widgets.

Do not rename or delete existing keys casually when they are already consumed; use a deliberate migration when key structure changes.

Layouts must tolerate:

- longer translated text;
- shorter translated text;
- pluralization;
- interpolation;
- different word order;
- RTL direction.

Arabic must remain RTL-safe.

The current localization infrastructure includes Arabic, English, German, and Chinese, but advertised language support must match actual translation completeness.

Translation catalogs should maintain key parity through automated validation where practical.

Do not manually edit generated localization output.

When adding product copy, update all required source translation files according to the project's current language-support policy.

---

# 27. ACCESSIBILITY

Accessibility is a delivery requirement, not optional polish.

Interactive UI should support, where applicable:

- semantic labels and meaningful control names;
- readable color contrast;
- logical focus order;
- visible focus states;
- keyboard navigation on desktop/web;
- appropriate touch target sizes;
- text scaling without broken layouts;
- screen-reader-friendly structure;
- status communication that does not rely on color alone;
- reduced-motion considerations for nonessential animation.

Every feature owns the accessibility quality of the UI it introduces.

Do not defer obvious accessibility defects to a hypothetical later cleanup phase.

For substantial UI changes, perform a targeted accessibility review of the affected flow and add automated coverage where practical.

Accessibility improvements should follow the existing design system rather than creating unrelated visual changes.

---

# 28. NAVIGATION

Navigation contracts must be intentional, stable, deep-link-safe where required, and permission-aware.

Routes should use stable identifiers or slugs rather than depending on transient in-memory objects when the destination can be reloaded independently.

Sensitive routes must follow deny-by-default authorization.

Do not rely on hiding navigation buttons as access control.

A user manually entering or restoring a restricted route must still be denied safely.

Route guards, backend authorization, and destination behavior must agree.

Avoid passing large mutable models or raw maps through route extras when the destination can load canonical data by ID.

When route contracts change:

- migrate callers;
- preserve compatibility when needed;
- update route-guard tests;
- update deep-link/restoration tests for important destinations.

Unknown or malformed sensitive routes must fail closed rather than becoming accessible accidentally.

---

# 29. ERROR HANDLING

Errors must be explicit, typed where practical, and meaningful to the layer receiving them.

Do not silently swallow exceptions unless silence is intentional, safe, and documented.

Avoid broad patterns such as:

```dart
catch (_) {}
```

Infrastructure errors should be translated before reaching presentation code.

UI state should distinguish meaningful outcomes such as:

```text
loading
success
empty
permissionDenied
validationError
networkError
serverError
notFound
conflict
```

Do not expose raw Supabase/PostgREST/internal exception text directly to end users when it leaks implementation detail or produces poor UX.

Preserve diagnostic context for developers without exposing sensitive data.

Retry only when the operation is safe to retry.

Do not convert every failure into a generic "Something went wrong" state when the application can provide a more useful and safe explanation.

Unexpected errors must remain observable through approved diagnostics rather than disappearing silently.

---

# 30. LOGGING

Logging must provide useful operational and development context without leaking sensitive data.

Never log:

- passwords;
- access or refresh tokens;
- service keys;
- private keys;
- full national IDs;
- payment credentials;
- sensitive personal or academic records;
- unrestricted raw profile/database rows.

Prefer structured, minimal context such as:

- operation name;
- feature/domain;
- safe identifiers when appropriate;
- error category;
- correlation/request identifiers when available.

Do not log entire request/response payloads by default.

Release builds should reduce development-only diagnostics and noisy logging.

Security-sensitive failures should be diagnosable without exposing secrets.

Avoid duplicate logging of the same error at every layer.

Logging is for observability and debugging, not a substitute for proper error handling or audit logs.

---

# 31. FINANCIAL DATA

Financial state is authoritative only when established by trusted backend verification.

Client applications may initiate, display, or request financial workflows, but they must never be able to declare payment completion or mutate authoritative settlement state directly.

A client must never be able to simply set:

```text
invoice.status = paid
```

Authoritative payment state must come from trusted sources such as:

- verified payment-provider webhooks;
- secure backend services;
- carefully scoped database functions;
- approved financial administration workflows.

Financial operations must provide:

- authentication;
- authorization;
- input validation;
- idempotency where applicable;
- auditability;
- replay/duplicate protection where relevant;
- clear failure and reconciliation behavior.

Do not trust client-provided totals, discounts, settlement state, or provider success flags without backend verification.

Separate user-visible payment UX from authoritative accounting state.

Financial records must preserve traceability for state changes and reversals.

---

# 32. STORAGE

Supabase Storage configuration is infrastructure and must be reproducible from the repository.

Do not depend on manually configured buckets or policies that are absent from migrations/infrastructure definitions.

For each bucket or storage workflow, define:

- purpose;
- ownership model;
- public/private status;
- read policy;
- upload policy;
- update/replace behavior;
- delete policy;
- path/naming convention;
- accepted MIME types;
- file-size limits;
- authorization scope.

Do not make a bucket public merely to simplify client access.

Prefer signed URLs or scoped access for private content.

Validate file type and size at trusted boundaries where appropriate.

Storage paths must not encode sensitive information unnecessarily.

Deleting database records and deleting associated storage objects must have a deliberate consistency strategy.

Do not assume storage RLS is equivalent to database RLS; verify storage policies explicitly.

---

# 33. REALTIME

Realtime subscriptions must be scoped, authorized, and lifecycle-safe.

Every subscription should define:

- exact data scope;
- filtering;
- authorization expectations;
- subscribe lifecycle;
- unsubscribe/dispose behavior;
- reconnect behavior;
- duplicate-subscription prevention;
- stale-state handling;
- bandwidth implications.

Do not subscribe to entire large tables when a narrower stream can satisfy the feature.

Do not create multiple listeners for the same logical data source unless intentional.

Realtime updates must not become an alternate authorization path; server-side access rules remain authoritative.

Handle reconnect and resubscribe behavior without duplicating messages or state.

When realtime is not required for UX, prefer normal fetch/cache flows rather than introducing persistent subscriptions.

Measure high-volume realtime usage before optimizing or expanding it.

## Current rollout discipline

Feature-data Realtime is added only when the relevant backend contract supports it. Auth/session events do not establish feature-data Realtime. Do not claim messaging or other domain Realtime exists merely because the backend has a Realtime foundation.

---

# 34. PERFORMANCE

Optimize for clear, bounded behavior before pursuing micro-optimizations.

Prevent obvious performance problems such as:

- unnecessary widget rebuilds;
- repeated identical database requests;
- N+1 query patterns;
- oversized realtime subscriptions;
- loading entire tables unnecessarily;
- unbounded lists;
- repeated expensive computations;
- unoptimized large images or media;
- redundant parsing/mapping;
- excessive provider invalidation.

Use pagination, lazy loading, caching, and targeted queries for potentially large datasets where appropriate.

Prefer reducing work over adding complex optimization layers.

Do not cache data without defining ownership, invalidation, and freshness expectations.

Performance changes must preserve correctness and data freshness requirements.

Profile or measure when performance is uncertain instead of guessing.

Do not broaden task scope into speculative optimization unless a concrete problem is observed or requested.

---

# 35. SECURITY-SENSITIVE DATA

Personally identifiable, academic, financial, and authentication-related data must follow least-exposure principles.

Sensitive examples include:

- national ID;
- phone;
- email;
- academic records;
- disciplinary/warning records;
- payment records;
- authentication/session information;
- privileged role assignments.

Do not expose complete profile rows merely because a user is authenticated.

Expose only the minimum fields required for the intended workflow.

For public or directory use cases, prefer restricted views, RPCs, or curated models containing intentionally public fields only.

Avoid copying sensitive records into logs, analytics, local preferences, route extras, or client caches without a justified need.

Mask or redact sensitive values when full visibility is unnecessary.

Client-side hiding is not data protection; the backend must enforce field/row access appropriately.

When uncertain whether data is public, treat it as private until the product contract explicitly says otherwise.

---

# 36. TESTING REQUIREMENT

Meaningful behavior changes should include focused tests proportional to risk.

Prioritize automated coverage for:

- authentication;
- authorization and permissions;
- route guards;
- registration and enrollment;
- grades and academic records;
- attendance;
- financial workflows;
- repositories;
- state-management behavior;
- database functions;
- RLS-sensitive flows.

Bug fixes should receive regression tests whenever practical so the defect does not silently return.

Do not add low-value tests that merely duplicate implementation details.

Prefer testing observable contracts, domain rules, state transitions, and security boundaries.

Keep tests deterministic and isolated from production services.

A small low-risk presentation-only change may not need a new test if existing coverage is sufficient, but do not use this as an excuse to skip tests for logic or security changes.

When testability is poor, treat that as an architectural signal rather than bypassing validation.

---

# 37. DATABASE TESTING

Database authorization must be tested from the perspective of different caller identities and permission sets.

At minimum, consider relevant actors such as:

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

Only test roles relevant to the affected contract; do not expand every small change into a full matrix unnecessarily.

Authorization tests should verify both:

- allowed operations succeed;
- forbidden operations fail.

Test relevant SELECT, INSERT, UPDATE, DELETE, RPC, and storage behaviors where applicable.

Include ownership and institutional-scope boundaries when those rules matter.

Do not validate RLS using service-role access and assume client policies are correct.

Security tests should target the real policy/function behavior rather than only checking policy existence.

---

# 38. BUILD VALIDATION

Validation must match the scope and risk of the change.

For substantial Flutter changes, run the relevant available checks, typically including:

```bash
dart format .
flutter analyze
flutter test
```

Run targeted tests first when they provide faster feedback, then broader validation when the task warrants it.

When platform-specific behavior is affected, run an appropriate build or platform check where the environment supports it.

Examples:

```bash
flutter build web
flutter build apk --debug
```

Do not run unrelated expensive builds merely for ceremony.

Do not claim a check passed unless it was actually executed successfully.

If a required validation step cannot run, report exactly what was not validated and why.

Generated-code projects should also verify code generation consistency when the affected change depends on generated output.

---

# 39. DATABASE VALIDATION

Database changes require database-specific validation.

After changing migrations, schema, RLS, database functions, storage policies, or backend data behavior, verify the relevant subset of:

- migration syntax;
- migration ordering;
- local apply/reset behavior where safe and available;
- database tests/pgTAP where present;
- RLS and permission behavior;
- affected queries;
- RPC/function behavior;
- constraints and data migration results;
- storage policies where applicable.

Do not claim database correctness solely because Flutter or Dart compiles.

Do not use production or remote destructive operations as a substitute for local validation.

When a migration includes backfill or transformation, verify resulting data assumptions explicitly.

If local Supabase validation is unavailable, state that limitation instead of presenting the database change as fully verified.

---

# 40. NO FALSE SUCCESS

Completion claims must match what was actually implemented and verified.

Never report:

```text
completed
fixed
working
verified
tested
production-ready
```

unless the statement is supported by the work performed.

Distinguish clearly between:

- implemented;
- statically checked;
- unit tested;
- integration tested;
- database validated;
- platform-built;
- manually verified;
- not verified.

Use precise statements such as:

```text
Implemented and verified with flutter analyze and 42 passing tests.
```

or:

```text
Implemented, but Android build was not run because the Android SDK is unavailable in this environment.
```

Do not imply end-to-end success from a narrower check.

Do not hide failed checks, skipped validation, or known blockers.

A successful commit or code edit is not evidence that the feature works.

---

# 41. INTEGRITY OF VALIDATION AND SAFEGUARDS

Do not weaken the project merely to obtain a passing result.

Never:

- disable tests to make CI green;
- delete failing tests without technical justification;
- weaken security checks;
- remove or bypass RLS to make queries succeed;
- bypass validation;
- suppress analyzer or lint errors broadly;
- replace real functionality with mocks in production code paths;
- hide failures instead of resolving or reporting them.

Fix the underlying issue whenever it is within the task scope.

If the root cause is outside the task scope, preserve the safeguard and report the blocker instead of bypassing it.

---

# 42. COMMENTS AND CODE EXPLANATION

Comments should explain intent, constraints, or non-obvious reasoning.

Do not use comments to restate obvious code.

Prefer self-explanatory names and structure over excessive commentary.

Use comments for:

- non-obvious business constraints;
- security assumptions;
- architectural boundaries;
- compatibility requirements;
- unusual workarounds;
- temporary constraints with a clear reason.

Do not leave stale comments that no longer match the implementation.

Do not use comments as a substitute for proper documentation when a decision affects multiple files or features.

---

# 43. NAMING

Names must communicate domain intent clearly.

Prefer names that describe:

- the owned concept;
- the action performed;
- the state represented;
- the responsibility of the type or function.

Avoid vague names such as:

```text
data
stuff
helper2
temp
newFile
managerThing
utils2
misc
```

Prefer domain-oriented names such as:

```text
EnrollmentRepository
GradePublishingService
StudentRegistrationState
RolePermissionResolver
```

Do not encode temporary implementation history into permanent names.

Follow the local naming conventions of the affected feature unless there is an explicit migration plan.

---

# 44. DEAD CODE AND OBSOLETE IMPLEMENTATIONS

Do not keep obsolete, duplicate, or superseded implementations indefinitely.

After a successful and verified migration, remove code that is no longer needed, including:

- unused imports;
- unreachable code;
- abandoned widgets;
- superseded services;
- duplicate implementations;
- obsolete compatibility layers whose migration is complete.

Never delete code merely because it appears unused.

Before removal, verify relevant references, generated usage, runtime registration, routing, reflection-like patterns, and configuration where applicable.

Dead-code cleanup must remain within task scope and must not become an unrelated refactor.

---

# 45. DEPENDENCY POLICY

Dependencies must be introduced deliberately.

Before adding a package:

1. confirm the problem cannot be solved cleanly with existing project dependencies or platform capabilities;
2. verify maintenance status and compatibility;
3. evaluate platform support;
4. understand security and transitive dependency impact;
5. avoid packages for trivial utilities;
6. verify licensing when relevant;
7. confirm the dependency fits the current architecture.

Do not add multiple libraries that solve the same core responsibility without an explicit architectural reason.

Pin or constrain dependency versions appropriately; avoid unconstrained dependencies when predictable builds matter.

Large architectural dependencies require a dedicated decision and migration plan.

Removing or replacing a dependency must preserve behavior and be validated across affected platforms.

---

# 46. DOCUMENTATION

Documentation must describe the current implemented system and its approved operating rules.

Do not present planned, hypothetical, partial, or retired behavior as if it already exists.

Architecture or contract changes must update the documentation that governs or explains them.

Use the correct document for the correct purpose:

- `AGENTS.md` defines how engineering work must be performed;
- `PROJECT_GOALS.md` defines product direction, feature decisions, priorities, and implementation intent;
- audit/backlog documents track discovered issues, temporary remediation items, and current work;
- README files describe the current project and usage at an appropriate level.

Do not place temporary defects, current bug lists, or implementation backlogs into this engineering constitution.

When implementation and documentation disagree, verify the current system and update the appropriate documentation rather than assuming the documentation is authoritative.

---

# 47. GIT CHANGE DISCIPLINE

Keep changes logically grouped and easy to review.

A commit or task should contain one coherent purpose whenever practical.

Do not:

- format the entire repository during an unrelated task;
- modify generated lockfiles without a dependency-related reason;
- touch platform files without a platform-related reason;
- include unrelated cleanup in the same change;
- overwrite unrelated user changes.

Review the final diff before considering work complete.

Use tools such as:

```bash
git diff --check
```

where appropriate.

The final diff should make it clear why each changed file belongs to the task.

## Local Git safety

Inspect `git status` before and after edits. Preserve unrelated user work; stage only authorized task files. Never push, force-push, reset hard, or clean away user changes without explicit approval and a verified safe plan.

---

# 48. REFACTORING LARGE FILES

When a task explicitly requires decomposition of a large file, refactor incrementally and preserve behavior.

For each file:

1. understand the current responsibility and execution flow;
2. identify meaningful responsibility boundaries;
3. extract cohesive widgets/classes/functions;
4. preserve public contracts;
5. preserve state behavior;
6. preserve UI appearance unless explicitly changing it;
7. preserve navigation and side effects;
8. format;
9. analyze;
10. run relevant tests;
11. compare behavior;
12. continue only after the current step is stable.

Do not split files mechanically by line count.

Do not refactor many unrelated large files simultaneously without intermediate verification.

Do not combine decomposition with redesign, behavior changes, or unrelated cleanup unless explicitly requested.

---

# 49. TEMPORARY WORK DOES NOT BELONG IN THE CONSTITUTION

This file must contain durable engineering rules, not temporary project problems.

Do not add:

- current bug lists;
- known broken screens;
- one-time migration tasks;
- temporary remediation priorities;
- oversized-file inventories;
- short-term cleanup targets;
- feature backlogs;
- release checklists tied to one milestone;
- issues that may become outdated after implementation.

Temporary work belongs in the appropriate product-goals, audit, backlog, issue-tracker, or task document.

If a temporary problem reveals a reusable engineering lesson, encode only the durable rule here and keep the specific problem elsewhere.

---

# 50. SEPARATION OF POLICY, PRODUCT DECISIONS, AND WORK ITEMS

Engineering policy, product direction, and current work must remain separate.

Use:

- `AGENTS.md` for durable engineering behavior and constraints;
- `PROJECT_GOALS.md` for product scope, feature decisions, priorities, and approved future direction;
- audit/backlog/task documents for current defects, remediation items, and implementation work.

AI agents must not interpret this constitution as a to-do list.

Rules in this file define how to think and execute when a task is assigned.

They do not authorize starting unrelated work merely because a rule mentions a domain, risk, or architectural concern.

When a rule conflicts with a temporary work item, preserve the engineering rule and resolve the work item within that constraint unless the user explicitly overrides the rule.

---

# 51. CONTRACT VERIFICATION BEFORE CHANGE

Known historical inconsistencies must never be treated as permanent assumptions.

Before changing a contract, verify the current implementation that directly governs it.

Relevant contracts may include:

- schema names and types;
- DTO/model fields;
- repository inputs and outputs;
- route parameters;
- permission names;
- localization keys;
- storage paths;
- RPC/function signatures;
- public feature APIs.

Do not copy historical bug lists into this constitution.

If a prior audit, TODO, or document reports a mismatch, verify whether it still exists before acting on it.

When a real mismatch is confirmed, fix or report it within task scope using the canonical source of truth for that contract.

---

# 52. USER DATA PROTECTION

Access to user data must follow least exposure and purpose limitation.

Authentication alone does not authorize access to sensitive profile or institutional data.

Interfaces must distinguish between scopes such as:

- self;
- intentionally public profile;
- teaching staff access;
- academic administration;
- privileged administration.

Expose only the fields required for the current workflow.

Public or directory experiences must use intentionally public data contracts rather than unrestricted profile rows.

Sensitive fields must not be copied unnecessarily into logs, analytics, route state, local preferences, or caches.

When the required visibility is unclear, default to private until the product contract explicitly defines otherwise.

---

# 53. ADMINISTRATION SECURITY

Administrative access must follow least privilege.

Access to Horus Control or an administrative screen does not imply unrestricted backend capability.

Every privileged action must be independently authorized according to the canonical permission model.

Administrative workflows should:

- validate actor permissions;
- validate target scope;
- validate requested state transitions;
- enforce server-side authorization;
- create audit context for critical actions.

Avoid broad “admin” bypasses when narrower permissions can express the required capability.

Administrative UI must reflect authorization state, but backend enforcement remains authoritative.

## Integrated application scope

For the current integrated app, University Operations is a permission-scoped capability; access to that domain is not a blanket grant. New manual account-administration surfaces require an explicit product task and trusted backend authority.

---

# 54. AUDITABILITY

Important privileged, financial, and sensitive state changes should produce auditable events.

Audit events should capture the minimum context needed to reconstruct what happened, such as:

- actor;
- action;
- target;
- timestamp;
- result/status;
- relevant request or correlation identifier where appropriate.

Do not store unnecessary secrets or sensitive payloads in audit records.

Audit logging must be tamper-resistant from ordinary client paths.

Examples of commonly auditable actions include role changes, account suspension, grade publication, enrollment overrides, payment state changes, and sensitive administrative updates.

Auditability must support accountability without becoming a duplicate copy of sensitive application data.

---

# 55. FUTURE REPOSITORY SPLIT AND MONOREPO MIGRATION

A future split into multiple applications or packages must be treated as an explicit migration program, not a routine refactor.

A possible target structure may include separate application and shared-package boundaries, but no exact folder layout is mandatory until the migration is approved.

Any migration must define:

- application boundaries;
- shared-package ownership;
- dependency direction;
- build and release strategy;
- environment/configuration strategy;
- migration order;
- validation checkpoints;
- rollback/recovery expectations where relevant.

Do not introduce speculative monorepo scaffolding during unrelated tasks.

Prefer incremental migration that keeps the current application working at every stage.

The target structure should emerge from verified ownership and dependency needs, not from a template copied in advance.

---

# 56. SHARED LOGIC ACROSS MULTIPLE CLIENTS

When multiple Horus clients exist, genuinely shared logic should be extracted deliberately rather than copied between applications.

Good candidates for shared packages include stable contracts and foundations such as:

- authentication primitives;
- permission primitives;
- shared models;
- API contracts;
- localization foundations;
- design-system foundations;
- reusable utilities with clear ownership.

Do not move client-specific or administrative-only capabilities into shared packages merely to reduce duplication.

Do not force similar-looking UI or workflows into one shared implementation when their behavior, security, or lifecycle differs.

Shared code must reduce duplication without weakening domain or security boundaries.

---

# 57. DEFINITION OF DONE

A task is complete only when the requested scope is implemented and the relevant verification has been performed.

Before reporting completion, confirm the applicable subset of:

- requested behavior exists;
- architecture remains coherent;
- unrelated behavior was not changed;
- formatting is valid;
- static analysis passes;
- relevant tests pass;
- database validation passes when applicable;
- security implications were reviewed;
- no sensitive data or secrets were introduced;
- generated output is current when relevant;
- final diff was reviewed;
- required documentation was updated.

Not every task requires every validation type.

Use the validations appropriate to the change and report any missing verification precisely.

Code written without relevant validation is implementation progress, not automatically completion.

---

# 58. FINAL REPORT REQUIREMENT

After any substantial task, provide a concise factual engineering report.

Include only relevant sections from:

## Completed
What was actually implemented.

## Files Changed
Important files created, modified, moved, or deleted.

## Architecture
Structural or ownership decisions that changed.

## Database
Migrations, policies, functions, tables, storage, or contracts affected.

## Security
Authorization, privacy, or security implications.

## Validation
Commands, tests, builds, and checks actually executed, including their results.

## Remaining Issues
Relevant blockers or out-of-scope issues intentionally left unresolved.

Do not include empty ceremonial sections when they add no value.

Never hide failures, skipped checks, or incomplete work.

The report must distinguish implementation from verification.

## Project-specific report template

For higher-impact tasks, the following project-specific template is suitable; report only sections that are relevant and evidence-backed:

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

For documentation-only changes, do not imply tests/builds ran when they did not.

---

# 59. WHEN UNCERTAIN

Do not invent project behavior, contracts, or architecture.

Inspect the minimum relevant source of truth needed to resolve the uncertainty.

Prefer existing local conventions unless they conflict with:

- this constitution;
- the explicit user task;
- a verified product decision;
- security or data-integrity requirements.

When several valid implementations exist, prefer the option with:

1. clearer ownership;
2. lower coupling;
3. stronger typing;
4. easier testing;
5. safer security boundaries;
6. lower long-term maintenance cost;
7. less unnecessary complexity.

If uncertainty cannot be resolved from the relevant code or contract, report the uncertainty rather than silently guessing.

---

# 60. CORE PRINCIPLE

Every change must leave Horus easier to understand, safer to operate, and easier to extend within the requested scope.

The engineering constitution exists to guide how work is performed, not to create work by itself.

Prefer:

- correctness over shortcuts;
- verified contracts over assumptions;
- least privilege over convenience;
- clear ownership over architectural ceremony;
- focused changes over opportunistic refactors;
- durable solutions over temporary bypasses;
- truthful validation over optimistic claims.

Do not trade long-term project integrity for short-term convenience.

Do not use long-term architecture goals as justification for unrelated work.

Implement what was requested, follow the established engineering rules, verify the relevant behavior, and stop when the task is complete.

## Agent skills and local issue triage

For this repository, follow this priority: explicit current user instruction → this `AGENTS.md` → canonical Horus specifications → installed skill guidance. The installed skills operate under this contract and must preserve its security, architecture, phase, and data rules.

### Issue tracker

New skill-generated issue/spec workflow artifacts use local Markdown under `.scratch/<feature-slug>/`. Existing Horus contracts, decision packets, and project documentation in `docs/` remain canonical; link to them rather than copying or replacing them. See `docs/agents/issue-tracker.md`.

### Triage labels

Use `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, and `wontfix`. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context Horus app. Read this contract and the relevant canonical Horus docs under `docs/`; do not create parallel glossary or ADR governance. See `docs/agents/domain.md`.

---
