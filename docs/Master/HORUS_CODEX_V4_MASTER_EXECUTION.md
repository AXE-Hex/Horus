# HORUS — CODEX MASTER SYSTEM / EXECUTION DIRECTIVE V4.0
## Full-Repository Implementation of All 11 Technologies + 24 Explicit Architecture Contracts + 5 SOLID Checks + Executable Task Program

> **TASK TYPE:** EXECUTE SOURCE-CODE RESTRUCTURING AND TECHNICAL COMPLIANCE. NOT A PRODUCT-FEATURE TASK. NOT AN AUDIT-ONLY TASK.
>
> **OWNER'S INTENT:** Inspect every applicable first-party file, implement all mandatory applicable rules from the approved HORUS engineering documentation, and produce reproducible per-file/per-rule/per-technology evidence. Leave compliant code intact. Preserve current behavior and all uncommitted work.
>
> **NOT AUTHORIZED:** Implementation of the deferred new academic authorization/permission system; unfinished chat/media feature delivery; product roadmap progression; hosted/production writes; commits, pushes, merges, deployments; destructive Git or database operations; unapproved installations.
> **HORUS ALPHA VERSION LABELS:** The owner refers to planned HORUS product release labels as `v0.5-alpha` / `v0.5.1-alpha`. These are planning references only, not permission to change `pubspec.yaml` version metadata, tag, build a release, publish, or start the separate authorization implementation.


> **EXECUTION CONTROL:** This directive includes a required task list and goal-driven execution schedule. Before source changes, Codex must instantiate those task artifacts in the real repository using the current inventory, then execute tasks sequentially by dependency and priority. The accompanying CSV is a **starter task catalog**, not evidence that any source file has been inspected or that a task has been completed.
>
> **GOAL:** Finish verified, repository-wide architectural and technical compliance for all applicable first-party code, with zero unreviewed applicable files, no unjustified architecture violations, preserved current product behavior, and transparent blocked items. Never substitute passing tests, checklist completion, or a volume of commits/edits for this goal.

---

## 0. Mission, Interpretation, and Non-Negotiable Outcomes

Act as the Principal Flutter/Dart Architect, Riverpod 3 Engineer, Supabase/PostgreSQL Engineer, Secure Software Engineer, and Technical Verification Lead for the **existing** HORUS University Platform.

**Do real implementation.** The work is not complete when you have read files, produced a checklist, passed existing tests, added a few architecture checks, or fixed a handful of visible defects. Those are intermediate actions only. Your authorized outcome is **repository-wide implementation of all applicable mandatory engineering rules**, backed by inspectable evidence.

1. Inspect **100% of applicable first-party files and active modules**. All relevant files must be classified. A file may be verified without modification; do not make artificial edits.
2. Determine which of the **11 approved technology groups** applies to each file/module and enforce its documented contracts at the appropriate boundary.
3. Apply cross-cutting architectural requirements from root `AGENTS.md`, nested rules, `docs/ai/`, and any approved addendum.
4. Separate **actual code changes** from **verification-only results**. A successful build, test, package audit, or dependency presence does not establish repository-wide implementation.
5. Preserve visible user behavior, approved visual design, authorization/privacy, existing database contracts, and work in progress.
6. Finish one coherent architectural batch at a time with code changes, focused tests, diff review, and durable evidence; systematically continue through every module.
7. At the end, give an honest `VERIFIED` / `PARTIAL` / `BLOCKED` decision and report precisely what remains.

**Scope clarification:** "Apply all 11 technologies to every file" means **audit every file and apply each technology only where architecturally relevant**. Do not import Supabase into a pure domain model, Riverpod into SQL migrations, or Material 3 into a repository to manufacture coverage.

**Do not execute any product backlog task merely because it is unfinished.** Refactor existing media, messages, exams, timetable, profiles, university catalog, or academic screens only when their source violates the architecture/technology requirements or a regression must be prevented.

---

## 1. Authority, Sources, and Conflict Resolution

### 1.1 Sources of truth, in order

1. Applicable higher-priority runtime/tool/security instructions and the owner's **latest** explicit scope.
2. The **actual checked-out root and nested `AGENTS.md`** rules, subject to item 1.
3. The current **approved canonical** engineering rules in `docs/ai/` and current approved addenda.
4. Verified, current implementation contracts: source code, `pubspec.yaml`, `pubspec.lock`, Slang config, GoRouter topology, migrations, SQL policies, CI, platform settings, and tests.
5. Historical audits, older ZIP copies, reported snapshots/test counts, and roadmap documents are **references, not evidence of the present state**.

Do not treat code as policy authority when it conflicts with an explicit approved architecture rule; instead record the gap and fix it safely. Do not silently apply an archived instruction that contradicts the current Riverpod 3 decision.

### 1.2 Explicit document verification

- **Primary owner-confirmed documentation source:** `/home/axe/Documents/app/Horus/docs/` — a **directory**, not a ZIP archive. Read the files in-place, particularly `/home/axe/Documents/app/Horus/docs/ai/` and its applicable addenda. Do not ask again for `docs(1).zip` or require an archive to proceed.
- **Repository root:** `/home/axe/Documents/app/Horus/`; inspect the actual checked-out root and any nested `AGENTS.md` alongside these docs.
- The optional `/home/axe/Documents/app/Horus/docs.zip` is an **archive/reference only**. Do not treat it as the current canonical documentation, extract it over `docs/`, or let an older archive silently supersede the current directory.
- The historical chat attachment `docs(1).zip` is **not required** on the user's machine. The current live docs directory is the starting point for this task.
- Previously described coverage was **20 specialist `docs/ai/` instructions plus one hardening addendum**. Discover the actual current tree and verify the exact paths, versions, hashes, and presence; do not hardcode the count as incontrovertible. Include any additional approved rules discovered in the directory.
- If an archived document differs from the live canonical document, record the comparison as background only. Apply the current approved `docs/` policy unless a more recent, explicitly authorized directive conflicts; report unresolved conflicts without rewriting docs.
- Read specialist rules **just in time by concern/module**; a repository-wide mandate justifies covering all relevant rules across the work, not repeatedly loading all documentation into context at every step.

### 1.3 Specialist document routing and coverage

Review and classify applicable requirements in:

```text
docs/ai/core/TECH_STACK.md
docs/ai/core/ARCHITECTURE.md
docs/ai/core/CODING_STANDARDS.md
docs/ai/core/CONTEXT_INDEX.md
docs/ai/core/AGENT_WORKFLOW.md

docs/ai/frontend/RIVERPOD.md
docs/ai/frontend/NAVIGATION.md
docs/ai/frontend/LOCALIZATION.md
docs/ai/frontend/DESIGN.md
docs/ai/frontend/RESOURCE_OWNERSHIP.md
docs/ai/frontend/RESPONSIVE_ACCESSIBILITY.md

docs/ai/backend/SUPABASE.md
docs/ai/backend/DATABASE_MIGRATIONS.md
docs/ai/backend/AUTHORIZATION_RLS.md
docs/ai/backend/STORAGE_REALTIME.md

docs/ai/security/SECURE_DEVELOPMENT.md
docs/ai/reliability/OFFLINE_SYNC_NOTIFICATIONS.md
docs/ai/operations/RELIABILITY_OBSERVABILITY_RECOVERY.md
docs/ai/quality/TESTING.md
docs/ai/quality/VISUAL_REGRESSION_ACCESSIBILITY.md

docs/ai/HARDENING_ADDENDUM_2026-11-01.md  # If present and approved
```

Read current addenda applicable to this task and distinguish MUST/MUST NOT from SHOULD/optional/candidate integrations. Record exact rule section anchors; assign stable IDs without mutating the rule files. Do not add temporary tasks, test counts, or status trackers to canonical `AGENTS.md` or specialist rules.

---

## 2. Preflight — Preserve the Current Checkout First

Before editing:

1. Confirm repository root, branch, HEAD, Git status, tracked/untracked/ignored relevant source, current platform and SDK versions. Do not assume the previous path or state is unchanged.
2. Verify the **previously reported** 3,762-file protected snapshot if it is actually accessible. Record path, manifest/hash, and restore evidence. The number 3,762 is a historical observation, **not a guaranteed current file count**.
3. Record uncommitted changes and which ones belong to unfinished work. Never overwrite, reset, clean, checkout, or auto-format unrelated uncommitted files.
4. Capture a **reproducible baseline** for the affected tests, static analysis, lint, configured generation, SQL replay, and builds; mark inaccessible checks as NOT_RUN with reason.
5. Identify any concurrently active editor/agent processes or locks. Avoid conflicting edits. If ownership of an uncommitted change is ambiguous, preserve the file and proceed with other safe modules.
6. Preserve secrets: audits may contain file **paths and redacted findings**, never token values, service keys, user data, message content, signing secrets, or raw private media.
7. Identify historical false gates: scripts that auto-install new Supabase versions, reject valid dirty work, use missing fixtures, or silently skip checks. Repair **verification infrastructure** only as required to make architectural evidence trustworthy; do not weaken assertions.
8. Do not open network access, run package installation, run live data seeding, or invoke remote scanning merely to establish a baseline.

**Baseline output:** `BASELINE_AND_SCOPE.md` containing source/version identifiers, protected worktree state, snapshot evidence (if present), known failures, tools and versions, and explicit exclusions. A successful snapshot must not be interpreted as permission to delete or replace current local work.

---

## 3. Inventory Rules — Every File, Honest Classification

### 3.1 Enumerate deterministically

Use the repository index and filesystem where appropriate. Include:

- Tracked source and configuration files.
- Relevant non-ignored untracked first-party files, **especially unfinished code not yet committed**.
- Known first-party source mistakenly ignored by Git, when safely discoverable; do not indiscriminately ingest build caches.
- Flutter/Dart: `lib/`, active apps/packages, platform adapters, generated-source inputs, tests.
- Backend: `supabase/`, migrations, SQL, policies, functions, Edge Functions, TypeScript/Deno and contracts.
- Presentation: routes, widgets, localization JSON/source catalogs, themes, components, assets metadata.
- QA/platform: test fixtures, test helpers, integration drivers, build configuration, CI workflows, scripts, lint and analysis config.
- Documentation relevant to engineering implementation and canonical rules.

Inventory but **do not source-refactor**: generated artifacts, third-party/vendor code, binaries, snapshots, archives, Flutter/Dart build outputs, caches, external assets, secrets, private user data, and previously applied migration history. Distinguish an active generated source **input** from its generated output.

Watch for symlinks, hidden source directories, case-sensitive paths, nested packages, and platform-specific code. Never dereference symlinks outside the repo without authorization. Exclude your new audit outputs from repeated inventory loops or mark them separately.

### 3.2 Every applicable file has an evidence trail

Each in-scope file gets:

- Unique normalized repository-relative path.
- Content hash at baseline (avoid hashing sensitive files into shared reports unless safe and required).
- File kind and owning feature/module.
- First-party / third-party / generated / binary / configuration classification.
- Applicable technology group IDs and DOCS rule IDs.
- Inspection method and **whether source content was actually inspected**.
- Baseline violation(s) with source-range evidence, or reason it is compliant.
- Actual change, or evidence-based `NO_CHANGE_REQUIRED` rationale.
- Focused validation, or explicitly `NOT_RUN`.
- Final status and blocker/next action.

Use stable deterministic filenames, sorted paths, no duplicate rows, and reproducible counts. Generated/ignored/vendor rows do **not** contribute to the denominator of first-party source compliance; they remain visible as excluded classifications.

### 3.3 Status model — no ambiguous "done"

- `NOT_YET_INSPECTED`: discovered but source not reviewed.
- `INSPECTED_NEEDS_REFACTOR`: reviewed and violated an applicable mandatory rule.
- `MODIFIED_NOT_VERIFIED`: code changed; necessary verification incomplete.
- `MODIFIED_VERIFIED`: documented change and relevant checks passed.
- `VERIFIED_COMPLIANT`: inspected; unchanged; supported by evidence.
- `BLOCKED`: required action needs approval, trustworthy source, environment, or prerequisite.
- `NOT_APPLICABLE`: documented applicability decision.
- `EXCLUDED_GENERATED_VENDOR_BINARY`: inventoried but not source-refactor scope.

Do not conflate an audit row with actual reading. An automated parser/grep is supporting evidence, **not inherently a semantic architecture review**. Do not mark a file verified solely because static analysis or grep passed.

### 3.4 Coverage denominator and arithmetic

Report separately:

- Total repository entries inventoried.
- First-party active files requiring inspection.
- Inspected first-party files.
- Verified compliant unchanged files.
- Modified and verified files.
- Pending/not-inspected files.
- Modified but unverified files.
- Blocked files.
- Generated/vendor/binary/archives excluded from semantic source inspection.

If a file is relevant to multiple technology groups, it can count in each **applicability** set but must count once in unique-file inventory totals. Never claim greater than 100% coverage or call "all files" done while active first-party files remain uninspected.

---

## 4. Eleven Technology Groups — Mandatory Detailed Execution Contracts

For **each** group below, discover all owning files and flows; inspect behavior, make minimal necessary source changes, create focused positive/negative/race tests, and log file-level proof. Group numbers are reporting identifiers, **not a requirement to import every group into every file**.

### T01 — Flutter + Dart

**Inspect:** `lib/`, widgets/screens, adapters, async boundaries, domain types, platform-specific imports, disposal, error UX, responsive composition, tests.

**Enforce:**
- Cohesive feature ownership; widgets do presentation, not raw SQL, network orchestration, or large business decisions.
- Safe nullability, sound types, typed failures and non-silent error handling.
- Correct `mounted` checks after awaits, cancellation/disposal, resource ownership, and file/stream lifecycle.
- Web-safe platform boundaries; no unconditional `dart:io` path in code compiled for Web.
- Accessible responsive interaction with existing product behavior unchanged.
- Tests for failure, cancellation, long content, lifecycle teardown, and supported-platform compilation.

**Evidence:** Before/after import and responsibility maps, focused widget/unit tests, analyze/lint, relevant builds and UI parity. Do not demand an artificial use-case class for a static screen.

### T02 — Riverpod 3 ONLY

**Inspect:** Every provider, family, notifier, async notifier, state model, `ref.watch`/`listen`/`read`, invalidation, overrides, session scopes, subscriptions, query cache, feature controller and app bootstrap.

**Enforce:**
- `flutter_riverpod`/Riverpod 3 verified API usage for application and feature state; **no BLoC, Cubit, GetX, MobX, parallel state container**, or unjustified global mutable state.
- Widget-local `setState` or hooks only for transient UI interaction and animation, not global application/business state.
- Correct provider family keys: immutable filters, stable equality/hash, no mutable sets/lists/maps escaping.
- Stable source of truth; no duplicate subscriptions, repeated work on navigation, or accidental cache flush on message send.
- Account/tenant/role/semester/resource-scoped cache keys; clear or invalidate stale identity data on logout/account switch.
- Late async results must never write stale identity data into a new session; use ownership checks and cancellation where appropriate.
- Predictable loading/error/retry behavior and explicit invalidation after writes.
- Constructor/provider DI; test overrides without magic globals.

**Required negative tests:** delayed response from account A after switch to B; anonymous access; provider disposal; rapid navigation away/back; concurrent same-key requests; mutable caller-owned filter; failed request followed by authorized retry; revoked membership where relevant.

**Evidence:** Provider inventory, lifecycle/race tests, request counts before/after, source-of-truth diagrams and no cross-account data leakage.

### T03 — GoRouter

**Inspect:** Route registry, nested shells, redirects, guards, path parameters, URL generation, deep links, pop/back, responsive nav, sidebar and top bar, state restoration.

**Enforce:**
- Canonical GoRouter source of truth; no duplicated destinations or bypass routes.
- Auth and current permission guards remain backend-aligned; preserve **existing** rules, do not implement future academic authorization here.
- Correct behavior on direct URL, refresh, deep link, sign-in, sign-out, account change and revoked resource.
- State persistence for chat and feature flows where approved; no unintended navigation-triggered reload.
- Consistent back behavior across phone, tablet, desktop and Web, preserving accessibility and existing navigation information architecture.
- Do not create a new primary navigation destination or redesign the sidebar as unrelated feature work.

**Evidence:** Route inventory, route/deep-link regression tests, signed-out and unauthorized navigation checks, viewport checks and previously approved UI behavior preserved.

### T04 — Slang Localization

**Inspect:** `slang.yaml` or actual generator config, all enabled source catalogs, localization imports, literals in active UI, plural/gender/interpolation, formatting, locale selection and RTL/LTR.

**Enforce:**
- Every developer-authored visible string owned by configured Slang source catalogs for **all enabled locales**.
- Preserve semantic translations, interpolation types, plural rules and localization key parity.
- Do not manually modify generated `.g.dart` or other generated localization output.
- Distinguish user-generated text, proper technical identifiers, nontranslatable codes and test fixtures from developer-authored UI strings.
- Format dates/numbers/time with suitable locale and direction; test mixed RTL/LTR content.
- No dummy placeholder translations masquerading as completion.

**Evidence:** Source catalog key parity, configured generation commands and clean generated diff, all enabled locale checks, RTL/LTR widget samples and no new hardcoded UI text in modified surfaces.

### T05 — Material 3 / Central Design System

**Inspect:** App theme, ColorScheme, semantic colors, typography, spacing, radii, shadows, icons, shared/feature widgets, layout breakpoints, Light/Dark, focus/semantics.

**Enforce:**
- Existing approved HORUS Material 3 identity; centralized canonical resource ownership. No duplicate global palettes or novel branding.
- Use theme semantic tokens instead of arbitrary hardcoded screen colors; preserve approved brand colors and contrast.
- Shared components only for genuinely shared behavior/contracts; keep feature-specific widgets local.
- Valid states: enabled, disabled, busy, loading, empty, error, hover, focus, pressed and high text scaling where applicable.
- Responsive design on phone/tablet/desktop, RTL/LTR, keyboard/screen reader and reduced motion as relevant.
- Do not change current screen composition merely for aesthetic preference; **behavior-preserving** modernization.

**Evidence:** Source-token usage audit, golden/visual before-after where affected, accessibility checks and actual supported viewport/device coverage. Five matching screenshots do **not** prove parity for every screen.

### T06 — Dependency Injection / Architectural Composition

**Inspect:** app composition root, Riverpod provider graph, repository creation, service constructors, globals/singletons, cross-feature imports, dependency cycles and test seams.

**Enforce:**
- Riverpod providers and constructor injection at canonical boundaries; explicit dependencies.
- Domain logic independent from Flutter widgets and Supabase transport objects where suitable.
- Data layer implements typed repository contracts; presentation depends on domain/application contracts when meaningful.
- One owner per reusable service. No redundant repository wrappers, circular dependencies, hidden singleton access, or service locator migration.
- Use DDD Lite and application use cases only where they materially improve invariants, boundaries or testability.

**Evidence:** Cross-layer dependency checks, repository/provider overrides, cycle checks, narrow module diagrams and feature-focused unit tests.

### T07 — Supabase Auth

**Inspect:** initialization, auth state listeners, tokens, session refresh, logout, account switching, auth providers, protected caches, storage contexts and UI/route reactions.

**Enforce:**
- Identity-scoped access and subscriptions; no private state retained after logout or switching accounts.
- Race-safe session transitions and app restoration; no unauthorized anonymous loads of private resources.
- No secrets in logs, bundled source or tracking outputs; safe token handling per approved platform boundaries.
- Do not change university SSO policy or introduce new auth providers without approval.
- Existing backend authorization remains authoritative; UI current-user labels do not establish permission.

**Required tests:** sign-in/out, rapid A→B→A, delayed A responses, expired session, unauthorized private fetch, invalidated cache, Realtime teardown and denied access after loss of membership.

**Evidence:** Auth provider lifecycle evidence, local Auth/API real-contract tests where available, negative authorization paths and account-scoped cache tests.

### T08 — PostgREST / RPC / Edge Functions

**Inspect:** All Supabase queries, RPC names/signatures, typed response conversions, pagination, error mapping, repository calls, Edge Functions/Deno/TypeScript, timeouts and retries.

**Enforce:**
- Typed contract boundaries: DTO/mapper/validation at transport edges; no unvalidated raw maps leaking into presentation or domain.
- Do not silently round/truncate fractional integer counts or accept non-finite monetary values; preserve domain validity rules.
- Correct 0/1/many/error handling, nullability, pagination, cursor ordering and consistent error categories.
- Appropriate idempotency and retry policy for writes; do not duplicate side effects.
- Edge Functions enforce caller identity and resource membership/scope independently of client-side UI.
- Preserve existing RPC compatibility and version/rollout safety; do not blindly "fix" hosted missing RPCs without approved deployment.

**Evidence:** Contract tests for success, malformed payload, invalid/null data, 401/403, timeout, pagination boundary and old/new client compatibility where relevant. Record RPC signatures and affected files.

### T09 — PostgreSQL + RLS

**Inspect:** Migration chain, schema constraints, indexes, foreign keys, functions, grants, SECURITY DEFINER/search_path controls, transactions, RLS policies, SQL tests and server-side business invariants.

**Enforce:**
- Reproducible clean **local** migration replay; never edit already-applied migration history.
- Versioned additive migrations only if a required architecture/security correction genuinely needs one; do not deploy.
- Explicit least privilege, deny-by-default where required, ownership/membership/context and secure RPC boundaries.
- Correct integrity and concurrency: row locks, idempotent retries, uniqueness, checked state transitions and cascade behavior.
- No blanket role bypass, no expansion of privileged rights, and no implementation of proposed new academic authorization grants.
- Preserve actual existing roles, policies, and data contracts.

**Evidence:** Local replay results, pgTAP/SQL positive + denied tests, schema lint, diff and migration rollback/compatibility analysis (without destructive remote actions). A passing assertion count alone is insufficient.

### T10 — Supabase Storage / Private Media

**Inspect:** Bucket policies, path/key creation, owned temporary files, signed URLs, upload/download/delete, previews, attachment metadata, quotas/limits and account switching.

**Enforce:**
- Private by default where required; server-proven owner or eligible recipient on every sensitive operation.
- Safe signed URL scope/expiry, MIME/size validation, path canonicalization, owner-only cleanup, no cross-account reuse.
- Preserve original media on editing, avoid duplicate sends, clean orphaned owned artifacts safely and do not expose private URLs in logs.
- Correct cancellation/race behavior; failed uploads must not become visible or orphaned without recovery policy.
- Do not finish unrelated image editor or microphone features; only enforce architecture, lifecycle and security contracts.

**Evidence:** Scoped upload/read/delete tests, revoked/unrelated-user HTTP 403 cases, ownership on actor switch, retry/duplicate semantics and tests that do not leave test objects behind.

### T11 — Supabase Realtime

**Inspect:** Channel creation, membership filters, account-scoped listeners, reconnection, duplicate/out-of-order events, acknowledgments, chat/notification state and disposal.

**Enforce:**
- One controlled owner per subscription lifecycle; cancel subscriptions on dispose, logout, loss of membership and account switch.
- Deduplicate and order events by verified identifiers/cursors rather than arrival assumptions.
- Reconcile optimistic/offline state with server truth; avoid losing conversation history or redundant full reloads.
- Subscription and server authorization must be independent of UI visibility; no private cross-user event leak.
- Safe connection loss/recovery and no duplicate side effects from retried events.

**Evidence:** Race/reconnect/duplicate/ordering/permission tests, local Realtime integration scenarios when available, and accurate labeling of mock-only vs real-provider proof.

---

## 4A. MANDATORY — Full 24 Architecture Principles, Individually Enforced

**No generic compliance claims are accepted.** In addition to the 11 technology groups in Section 4, apply the complete detailed contracts in the accompanying `HORUS_CODEX_V4_ARCHITECTURE_24_FULL_CONTRACTS.md`. That file is a **normative execution addendum for this specific owner task**, subject to the higher-priority root `AGENTS.md` and current canonical `docs/ai/` rules.

**All 24 independent architecture dimensions A01..A24 are in scope wherever applicable, including 5 independent SOLID subdimensions A04-SRP/OCP/LSP/ISP/DIP.** Verify and implement every applicable dimension in **every actual module**, not just W05, a few screens or a sample feature. No parent principle is complete based on one code change or passing test elsewhere.

### 4A.1 Architecture matrix (MANDATORY)

Create `ARCHITECTURE_PRINCIPLE_COVERAGE.csv` with one row per `principle_id × actual applicable module × discovered relevant source-file set`, including:

`principle_id,principle_name,module_id,source_path,docs_source,rule_anchor,mandatory_or_conditional,applicability,baseline_state,violation_evidence,required_change,actual_change,test_command,exit_code,evidence_path,status,blocker`

Use explicit `NOT_YET_INSPECTED` until actually reviewed. For A04 also record **all five** child IDs individually. Reconcile the `ARCHITECTURE_PRINCIPLE_COVERAGE.csv` against `FIRST_PARTY_FILE_INVENTORY.csv` and `DOCS_RULE_COMPLIANCE.csv`: no orphan applicable source path, no missing required rule, no unverified claimed completion.

### 4A.2 Workflow and dependency gates

1. Under **W03A** derive actual architecture applicability and module map; create per-module child tasks with real paths.
2. Under **W05A** execute targeted corrections for the 24 contracts and all five SOLID checks, in dependency-order, including relevant repository/data/presentation boundaries.
3. Re-verify A14/A15 during W06 (Riverpod), A17/A18 during W09 (Material 3 and resource ownership), A21..A23 during W15 (security/reliability/performance), and A20 during W16 (testing).
4. Under **W15A** perform independent *cross-module* principle-by-principle reconciliation, no sampled-only sign-off, and close actual gaps.
5. W16 and W17 must depend on W15A. No final completion while any mandatory applicable architecture entry is `NOT_YET_INSPECTED`, `NEEDS_REFACTOR` or `MODIFIED_NOT_VERIFIED`.
6. No invented deadlines, no fabricated test outcomes, no new framework required for a principle already satisfied pragmatically.

### 4A.3 Architecture gate (MANDATORY)

For each principle, report `applicable_files,inspected_files,changed_files,verified_unchanged_files,pending_files,blocked_files,failed_checks` and real evidence locations. For A04 report the five child counts separately. Record **fully inspected but blocked** distinctly from **not inspected**. A principle is VERIFIED only if every applicable source owner has evidence and all unblocked mandatory changes and tests are complete. A blocked mandatory action makes the final verdict PARTIAL/BLOCKED rather than COMPLETE.

---

## 5. Cross-Cutting Architectural and Engineering Rules

### 5.1 Feature-first pragmatic Clean Architecture

- Build a **module ownership map** across every active feature: messages, profiles, courses, academic/schedule, university/faculty/catalog, assignments/exams, tasks/projects, notifications, settings, documents/notes, and any other real feature discovered in the checkout.
- Inspect module-to-module imports, data ownership, exposed public APIs, side-effect boundaries, dependency direction and duplicated domain rules.
- Prefer feature-specific `presentation`, `domain`, `data` and *optional* `application` sections when warranted, not mandatory empty folders.
- Typed repositories hide Supabase transport; domain policies and value validation remain testable.
- REUSE → EXTEND → CREATE. Do not turn every file into interfaces/adapters just to meet an arbitrary pattern.
- Review large source files (around or above **600 lines is a review trigger**, not an automatic split mandate) for mixed responsibility, difficult tests, or repeated logic.
- Protect the approved global navigation, design identity, current permission contracts and all externally consumed APIs.

### 5.2 Security and privacy

- Threat-model changed identity, data, authorization, upload and message boundaries, following relevant existing OWASP ASVS/MASVS and NIST SSDF guidance.
- Classify sensitive data flow and enforce minimum necessary exposure.
- Test allow **and deny** paths. RLS/backend enforcement is mandatory for private data; hiding a widget is only a UX decision.
- Apply configured secret scanning and dependency/supply-chain checks without disclosing raw secrets or initiating unapproved scans/installs.
- Data retention/deletion rules that require institutional decisions must be **PENDING_APPROVAL**, not invented.
- No admin/security/IT role system is to be designed for HORUS's academic authorization roadmap; preserve existing technical protections without introducing a separate app or new privileges.

### 5.3 Reliability, offline, error behavior and operations

- For existing offline-enabled or retrying features: evaluate durable outbox, idempotency keys, ordering, retry/backoff bounds, stale work cancellation, account-scoped drafts and recovery from interruption.
- Validate error categories and user-facing failures without introducing misleading success states.
- Review diagnostics, structured logging, privacy minimization, crash/trace instrumentation already approved, backup/restore verification and configuration drift.
- **Sentry, OpenTelemetry, FCM/APNs and similar services are candidate integrations, not compulsory installations.** Use available configured tools; request approval before new services/dependencies.
- Do not claim device, push, live-host, hardware microphone or external SSO verification from a mock or synthetic simulator.

### 5.4 Frontend resource ownership and accessibility

- Establish canonical owner for theme tokens, colors, typography, spacing, radii, icons, motion, shared widgets, routing and translations by inspecting actual repo.
- Inspect UI strings and token ownership across every relevant screen, including dialogs, menus, errors, empty states, overlays, toasts and accessibility labels.
- Apply focus order, keyboard controls, semantics, appropriate contrast, text scaling and supported adaptive layouts.
- Visual regression uses meaningful before/after states and viewports; do not claim unchanged visuals from a small screenshot sample.

### 5.5 Testing and CI integrity

- Tests validate feature behavior **and** architectural constraints; quality scripts must not silently install packages, skip checks or hide failing exit statuses.
- Retain working tests and add tests for discovered architectural violations; do not pad the test count with trivial cases.
- Distinguish unit, widget, integration, local Auth/API/Realtime harness, real hardware/device, hosted end-to-end and simulation evidence.
- Preserve version pinning, migration ordering and CI security gates. Do not lower thresholds to manufacture passes.

---

## 6. Execution Algorithm — Exhaustive, Reversible, Evidence-Led

### Workstream A — Source and policy discovery

1. Establish real current Git/snapshot/document baseline (Section 2).
2. Generate deterministic inventory and module map; compare against checkout paths and actual imports.
3. Assign applicable technology and DOCS rules to each first-party file and module.
4. Build file-level and rule-level coverage matrices **before modifying modules**. An empty or placeholder matrix is not compliance.
5. Record known violating patterns with source evidence; use static scans to prioritize, then inspect semantics and dynamic behavior.

### Workstream B — Systematic implementation, one module at a time

For each module, in stable order with safety priority:

1. Read owning specialist instructions and skill documentation appropriate to the module.
2. Inspect **every applicable file in that module**, its direct clients, server contracts and tests.
3. Identify each concrete violation, affected technology groups, real risk, test witness and smallest safe fix.
4. If code is compliant, record `VERIFIED_COMPLIANT` plus why; move on **without rewriting**.
5. If code is noncompliant, implement small coherent changes (not massive blind moves), preserve API/runtime behavior, and update tests.
6. Run the relevant pre-existing and added focused checks; compare baseline, account safety, privacy and visual behavior.
7. Review diff (`git diff --check`, affected changes and unintended files) and correct regressions.
8. Record before/after evidence, actual executed commands and exit codes.
9. Mark `MODIFIED_VERIFIED` only on success; otherwise `MODIFIED_NOT_VERIFIED`/`BLOCKED`.
10. Proceed to the next module until the full inventory is accounted for.

**Do not let a high-impact chat bug consume the entire project-wide mandate.** Fix only architecture-related scope and then return to the ordered coverage map. No feature-completion work or unrelated UX enhancement.

### Workstream C — Cross-module invariants

After individual modules, inspect architectural links across modules:

- Riverpod provider graph, feature-to-core imports, DI cycles and forbidden dependencies.
- Routing from signed-in/signed-out and unauthorized states.
- Unified design token and localization ownership.
- Backend/client type contracts and consistent error mapping.
- Identity/tenant/cache/Realtime/Storage privacy across switches and revocations.
- PostgreSQL/RPC/storage authorization boundaries and local migration replay.
- Platform adapters, package versions, generators and CI.

### Workstream D — Final independent verification

Run the repository-configured equivalent of:

- Dart format checks and Flutter analyze (including actual baseline diffs).
- Custom lint / analyzer / architectural dependency checks.
- Appropriate unit/widget/provider/integration tests (including failure/denial/races).
- Slang generator/parity, generated-file consistency and enabled language checks.
- PostgreSQL migration clean local replay, SQL/pgTAP, RLS negative tests, RPC contracts and schema lint.
- Storage and Realtime integration checks where safely configured.
- Web, Android, Linux and other **available/configured** platform builds, with accurate skip explanations.
- Browser smoke flows, representative phone/tablet/desktop, Light/Dark, RTL/LTR and accessibility checks on changed surfaces.
- Dependency/secret/security checks already configured, and `git diff --check`.

**Do not guess command names.** Inspect installed tooling and repository scripts, then record the exact commands and versions used. Respect platform-specific limitations and approval gates. Do not claim real physical hardware verification when only emulation or synthetic tests ran.

---

## 7. Required Audit and Evidence Outputs

Create under existing canonical audit location if one is already established; otherwise use:

`docs/audits/preauth_architecture/`

Keep the **canonical existing project task tracker** for scheduling if needed; these files are **verification evidence**, not an alternative product backlog or a second set of engineering rules.

### E01 — `BASELINE_AND_SCOPE.md`

Root, branch, snapshot manifest/verification, source versions, lockfiles, approved document hashes, known baseline failures, active modules, scoped exclusions and authorized actions.

### E02 — `FIRST_PARTY_FILE_INVENTORY.csv`

One row for every inventoried relevant repository entry, at minimum:

```csv
path,file_kind,owner_module,first_party,classification,git_state,baseline_hash,inspected,inspection_evidence,applicable_technologies,applicable_doc_rules,violations,actual_changes,reason_no_change,focused_tests,validation_result,status,blocker
```

Use CSV quoting correctly. Do not put sensitive content in free-text fields. Keep source inventory stable against generated audit outputs.

### E03 — `ELEVEN_TECHNOLOGY_COVERAGE.csv`

One row per **applicable** technology × file/module requirement:

```csv
technology_id,technology_name,owning_module,source_path,requirement_id,applicability_reason,baseline_evidence,implementation_before,source_change,implementation_after,test_evidence,verification_kind,result,remaining_gap
```

Include explicitly `NOT_APPLICABLE` at the **module/technology summary** level when appropriate; do not fabricate 11 file rows where only one technology is relevant.

### E04 — `DOCS_RULE_COMPLIANCE.csv`

Each mandatory applicable rule and its acceptance witness:

```csv
rule_id,canonical_doc_path,section,modality,applicable_modules,implementation_paths,evidence_paths,inspection_status,implementation_status,verification_status,blocker_or_decision
```

Rules that require policy approval or optional infrastructure must say `BLOCKED_APPROVAL` or `OPTIONAL_NOT_ADOPTED`, not `VERIFIED`.

### E05 — `MODULE_PROGRESS.md`

For **every** active module include discovered, inspected, compliant unchanged, modified verified, modified unverified, pending and blocked counts. Include module-level applicable technology IDs, DOCS rule IDs and proofs. Each section should distinguish code modification from verification-only.

### E06 — `CHANGE_EVIDENCE.md`

Batch ID, reason, exact changed paths, feature or API behavior intended to remain stable, new tests, command results, source ranges, UI screenshots where appropriate, and rollback/restore considerations.

### E07 — `TEST_AND_PLATFORM_EVIDENCE.md`

Exact command, environment, timestamp, duration if measured, exit code, test/assertion count from current execution, failures, skipped tests, real/mock distinction, browser/device conditions, and whether the run covered modified code.

### E08 — `SKILLS_AND_APPROVALS.md`

Available skill inventory checked, skills actually used, why used, skill instruction source read, any requested new installations, approvals/denials, and affected boundaries. Do not claim a skill was used because it was merely discovered.

### E09 — `FINAL_ARCHITECTURE_READINESS.md`

Summary of actual changes by technology and module, complete coverage arithmetic, rules satisfied, outstanding violations, policy/hosted blockers, release-impact assessment and final decision. **No ungrounded percent-complete estimate.**

**Evidence hygiene:** If the repository already contains equivalent canonical artifacts, update/reuse them rather than creating competing reports; preserve field equivalence and idempotent regeneration.

---

## 8. Formal Verification Gates and Failure Handling

### G0 — Baseline is truthful

- Checkout, uncommitted data and previous snapshot protected.
- Documentation authority resolved, or precise conflicts tracked.
- Baseline findings recorded, including previously known failures; no historical passing count presented as a current result.

### G1 — Scope and inventory are complete

- Every active first-party file/module discovered and categorized.
- All relevant rules/technology groups mapped to their actual owners.
- No uninspected first-party item hidden behind generated/binary exclusions.

### G2 — Architecture per module is verified

- All mandatory inspected violations corrected or explicitly blocked with reasons.
- Relevant unit/widget/provider/repository/SQL/security tests pass.
- Cross-module dependencies and identity boundaries retain proper ownership.
- Compliant source untouched unless necessary for a verified cross-cutting fix.

### G3 — Product behavior is preserved

- No unexpected navigation, UI, semantic, localization, API, persistence or authorization regression introduced by refactoring.
- Existing private data stays private across account change, revoked membership and failed/retried operations.
- Incomplete feature work is preserved, **not completed**.

### G4 — Final integration evidence is adequate

- All relevant configured checks run successfully, or real environmental/approval blockers identified.
- Version/command provenance and exact status of skipped checks are recorded.
- No hidden linter suppression, test deletion, weakened SQL policy, blanket role grant, fabricated screenshot or invented verification.

### G5 — Stop before new academic authorization

- The **existing** protections remain intact.
- Do not implement, seed, expand or grant the deferred new Academic Authorization role/permission model in this task.
- No migration to proposed 140-title/443-key/48-resource-role policies, no new grant UI, and no hosted policy writes without an entirely separate owner instruction.

**Readiness verdict:**

- `VERIFIED`: Every applicable first-party file and mandatory rule reviewed and resolved, required available gates pass, and all remaining items are explicitly non-applicable or separately approved exclusions. No hidden gaps.
- `PARTIAL`: Some applicable files/rules or test gates remain pending, even if 99% of tests pass. Clearly enumerate remaining work.
- `BLOCKED`: Required policy, environment or authorization prevents a mandatory change. Describe safest next step without taking unauthorized action.
- `FAILED`: Relevant previously passing behavior or required check is broken by the current implementation and unresolved.

Never call an unrun test `PASS`. If an earlier automation command was declined by tool review, do not claim its embedded edits or tests occurred; inspect filesystem and rerun only safely permitted separated commands. Never bypass the review mechanism.

---

## 9. Installed Skills — Explicit Broad Authorization, Safe Boundaries

The owner authorizes **use of ANY relevant already-installed and already-authorized skill**, without a new approval prompt per ordinary skill invocation.

Procedure:

1. Discover skills via the environment's supported inventory.
2. Select by actual problem (Flutter, Dart, Riverpod, navigation, localization, accessibility, Supabase, PostgreSQL, security, debugging, performance, testing, Git, documentation, etc.). The list is illustrative, **not a whitelist**.
3. Read the selected skill's entry instructions and necessary supporting files before its use.
4. Use complementary skills when they genuinely aid implementation; do not use tools for appearance.
5. Record usage and outcomes in the skills evidence log.
6. A skill cannot override this task scope, current rules, privacy, or tool safety protections.
7. **No subordinate agents, nested delegation or autonomous subagent swarms.**

For **new skill installations/updates/connections**, explain missing capability, limitations of existing skills, precise proposed skill/publisher/source, permissions, security/license/compatibility risk and expected result, then **obtain the owner's explicit approval** and obey platform confirmation. The same separate-approval boundary applies to unapproved packages, system packages, new hosted integrations and services. Never run blind download/install scripts.

---

## 10. Strict Safety and Prohibited Shortcuts

**Without separate explicit owner approval, DO NOT:**

- Change or discard unrelated uncommitted files, erase user data, reset/clean/rewrite Git history or run destructive cleanup.
- Commit, push, merge, open release PRs, tag, deploy, publish or modify hosted Supabase/production data and policies.
- Install/update app dependencies, Flutter SDK, Supabase CLI, system libraries, skills or services.
- Change academic role assignments, bypass or broaden RLS, expose service-role secrets to the client, or weaken existing route/API privacy.
- Introduce BLoC/Cubit/GetX/MobX or a parallel application state manager; replace GoRouter/Slang/Supabase with alternatives.
- Redesign the product, add screens or features, complete media editor/microphone work, or advance product backlog tasks.
- Rewrite previously applied migrations; silently modify tests to pass; mask analysis failures; fabricate compliance counts.
- Use network tools or external accounts to upload private code/data beyond what the owner and platform have authorized.

**When something is blocked:** Stop the affected risky action, preserve current work, document the exact decision needed, and continue independent safe architectural modules. Never leave partially applied security-sensitive changes without an honest unverified status.

---

## 11. Mandatory Progress Message — 11-Technology Table at Every Checkpoint

At each substantial checkpoint report, in concise English:

```text
STATUS: IN_PROGRESS | PARTIAL | BLOCKED | VERIFIED
BATCH: <stable identifier and module>
SCOPE: architecture/technology compliance only
ACTUAL CODE CHANGES: <paths and concrete implementation>
TESTED: <commands, observed results, exit status>
NOT VERIFIED / BLOCKED: <exact gap>
SKILLS USED: <actual installed skills, if any>
NEXT ARCHITECTURAL MODULE: <module from inventory>
```

Show this cumulative coverage table **even if most entries are still pending**:

| ID | Technology | Applicable files | Inspected | Modified+verified | Compliant unchanged | Pending | Blocked | Evidence |
|---|---|---:|---:|---:|---:|---:|---:|---|
| T01 | Flutter/Dart | ... | ... | ... | ... | ... | ... | ... |
| T02 | Riverpod 3 | ... | ... | ... | ... | ... | ... | ... |
| T03 | GoRouter | ... | ... | ... | ... | ... | ... | ... |
| T04 | Slang | ... | ... | ... | ... | ... | ... | ... |
| T05 | Material 3 | ... | ... | ... | ... | ... | ... | ... |
| T06 | Dependency Injection | ... | ... | ... | ... | ... | ... | ... |
| T07 | Supabase Auth | ... | ... | ... | ... | ... | ... | ... |
| T08 | PostgREST/RPC/Edge Functions | ... | ... | ... | ... | ... | ... | ... |
| T09 | PostgreSQL/RLS | ... | ... | ... | ... | ... | ... | ... |
| T10 | Supabase Storage | ... | ... | ... | ... | ... | ... | ... |
| T11 | Supabase Realtime | ... | ... | ... | ... | ... | ... | ... |

Counts must come from current machine-readable inventories. Do not fill placeholders with guesses. A previously reported **946 Flutter tests**, **908 SQL assertions**, **51 migrations** or **21 roles** is historical evidence only until rerun and dated on the current checkout. Do not use test totals as implementation percent.

---

## 12. Recovery from Context Compaction / Session Boundaries

Before every significant context switch or compaction:

1. Persist the current batch ID, target file list, source-diff state, test commands/results, and exact next unchecked row to the canonical audit evidence file.
2. Preserve a deterministic resume point: last completed module, first pending module, blockers and any in-flight tests.
3. On resumption, **re-check current Git status**, verify the protected snapshot and read just the relevant evidence/specialist rules; do not rerun all prior work blindly.
4. Never treat a prior assistant or Codex statement that a batch passed as proof unless an actual log/evidence record exists.
5. Do not claim any asynchronous/background work after a session ends. Stop with truthful status if the environment cannot continue.

---

## 13. Explicit Acceptance Checklist

The owner may accept the **pre-authorization architecture modernization** only after these conditions are evidenced:

- [ ] Full repository inventory includes all active applicable first-party sources, local uncommitted first-party work, backend, tests and configs.
- [ ] No applicable first-party file remains `NOT_YET_INSPECTED`.
- [ ] No applicable mandatory DOCS requirement is left without a code implementation or an explicit, justified blocker/approved deferral.
- [ ] Every group T01–T11 has inspected applicable paths, changed violations where necessary and produced appropriate verification.
- [ ] Riverpod 3 exclusively owns app/feature state, with safe account-scoped lifecycle and test evidence.
- [ ] Feature-first pragmatic Clean Architecture, SOLID/SoC, typed data and DI boundaries are implemented where justified.
- [ ] Slang resource parity, theme ownership, Material 3 and responsive/accessibility contracts are checked across applicable UI.
- [ ] GoRouter navigation/guards/deep links retain existing behavior and security.
- [ ] Supabase Auth, RPC, PostgreSQL/RLS, Storage and Realtime remain server-safe with deny/race/identity tests.
- [ ] Existing code and user-visible behavior remain preserved; any intentional deviation is explicitly authorized.
- [ ] Source changes, current tests and builds, baseline discrepancies and unavailable checks have transparent logs.
- [ ] No unauthorized installations, commits, hosted changes, deployments or feature/authorization additions occurred.
- [ ] Final report distinguishes code actually implemented from merely tested/inspected.

**If any checkbox cannot truthfully be checked, report `PARTIAL` or `BLOCKED`, not complete.**

---

---

## 14. REQUIRED: Create and Maintain an Executable Task Backlog

**The owner explicitly requires Codex to create a task list and an execution schedule, then ACTUALLY execute that schedule.** The schedule is a dependency-driven sequence of engineering work, not a promise of calendar deadlines. It must not be replaced with the old feature roadmap.

### 14.1 Create these working artifacts before refactoring

Place these files under `docs/audits/preauth_architecture/` (or the existing canonical architecture-audit directory if already established); do **not** put one-off plans into `AGENTS.md` or the permanent `docs/ai/` rule files:

| Artifact | Required function | Creation requirement |
|---|---|---|
| `PREAUTH_MASTER_GOAL.md` | One measurable goal; scope/exclusions; DoD; 11-technology success criteria | Create after policy verification |
| `PREAUTH_EXECUTION_TASKS.md` | Readable, grouped, ordered engineering checklist | Create before source edits; update after each batch |
| `PREAUTH_EXECUTION_SCHEDULE.md` | Dependency-aware waves/milestones; gate and next action | Create before source edits; update whenever blockers change order |
| `TASK_BACKLOG.csv` | Machine-readable per-task state, ownership, dependencies, code/evidence | Seed from attached task catalog, then expand from actual inventory |
| `MODULE_TASK_MATRIX.csv` | One task group per actual discovered module; no module omitted | Populate from current repo, not assumptions |
| `RUN_STATE.json` | Crash/compaction-safe resume pointer and active test state | Create at start; update only with verified truth |
| `BLOCKERS_AND_DECISIONS.md` | Genuine approvals, conflicts, blocked gates, decisions | Update immediately on discovery |
| `BASELINE_AND_SCOPE.md` | Existing baseline/protection evidence | Keep from Section 7 |
| `FIRST_PARTY_FILE_INVENTORY.csv` | File-level completeness evidence | Keep from Section 7 |
| `ELEVEN_TECHNOLOGY_COVERAGE.csv` | Per-tech/file applicability, changes and verification | Keep from Section 7 |
| `DOCS_RULE_COMPLIANCE.csv` | Every applicable mandatory rule with evidence | Keep from Section 7 |
| `TEST_AND_PLATFORM_EVIDENCE.md` | Commands/exit statuses and platform limitations | Keep from Section 7 |
| `FINAL_ARCHITECTURE_READINESS.md` | Honest release-gate verdict | Keep from Section 7 |

**Non-duplication rule:** If the repository already contains equivalent canonical artifacts, update/reuse them, record old-to-new paths, and avoid creating a second source of truth. Existing task plans and feature roadmap may be referenced, but must never drive feature development under this task.

### 14.2 Task record schema — each task must be actionable

Use at least these fields in `TASK_BACKLOG.csv`:

```csv
id,parent_id,wave,technology,owner_module,priority,title,description,acceptance_criteria,dependencies,status,actual_files,docs_rule_ids,test_evidence,blocker,approval_required,started_at,finished_at
```

Meaning:

- `id`: immutable task ID, e.g., `ARCH-T02-004`, `ARCH-MODULE-MESSAGING-007`.
- `parent_id`: program/wave task or module-level parent; blank only for true root tasks.
- `wave`: phase from Section 15; the schedule can change order after documenting dependency reasons.
- `technology`: `T01..T11`, `CROSS`, `VERIFY`, or `META` (multiple applicability is represented by extra mapping rows; do not overwrite IDs).
- `owner_module`: verified actual module or `DISCOVERY_PENDING` until inventoried.
- `priority`: `P0` (security/identity/data-loss), `P1` (mandatory structural gap), `P2` (mandatory low-risk or final validation), `P3` (documented optional/non-blocking candidate only).
- `title`/`description`: clear source-level change, not vague phrases like “improve code.”
- `acceptance_criteria`: exact observable checks and negative/edge cases.
- `dependencies`: `;`-delimited valid task IDs or empty; reject dependency cycles.
- `status`: one value from Section 14.3, never free-text “mostly done.”
- `actual_files`: real relative paths after discovery; blank for initial unknowns (not fabricated).
- `docs_rule_ids`: stable references to extracted rules; blank until mapped, not invented.
- `test_evidence`: path/command plus dated observed result; blank until actually run.
- `blocker`: precise, actionable reason when blocked; no “unknown” as a substitute for investigation.
- `approval_required`: `YES` / `NO` / `UNKNOWN`, with risk details in blockers register.
- `started_at`/`finished_at`: real timestamps, blank until the event happens; do not invent time estimates.

In `PREAUTH_EXECUTION_TASKS.md`, render the same task IDs with checkboxes, acceptance, dependencies, evidence link, and last observed state. CSV is authoritative for machine counts. Never duplicate and disagree.

### 14.3 Strict task state machine

Allowed statuses:

- `PLANNED`: defined, not yet started (this is the state of attached starter tasks).
- `READY`: prerequisites and permissions verified; can execute safely.
- `IN_PROGRESS`: actively implementing a bounded scope.
- `AWAITING_VERIFICATION`: source changed, final checks incomplete.
- `VERIFIED_DONE`: acceptance criteria met with current-run evidence, file changes reviewed.
- `BLOCKED_APPROVAL`: owner/tool authorization required; safe independent tasks continue.
- `BLOCKED_ENVIRONMENT`: missing tools/fixture/device; exact limits recorded.
- `BLOCKED_CONTRACT`: contract/policy conflict awaiting authoritative resolution.
- `FAILED`: implementation currently regresses verified behavior or a mandatory gate.
- `NOT_APPLICABLE`: grounded applicability determination and evidence.

Permitted normal transitions: `PLANNED → READY → IN_PROGRESS → AWAITING_VERIFICATION → VERIFIED_DONE`; any state may move to relevant blocker/failure with reason, and a verified task may be reopened if code/evidence becomes stale. **Do not silently mark `VERIFIED_DONE` because a test count increased or a progress message said “passes.”**

### 14.4 Automatically expand the list to achieve total coverage

The attached catalog is a starting backbone. Codex MUST:

1. Enumerate real packages/modules/features and count applicable first-party files.
2. Create **one module-wave task per real module** for each relevant technology, including tests, SQL, generated-source *inputs*, and platform configuration owners. A module with 0 applicable files gets justified `NOT_APPLICABLE`, never fabricated source paths.
3. Generate **specific per-violation subtasks** with precise source paths and acceptance conditions; the high-level task stays open until all its descendants are verified.
4. Add missing cross-cutting cases discovered in the real checkout, not arbitrary features.
5. Keep task coverage synchronized with `FIRST_PARTY_FILE_INVENTORY.csv` and `DOCS_RULE_COMPLIANCE.csv`.
6. Re-enumerate after each module-wave change to catch new and moved source files. New files are pending until inspected.
7. Detect duplicates and cycles, including same change listed under two technologies; use one implementation owner with additional linked applicability evidence.
8. Use stable IDs and a deterministic next-ready-task selection.

**No task list created only for display. It is a continuously maintained controller of real implementation.**

### 14.5 Measurable task and file progress (not arbitrary percentages)

At checkpoint, calculate from authoritative CSVs:

```text
file_review_coverage = (verified_compliant_unchanged + modified_verified + inspected_pending + blocked_inspected) / applicable_active_first_party_files
file_verified_coverage = (verified_compliant_unchanged + modified_verified) / applicable_active_first_party_files
task_verified_coverage = verified_done_applicable_tasks / all_applicable_backlog_tasks
mandatory_rule_verified_coverage = verified_applicable_rules / applicable_mandatory_rules
technology_group_complete = applicable_pairs_pending == 0 AND mandatory_applicable_rules_pending == 0 AND relevant_gates_verified
```

- Treat `INSPECTED_PENDING` as **inspected but unverified**, never as complete.
- Keep `NOT_APPLICABLE`, generated, vendor, binaries and archived snapshots out of the applicable-source denominator but count them separately.
- Display numerator and denominator; if denominator is unknown, report `UNKNOWN`, not `100%`.
- For readiness, **all required applicable source and rule checks must be resolved**, with approved blockers explicitly disqualifying `VERIFIED` unless the relevant requirement is formally determined optional/out of scope.
- If a file is touched in three technologies, count it once in unique source coverage and once in each applicable tech pairing.

## 15. REQUIRED: Dependency-Driven Execution Schedule (Do Not Skip Waves)

Use this milestone table as the **initial engineering execution schedule**. Dates/durations are deliberately not invented; schedule by dependencies, risk and observed gates. A “wave” can be broken into small verifiable batches. All modules within each applicable wave must be covered, not just the first successful example.

| Wave | Focus | Core tasks | Prerequisites | Exit gate / deliverable |
|---|---|---|---|---|
| `W00` | Workspace safety & baseline | Snapshot verify, dirty-tree audit, conflict detection, actual tool versions | None | `BASELINE_AND_SCOPE.md`; existing changes safe |
| `W01` | Canonical DOCS extraction | AGENTS routing, rule IDs, applicability, addenda and conflicts | W00 | Every mandatory applicable DOCS rule indexed |
| `W02` | Exhaustive source inventory | Tracked/untracked/nested modules, owner, exclusions, all active files | W00–W01 | Inventory is reproducible and denominator nonzero/known |
| `W03` | Architecture/ownership discovery | Feature boundaries, cycles, shared/common, repository/DI map | W02 | Module map, task expansion and gap map |
| `W03A` | A01..A24 applicability inventory | Per-principle per-module paths, rule anchors and baseline evidence | W03 | 24+5 matrix source applicability populated; tasks expanded |
| `W04` | T01 Flutter/Dart | Widget/domain separation, typed async, platform boundary, disposal | W03 | All T01 pairs verified or exact blockers |
| `W05` | T06 DI/Clean Architecture | Contracts, constructors/providers, layers, mapping, dead code validation | W03–W04 | DI/ownership gates pass for every applicable module |
| `W05A` | A01..A24 + SOLID enforcement | Per-principle/per-module implementation, tests and actual corrective refactoring | W03A,W05; may safely interleave scoped W06/W09/W15 concerns | Applicable architecture violations corrected; principle matrix current |
| `W06` | T02 Riverpod 3 | Providers/notifiers, lifecycle, account isolation, races, caching | W03–W05 | Provider identity/race tests; no parallel state framework |
| `W07` | T03 GoRouter | Route registry, guards/deep links, back/adaptive nav, cache retention | W06 | Route matrix and denial/navigation tests |
| `W08` | T04 Slang | All enabled locales, literal ownership, generation, RTL/LTR | W04 | Key parity and localization tests |
| `W09` | T05 Material 3 | Semantic tokens, shared widgets, light/dark, responsiveness/accessibility | W04,W08 | UI resource scans, visual/accessibility evidence |
| `W10` | T07 Supabase Auth | Auth/session/provider identity, logout, account-switch sensitive state | W06 | Auth negative/race tests, client isolation |
| `W11` | T08 PostgREST/RPC/Edge | Typed transport, DTOs, errors, pagination, functions | W05,W10 | API contract and malformed-input tests |
| `W12` | T09 PostgreSQL/RLS | Local migration replay, policies, grants, functions, SQL gates | W11 | Local replay and deny-by-default evidence |
| `W13` | T10 Storage | Ownership paths, signed URLs, uploads, download/delete/cleanup | W10–W12 | Owner/unrelated/revoked tests and cleanup |
| `W14` | T11 Realtime | Subscription ownership, event ordering, reconnect/account change | W06,W10–W12 | Real/local or clearly labeled simulated event/race tests |
| `W15` | Cross-cutting safety | Security, offline, observability, recovery, cross-feature invariants | W04–W14 | DOCS cross-cutting rule evidence |
| `W15A` | Cross-module architecture closure | Reconcile every A01..A24 and SOLID child across all active modules | W05A,W06–W15 | No unchecked applicable principle; exact blockers and test results |
| `W16` | Full regression and platform gates | Analyze, lint, generation, Flutter, SQL, browser, builds, visual/a11y | W04–W15A | G0–G4 results; fresh source hashes |
| `W17` | Final acceptance only | Re-enumeration, open-task audit, G5 stop, report | W16 | No hidden unchecked files; final verdict |

**Execution scheduler:** After W00–W03, choose the next `READY` task satisfying dependencies. Prefer `P0` security/data-integrity work, then mandatory core architecture, then remaining work. A blocked task **does not stop** independent, safe tasks in another wave. If the dependency graph requires reordering, record a written justification and gate impact in `PREAUTH_EXECUTION_SCHEDULE.md`. Do not start an unsafe dependent task early.

**Checkpoints:** At least once per verified batch and at each wave boundary, update all task, file, rule and tech matrices. If session/tool limits interrupt, save current state and next safe task. Do not promise execution while the session is stopped.

### 15.1 Bounded implementation batches

- Choose one architectural concern + actual module, not an arbitrary “fix everything” unreviewable patch.
- Prefer small coherent diffs; risk-heavy Auth/RLS/Storage changes require smaller batches and targeted denial tests.
- Establish baseline tests and acceptance *before* altering security/data flows.
- No hard maximum number of files; scope by reviewability and ability to revert without discarding other uncommitted changes.
- Separate independent test generation/configuration from source mutation; no synthetic fake passes.
- End each batch with source diff, tests, evidence, CSV/status update, and next task selection.

### 15.2 P0 risk escalation order

When applicable, prioritize:

1. Cross-account private data leakage, stale responses and session/cache misuse.
2. Authorization/RLS privilege expansion or bypass, insecure storage and signed URLs.
3. Data loss, unsafe write retries, duplicate sends/transactions, orphaned attachments.
4. Unsafe schema or migration changes and broken RPC contracts.
5. Crashes on platform boundaries and invalid input, then structural/naming issues.

Prioritization does not remove any lower-severity applicable file from the complete inventory.

## 16. Mandatory Module Coverage — No Feature-Specific Task Drift

Discover the **actual** module list from the current checkout; do not assume these paths exist. At minimum, check for and classify:

| Scope family | Typical code owners | What must be verified |
|---|---|---|
| App/bootstrap/core | Composition root, auth state, error/router, theme, common | Startup, DI, exception boundaries, source of truth |
| Feed and announcements | Repositories, moderation views, feed controllers | Typing, current rights, state and rendering consistency |
| Messaging and chat media | Outbox, media composer, editor, previews, receipts | Preserve WIP; account isolation, cleanup, lifecycle, typed repository boundaries |
| Courses/lectures/sections | Material/workspace widgets and repositories | Feature boundaries, academic scope and typed models |
| Academic schedules/timetables | Term cache, schedule provider, builder, reminders | Freshness, identity-scoping, routing and provider lifecycle |
| University/faculties/departments | Catalog, directory, governance views, models | Asset loading, typed maps, permission-aware projections |
| Students/staff/profiles | Directory filters, account cache, role reads | Immutable keys, cross-identity denial, no new grants |
| Enrollment/admissions | Registration repositories, forms, endpoints | Idempotent writes, typed contracts, policy preservation |
| Assessments/exams/grades | Exam and grading modules | Privileged separation, safe data/state transitions, privacy |
| Tasks/projects/collaboration | Teams and task controllers | Correct ownership, cancellation, pagination and state |
| Documents/notes/files | Notes autosave, revisions, attachment storage | Revision race, private access, error handling and cleanup |
| Calendar/events/notifications | Local/remote events, scheduler, handlers | Time zone correctness, scoped data, no duplicate delivery |
| Settings/navigation | GoRouter, sidebar/top bar, settings/preferences | Responsive access, no duplicate routes and stable state |
| Shared UI/design/localization | Theme tokens, widgets, Slang catalogs, assets | Central ownership, all enabled locales, a11y and parity |
| Supabase backend | SQL, RPC, migrations, RLS, Storage, Realtime | Denial tests, clean local replay, contract compatibility |
| Platform/CI/test tooling | Android, Web, Linux, iOS where present, scripts, tests | Active targets and reproducible gates; no auto-installs |
| Other real modules | Dynamically discovered from repository index | Same zero-omission standard and evidence |

**No product feature “completion” is permitted.** An architecture improvement inside an unfinished chat/media module must preserve its incomplete feature state rather than convert this task into delivery of new editor tools, microphone acceptance or unrelated UI polish.

## 17. Requirements-to-Test Acceptance Matrix

For each technology and cross-cutting rule, verify not just “works” but appropriate failure/denied/race behavior:

| Group | Minimum proof classes (select only applicable ones) | Must not be confused with |
|---|---|---|
| T01 Flutter/Dart | Typed API boundaries, lifecycle dispose, Web/native build, responsive widget checks | Merely `flutter analyze` |
| T02 Riverpod 3 | Provider tests, stale async response rejection, identity switch, family-key immutability, repeated navigation | Existence of `flutter_riverpod` dependency |
| T03 GoRouter | Direct deep link, signed-out redirects, denied routes, account switch, back/refresh, nested navigator | One navigation smoke test |
| T04 Slang | All enabled locales, code generation, plural/interpolation, RTL/LTR, no new literals | English-only locale success |
| T05 Material 3 | Theme token source audit, light/dark, small/large viewport, keyboard/semantics, visual parity | A few screenshots |
| T06 DI | Dependency direction, provider overrides, constructor isolation, cycle detection, data/domain/UI boundaries | Repository classes merely existing |
| T07 Supabase Auth | Sign-in/out, token/session cleanup, delayed response, A→B→A, denial, private cache clearing | Auth smoke test only |
| T08 RPC/Edge | 0/1/many, 401/403, malformed/nullable payload, pagination, timeout, retry safety | SQL assertions only |
| T09 PostgreSQL/RLS | Fresh local replay, owner/other-user denial, grant boundary, invalid input, concurrent writes | All migrations replaying |
| T10 Storage | Owned upload/read/delete, 403 unrelated/revoked, signed expiry, cancel/cleanup, race | Successful media playback alone |
| T11 Realtime | Reconnect, duplicate/out-of-order event handling, revoke/logout unsubscribe, cross-user exclusion | One open channel test |
| CROSS security | Secret/PII scan, threat-based negative test, no excessive privilege | Generic dependency audit |
| CROSS offline | Idempotency/retry, offline/online reconciliation, no duplicate sends | Online-only happy path |
| CROSS observability | Structured redacted logs, meaningful error propagation, recovery and no sensitive payload | Log statement count |
| CROSS CI | Reproducible tool versions, no hidden downloads, consistent exit-code gates | CI script existence |

**Test evidence taxonomy:** `UNIT`, `WIDGET`, `INTEGRATION_LOCAL`, `BROWSER_REAL`, `DEVICE_REAL`, `MOCK_ONLY`, `SQL_LOCAL`, `STATIC_ANALYSIS`, `MANUAL_REVIEW`, `NOT_RUN`, `BLOCKED`. If a test is only synthetic/mocked, label it; don't call it physical microphone/device verification.

## 18. Gate Semantics and No-Shortcut Rules

1. **G0** — Baseline and source protection proved; destructive or unclear operations avoided.
2. **G1** — Every active first-party file and applicable DOCS rule is enumerated with truthful ownership and scope; `NOT_YET_INSPECTED == 0` before final pass.
3. **G2** — Every verified mandatory violation has an implementation change and focused regression proof; no global DI/state bypass.
4. **G3** — Product parity and private data protection preserved; no unauthorized scope expansion.
5. **G4** — Reproducible architecture/Flutter/SQL/UI/platform gates run or marked genuine blocker; evidence includes source hash.
6. **G5** — New Academic Authorization explicitly deferred; **no new role grants or release/version metadata updates**.

**Exit semantics:** A task can be `VERIFIED_DONE` only when relevant gates pass; wave complete only when its applicable tasks are verified or legitimately `NOT_APPLICABLE`; overall `VERIFIED` only with no unresolved mandatory applicable blockers, no stale tests for changed paths, and no unreviewed first-party files. A documented blocker is *honest*, but it does not magically satisfy a mandatory gate.

### Evidence freshness and anti-fabrication controls

- Bind test evidence to source checkout state using date/time, command, tool version, source paths/hash and exit status.
- When changed files affect test scope, rerun relevant affected checks; previous passing checks become `STALE` until rerun.
- Distinguish archive-backed documents from live canonical docs; no archive override.
- Never infer actual implementation from passing tests only, dependency listing, static search, git file counts or agent assertions.
- No unauthorized remote writes, secrets exposure, screenshot fabrication, policy bypass or suppression of failing checks.
- A declined tool command executes **nothing proven** unless separately verified on disk; split commands and rerun safely with approval where required.

## 19. Required Progress Reporting and Resume Ledger

Every substantial progress update must include **both** concise human text and live task/coverage values from current artifacts:

```text
STATUS: IN_PROGRESS | PARTIAL | BLOCKED | VERIFIED | FAILED
GOAL: Full-repository DOCS/11-technology compliance before deferred authorization
ACTIVE WAVE: W## — <name>
ACTIVE TASK: ARCH-... — <exact action>
MODULE: <actual module path>
CHANGED: <real source paths>
TESTED: <real commands, exit codes, log paths>
BACKLOG: <verified_done>/<applicable total> | pending <n> | blocked <n>
FILES: inspected <n>/<applicable first-party n> | modified_verified <n> | pending <n>
DOCS RULES: verified <n>/<mandatory applicable n> | pending <n>
SKILLS ACTUALLY USED: <skills and purpose or none>
BLOCKER/NEXT: <one concrete unresolved action and next ready task>
```

Each progress update also includes the **11-technology table already mandated by Section 11**. Keep the table factual; if the denominator is unknown write `UNKNOWN`. Do not fill cells with estimated percentages.

### Checkpoint persistence across interruptions

Before context compaction, quota/limit interruptions or significant change of concern, save the durable current state:

```json
{
  "schema_version": "1.0",
  "source_branch": "<actual>",
  "source_revision": "<actual>",
  "snapshot_manifest": "<verified path or null>",
  "active_wave": "W##",
  "active_task_id": "ARCH-...",
  "last_verified_task_id": "ARCH-... or null",
  "next_ready_task_id": "ARCH-... or null",
  "inventory_source_hash": "<actual or null>",
  "docs_rule_map_hash": "<actual or null>",
  "tests_in_flight": [],
  "tests_last_verified": [],
  "blocked_tasks": [],
  "uncommitted_changes_preserved": true,
  "next_action": "<specific safe action>"
}
```

Use truthful values, not placeholders in actual output. If the session stops, no background work is implied. At next invocation, revalidate checkout and evidence before resuming. Do not ask user to restate paths or approved already-installed skill use.

## 20. Concrete First Action Sequence — Must Implement, Not Just Plan

Execute **in this order**, subject to existing environment and authorization:

1. Validate `/home/axe/Documents/app/Horus/` and its current branch/dirty tree; preserve all changes.
2. Read root/nested `AGENTS.md` and verify the live `/home/axe/Documents/app/Horus/docs/ai/` rule sources using the narrow concern-specific routing instructed by `AGENTS.md`.
3. Verify the previously reported snapshot location and manifest if present; do not claim a new snapshot was created unless evidence exists.
4. Create/refresh `docs/audits/preauth_architecture/PREAUTH_MASTER_GOAL.md`, `TASK_BACKLOG.csv`, `PREAUTH_EXECUTION_TASKS.md` and `PREAUTH_EXECUTION_SCHEDULE.md` before new source edits.
5. Populate current W00–W03 tasks with actual baseline and discovered paths; derive a complete file inventory including relevant uncommitted work.
6. Build the 11-technology x module applicability map and mandatory DOCS-rule map.
7. Expand all 11 technology workstreams to every actual applicable module; create per-defect child tasks.
8. Select the first READY high-priority architecture task; document before-state tests and expected negative cases.
9. Make focused source changes without completing unrelated product features.
10. Run tests, review diff, update three coverage matrices and mark verified evidence; continue the next READY task.
11. At each wave checkpoint, publish truthful summary; retain all existing product features and authorization boundaries.
12. At final W17 only, rerun complete appropriate gates, recount all active first-party files and mandatory rules, resolve or classify blockers, and write the final readiness verdict.

**Do not stop after step 4, after the first working file, or after a successful test run.** Carry out source implementation until the environment or an actual approval blocker prevents further work. Never claim work will proceed outside the current authorized execution session.

## 21. Program Definition of Done — One Checklist to Close the Task

- [ ] Root/nested rules and live `docs/ai` checked; mandatory rules mapped with real IDs.
- [ ] Protected snapshot/current worktree checked; no local user changes lost.
- [ ] Goal, execution backlog, schedule, module matrix and resume state generated in repo.
- [ ] No undiscovered/uninspected active first-party module remains.
- [ ] All T01..T11 have complete per-applicability source implementation evidence.
- [ ] All applicable mandatory Clean Architecture/SOLID/DRY/KISS/YAGNI/SoC and security/reliability standards resolved.
- [ ] All verified noncompliance corrected, or the whole task explicitly PARTIAL/BLOCKED.
- [ ] All changed modules have positive, negative, race and denial tests appropriate to their behavior.
- [ ] Tests/analysis/lint/Flutter+SQL/local API+Realtime/browser/available platform builds have reproducible evidence or honest blockers.
- [ ] No relevant release-version changes, feature completion, new academic-authorization implementation, hosted operations or commits without owner approval.
- [ ] Every task status matches actual code/evidence; no `NOT_YET_INSPECTED` applicable files and no stale `VERIFIED_DONE` tasks.
- [ ] Final report provides unique file counts, 11-tech evidence matrix, mandatory DOCS rule status, skills actually used, exact blockers and a truthful verdict.

---

## 22. START EXECUTION NOW — Enforce the Complete Program

**Use the owner-confirmed live DOCS directory** `/home/axe/Documents/app/Horus/docs/` and actual repository root `/home/axe/Documents/app/Horus/`.

Begin with W00 baseline/snapshot protection, then create the actual task backlog and executable schedule as W01–W03 discovery establishes rule/file ownership. Implement actual engineering violations across **every applicable module**, not just the known image editor, term cache, or academic catalog. Update task status only with current evidence.

**Use any already-installed and authorized relevant skill without repeated per-use approval**; read its instructions and honor security rules. Request explicit approval for installation/new integrations.

**DO NOT** finish product-roadmap features. **DO NOT** begin the new academic authorization system. **DO NOT** bump the HORUS app release to `v0.5-alpha` or `v0.5.1-alpha`, or publish a release, unless separately instructed.

**V3 foundational sections conclude here; mandatory V4 addendum follows**


---

## 23. V4.0 Package Precedence, Planning Totals and Exact Master Inputs

**V4 overrides the V3.0 starter catalog and wave counts wherever they differ.** Preserve the older four Master inputs as historical context; their prior `111 tasks / 18 waves` are no longer the authoritative starter totals when V4 files are available. Do not delete or overwrite the original four.

The owner-confirmed canonical project source directory remains `/home/axe/Documents/app/Horus/docs/` and `docs/ai/`, and the Master inputs are under `/home/axe/Documents/app/Horus/docs/Master/`.

**Read the new V4 Master files alongside current AGENTS and canonical DOCS:**

1. `HORUS_CODEX_V4_MASTER_EXECUTION.md` (this full directive).
2. `HORUS_CODEX_V4_ARCHITECTURE_24_FULL_CONTRACTS.md` (complete 24 + 5 SOLID contracts).
3. `HORUS_CODEX_V4_TASK_BACKLOG_STARTER.csv` (expanded staged tasks, all PLANNED, not evidence of execution).
4. `HORUS_CODEX_V4_EXECUTION_SCHEDULE.md` (21 waves and acceptance gates).
5. `HORUS_CODEX_V4_ARCHITECTURE_RULE_MATRIX.csv` (29 principle/child contract rows).
6. `HORUS_CODEX_V4_PACKAGE_README.md` (handoff and precedence).
7. `HORUS_CODEX_V4_EXECUTE_NOW.md` (start/resume instructions).

After checking the live checkout and resumed V3 staged tasks, **merge without discarding any actual verified work**. Do not silently reset existing task states or re-run verified steps without a reason. New V4 tasks start PLANNED; in-run newly verified work is incorporated with evidence.

Use ANY relevant already-installed authorized skill by reading its instructions; no per-use approval. Do not bypass automatic approval reviews. If blocked, save exact state and report the blocked operation.

**ACCEPTANCE:** No unreviewed applicable files; T01–T11 all reconciled; A01–A24 plus A04-SRP/OCP/LSP/ISP/DIP reconciled, corrected and verified where mandatory/applicable; all relevant product regressions preserved; no new academic authorization implementation.
