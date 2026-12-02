# HORUS — Mandatory 24 Architecture Contracts and 5 Independent SOLID Checks (V4.0)

> **Status:** APPROVED EXECUTION TASK SPECIFICATION ONLY. It does not claim any code was modified, any audit completed or any test run.
>
> **Owner requirement:** ALL applicable principles below must be implemented across the entire checked-out first-party repository, not merely mentioned, tested once or addressed in representative features. Preserve correct code. Do NOT enforce any principle on a file for which it is inapplicable.

## Required implementation semantics

- Every A01..A24 and each A04-SRP/OCP/LSP/ISP/DIP has an independently traceable task, applicable file/module set, concrete violations, actual corrective source changes (when needed), positive/negative tests as applicable, and source-level evidence.
- For each principle × active module, create a `REQUIRED`, `VERIFIED_COMPLIANT`, `MODIFIED_VERIFIED`, `BLOCKED`, or `NOT_APPLICABLE` entry. Do not invent paths; enumerate from the live checkout. Mark new rows initially `NOT_YET_INSPECTED` until inspection.
- Parent A04 SOLID is not complete if any child subprinciple is pending; a passing SOLID lint or generic code-quality score does NOT close it.
- One real code correction may satisfy multiple related principles if traced to each separately with independent acceptance rationale. Do not duplicate wrappers or implementation to increase coverage metrics.
- No blanket requirement to add presentation/domain/data/application folders to every feature. Choose meaningful boundaries according to the verified project rules and complexity.
- These 24 are **an auditable breakdown of requirements**, NOT 24 additional libraries or permission to override canonical DOCS. Where the current canonical DOCS defines a MUST/SHOULD split, preserve it. A conditional rule must be assessed, not blindly enabled.
- Never broaden existing RBAC/RLS or other privileges, touch hosted resources, install new packages or finish product features as part of architecture enforcement.

## Per-contract execution and evidence

### A01 — Clean Architecture

- **Primary wave:** `W05A`. **Canonical rule anchors:** `docs/ai/core/ARCHITECTURE.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Map inbound presentation, application orchestration, domain policies and outbound persistence boundaries in every feature; locate UI-to-Supabase calls, platform-dependent domain logic and mixed responsibilities.
- **Required corrective implementation:** Move network/storage/platform implementations behind typed contracts; move decision logic into testable domain/application services only when complexity warrants; preserve presentation APIs, behavior and existing ownership.
- **Required tests and evidence:** Dependency-direction architectural checks; domain tests without Flutter/Supabase; repository adapters tested with mocked transport; same-flow widget regression.
- **Acceptance:** No applicable presentation-to-persistence coupling or outward domain dependency remains without documented justified exception; module-specific positive/failure tests pass.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

### A02 — Feature-Based Architecture

- **Primary wave:** `W05A`. **Canonical rule anchors:** `docs/ai/core/ARCHITECTURE.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Inventory feature roots, shared/core ownership, cross-feature imports, circular references and misplaced helpers/models/widgets, including uncommitted modules.
- **Required corrective implementation:** Relocate by verified feature ownership; expose small public feature interfaces; keep domain-specific components local; adjust imports, tests and route/provider composition without changing user behavior.
- **Required tests and evidence:** Feature boundary import checks; public API references; integration smoke tests for moved features and direct navigation.
- **Acceptance:** Every active feature has a documented owner, internal structure appropriate to its size and no unexplained cross-feature dependency.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

### A03 — Modular Architecture

- **Primary wave:** `W05A`. **Canonical rule anchors:** `docs/ai/core/ARCHITECTURE.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Construct an actual module dependency graph, detect cycles, hidden bidirectional imports, mutable shared globals and cross-module data leakage.
- **Required corrective implementation:** Break cycles by stable contracts/events/typed interfaces at ownership boundaries; maintain modular-monolith deployment; avoid new services and gratuitous packages.
- **Required tests and evidence:** Dependency graph cycle test, forbidden import tests, contract regressions across modules.
- **Acceptance:** No unjustified feature cycles; shared contracts have a single owner; no unnecessary microservices or new top-level app domains.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

### A04 — SOLID (parent)

- **Primary wave:** `W05A`. **Canonical rule anchors:** `docs/ai/core/CODING_STANDARDS.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Independently audit SRP/OCP/LSP/ISP/DIP with A04-SRP through A04-DIP for every applicable object/service/provider contract.
- **Required corrective implementation:** Perform the changes specified by the five child principles; do not mark A04 complete merely because Clean Architecture passes.
- **Required tests and evidence:** All five child acceptance suites and a consolidated cross-module regression must pass.
- **Acceptance:** A04 closes only after A04-SRP, A04-OCP, A04-LSP, A04-ISP and A04-DIP are all evidence-complete.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

#### A04-SRP — Single Responsibility Principle

- **Independent inspection:** Find classes/widgets/services that change for multiple unrelated reasons, especially UI+IO+permission logic.
- **Corrective implementation:** Split cohesive responsibilities at actual seam; keep small helper classes when one reason to change.
- **Evidence:** Unit tests for extracted responsibilities, widget behavior parity and no new cross-layer dependency.
- **Independent acceptance:** Every refactored unit has one explainable reason to change.
- **Closure rule:** Record a separate subprinciple × module applicability/result, even when one correction satisfies several principles.

#### A04-OCP — Open/Closed Principle

- **Independent inspection:** Look for repeated type switches or feature changes requiring edits in multiple independent implementations.
- **Corrective implementation:** Use constrained strategies/typed polymorphism only for proven variation; do not introduce extension frameworks for hypothetical needs.
- **Evidence:** Add representative variation without changing stable policy, contract backward-compatibility tests.
- **Independent acceptance:** Extensible variation points exist where required without proliferating unused abstraction.
- **Closure rule:** Record a separate subprinciple × module applicability/result, even when one correction satisfies several principles.

#### A04-LSP — Liskov Substitution Principle

- **Independent inspection:** Review repository implementations and platform adapters for stronger preconditions, weakened postconditions, inconsistent errors or async cancellation.
- **Corrective implementation:** Normalize interface semantics and failure contracts; redesign incorrect inheritance as composition.
- **Evidence:** Run same contract suite against fake and concrete adapters, null/denied/timeout edge cases.
- **Independent acceptance:** Every implementation can substitute for its contract without caller-specific workarounds.
- **Closure rule:** Record a separate subprinciple × module applicability/result, even when one correction satisfies several principles.

#### A04-ISP — Interface Segregation Principle

- **Independent inspection:** Identify broad repository/service interfaces forcing consumers to depend on unrelated methods or unsafe role-agnostic operations.
- **Corrective implementation:** Split by coherent use and authorization boundary while preserving API compatibility where necessary.
- **Evidence:** Compile against narrow fakes; test provider consumers and unchanged integrations.
- **Independent acceptance:** Clients depend only on capabilities they actually use; no no-op/throw-unsupported contract methods.
- **Closure rule:** Record a separate subprinciple × module applicability/result, even when one correction satisfies several principles.

#### A04-DIP — Dependency Inversion Principle

- **Independent inspection:** Identify high-level modules directly constructing and importing HTTP/Supabase/Storage/platform concrete services.
- **Corrective implementation:** Introduce smallest stable abstraction at the high-level boundary and wire concrete service in Riverpod composition root.
- **Evidence:** Import-rule checks, fake adapter unit tests, concrete integration tests.
- **Independent acceptance:** No inverted dependency violations in active high-level modules.
- **Closure rule:** Record a separate subprinciple × module applicability/result, even when one correction satisfies several principles.

### A05 — DRY

- **Primary wave:** `W05A`. **Canonical rule anchors:** `docs/ai/core/CODING_STANDARDS.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Find duplicate behavior in formatters, validators, repository queries, route guards, theme tokens, permission helpers and UI controls; distinguish purposeful context-specific variation.
- **Required corrective implementation:** Consolidate genuinely identical semantics behind a canonical owner or shared contract; do not collapse different business rules merely because they look similar.
- **Required tests and evidence:** Regression tests for each original call site, equivalence tests, search for parallel implementations.
- **Acceptance:** Duplicate identical domain policy or integration logic is removed or explicitly justified; no new god shared utility module.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

### A06 — KISS

- **Primary wave:** `W05A`. **Canonical rule anchors:** `docs/ai/core/CODING_STANDARDS.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Review needless indirection, multi-layer pass-throughs, nested branching, unnecessary generics and lifecycle complexity; measure risk of simplification.
- **Required corrective implementation:** Simplify while preserving invariants, typed contracts and security; prefer few understandable components over speculative abstraction.
- **Required tests and evidence:** Focused behavioral parity, failure-path tests and diff review against baseline; complexity rationale in change evidence.
- **Acceptance:** Each introduced abstraction has a demonstrated use and simple code is not replaced with more complex architecture without benefit.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

### A07 — YAGNI

- **Primary wave:** `W05A`. **Canonical rule anchors:** `docs/ai/core/ARCHITECTURE.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Find unused abstraction interfaces, unreferenced adapters, speculative future providers/services and dormant paths; verify whether dead code is genuinely referenced dynamically.
- **Required corrective implementation:** Remove proven unused speculative code only with safe reference evidence; keep active WIP and legacy contracts needed for compatibility.
- **Required tests and evidence:** Static and dynamic reference checks; current route/API/feature regressions; no behavior loss.
- **Acceptance:** No speculative infrastructure added; removals only for proven unused code and approved scope.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

### A08 — Separation of Concerns

- **Primary wave:** `W05A`. **Canonical rule anchors:** `docs/ai/core/ARCHITECTURE.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Inspect widget build methods, providers, RPC adapters, validation, formatting, persistence and side effects for unrelated responsibilities in same unit.
- **Required corrective implementation:** Separate presentation, state coordination, business policy and IO at meaningful boundaries; keep trivial local UI state local.
- **Required tests and evidence:** Pure-logic tests, transport stubs and widget golden/interaction checks, including error and loading paths.
- **Acceptance:** Each concern has one recognizable owner; UI no longer performs business-critical query/authorization decisions.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

### A09 — DDD Lite

- **Primary wave:** `W05A`. **Canonical rule anchors:** `docs/ai/core/ARCHITECTURE.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Identify genuinely complex domain invariants, terminology ambiguities, cross-layer primitives and weakly typed IDs; record where simple CRUD needs no rich domain model.
- **Required corrective implementation:** Use entities/value objects/domain services only for real invariants; model immutable identifiers/states when justified; avoid heavyweight DDD ceremony.
- **Required tests and evidence:** Invariant tests, invalid state rejection, serialization/mapping parity and no-framework domain tests.
- **Acceptance:** Complex rules have explicit domain owners; simple features remain simple; no speculative aggregates or event sourcing.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

### A10 — Repository Pattern

- **Primary wave:** `W05A`. **Canonical rule anchors:** `docs/ai/core/ARCHITECTURE.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Enumerate all Supabase/PostgREST/Storage/SQL calls in UI/providers, untyped repositories, duplicated query composition and absent failure contracts.
- **Required corrective implementation:** Implement typed repository interfaces where needed; place concrete adapters in data layer; isolate network and caching side effects; preserve query filtering/pagination.
- **Required tests and evidence:** Fake/in-memory repository tests, transport contract tests, server-side denial tests for protected reads/writes.
- **Acceptance:** All applicable persistence access goes through owned data boundaries, without blanket repositories for local-only transformations.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

### A11 — Dependency Injection

- **Primary wave:** `W05A`. **Canonical rule anchors:** `docs/ai/core/ARCHITECTURE.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Map constructors, provider overrides, global singletons, direct service initialization and lifecycle ownership for Auth, repositories and platform adapters.
- **Required corrective implementation:** Use Riverpod 3 composition and constructor injection; make resources overrideable/testable; remove unjustified service locators and hidden mutable global state.
- **Required tests and evidence:** Provider override tests, disposal/account-switch tests, fake adapter injection and dependency cycles.
- **Acceptance:** Every IO/side-effect boundary can be tested with controlled dependencies; no competing DI framework introduced.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

### A12 — Dependency Inversion

- **Primary wave:** `W05A`. **Canonical rule anchors:** `docs/ai/core/ARCHITECTURE.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Find domain/application imports of Supabase, Flutter UI, HTTP and concrete infrastructure; inspect transitive dependencies and callback contracts.
- **Required corrective implementation:** Invert outward dependencies through minimal typed contracts owned by appropriate domain/application modules; wire implementations at composition roots.
- **Required tests and evidence:** Automated import direction checks, pure domain tests and concrete adapter contract tests.
- **Acceptance:** High-level policy does not require importing infrastructure details; no generic abstraction invented without a real substitution seam.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

### A13 — Typed Models / DTOs / Mappers

- **Primary wave:** `W05A`. **Canonical rule anchors:** `docs/ai/core/CODING_STANDARDS.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Locate Map<String,dynamic> and dynamic crossing domain/presentation boundaries, unchecked parsing, silent numeric coercion, inconsistent nullable fields and mutable transport objects.
- **Required corrective implementation:** Introduce validated typed DTOs and explicit mappers at data boundaries; reject invalid payloads, fractional count coercion and non-finite amounts; avoid leaking raw transport maps.
- **Required tests and evidence:** Valid/invalid/partial payload tests; pagination/serialization parity; API compatibility and edge-case tests.
- **Acceptance:** Every active cross-layer transport has explicit typed semantics and error behavior; raw map use limited to integration edges.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

### A14 — Immutable State

- **Primary wave:** `W06`. **Canonical rule anchors:** `docs/ai/frontend/RIVERPOD.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Inspect mutable collection exposure in provider family keys, state, repository results, filters and cached model objects; find hidden in-place mutations.
- **Required corrective implementation:** Use immutable data structures, defensive copies/unmodifiable views and controlled transitions; maintain Riverpod 3 invalidation semantics.
- **Required tests and evidence:** Mutation-attempt tests, provider family key stability, rebuild/invalidation and identity switch regressions.
- **Acceptance:** External callers cannot silently mutate shared state/cache keys; all meaningful updates trigger correct state transitions.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

### A15 — Single Source of Truth

- **Primary wave:** `W06`. **Canonical rule anchors:** `docs/ai/frontend/RIVERPOD.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Enumerate duplicated caches, mirrored mutable auth/profile/role state, local-vs-remote unsynchronized records and competing provider projections.
- **Required corrective implementation:** Select canonical owning source with derived selectors; document offline/source precedence; remove accidental competing authorities.
- **Required tests and evidence:** Cross-view consistency, refresh/invalidate/navigation, stale event and account-switch tests.
- **Acceptance:** Each logical state has one explicit authority and coherent projections; stale sources cannot silently override authoritative updates.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

### A16 — Clean Code / Maintainability

- **Primary wave:** `W05A`. **Canonical rule anchors:** `docs/ai/core/CODING_STANDARDS.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Inspect naming, hidden side effects, giant build methods, nested conditions, confusing null/error paths, magic literals and files around or beyond recommended review threshold.
- **Required corrective implementation:** Extract coherent helpers/files, use descriptive typed APIs, reduce nesting, centralize documented constants; do not split solely by line count.
- **Required tests and evidence:** Formatting/lint/analyze, focused behavior tests, final diff readability and code owner review artifacts.
- **Acceptance:** Code expresses responsibility and failures clearly; no unjustified refactor of already-compliant code.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

### A17 — Reusable Components

- **Primary wave:** `W09`. **Canonical rule anchors:** `docs/ai/frontend/RESOURCE_OWNERSHIP.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Inventory repeated widgets, form controls, loading/empty/error views and layout patterns; distinguish feature-specific contract differences.
- **Required corrective implementation:** Reuse/extend canonical shared components for truly shared behavior while keeping domain-specific widgets in their feature.
- **Required tests and evidence:** Widget behavioral regressions across each consumer, semantics/focus tests and light/dark/responsive coverage.
- **Acceptance:** One canonical owner per shared contract; no unrelated feature coupling or duplicated widget implementations.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

### A18 — Design System Architecture

- **Primary wave:** `W09`. **Canonical rule anchors:** `docs/ai/frontend/DESIGN.md;docs/ai/frontend/RESOURCE_OWNERSHIP.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Scan theme colors, typography, spacing, radii, icons, density, motion, hardcoded UI colors and duplicated component token definitions.
- **Required corrective implementation:** Route styles through existing Material 3 ColorScheme/theme tokens, resource owners and approved shared widgets without rebranding.
- **Required tests and evidence:** Token ownership checks, light/dark, RTL/LTR, responsive, visual regression and accessibility tests.
- **Acceptance:** All applicable UI uses canonical semantic resources; no new feature-local palette or inconsistent duplicate token ownership.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

### A19 — Error Handling Architecture

- **Primary wave:** `W05A`. **Canonical rule anchors:** `docs/ai/core/CODING_STANDARDS.md;docs/ai/backend/SUPABASE.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Trace failures from SQL/RPC/HTTP/Storage through repositories/providers to UI; identify swallowed errors, unbounded retry, sensitive log leaks and misleading success states.
- **Required corrective implementation:** Use explicit typed failures/result semantics where justified, expected vs unexpected classification, safe retries, user-friendly localized rendering and structured diagnostics.
- **Required tests and evidence:** Timeout/auth/permission/network/malformed-data tests, safe logging assertions and no-false-success UI checks.
- **Acceptance:** No critical failure silently swallowed; surfaced errors are bounded, typed where useful and do not leak private data.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

### A20 — Testing Architecture

- **Primary wave:** `W16`. **Canonical rule anchors:** `docs/ai/quality/TESTING.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Map units and risk boundaries to existing unit/widget/integration/SQL/contract tests; find untested negative states, brittle fixtures and tests that silently skip.
- **Required corrective implementation:** Add testable seams and required targeted tests; use deterministic fakes, isolation and approved real local harness where necessary; preserve valid assertions.
- **Required tests and evidence:** Positive/negative/edge/race contracts, code-quality gates, reproducibility and distinct Web/native/local SQL evidence.
- **Acceptance:** Every mandatory changed behavior has a fresh, relevant reproducible test; infrastructure limits appear as explicit blockers.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

### A21 — Security by Design

- **Primary wave:** `W15`. **Canonical rule anchors:** `docs/ai/security/SECURE_DEVELOPMENT.md;docs/ai/backend/AUTHORIZATION_RLS.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Identify trust boundaries and privileged data/actions; audit authorization not delegated to UI, secret handling, private Storage and hostile/malformed inputs.
- **Required corrective implementation:** Keep server-enforced current RBAC/ABAC/RLS, least privilege, secure input validation, private-media lifecycle and safe logging; do NOT implement new academic roles.
- **Required tests and evidence:** Unauthorized/other-account/revoked/malformed tests, secrets and dependency scans and local RLS denial evidence.
- **Acceptance:** No verified privilege regression or privacy leak; new academic authorization remains out of scope.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

### A22 — Reliability & Resilience

- **Primary wave:** `W15`. **Canonical rule anchors:** `docs/ai/reliability/OFFLINE_SYNC_NOTIFICATIONS.md;docs/ai/operations/RELIABILITY_OBSERVABILITY_RECOVERY.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Trace network loss, retries, idempotency keys, durable outbox, offline writes, realtime duplicates, navigation restoration and recovery paths.
- **Required corrective implementation:** Repair verified unsafe retries and transient-state ownership; preserve exactly-once effects via idempotent contracts, ordered events and durable recovery where documented.
- **Required tests and evidence:** Offline/online transition, duplicate delivery, retry storm, account-switch, crash recovery and restore drill tests.
- **Acceptance:** Mutations are safe under retry and interruption; unavailable external notification channels remain candidly blocked.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

### A23 — Performance Engineering

- **Primary wave:** `W15`. **Canonical rule anchors:** `docs/ai/quality/TESTING.md;docs/ai/frontend/RIVERPOD.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Measure unnecessary UI rebuilds, duplicate network queries, provider invalidations, large memory media, long lists and slow pagination, using representative baseline scenarios.
- **Required corrective implementation:** Fix proven hot spots with selective watch/caching, bounds, pagination and lifecycle disposal; avoid speculative optimization that harms correctness.
- **Required tests and evidence:** Before/after measured build/request/memory scenarios, benchmark evidence and correctness regressions.
- **Acceptance:** No documented performance regression; changes show measurable justification and maintain safe data boundaries.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

### A24 — Maintainability & Scalability

- **Primary wave:** `W15A`. **Canonical rule anchors:** `docs/ai/core/ARCHITECTURE.md;docs/ai/core/CODING_STANDARDS.md` (resolve exact section and current rule IDs at runtime).
- **Inspect all applicable file owners:** Evaluate extension points, module coupling, API compatibility, onboarding/build quality, size growth, dependency ownership and maintenance costs.
- **Required corrective implementation:** Consolidate ownership and stable contracts, eliminate repeated boilerplate where harmful, document nonobvious architecture decisions in audit artifacts; avoid speculative overengineering.
- **Required tests and evidence:** Architecture graph stability, backward-compatibility regression, integration build checks and extension scenario review.
- **Acceptance:** Existing features remain extendable without global edits; docs and evidence match actual source, not hypothetical future architecture.
- **Required file-level evidence:** inspected paths, before violation lines, changed diff/commit-free working-tree paths, exact test command + exit code, exceptions and reason for unchanged compliant files.

## Universal acceptance proof for each applicable architecture concern

1. `RULE_MATCH`: cite the actual applicable approved DOCS rule and whether it is MUST, SHOULD or conditional.
2. `MODULE_SCOPE`: list real active files/modules and classify excluded generated/vendor/binary/legacy source separately.
3. `BEFORE`: demonstrate a real observed deviation or compliance; generic code-search output alone does not verify architectural semantics.
4. `AFTER`: identify source diff and owner, or evidence-backed reason for no edit.
5. `TEST`: cover normal, invalid, failure, navigation/lifecycle, privacy/denial and platform-specific cases as actually relevant.
6. `GATE`: no applicable unchecked file or mandatory rule may be claimed complete; blocked items remain visible.

### Non-goals

Do not complete chat media editor features, add university workflows, create permissions v1.3.1, change published alpha versions, upgrade packages without approval or rewrite applied migrations. Do not erase uncommitted work or bypass automatic approval review.
