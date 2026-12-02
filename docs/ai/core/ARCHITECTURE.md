# HORUS — Architecture and Module Ownership

## Non-negotiable approach

- **Modular Feature-First** owns code and data by business capability.
- **Pragmatic Clean Architecture** separates responsibilities only where this reduces coupling or improves security/testing. Do not force empty `domain`, `usecases` or `datasources` directories into trivial features.
- Use SOLID, DRY, KISS, YAGNI and Separation of Concerns with practical judgment; prefer cohesive units over unnecessary indirection.
- **Riverpod 3 only** for application/feature state and composition-root dependency injection; see `../frontend/RIVERPOD.md`. Do not introduce a competing state-management framework.
- **DDD Lite** for important domain language, value objects and enforceable invariants, not for every static screen.
- Favor a **modular monolith**, not speculative microservices, CQRS, global event buses or event sourcing.

## Ownership and dependency direction

When complexity warrants, prefer:

```text
lib/
  app/                 # bootstrap, global routing, composition
  core/                # error contracts, networking, security primitives
  shared/              # stable design system, i18n and reusable UI only
  features/<capability>/
    presentation/      # screens, widgets, Riverpod presentation state
    domain/            # pure business models, contracts, invariants
    data/              # DTO mapping, Supabase adapters, repositories
```

Use existing checkout paths and naming unless an explicitly approved refactor changes them. The structure above is **guidance, not proof it exists**.

A typical runtime flow:

```text
Screen/Widget
  -> Riverpod Notifier/AsyncNotifier/Provider
  -> Domain operation or use case when warranted
  -> Typed repository contract
  -> Repository implementation / Supabase client
  -> RPC/RLS/PostgreSQL/Storage
  -> typed result -> state -> UI
```

Compile-time direction: domain must not import Flutter widgets, Supabase SDK objects or persistence-specific DTOs. Data implements contracts consumed by higher layers. Shared UI does not own feature business rules.

## Single ownership and cross-feature collaboration

- Assign one canonical owner to each business concept; avoid duplicated invariants and storage contracts across feature modules.
- Do not directly import another feature's private providers, persistence models, or SQL assumptions. Use a stable public contract or deliberately scoped application coordination.
- Reject duplicate repository providers, duplicated business rules and parallel navigation flows that expose the same action in incompatible ways.
- Distinguish backend/domain ownership from visible navigation destinations. Do not rewrite router branch topology solely to match a UI tab count.

## Data and authorization boundaries

- Backend/database is authoritative for regulated academic, financial and permission-sensitive operations.
- Validate tenant/university, college, term, course/section/group, record ownership and delegation as applicable. Server permissions cannot be replaced by UI hiding.
- Reconcile migrations, RLS, RPC and Dart data models before modifying a data contract. Design for safe failures and transactions.
- Do not use insecure local caches or hardcoded academic/financial decisions as authoritative substitutes.

## Refactor rule: REUSE → EXTEND → CREATE

1. Identify the smallest owning feature and the actual present path, not just an ideal directory.
2. Inspect current entry points, interface and direct consumers.
3. Preserve existing behavior, route/deep-link contracts and protected data.
4. Introduce only a necessary boundary; avoid project-wide rewrites.
5. Add regression/denial tests relevant to the change.
6. Validate exact diff and rollback feasibility.

## Definition of architectural compliance

The change has clear ownership, a stable call path, no new competing state framework or DI container, no unauthorized cross-domain access, relevant tests, and no unreviewed migration or behavior regression.

## Architectural decision checks

Before introducing a layer, service, shared base class or abstraction, establish actual reuse or an enforceable boundary. Do not move business logic into widgets, repositories into unrelated UI packages, or feature-specific models into shared code. Cross-feature flows should use owned interfaces and typed contracts, not depend on private provider internals.

Do not interpret a historical target folder layout as a demand to rewrite the checkout. Cohesion and testability matter more than directory symmetry.

## API contracts, side effects and consistency

- Use a defined owning domain for cross-feature identifiers, invariants and repository interfaces; dependencies may reference the owner through stable contracts without copying source-of-truth business logic.
- Model DTO/serialization at infrastructure edges; do not let UI consume arbitrary PostgREST JSON as if it were validated domain state.
- Keep operations idempotent where retries or repeated submissions are possible. Transactional invariants belong in trusted backend transactions, not multi-call optimistic client sequences.
- Treat error contracts, authentication and authorization denials as part of each public repository interface. Avoid swallowing failures or substituting default-success values.
- Bound caches by identity, tenant, scope and policy version when appropriate; invalidate on account change, access revocation or authoritative updates. Never cache privileged results under global keys.

## Pragmatic Clean Architecture: application layer and dependencies

A complex feature **may** have four responsibilities; not every capability needs all four directories:

```text
features/<capability>/
  presentation/      # Flutter screens/widgets, route entry, Riverpod presentation state
  application/       # optional orchestration, commands/use cases, coordination and transactions
  domain/            # pure entities, value objects, invariants, repository interfaces
  data/              # persistence DTOs, adapters, API/SQL mapping, repository implementations
```

- **Compile-time dependency direction:** presentation/application depend on stable domain contracts; data implements the domain-facing contracts. Dependency wiring happens at the application composition root via Riverpod and constructor injection. Domain must not import Flutter, Riverpod, Supabase, SQL DTOs or platform plugins.
- **Runtime call direction is different:** widget → feature provider/controller → optional application service/use case → typed repository → Supabase/SQL/RPC → mapped result → provider state → UI. Do not conflate runtime call order with import direction.
- **Application layer is optional:** add it only for substantial orchestration, multi-step workflows, transactions or reusable commands. For simple reads, a provider can use an injected repository directly. Do not add a one-line use case for every repository method.
- Shared cross-feature behavior uses a clearly owned public contract; never share another module's internal provider or datasource merely to save a method call.

### DDD Lite decision rules

| Building block | Use when | Reject when |
|---|---|---|
| Entity | Identity and lifecycle matter, with behavior/invariants tied to an ID | A simple rendered label or temporary DTO |
| Value object | Small immutable concepts with validation/equality (e.g., money, credit units, date interval) | Primitive value has no meaningful invariant |
| Aggregate / boundary | Several entities must satisfy one atomic business rule | Artificial nesting without transaction requirements |
| Domain service | Business rule spans multiple domain concepts and fits no entity | It simply wraps database CRUD |
| Repository contract | Domain/application must be testable independent of persistence | A new abstraction merely duplicates an existing stable one |
| Domain event | A real cross-boundary reaction requires explicit ownership and delivery semantics | Speculative event bus/event sourcing |

- Establish a **ubiquitous language** for academic/administrative terms; keep naming consistent between domain, contracts, and tests, without treating a UI label as official policy.
- Validate immutable value objects at creation and keep invariants close to the entity/operation that owns them. Treat backend enforcement and versioned academic policies as authoritative when regulated data is involved.
- Decide aggregate transaction boundaries explicitly: a client-side sequence of writes cannot replace an atomic server operation when partial failure would violate an invariant.
- Prefer composition over inheritance; avoid giant base repositories, generic "Manager" classes or universal service locators.

### Composition root and dependency injection

- Reuse the repository's existing `ProviderScope`, root overrides and canonical client-provider ownership. Do not create another global container or arbitrary singleton registry.
- Expose one canonical provider for each shared client/repository abstraction; feature providers depend on these contracts and accept constructor-injected pure collaborators where appropriate.
- Select implementations at a composition boundary; test overrides replace dependencies without allowing domain models to import framework SDKs.
- Distinguish request-scoped, user-scoped and application-lifetime dependencies. Subscriptions/clients holding sensitive identity state must have explicit disposal and invalidation behavior.
- Before consolidation, locate every override, caller and generated provider; similar names do not prove interchangeable contracts.

### Anti-corruption and API boundary policy

- Translate untrusted API/SQL DTOs into validated domain types at the data boundary; distinguish absent, null, wrong type and forbidden fields.
- Version or intentionally migrate contract-breaking changes. Validate consumers, migrations, failure semantics and rollback before changing public feature interfaces.
- Do not let legacy schema naming leak through every widget. Keep adapters small and testable without introducing a second parallel business model as a source of truth.
