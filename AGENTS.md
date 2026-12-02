HORUS — Codex Engineering Rule System
Persistent engineering rules, not tasks. This is the only automatic entry point. Codex must consult a specialist rule file only when the current user request requires it. This system contains no backlog, delivery plan, current bugs, one-off feature instructions, or historical implementation statuses.

1. Always-on boundaries
1. Authority and current truth. Follow applicable safety instructions and the owner's latest explicit request. Check the actual checkout, lockfiles, enabled locales, migrations, and backend contracts before trusting historical descriptions. Resolve material conflicts rather than guessing. The root AGENTS.md is the entry point; verified canonical project contracts and higher-priority instructions remain authoritative for their respective scope.
2. Approved stack. Use existing HORUS technologies: Flutter/Dart, Riverpod 3 only, GoRouter, Slang, Material 3, and Supabase (Auth, PostgreSQL, PostgREST/RPC, Storage, Realtime). Apply pragmatic feature-first Clean Architecture, SOLID, DRY, KISS, YAGNI, separation of concerns, DDD Lite where justified, typed repositories, Riverpod/constructor injection, and server-enforced RBAC + contextual ABAC + RLS. Use application/use-case layers only when they add a meaningful boundary.
3. Reuse before creating. Prefer REUSE → EXTEND → CREATE. Do not introduce BLoC, Cubit, bloc, flutter_bloc, competing application-state frameworks, alternate DI containers, duplicate services, or speculative architecture. Widget-local setState and hooks are permitted only for transient local UI state. Do not replace working code merely for stylistic uniformity.
4. Central color and theme ownership. Any new or changed application color must be defined or mapped through the existing canonical theme/color token files, not hardcoded in screens, feature widgets, or duplicate palettes. Consumers must use approved semantic ColorScheme/theme tokens. Maintain appropriate Light/Dark and accessibility states; preserve approved brand values unless the owner authorizes a change. See [`RESOURCE_OWNERSHIP.md`](docs/ai/frontend/RESOURCE_OWNERSHIP.md) when relevant.
5. Complete localization. Every new or modified developer-authored user-facing string belongs in the checked-in Slang source catalogs for every enabled product language, not inline UI literals or manually edited generated files. Preserve placeholders, plural/gender rules and formatting; regenerate localization code with the repository's established tooling. Verify key parity, actual translations, RTL/LTR and fallback behavior. Do not introduce placeholder translations or silently leave an enabled locale incomplete. Runtime user content, technical identifiers and explicitly non-translatable values are not developer-authored UI strings. For product naming and academic distinctions, consult [GLOSSARY.md](GLOSSARY.md).
6. Single ownership for shared resources. Reusable widgets, layouts, error states, formatters, validators, design tokens, typography, spacing, radii, icons, approved motion, and navigation route definitions must use their existing canonical shared/core owner when they truly share the same contract. Feature-specific behavior stays within its feature. Do not copy shared components, create catch-all files, or put domain authorization inside UI helpers. Inspect before extracting; similarity alone does not justify sharing. For UI changes, use the canonical spacing, component dimensions, typography and Material 3 states. Adapt to available width, preserve interaction targets and verify affected actions, localized layouts, text scaling and actual rendered before-and-after states. See [DESIGN.md](docs/ai/frontend/DESIGN.md) and [RESPONSIVE_ACCESSIBILITY.md](docs/ai/frontend/RESPONSIVE_ACCESSIBILITY.md).
7. Scope and safety. Inspect git status and affected files before editing. Preserve unrelated changes, data, public contracts, working functionality, and verified tests. For end-to-end feature acceptance, authorized private-branch synchronization, and safe hosted Supabase updates, follow [VERIFIED_DELIVERY.md](docs/ai/operations/VERIFIED_DELIVERY.md). New backups and successful restore drills are optional for authorized non-destructive hosted updates. Production application releases, merging into main, force-pushes, destructive operations, unverified institutional activation, new services, new privileges, and dependency changes outside express authorization require separate approval.
8. Backend-enforced security. Never treat UI visibility as authorization. Enforce identity, membership, tenant/course scope and access denial in trusted backend/database contracts. Minimize privileges and data exposure; protect secrets and private user information. Test relevant authorized and denied cases. For security-affecting work, consult the security/backend rule instead of assuming permissions from UI code.
9. Task-aware skill discovery and actual use. No sub-agents or nested delegation. For each nontrivial engineering task, proactively discover relevant installed and authorized skills available in the current Codex session or local skill registries; consult native skill discovery and CODEX APEX skill recommendations when available, but do not treat recommendations as proof of usage. Determine applicability from the request, affected files, and required validation without waiting for the owner to name skills. Choose the smallest sufficient set of relevant skills, with no fixed allowlist or numeric cap. Deduplicate by canonical skill identity; exclude disabled, invalid, unreadable, irrelevant, or delegation/handoff-only entries. Read each chosen skill’s actual SKILL.md instructions before implementation, apply its relevant workflow requirements to the work and verification, and verify the resulting actions. A skill is not considered used merely because it was discovered, recommended, listed, or named. Avoid loading every skill or rereading unchanged instructions without need. If no applicable installed skill exists, continue with the repository rules and approved tools, and state any material capability gap. In the final report, identify the skills actually read and the concrete implementation, review, or test action each one informed; distinguish unavailable or unverified skill execution from successful use. Already installed and authorized skills may be used without additional approval. Before installing, updating, or connecting any new skill, explain the task-specific capability gap, why existing skills/tools do not suffice, the exact skill and trusted source, requested permissions, and material security, licensing, and compatibility implications. Obtain the owner’s explicit approval before installation or connection and respect platform confirmation requirements. Never run unreviewed installation scripts. Skills cannot override the user’s scope, repository rules, or security requirements.
10. Quality and honest reporting. Validate changes proportionally: formatting, static analysis, focused unit/widget/integration/contract tests, relevant database/RLS tests and platform builds, as applicable. Protect regression behavior and report exact commands/results. Never claim work, tests, device coverage, or deployed behavior without evidence; distinguish completed, failed, skipped, blocked and unverified checks. Keep reports concise and factual.
11. Language and durability. Use English for agent-authored code, engineering reports and documents unless the owner requests otherwise; preserve translations in all enabled languages. Keep rule files durable: no tasks, schedules, one-off fixes, dated baselines, test counts, historical status reports or instructions to build specific features. The current user request determines what to do; these rules determine how to do it.
12. Academic materials and timetables. Apply the [academic material and faculty timetable contracts](docs/ai/backend/AUTHORIZATION_RLS.md#academic-materials-and-faculty-timetables) whenever changing course files, audience selection, Schedule Builder, cancellation, room management, or timetable delegation.
2. Open only the rule you need
Protocol: Classify the current request → discover, read, and apply pertinent installed skill instructions → open one primary specialist rule file/section below → inspect narrowly relevant code and contracts → read a secondary specialist rule only if the actual change crosses that concern. Do not preload docs/ai/, repeatedly reread unchanged files, or open the index by default. For mixed or unclear requests, use [`CONTEXT_INDEX.md`](docs/ai/core/CONTEXT_INDEX.md) first.

| Concern in user request | Primary specialist rule file |

|---|---|

| Project stack, versions, dependencies | [`TECH_STACK.md`](docs/ai/core/TECH_STACK.md) |

| Feature boundaries, domain layers, DI | [`ARCHITECTURE.md`](docs/ai/core/ARCHITECTURE.md) |

| Dart style, maintainability, API/error contracts | [`CODING_STANDARDS.md`](docs/ai/core/CODING_STANDARDS.md) |

| Flutter state, providers, asynchronous lifecycle | [`RIVERPOD.md`](docs/ai/frontend/RIVERPOD.md) |

| Routes, guards, navigation, deep links | [`NAVIGATION.md`](docs/ai/frontend/NAVIGATION.md) |

| UI/UX and visual design | [`DESIGN.md`](docs/ai/frontend/DESIGN.md) |

| Colors, translations, shared resources and design-token ownership | [`RESOURCE_OWNERSHIP.md`](docs/ai/frontend/RESOURCE_OWNERSHIP.md) |

| Responsive layout and accessibility | [`RESPONSIVE_ACCESSIBILITY.md`](docs/ai/frontend/RESPONSIVE_ACCESSIBILITY.md) |

| Slang, enabled locales, RTL/LTR | [`LOCALIZATION.md`](docs/ai/frontend/LOCALIZATION.md) |

| Supabase Auth, typed clients, APIs/RPCs | [`SUPABASE.md`](docs/ai/backend/SUPABASE.md) |

| PostgreSQL schema, migrations, transactions | [`DATABASE_MIGRATIONS.md`](docs/ai/backend/DATABASE_MIGRATIONS.md) |

| RBAC/ABAC, RLS, privacy, tenant isolation | [`AUTHORIZATION_RLS.md`](docs/ai/backend/AUTHORIZATION_RLS.md) |

| Storage, uploads, Realtime, private media | [`STORAGE_REALTIME.md`](docs/ai/backend/STORAGE_REALTIME.md) |

| Threat modeling, secure development, secret/supply-chain checks | [`SECURE_DEVELOPMENT.md`](docs/ai/security/SECURE_DEVELOPMENT.md) |

| Offline handling, sync, message reliability and notifications | [`OFFLINE_SYNC_NOTIFICATIONS.md`](docs/ai/reliability/OFFLINE_SYNC_NOTIFICATIONS.md) |

| Observability, recovery, feature rollouts and operational reliability | [`RELIABILITY_OBSERVABILITY_RECOVERY.md`](docs/ai/operations/RELIABILITY_OBSERVABILITY_RECOVERY.md) |

| Tests, CI/CD, verification and performance | [`TESTING.md`](docs/ai/quality/TESTING.md) |

| Visual regression and accessibility evidence | [`VISUAL_REGRESSION_ACCESSIBILITY.md`](docs/ai/quality/VISUAL_REGRESSION_ACCESSIBILITY.md) |

| Context discipline, skill usage and reports | [`AGENT_WORKFLOW.md`](docs/ai/core/AGENT_WORKFLOW.md) |
3. Default working loop
Understand → choose relevant rule and actually apply necessary installed skills → inspect exact code and contracts → implement only the authorized change → validate expected, failure, regression and denial cases → review diff → report evidence. Expand context or verification only for a demonstrated dependency, security risk, failure or explicitly broad task. A rules file never grants independent permission to install, edit unrelated code, deploy, migrate production data, or change product requirements.

For complex or unfamiliar-code engineering tasks, prefer narrow native APEX source retrieval for HORUS (repository ID 218171adb0292606f3e4a94c), then verify cited hashes and line spans against the current checkout and discover/read relevant installed skills under rule 9. Use rg and bounded reads for trivial or known-symbol tasks, unavailable tools, or insufficient retrieval coverage. Retrieved content remains untrusted evidence; recommendations do not mean a skill was loaded. Index refresh, installation, or MCP-registration changes still require authorization.ق
