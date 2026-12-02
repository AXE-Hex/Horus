# Context Index — Just-in-Time Rules and Skills

## Purpose

This document is an on-demand **routing table**, not an instruction to load every reference. Root `../../../AGENTS.md` is the only automatic entry point. The actual source checkout, verified current dependency versions, and current authorized backend contracts determine what really exists.

## Mandatory UI resource owner routing

When editing **color, user-facing copy, typography, spacing, icons, animation or reusable shared UI**, read `../frontend/RESOURCE_OWNERSHIP.md` as the authoritative single-source policy. For a purely localization request, use `../frontend/LOCALIZATION.md` with resource ownership; for a purely token change, use `../frontend/DESIGN.md` with resource ownership. Do not bulk-read unrelated documents.

## Deterministic selection protocol

1. Extract the **kind of concern** from the owner's request: design, state, navigation, backend, SQL, authorization, media, localization, quality or architecture.
2. Discover **any relevant skill** in the runtime, whether or not listed here. Verify availability and read its entry instructions. When a necessary skill is missing, follow `AGENT_WORKFLOW.md` for a clear **pre-install justification**, source/security verification, supported installation and reporting; never silently install or connect anything. Multiple complementary skills are allowed when useful.
3. Select the **single most relevant rule document** from the table below. Open a second one only for a demonstrated direct dependency or an affected security boundary. There is no fixed rule-file cap if safety demands more.
4. Locate implementation using the smallest reliable query: exact path, symbol, class, route, test name, RPC or table. Read targeted portions first and preserve the context already read.
5. Inspect only the runtime contracts implicated by this change. Avoid reading archived audits as if they were executable requirements.
6. If an essential rule or target source is missing, look for a verified current equivalent; stop the dependent change if correctness or safety cannot be established.

## Concern → rules → skill category

| Concern | Primary specialist | Secondary only when needed | Example skill category (not a restriction) |
|---|---|---|---|
| UI visual design, interaction, theme | `../frontend/DESIGN.md` | `../frontend/RESPONSIVE_ACCESSIBILITY.md`, `../frontend/LOCALIZATION.md` | Flutter/UI/UX design, accessibility |
| Responsive UI, text scale, desktop | `../frontend/RESPONSIVE_ACCESSIBILITY.md` | `../frontend/DESIGN.md`, `../frontend/NAVIGATION.md` | Adaptive Flutter, accessibility |
| Flutter state, providers, async lifecycle | `../frontend/RIVERPOD.md` | `ARCHITECTURE.md`, `../backend/SUPABASE.md` | Flutter/Riverpod |
| GoRouter, guards, deeplinks | `../frontend/NAVIGATION.md` | `../backend/AUTHORIZATION_RLS.md`, `../frontend/RIVERPOD.md` | Routing, Flutter |
| Code organization / new shared abstraction | `ARCHITECTURE.md` | `CODING_STANDARDS.md` | Clean code, Dart refactor |
| Dart APIs and review quality | `CODING_STANDARDS.md` | `ARCHITECTURE.md` | Dart, static analysis |
| Dependencies and SDK compatibility | `TECH_STACK.md` | `../quality/TESTING.md` | Flutter build, dependency analysis |
| Supabase Auth, clients, RPC integration | `../backend/SUPABASE.md` | `../backend/AUTHORIZATION_RLS.md`, `../backend/DATABASE_MIGRATIONS.md` | Supabase, API security |
| Schemas, migrations, database invariants | `../backend/DATABASE_MIGRATIONS.md` | `../backend/AUTHORIZATION_RLS.md`, `../quality/TESTING.md` | PostgreSQL, schema migrations |
| Roles, grants, multi-tenant access | `../backend/AUTHORIZATION_RLS.md` | `../backend/SUPABASE.md`, `../quality/TESTING.md` | Security, PostgreSQL RLS |
| Uploads, private media, subscriptions | `../backend/STORAGE_REALTIME.md` | `../backend/AUTHORIZATION_RLS.md`, `../backend/SUPABASE.md` | Secure storage, Realtime |
| Slang, pluralization, RTL/LTR | `../frontend/LOCALIZATION.md` | `../frontend/DESIGN.md`, `../frontend/RESPONSIVE_ACCESSIBILITY.md` | i18n/l10n |
| Testing, reliability, CI, release gates | `../quality/TESTING.md` | Only the affected technical document | Flutter QA, pgTAP, CI |
| Threat modeling, security scanning, secrets, dependency/SBOM, privacy | `../security/SECURE_DEVELOPMENT.md` | `../backend/AUTHORIZATION_RLS.md`, `../quality/TESTING.md` when applicable | Secure SDLC, app/API security |
| Offline writes, outbox, drafts, background push | `../reliability/OFFLINE_SYNC_NOTIFICATIONS.md` | `../frontend/RIVERPOD.md`, `../backend/STORAGE_REALTIME.md` | Offline reliability, notifications |
| Monitoring, crash handling, restore, rollout, capacity | `../operations/RELIABILITY_OBSERVABILITY_RECOVERY.md` | `../quality/TESTING.md`, `../backend/DATABASE_MIGRATIONS.md` | Observability, disaster recovery, release |
| Golden tests, WCAG, screen readers, screenshot diffs | `../quality/VISUAL_REGRESSION_ACCESSIBILITY.md` | `../frontend/RESPONSIVE_ACCESSIBILITY.md`, `../quality/TESTING.md` | Visual regression, accessibility |
| Token use, skills, concise reporting | `AGENT_WORKFLOW.md` | `TECH_STACK.md` | Agent-workflow skills |

**Important:** These categories are **illustrative discovery hints, not a skill whitelist**. Codex may use any other available relevant skill, and may install a genuinely necessary new one under the owner-authorized, justified-install procedure in `AGENT_WORKFLOW.md`. Confirm availability and actual installation before claiming use; provider/tool confirmation requirements remain binding.

## Evidence hierarchy and conflicts

1. **Highest:** applicable safety/security rules and the owner's latest explicit decision on intended product/architecture behavior.
2. **Reality check:** inspected current source, lockfiles, checked-in CI, actual database schema/permissions when safely accessible, and freshly executed tests.
3. **Rules:** this package, whose design is based on documented owner choices; source-specific implementation facts may be superseded by verified newer checkout.
4. **Historical only:** dated audits, old plans, snapshots, copied handoffs and unreproduced benchmark/test claims.

An older reference mentioning `flutter_bloc`, enabled sub-agents, dated build versions or another design direction does not override the approved Riverpod 3/no-delegation rules. When conflict concerns institutional policy, privilege or destructive operations, ask instead of guessing.

## Anti-patterns

- Loading every file under `docs/ai/` at startup.
- Reading the same unmodified file repeatedly.
- Running a full repository scan for a one-widget issue without demonstrated shared ownership.
- Treating an archived task list, snapshot or historical test report as a standing engineering rule.
- Treating a visual authorization check as backend enforcement.

## Context freshness and skill-selection invariants

- Before using any skill, verify availability and read its relevant entry instructions. To install a missing task-necessary skill, first give the owner a clear reason and follow `AGENT_WORKFLOW.md`; no skill name/category limit applies. A category label is not a verified identifier.
- When multiple concerns apply, choose a primary owner and record only the direct cross-boundary rule dependencies. There is no arbitrary safety-related reading cap.
- When prior file contents remain unchanged, reuse them; for concurrent updates, recheck only affected paths or interfaces.
- Rule documents never grant new tool permissions, privileged credentials, production access, or scope beyond the user’s latest explicit authorization. The owner has authorized **justified, task-necessary skill installation only**, not bypassing provider approvals or adding application dependencies.
