# HORUS — Codex Engineering Rule System

> **Persistent engineering rules, not tasks.** This is the **only automatic entry point**. Codex should consult a specialist file **only when the current user request requires its rules**. This system does not contain a backlog, delivery plan, current bugs or instructions to build specific features.

## 1. Always-on boundaries

1. Follow applicable safety instructions and the owner's latest explicit request. Verify current source code, lockfiles and database contracts before trusting historical claims. Resolve material conflicts rather than guessing.
2. **Use the existing HORUS stack:** Flutter/Dart, **Riverpod 3**, GoRouter, Slang, Material 3 and Supabase (Auth, PostgreSQL, RPC/API, Storage, Realtime). Engineering principles: modular feature-first, pragmatic Clean Architecture (optional application layer), SOLID/DRY/KISS/YAGNI/SoC, DDD Lite where warranted, typed repositories, provider/constructor injection, server-enforced **RBAC + contextual ABAC + RLS**.
3. Prefer **REUSE → EXTEND → CREATE**. Do not introduce competing state frameworks (BLoC/Cubit), DI containers, duplicate services or speculative architecture. Widget-local `setState`/hooks are permitted for UI-local state only.
4. Respect authorization and scope: inspect `git status` and affected files before edits; preserve unrelated changes, data and functionality. Follow [VERIFIED_DELIVERY.md](docs/ai/operations/VERIFIED_DELIVERY.md) for end-to-end feature acceptance, authorized private-branch synchronization and safe hosted Supabase updates. Production application releases, merging into main, force-pushes, destructive operations, unverified institutional activation, new services, new privileges and dependency changes outside express authorization require separate approval.
5. Never treat UI visibility as authorization. Enforce access in trusted backend/database boundaries, minimize privileges, protect private data and secrets, and verify denial paths for affected functionality.
6. **No sub-agents or nested delegation.** Codex may discover and use **any relevant skill available and authorized in its current environment**, regardless of its name, category, author or whether it appears in this rules index; there is no fixed allowlist or numerical limit. Verify availability and read the skill instructions before use. **Using an available skill needs no additional approval; installing, updating or connecting a new skill requires explicit approval.** Skills do not override user scope, security rules or higher-priority instructions.
7. English for agent-authored engineering communication and documents unless explicitly requested otherwise. Preserve Slang resources and existing translated product strings. For product naming and academic distinctions, consult [GLOSSARY.md](GLOSSARY.md).
8. Never claim a change or test was completed without evidence. State failed, skipped, blocked or unverified checks clearly. Keep reports short and factual.
9. Keep rules durable and organized. **No tasks, schedules, one-off screen fixes, implementation requests, old test counts, or historical status reports** in these files. The current user request determines **what** to do; these rules determine **how** to work.

10. For UI changes, use the canonical spacing, component dimensions, typography and Material 3 states. Adapt to available width, preserve interaction targets and verify affected actions, localized layouts, text scaling and actual rendered before-and-after states. See [DESIGN.md](docs/ai/frontend/DESIGN.md) and [RESPONSIVE_ACCESSIBILITY.md](docs/ai/frontend/RESPONSIVE_ACCESSIBILITY.md).

## 12. Academic materials and timetables. Apply the [academic material and faculty timetable contracts](docs/ai/backend/AUTHORIZATION_RLS.md#academic-materials-and-faculty-timetables) whenever changing course files, audience selection, Schedule Builder, cancellation, room management, or timetable delegation.
2. Open only the rule you need

**Protocol:** Classify the current request → discover and use any relevant available skill(s) (not limited to listed categories) → open **one primary rule file/section** below → inspect narrow relevant code and contracts → add a secondary rule only if the actual change crosses its boundary. Do not preload `docs/ai/`, read the same unchanged file repeatedly, or open the index unnecessarily. For mixed/unclear requests, use [`CONTEXT_INDEX.md`](docs/ai/core/CONTEXT_INDEX.md) first.

| Concern in user request | Primary rule file |
|---|---|
| Project stack, versions, dependencies | [`TECH_STACK.md`](docs/ai/core/TECH_STACK.md) |
| Feature boundaries, domain layers, DI | [`ARCHITECTURE.md`](docs/ai/core/ARCHITECTURE.md) |
| Dart style, maintainability, API/error contracts | [`CODING_STANDARDS.md`](docs/ai/core/CODING_STANDARDS.md) |
| Flutter state, providers, async lifecycle | [`RIVERPOD.md`](docs/ai/frontend/RIVERPOD.md) |
| Routes, guards, navigation, deep links | [`NAVIGATION.md`](docs/ai/frontend/NAVIGATION.md) |
| UI/UX, visual design, components | [`DESIGN.md`](docs/ai/frontend/DESIGN.md) |
| Responsive layout, accessibility | [`RESPONSIVE_ACCESSIBILITY.md`](docs/ai/frontend/RESPONSIVE_ACCESSIBILITY.md) |
| Slang, Arabic/English, RTL/LTR | [`LOCALIZATION.md`](docs/ai/frontend/LOCALIZATION.md) |
| Supabase Auth, typed clients, APIs/RPCs | [`SUPABASE.md`](docs/ai/backend/SUPABASE.md) |
| PostgreSQL schema, migrations, transactions | [`DATABASE_MIGRATIONS.md`](docs/ai/backend/DATABASE_MIGRATIONS.md) |
| RBAC/ABAC, RLS, privacy, tenant isolation | [`AUTHORIZATION_RLS.md`](docs/ai/backend/AUTHORIZATION_RLS.md) |
| Storage, uploads, Realtime, private media | [`STORAGE_REALTIME.md`](docs/ai/backend/STORAGE_REALTIME.md) |
| Tests, contract tests, CI/CD, verification, performance, observability | [`TESTING.md`](docs/ai/quality/TESTING.md) |
| Context discipline, skill usage, reporting | [`AGENT_WORKFLOW.md`](docs/ai/core/AGENT_WORKFLOW.md) |

## 3. Default working loop

**Understand → route to rule/skill → inspect exact code → implement authorized change → validate relevant expected, failure and denial cases → review diff → report evidence.** Increase context or verification only for a demonstrated dependency, security risk, failure or explicitly broader request. Never infer that a rules file grants authorization to edit or deploy anything.
