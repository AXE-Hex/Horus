# HORUS — Riverpod 3 and Dependency Lifecycle

**Final owner decision:** Riverpod 3 / `flutter_riverpod` is the **ONLY** approved HORUS application and feature state-management framework. Do not migrate to BLoC/Cubit or any competing framework. This reference is not an instruction to rewrite already-working features without need.

## State ownership

- Use `Provider` for stable dependencies and derived immutable read models; `FutureProvider`/`StreamProvider` where their cancellation/lifecycle and access pattern fit; `Notifier`/`AsyncNotifier` for application workflows that own mutations and state transitions.
- Prefer the existing codebase's manual/generated Riverpod patterns; do not mix incompatible code-generation conventions accidentally.
- `StatefulWidget`, Flutter hooks and `setState` are allowed for **strictly widget-local** transient state (focus, animation, selection affordance), not duplicated authoritative application state.
- **Do not introduce or adopt** `bloc`, `flutter_bloc`, BLoC/Cubit, GetX, MobX, Signals, a standalone Provider-based application architecture, or a second dependency-injection container. If competing state code already exists, replace it only through a tested, behavior-preserving Riverpod 3 refactor.
- A transitive dependency on `provider` inside `pubspec.lock` is not proof that the project has adopted it.

## Canonical dependency graph

```text
Presentation widget
  -> scoped feature provider/controller
  -> repository interface/provider
  -> injected Supabase client or trusted API adapter
  -> verified server data contract
```

- One owner for each shared provider and repository. Inspect usages and test overrides before consolidating duplicate-looking definitions.
- Inject external SDK clients through the existing provider tree; do not add direct `Supabase.instance.client` calls in feature modules when a canonical injected client exists.
- Consumers should watch narrow derived values/selectors to reduce unnecessary rebuilds.
- Reuse established provider families/parameters for **user, tenant, course, term, project or group** scopes where appropriate.

## Async and lifecycle correctness

- Model loading, data, truly empty, error, retry, stale and permission-denied cases when relevant.
- Close subscriptions/disposables; prevent updates after widget/controller disposal and stale future completions from modifying another session.
- Avoid duplicate network subscriptions and unbounded providers. Verify `autoDispose`, keep-alive, family key equality and cache invalidation against the actual feature behavior.
- On logout, account switch, tenant switch, scope revocation or group membership loss: unsubscribe and invalidate scoped sensitive providers/caches so previous users' data cannot reappear.
- Ensure reload/refresh does not show optimistic success while the backend operation is still pending or was rejected.
- Implement idempotent operations when retries or concurrent taps can repeat a critical request.

## Data mutation design

1. Validate local inputs for UX, then call the authorized repository/endpoint.
2. Let the backend validate identity, permission, scope and business invariants.
3. Surface typed error categories and retry options rather than silently swallowing exceptions.
4. Invalidate only affected providers after confirmed write; don't refresh unrelated screens.
5. Protect optimistic UI with explicit rollback, conflict resolution and identity checks.

## Verification

- Test transitions: first load → data; empty; permission denied; offline/server error; retry; cancellation; account/role switch; concurrent request.
- Use provider overrides and controlled fakes in unit tests without mocking the actual policy decision being tested.
- Add widget checks for stale state, different device densities and navigation restoration when affected.

**Stop:** if a feature cannot be made correct without altering a shared provider contract or security boundary, inspect its actual consumers and obtain the proper scope/approval first.

## Practical provider choice

| Need | Appropriate existing Riverpod pattern |
|---|---|
| Synchronous derived dependency | `Provider` or project equivalent |
| Read-only async data | `FutureProvider`/`StreamProvider` when suitable |
| Async mutation and domain state | `AsyncNotifier` or established feature controller |
| Business state with synchronous transitions | `Notifier` or established feature controller |
| Focus, field visibility, transient animation | Widget-local state / hooks / `setState` |

Use established provider family/override idioms; do not mechanically convert all providers or duplicate fetch state in widgets. Avoid triggering async mutations in `build()`.

## Identity-scoped state, concurrency and correctness

- Key user/tenant/role-sensitive providers by the actual authorized context or invalidate their cached data during sign-out, account/role switch, membership revocation or reset.
- Treat out-of-order requests, rapid filter changes and widget disposal as first-class concurrency cases; stale completions must not overwrite newer authorized state.
- Avoid indiscriminate provider-wide refreshes to compensate for unclear state ownership. Prefer targeted invalidation and derived data from a single canonical source.
- Dispose listeners, stream subscriptions and timers through the matching provider/widget lifecycle; keep widget-local state for ephemeral visual interaction only.
- Include provider override, identity transition, cancellation/retry and failure-path tests for changes to state ownership or network flows.

## Riverpod 3 composition and API design

- Choose provider forms from **verified installed Riverpod 3 APIs**, not remembered v1/v2 syntax. `Provider` models dependencies/derivations; asynchronous query providers own read lifecycle; a `Notifier`/`AsyncNotifier` coordinates intentional application state mutations.
- Keep generated `@riverpod` providers consistent with the project's generator/annotations and committed artifacts. Do not invent or hand-edit `*.g.dart`.
- Prefer immutable view state, stable provider family keys, explicit user/tenant/term identity and one source of truth. Avoid writing a copy of server-backed data into multiple mutable providers.
- Use dependency providers for repository instances; overrides and constructor injection make isolated unit tests possible. Domain services remain framework-neutral.
- **Avoid side effects in build/watch:** network writes and imperative navigation belong to explicit actions/listeners with lifecycle handling. Only listen to provider changes at the suitable owner scope.
- For asynchronous mutations, ensure double-taps, cancellation, back navigation, racing reloads and account changes cannot commit an old result into a new context.
- Use narrow selective observation only after correctness; selectors require equality-aware models and must not hide necessary rebuilds.
- `keepAlive` and disposal are policy decisions about lifespan, privacy and resource load; never leave user-sensitive caches alive across identity changes just to reduce requests.

## State transition test matrix

| Transition | Required assertion when relevant |
|---|---|
| Initial/refresh load | Loading becomes expected data or distinguishable empty state |
| API unauthorized/expired session | Typed denial, no restricted data survives |
| Retry/partial network failure | No false success; safe repeat behavior |
| Request A finishes after request B | B's authorized result remains authoritative |
| Logout / account change | Private cache/subscriptions invalidated, no flash of A's data |
| Membership revocation | Scoped data no longer readable, rendered or subscribed |
| Cancellation/disposal | No post-dispose updates, leaked listeners or duplicate subscriptions |
| Optimistic change rejected | Full rollback + correct accessible error feedback |

Runtime state management is independent of UI-local ephemeral state: `setState` and hooks remain valid for an isolated field/focus/animation without becoming a competing application state framework.
