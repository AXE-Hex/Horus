# V4 foundation verification

This is evidence, not a task-status register. The canonical Markdown tracker owns status.

## Protected working tree

Branch `feat/messaging-presence-media-ci`, HEAD `4bc8236e4e06a288cb9282c2d504d60d840d9bf5`. All 3,762 protected archive entries rehashed without mismatch. Existing modifications and owner removals remain untouched. Git does not identify the author of dirty files; no exclusive ownership is inferred. No subordinate agents launched. Private snapshot report: `v4-staged/w00-current-check.json` in the existing protected workspace.

## Rule precedence

Only root AGENTS.md was found outside build/tool output. `docs/ai/core/TECH_STACK.md` and `frontend/RIVERPOD.md` explicitly supersede historical BLoC recommendations. The root rule and current user require explicit approval before new skill installation; broader installation language in `core/AGENT_WORKFLOW.md` does not override them. No skill or dependency installed. No hosted changes or new academic authorization are permitted. Missing historical V3 Master files are not reconstructed from assumptions.

`DOCS_RULE_COMPLIANCE.csv` assigns content-derived IDs and current source hashes to extracted bullet/numbered clauses. This is a candidate extraction: tables, contextual obligations and conditional applicability still require semantic review. It is not a completed DOCS compliance assessment.

## Inventory implementation

`.github/scripts/architecture_inventory.py` records tracked, untracked and ignored source/config candidates, including missing tracked paths. It classifies platform configuration and extensionless CI files, identifies symlinks without dereferencing them, excludes tool-generated caches from ignored-source enumeration, and does not read sensitive environment configuration. Unknown paths remain explicit review items. No file is semantically signed off by this generator.

Focused tool regression: 13 tests passed, including real temporary Git fixtures covering missing paths, symlinks, ignored sources and sensitive configuration. CI already discovers `.github/scripts/test_*.py`; no competing workflow was added.

## Current classification counts

- ASSET_REVIEW: 169
- AUDIT_EVIDENCE: 7
- DOCUMENTATION: 2751
- FIRST_PARTY_SOURCE_OR_CONFIG: 748
- GENERATED_SOURCE: 10
- MISSING_TRACKED_REVIEW: 1
- SENSITIVE_CONFIGURATION_REVIEW: 1
- UNCLASSIFIED_REVIEW: 63

## Source/config ownership candidates

- `.env.example`: 1
- `.flutter-plugins-dependencies`: 1
- `.githooks`: 1
- `.github`: 25
- `.gitignore`: 1
- `.metadata`: 1
- `analysis_options.yaml`: 1
- `android`: 20
- `feature:academic`: 57
- `feature:auth`: 5
- `feature:colleges`: 13
- `feature:enrollment`: 20
- `feature:feed`: 21
- `feature:institutional`: 5
- `feature:messaging`: 74
- `feature:navigation`: 1
- `feature:onboarding`: 13
- `feature:profiles`: 7
- `feature:settings`: 13
- `feature:shared`: 20
- `feature:splash`: 1
- `feature:students`: 9
- `feature:university`: 2
- `feature:welcome`: 1
- `integration_test`: 4
- `ios`: 21
- `lib:core`: 55
- `lib:main.dart`: 1
- `lib:shared`: 36
- `linux`: 10
- `macos`: 19
- `pubspec.lock`: 1
- `pubspec.yaml`: 1
- `slang.yaml`: 1
- `supabase`: 85
- `test`: 166
- `tool`: 16
- `web`: 2
- `windows`: 17

Source ownership is path-derived pending dependency/semantic inspection. Generated assets, root governance and platform applicability still require review before the denominator can be certified. All T01–T11 and all A01–A24 plus five SOLID children remain open. No whole-program completion percentage is asserted.

## Fresh test evidence and bounded immutable-state correction

- Full Flutter baseline: `flutter test --no-pub --reporter expanded`, exit 0, 950 passed. The newly added prerequisite test was not in this baseline run; it passed separately after the correction.
- `flutter test --no-pub --reporter expanded test/features/enrollment/domain/registration_eligibility_test.dart test/features/academic`: exit 0, 156 passed.
- `flutter analyze --no-pub`: exit 0, no issues.
- Engineering-tool tests: 14 passed after the external directory-symlink regression was added.
- `python3 .github/scripts/check_architecture.py`: exit 0. Changed-file `git diff --check`: exit 0.

`lib/features/academic/domain/course.dart` previously retained a mutable prerequisite list. Clearing that input changed registration eligibility from locked to unlocked; the regression failed before the correction. The constructor now snapshots with `List.unmodifiable`; callers cannot mutate the published list. No business thresholds, UI, RPC or backend rules changed. This is A14 bounded evidence; it does not complete global architecture waves or assert server-side authorization correctness.

Independent SOLID review for this bounded Course model: SRP remains one course-value responsibility; no persistence/UI dependencies (DIP); no subclasses/implementations or substitution contracts found (LSP not applicable to this correction); no consumer interface was introduced (ISP not applicable); no demonstrated new variant/extension requirement (OCP not applicable to this correction). These conclusions are limited to this value model and its prerequisite consumer, not module-wide SOLID signoff.

## Profile, permission and test-lifecycle corrections

ProfileModel now snapshots roles and tags. The red test observed an existing AuthState role change from Student to Rector through external list mutation. This is client-state integrity evidence, not server privilege-escalation proof. Focused auth/router/auth-screen verification passed 141 tests.

AuthState now snapshots permission codes with an unmodifiable Set; copyWith inherits the same invariant. The red test changed published permission decisions without a state update. Focused auth/router/auth-screen/academic-identity verification passed 145 tests. Public field types, grants, server policies, API requests and backend role assignments remain unchanged. The constructor cannot remain const while taking a defensive runtime snapshot: 29 affected files were protected in `v4-staged/permission-snapshot-before.tar.gz`, and every unrelated byte was compared before applying required formatting to one route test. Assertions and working-tree changes are retained.

The first complete post-model run passed 951 tests and failed one existing inbox test: it called pumpAndSettle before the account-switch HTTP response completed. A controlled HTTP completion gate reproduced the timeout at the same line. The fixture now asserts loading, allows HTTP to complete in runAsync, awaits the actual provider result and then settles frames. No assertion or timeout limit was removed. Four focused inbox tests passed, followed by a complete 952-test pass. A final full suite including the permission snapshot correction is running.

Generation initially reported the expected `auth_provider.g.dart` source-hash change after const constructor calls changed. The generated diff contains only that source hash; it was produced by build_runner, not edited manually. A second configured generation check passed with all 10 outputs unchanged. Full Dart formatting passed across 543 files; analysis and custom lint passed. Backend/SQL/platform/device verification was not repeated for this bounded client-state batch.

## Skills applied in this batch

- codebase-design: preserve owning model/state boundaries without adding pass-through services.
- clean-code-guard: review production snapshots and inventory safety; avoid duplicated policies or speculative frameworks.
- test-guard: exercise actual eligibility/AuthState objects and real filesystem/Git fixtures; only HTTP is controlled for the asynchronous inbox test.
- diagnosing-bugs: reproduce the intermittent timeout with an externally controlled pending HTTP request before correcting test scheduling.
- docs-guard: distinguish fresh results, historical evidence, lexical candidates and unsigned whole-module compliance.
- code-security: retain server authority and private configuration/path boundaries; do not describe client role mutation as verified backend escalation.

All 11 technologies and all 24 parent architecture contracts plus the five separate SOLID children remain globally open. Independent Course-model SOLID observations above do not certify auth, other models or whole modules. No new academic authorization, backend/migration changes, hosted changes, installation or publication occurred.

## W01 extraction and precedence verification

922 unique source-content IDs now cover all extracted nonblank rule-body lines from root AGENTS and the 21 live specialist/addendum files, including tables, prose and fenced examples. Every recorded line reference, source hash and source-text span was checked against disk; these are source extraction checks, not file implementation signoff. The trailing non-English artifact in the owner-provided root file is omitted from the English extraction; root AGENTS itself is unchanged.

Resolved precedence conflicts: current Riverpod-only decisions supersede historical BLoC references; root/latest user approval requirements supersede broad skill-installation wording; no-delegation remains authoritative; the hardening addendum's prior product/academic-authorization ordering does not authorize excluded feature work; current owner/approval-confirmed canonical Markdown tracking supersedes competing live-task-file suggestions. No rule files were changed or historical V3 files fabricated. W01 semantic classification and file applicability remain open.

Final post-permission result: **953 Flutter tests passed**, exit 0. Engineering-tool tests: **17 passed**. Formatting, static analysis, custom lint and generation consistency passed. All logs are retained in the protected v4-staged evidence directory. No tests remain in flight. Source and test review: clean-code-guard and test-guard clean for this bounded batch. Current canonical resume is W01-005; this is not full-program acceptance.

## W01–W02 continuation gate

Rule obligations are scoped in RULE_CLASSIFICATION_DECISIONS.md; examples and optional vendor choice are separate from mandatory constraints. All source spans and hashes remain traceable. W02 classified 3760 unique paths and identified 812 active first-party inspection entries (technical source/configuration plus live engineering/governance documents). Every tracked and nonignored untracked path is represented. Ignored paths contain no unknown or omitted first-party source candidates. Build/runtime artifacts are counted by exclusion class without ingesting private logs.

Native generated files, Gradle vendor scripts/JAR, local SDK properties, sensitive signing/environment files and historical Task_Plan snapshots are excluded from source-refactor counts with distinct classifications. Neither an arbitrary build-named feature directory nor a similarly named first-party test artifact is excluded. Sensitive file contents and private runtime logs are not hashed or read. Source-boundary fixtures reproduced private-signing classification omissions; those checks now pass.

Per-file technology references and normalized rule groups resolve through 1288 unique group/rule links. The CSV-stream regression exposed a single-pass iterator bug in group generation; converting the input to an immutable tuple fixed it. All 20 engineering-tool tests pass, including the real CSV-iterator contract. These are source-scope mappings, not semantic or functional signoffs. W02 inventory gates are complete; W03 ownership and semantic dependency review is next. Every global technology/principle remains open. V4 NOT_STARTED replaces its legacy PLANNED spelling under the latest owner directive; historical tracker sections and task IDs are preserved.

## W03 priority exception — embedded device-lock privacy

A real production-widget/HTTP/native-channel regression reproduced an existing locked conversation being fetched and rendered inside the desktop inbox. The old route-level gate did not protect the shared embedded thread path. The shared ConversationThreadView now owns the existing ChatLockGate, keyed by the actual conversation ID; the route-level duplicate is removed. Its public ConsumerStatefulWidget contract and constructor parameters are retained. Native unlock is invoked once per attempt; cancellation keeps the body and message requests absent. This is local presentation privacy, not encryption or backend authorization. No new role/grant/RLS logic was introduced.

Before repair: protected fixture message visible while its real ChatDeviceLock setting was enabled; explicit missing-gate assertion also failed. After repair: 12 focused tests passed; 290 messaging/auth/router regressions passed; strengthened inbox workflow (cancel then successful retry) and width checks passed 5 tests. Analysis/custom lint clean. Native authentication and secure storage are controlled platform seams; physical-device behavior is not certified by these tests.

The entire pre-existing thread-state, rendering, recorder, composer and outbox body after the WidgetsBindingObserver declaration is byte-for-byte identical to the recoverable pre-repair archive. Only the protective composition and private widget generic changed. Existing user changes remain intact. The source import cycle between inbox and thread screen remains a separate A03 correction task; this security repair does not claim to resolve it or close any whole architecture/technology dimension.

Native APEX returned no structural matches and reported its 200-changed-file coverage limit. Direct checkout/hash/source-line inspection was used. Recommendations were filtered: disabled/delegation handoffs and irrelevant WooCommerce advice were not used; no skill installation or index/global MCP change occurred.

## W03 ownership/discovery exit

All 16 actual feature directories now have responsibility, repository/provider entry and existing test maps in MODULE_OWNERSHIP.md / MODULE_OWNERSHIP_EVIDENCE.json. Module discovery tasks are complete only for ownership; no whole feature or file compliance has been certified. The graph traces 354 non-generated Dart source files with original URI line spans/hashes, 66 cross-feature implementation-boundary candidates, one confirmed two-file import SCC and zero missing internal targets. Library parts are distinguished from import cycles. Conditional imports are included conservatively; composition-level coarse cycles are not falsely reported as independent code cycles. The seven existing Edge Function TypeScript files' local imports are one-way through server/content/image validation; no second application package was found.

Private-boundary regression now covers lexical package/relative path escapes and symlink targets. The graph does not index those target contents. All 23 engineering-tool tests pass. Actual source inspection found a single production SDK singleton/provider and ProviderScope, confirmed raw registration/schedule JSON crossings, and mixed shared DTO ownership. No scattered literal Color constructors were found in feature/shared presentation; semantic token use remains to be reviewed in its own wave.

Four concrete module correction tasks were added to the existing canonical tracker with source locations, preserved contracts and prerequisites. Current-code ownership discovery gates are complete; all implementation/independent SOLID closure obligations remain open. Next primary task is W04-001 widget business/network flow inspection, with A03 semantic inspection continuing. No new backend, academic authorization, dependency, version, commit or hosted operation.
