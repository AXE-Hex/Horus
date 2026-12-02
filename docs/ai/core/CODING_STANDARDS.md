# HORUS — Dart Coding Standards and Maintainability

**Scope:** all new and modified production Dart, supporting backend code, tests and engineering automation. Match local formatting/lints and verified patterns first.

## Centralized resources — required for relevant changes

All UI colors and visual constants must use the established central theme/tokens; all developer-authored user-facing copy must be sourced from complete Slang catalogs for **every supported locale**; reusable widgets/formatters/layout components must use the existing shared/core owner when the contract is truly common. Follow `../frontend/RESOURCE_OWNERSHIP.md` for rules, exceptions and tests. Avoid duplicate color definitions, untranslated UI strings and generic `shared.dart` aggregators.

## Principles in practice

| Principle | Required behavior |
|---|---|
| Single Responsibility | Separate UI composition, application state, domain decisions and persistence. |
| Open/Closed | Extend stable small contracts; avoid growing unstructured condition chains. |
| Liskov Substitution | Concrete repositories and services preserve interface preconditions, errors and invariants. |
| Interface Segregation | Prefer meaningful narrow interfaces over god-repositories. |
| Dependency Inversion | Higher-level rules depend on contracts; Supabase-specific code stays at the edge. |
| DRY | Deduplicate genuine domain logic, not every superficially similar widget. |
| KISS/YAGNI | Deliver only the required robust capability; no architecture for hypothetical features. |
| Separation of Concerns | Do not hide database, authorization or network side effects in widgets. |

## Dart and Flutter conventions

- Use descriptive names, idiomatic Dart 3, null-safety, typed parameters and typed failures/results where useful.
- Prefer immutable values and explicit state transitions. Avoid magical strings, unsafe casts and untyped maps across feature boundaries.
- Keep asynchronous behavior cancellation-aware: handle disposal, stale requests, errors and competing operations.
- Never suppress errors silently or show a success state before the authoritative operation confirms it.
- Keep side effects out of `build()` and of pure mappers; avoid uncontrolled global singletons.
- Use constructor injection and canonical Riverpod providers for actual dependencies.
- A roughly **600-line** file is a **review signal**, not an absolute cutoff; split only when cohesion or maintainability benefits. Avoid splitting stable coherent logic into many tiny files.
- Keep feature-specific business logic outside `shared/` and `core/`. Stable cross-cutting abstractions belong there when they truly serve multiple modules.
- Keep generated files machine-generated; verify generator commands in current repository before running.
- Follow `dart format`, the checked-in analyzer/lint configuration, and tests appropriate to changed behavior.

## Service and repository contracts

- Repositories express domain capabilities, not automatically one class per SQL table.
- Represent expected errors in typed state/results (network unavailable, permission denied, invalid input, conflict, stale record, etc.).
- Do not leak Supabase row maps or low-level SDK exceptions directly to presentation code as the canonical domain model.
- Use explicit pagination, stable ordering, retry policy and ownership checks where relevant.
- Protect optimistic updates with rollback on server failure and with concurrency/version checks when data may change on other devices.

## Review before merge or handoff

1. Is the change limited to requested behavior?
2. Does each important function have one understandable responsibility?
3. Are there duplicated routes/providers/business rules or unused new abstraction layers?
4. Are errors, partial failure, cancellation and lifecycle handling correct?
5. Are permissions enforced beyond the UI?
6. Are tests meaningful rather than vacuous pass-only mocks?
7. Does the final diff avoid generated/manual conflicts, secrets and unrelated formatting?

Do not disable lints, remove failure tests, or weaken authorization to manufacture a passing check.

## Code review and maintainability triggers

Keep widget construction declarative; move data access and business decisions to the existing provider/domain/repository path. A cohesive file above ~600 lines is a review signal, not an automatic requirement to split. Split by responsibility, not line count alone. Prefer meaningful names and small interfaces over generic utilities and mutable global helpers.

## Failure, diagnostics and performance conventions

- Handle expected failures through typed/domain errors, not blanket exception catches, successful empty lists, silent returns or forced non-null assertions.
- Make cancellation, retry, timeout, concurrent mutation and stale-result behavior explicit when operations are asynchronous.
- Never log secrets, authentication tokens, signed file URLs, private messages or full sensitive records. Use privacy-safe identifiers and error categories, not raw payloads.
- Keep UI builds pure: do not initiate network requests or expensive data transformations during every rebuild. Avoid unbounded loops, N+1 calls and unnecessary full-list materialization.
- Preserve stable public behavior with characterization/regression tests when refactoring complex logic; perform small, reviewable diffs and check analyzer/lints before completion.

## Explicit Dart API and failure contracts

- Public methods specify meaningful input/output types, nullability, ownership, cancellation semantics and expected error categories; avoid `dynamic` across architectural boundaries unless an external API requires it and mapping validates it.
- Normalize external exceptions at the adapter boundary into stable typed errors (e.g., unauthenticated, forbidden, invalid, conflict, rate-limited, unavailable, internal). Do not turn permission denial into "empty" or timeout into "success".
- Separate developer diagnostics from user messages. Messages should offer actionable retry/recovery without revealing secrets, record existence or private authorization details.
- Choose deliberate `Future`, `Stream`, async notifier, or callback contracts. Define behavior for double-submit, cancellation, stale responses, pagination and concurrent writes. Never start IO in `build()`.
- Keep serialization and validation deterministic: tested mapping for timestamps/time zones, numeric precision, enum unknown values, nullable columns, and schema evolution.
- Keep named operations idempotent or backed by idempotency keys where retry could cause duplicate durable side effects.

## Comprehensive anti-pattern review

Reject these patterns unless a current, documented requirement demonstrates a safe exception:

1. Widgets owning SQL/API clients, authentication decisions, persistence rules and visual layout in one object.
2. Domain code importing Flutter widgets, third-party database DTOs or `SupabaseClient`.
3. Features importing each other's `internal/`/`data/` implementations and creating circular dependencies.
4. Generic `BaseRepository`/`Utils`/`Manager` used for unrelated business concepts.
5. Use cases, interfaces or empty layers introduced solely to resemble a diagram.
6. Hidden global mutable app state, second state-management architecture, or duplicate DI containers.
7. Blanket `catch (_) {}`; false "success" or "no data" after permission/network failure.
8. Hardcoded institution-specific grades, credit policies, roles or authorization grants in Flutter.
9. Repeated unbounded queries/subscriptions and N+1 reads in list-build paths.
10. Check-in of tokens, service keys, private sample data or sensitive diagnostics.
11. Hardcoded UI colors and inconsistent navigation paths when semantic shared controls exist.
12. Suppressing failing tests, lints or security assertions instead of correcting behavior.

## Readability and review threshold

- Around **400–600 lines** is a prompt to evaluate class/file cohesion; >600 lines requires conscious review, **not** a forced split. Favor stable domain boundaries over line-count-driven fragmentation.
- Require tests before moving complex behavior; use reviewable diffs and avoid unrelated formatting churn.
- Prefer explicit interfaces and small, cohesive methods over code-generation or abstraction proliferation for simple flows.
