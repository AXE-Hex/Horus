# Technology Stack — Approved and Verified Boundaries

## Approved choices

| Area | Technology and role | Runtime verification source |
|---|---|---|
| Application | **Flutter / Dart** across supported platforms | `pubspec.yaml`, `pubspec.lock`, platform folders, CI, actual SDK |
| Application state | **Riverpod 3**, `flutter_riverpod`; relevant hooks/generated providers | Imports, `pubspec.lock`, provider definitions and tests |
| Routing | **GoRouter**, guarded nested routing and deep links | Router declarations and route tests |
| Localization | **Slang**, generated localization resources | Localization config, source resources, generator scripts |
| UI system | Material 3, HORUS semantic themes, shared components | Active theme and approved assets |
| Backend | Supabase Auth, API/PostgREST, RPC/functions | Current client wrappers and backend contract |
| Database | PostgreSQL, versioned SQL migrations, grants, RLS | Deployed schema (when authorized), migrations, pgTAP |
| Media / live updates | Supabase Storage and Realtime | Buckets/policies, subscriptions, storage code |
| DI | Canonical Riverpod providers and constructor injection | Existing DI/provider graph |
| Architecture | Feature-first modular monolith, pragmatic Clean Architecture | Present code/dependency boundaries |

## Non-negotiable compatibility

- **Riverpod 3 (`flutter_riverpod`) is the ONLY approved HORUS application and feature state-management framework.** Historical instructions recommending BLoC/Cubit or `flutter_bloc` are superseded. Never introduce or migrate toward those frameworks. Preserve and standardize Riverpod 3 using verified installed APIs and behavior-preserving refactoring.
- Flutter hooks and `setState` are allowed for **genuinely widget-local** interaction, animation, focus, selection and lifecycle; they are not a second application state system.
- Do not infer state-framework adoption from a **transitive** `provider` entry in `pubspec.lock`.
- Keep the canonical Supabase client and repository providers; do not introduce global singleton access or another DI container without an approved requirement.
- Avoid needless microservices, CQRS, event sourcing, alternate database engines, message brokers or third-party analytics that duplicate current capabilities.

## Version and dependency policy

1. Determine SDK and package versions from **the real checkout**, not historical documentation. Archived version numbers are only date-stamped observations.
2. Use dependencies already available; prefer established project packages and patterns.
3. New or updated dependencies can change behavior, supply-chain exposure, build artifacts and supported platforms; assess and ask for the necessary authorization first.
4. Do not edit generator output manually. Run the **repository-configured** generation scripts for Riverpod, Slang or other generated sources; do not invent commands if scripts differ.
5. Check Flutter web/desktop compatibility where affected: for example, a `dart:io File` path may fail on web; SDK/browser restrictions can differ.
6. Validate affected Android/iOS/web/desktop builds using configured environments, not merely because platform directories exist.
7. The Supabase project/service URL, tenant identities, academic bylaws and privileged access policies are **runtime context**, not constants to hardcode in rules.

## Layer-specific technology ownership

```text
Flutter widgets & navigation: presentation and user interaction
Riverpod providers/notifiers: application state and orchestration
Typed repositories/domain: business contracts and validation boundaries
Supabase client/RPC: untrusted-client-to-trusted-server interface
PostgreSQL constraints/grants/RLS: authoritative security and transactions
```

For architecture details see `ARCHITECTURE.md`; state lifecycle see `../frontend/RIVERPOD.md`; security see `../backend/AUTHORIZATION_RLS.md`.

## Tooling and dependency hygiene

- Check `pubspec.yaml`, `pubspec.lock`, installed Flutter/Dart versions, CI and platform configs together before diagnosing SDK or package mismatches.
- Treat generated code as generated: edit its sources and run only the generators configured by the checkout; include generated drift checks where the repo uses them.
- Do not infer application framework usage from a transitively locked package. A transitive `provider` dependency is not an instruction to use it for application state.
- Prefer maintained, already-approved packages. Confirm license, security implications, supported Flutter platforms and version constraints before recommending additions; obtain applicable approval before installation.
- Prefer a modular monolith and standard Supabase capabilities. Use external background services only when an authorized, verified requirement and operational design justify them.

## Technology decisions and forbidden substitutions

| Concern | Adopted approach | Do not silently substitute |
|---|---|---|
| Application state | **Riverpod 3 exclusively**, `flutter_riverpod`, existing compatible generator/hooks patterns where used | `bloc`, `flutter_bloc`, Cubit, GetX, MobX or any second application-state framework |
| DI | Riverpod providers + constructor injection | New service locator/DI container without a reviewed decision |
| Navigation | GoRouter and existing nested shell/deep-link contracts | Ad hoc navigation or blanket route replacement |
| Localization | Slang source files and configured generators | Hardcoded user-facing translations or an unapproved i18n rewrite |
| Material system | Material 3, verified HORUS semantic theme / ColorScheme | Global hardcoded colors, mismatched component libraries |
| Backend | Supabase / PostgreSQL, trusted RPCs and versioned migrations | Unapproved second persistence/auth system |
| Backend authorization | Scoped RBAC + contextual ABAC + RLS | Visibility-only authorization or broad admin grants |
| Quality | Focused unit/widget/integration/pgTAP/security checks + checked-in CI | Shallow mocks mistaken for end-to-end proof |

Package names above identify **decisions**, not a guarantee they are installed in the current checkout. Read `pubspec.yaml`, lockfile, CI and source before changing dependencies, generating code, or pinning versions.

## Version and maintenance contract

- Distinguish **approved architectural choices**, **installed package versions**, and **proposed additions**. Record differences instead of silently changing one to match another.
- Before dependency upgrades check transitive conflicts, Flutter/Dart SDK bounds, platform min SDKs, security advisories, generated-code compatibility and CI matrices. Require owner approval for external installation or lockfile churn outside scope.
- Maintain framework choice without rewriting stable Flutter code just for uniformity; migration must be behavior-preserving and separately justified.

## Additional engineering capabilities — gated, not mandatory new packages

The following are **engineering requirements or candidate integrations**, not changes to the approved Flutter + Riverpod 3 + GoRouter + Slang + Supabase stack and not claims of current installation:

| Capability | Decision | Where governed |
|---|---|---|
| Threat modeling, ASVS/MASVS alignment, SAST, secret/dependency/license scanning, SBOM, supply-chain integrity | Security review and verification gates; evaluate already configured tools first | `../security/SECURE_DEVELOPMENT.md` |
| Personal-data retention, deletion/archival, secure device storage, key and credential lifecycle | Enforce approved institutional/privacy rules; unspecified retention is **PENDING_DECISION** | `../security/SECURE_DEVELOPMENT.md` |
| Crash reports, privacy-safe telemetry, SLOs, performance budgets, backup/restore drills, incident handling | Operational contracts; Sentry/OpenTelemetry are **optional vendor choices**, never auto-install | `../operations/RELIABILITY_OBSERVABILITY_RECOVERY.md` |
| Durable offline outbox, idempotency, account-scoped drafts, safe background/push delivery | Implement per-feature when required and supported; FCM/APNs are **optional platform integrations** | `../reliability/OFFLINE_SYNC_NOTIFICATIONS.md` |
| Golden/visual-regression checks, WCAG 2.2 AA-focused accessibility verification | Risk-based CI, interaction and screen-reader acceptance | `../quality/VISUAL_REGRESSION_ACCESSIBILITY.md` |
| Feature flags, compatibility checks and progressive delivery | Only when reducing measurable rollout risk, never an authorization bypass | `../operations/RELIABILITY_OBSERVABILITY_RECOVERY.md` |

Review available license, SDK, build, security, privacy and hosted-cost constraints before adding **any** dependency. Riverpod 3 remains the **only** application state manager; do not introduce BLoC/Cubit or a parallel DI/state container.
