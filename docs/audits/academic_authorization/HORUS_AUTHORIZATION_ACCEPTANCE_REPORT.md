# HORUS authorization acceptance report

**November 30, 2026, Cairo.** The dynamic authorization cutover is in progress. The exact initial platform scope is verified locally. The [canonical tracker](../../../planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md) owns task status.

## Implemented and verified

- Private authority domains, one controlled platform owner designation, immutable bootstrap history, and denial of title-based or metadata-based ownership.
- One deny-first evaluator for two platform operations, ordered batches, explicit denial, current version selection, and a bounded authenticator requirement for sensitive role creation.
- Creation of inactive definitions with text identifiers through the authenticated role RPC and My Access in Flutter. Role creation records the actor, policy version, and decision ID. The same repeated request returns the original identifier and audit event.
- All 21 institutional decisions retain their prior inactive status. The 443 academic catalog entries and 30 legacy mappings were reviewed as registers and remain inputs to the cutover. Zero academic grants were migrated or activated. Nine demonstrably enforced platform operations cover ownership self-inspection, inactive role creation, hierarchy changes, role catalog reads, and bilateral ownership transfer.

## Exact verification

| Check | Result |
| --- | --- |
| New independent local Supabase replay | 120 migrations applied from the current checkout against a synthetic development seed |
| Full pgTAP regression | 62 suites and 1,951 assertions passed. The three new suites account for 54 of those assertions. |
| Initial ownership concurrency | Observed two competing transactions. One committed owner and one audit event remained. |
| Actual Auth and PostgREST | Seven ownership and decision API checks passed using signed sessions. Genuine TOTP tests proved that a recent factor enables creation, that the same request is idempotent, and that factor removal immediately rejects the previous AAL2 token. |
| Flutter analysis | `flutter analyze --no-pub` passed |
| Flutter focused tests | `flutter test --no-pub test/features/settings/my_access_screen_test.dart --reporter expanded` passed all 16 tests |
| Flutter release Web | `flutter build web --no-pub --release` passed with isolated loopback configuration |
| Actual release Chromium | The owner designation appeared only for the designated synthetic account. An elevated session submitted the role form through PostgREST. SQL readback found one inactive definition and one matching audit event. Phone Arabic dark and desktop English light inspections passed. |

Verification used the existing software only. The TOTP-enabled local stack used synthetic identities and local keys. Screenshots contain synthetic profiles and no credentials. [Desktop owner](evidence/dynamic_authorization/ownership-self-1280-en-light.png), [mobile owner](evidence/dynamic_authorization/ownership-self-390-ar-dark.png), [desktop role form](evidence/dynamic_authorization/role-create-1280-en-light.png), and [mobile role form](evidence/dynamic_authorization/role-create-390-ar-dark.png).

## Deployment and remaining gates

The private development branch and local Git HEAD matched `cb7f3c35012d21580c9969f058cbf219598548b8` at intake. Hosted HORUS recorded 75 migrations. The six rebuild migrations and the Flutter feature are local worktree changes. No hosted feature was deployed and no live owner was appointed.

My Access can step up a signed session with an existing verified authenticator. In-app enrollment remains outside this verified scope. The Android ARM64 release build passed in a clean copy, with no dependency changes. Native-device interaction remains unverified because ADB found no attached device.

Emergency recovery, live tenant and resource bindings, effective dynamic role assignments, delegation, approvals, Realtime synchronization, and operation-by-operation replacement of legacy authorization remain open. Legacy academic consumers continue to enforce the current server rules during this migration. See [the migration plan](../../specs/HORUS_AUTHORIZATION_MIGRATION_PLAN.md) and [the security model](../../specs/HORUS_AUTHORIZATION_SECURITY_MODEL.md).

## Role graph verification

The fourth forward migration was applied to the fresh 120-migration synthetic baseline. All **63 suites and 1,968 assertions** passed together. The added role hierarchy suite contains 17 assertions.

Two concurrent opposite-edge tests observed the second transaction waiting on the domain graph revision. The first edge committed. The second request failed as a cycle under READ COMMITTED and failed serialization under REPEATABLE READ. Both runs retained one valid edge.

Real elevated Auth/PostgREST tests added and removed a same-domain hierarchy relationship. A repeat returned no change. Cross-domain relationships, cycles, and a nonowner operation were denied. Configure and remove operations have distinct policy identifiers and leave immutable audit events. Neither operation authorizes use of an academic permission. Graph management currently has an RPC contract. The platform role form remains the existing UI integration.

## In-app authenticator and release validation

- The authenticator prompt uses an account-scoped transport. A delayed response cannot install credentials after the account, session, or UI scope changes. The two repository tests cover the successful receipt and a delayed completion after account switch.
- The latest focused Flutter run passed **18 tests**. Static analysis passed. The full Flutter run with the MFA flow included passed **1,227 tests**, with three skips.
- The final Flutter release Web build passed. Chromium entered a real TOTP code in My Access, reached the actual Auth verification endpoint, and created an inactive role. A second signed account could not see platform controls. [Arabic mobile authenticator prompt with an empty input](evidence/dynamic_authorization/authenticator-390-ar-dark.png).
- The local browser proxy initially timed out on the request body framing for Auth challenge calls. Buffering that isolated fixture request and recalculating its length resolved the runtime verification. The fix did not change hosted Auth configuration.
- The Android ARM64 release build passed with JDK 17 after the Flutter build regenerated release-mode plugin registration. The earlier `--no-pub` build used a generated registrant containing the dev-only integration-test plugin. The lockfile hash stayed the same.

## Platform ownership transfer

- The fifth forward migration was applied over the fresh isolated baseline. The full database regression passed **64 suites and 1,991 assertions**. The transfer suite supplies 23 assertions.
- Two distinct synthetic owners completed a genuine Auth and PostgREST transfer with recent MFA. The unrelated account had no transfer visibility. The former owner immediately lost platform ownership, and replay returned the same revision. Readback verified one accepted event and the single current owner at revision two.
- The two accept-versus-cancel races each observed the second transaction waiting on the ownership lock. Both outcomes retained one owner and one final event. The candidate's approval is bound to the exact request, current owner revision, and expiry.
- Transfer defaults to a 24-hour request lifetime. The verified transport implements initiation, scoped listing, cancellation, and recipient acceptance. The Flutter workflow is verified below. Emergency recovery remains pending. No real account was designated.

## Local timing sample

Thirty measured SQL executions after four warm-ups in the synthetic database measured a single ownership decision at 3.947 ms median and 5.649 ms p95. A 32-operation mixed batch measured 16.784 ms median and 25.270 ms p95. This excludes network latency and was measured on the four-operation evaluator before the transfer upgrade.

## Trusted tenant scope

A new isolated database passed **123 clean migrations, 65 SQL suites, and 2,011 assertions**. The tenant suite contributes 20 assertions. It verified exact ancestry and term matching, no fallback to revoked versions, validity windows, cross-tenant moves, and private ACLs.

Tenant-and-college bindings require explicit operator evidence and a current immutable revision. Existing membership remains intact. The private resolver returns scope evidence to future registered enforcement paths. It issues no academic grant and the migration seeds no tenant or college binding.

## Platform ownership transfer workspace

My Access displays the authenticated account's bounded request list. The server evaluates request, cancellation, and acceptance separately. The client clears decisions on identity changes and refreshes expiring actions. An unrelated account cannot discover identities or transfer history through the projection.

- Thirteen additional pgTAP assertions cover permissions, exact recipient, unavailable sessions, explicit denial, and expiration. The authenticated issuer can see an expired outgoing request as terminal. An expired incoming request no longer establishes recipient visibility.
- The focused Flutter command `flutter test --no-pub --reporter expanded test/features/settings/my_access_screen_test.dart test/features/authorization` passed 19 tests. The new regression covered invalid self-transfer, exact recipient payload, dismissing confirmation without a write, successful acceptance, and account switching. `flutter analyze --no-pub` passed.
- The release Web build passed. Chromium used two separate browser contexts and separate sessions against isolated GoTrue and PostgREST. The current owner verified an authenticator and requested the transfer in English at 1280 px. The intended recipient independently verified an authenticator and accepted in Arabic at 390 px. A third signed account saw no request. Server readback showed one owner at revision three and revoked the former owner's authority.
- Rendered evidence shows the [desktop outgoing request](evidence/dynamic_authorization/transfer-outgoing-1280-en-light.png), [Arabic mobile confirmation](evidence/dynamic_authorization/transfer-confirm-390-ar-dark.png), and [Arabic mobile acceptance](evidence/dynamic_authorization/transfer-accepted-390-ar-dark.png). Only synthetic profiles were used. The run log is `browser-app-transfer.log` in the existing local verification workspace.
- Source and tests are in `lib/features/authorization/`, the four Slang catalogs and their generated outputs, `test/features/settings/my_access_screen_test.dart`, `supabase/migrations/20261130114100_platform_transfer_workspace.sql`, and `supabase/tests/platform_transfer_workspace.test.sql`.

## H13 candidate preflight with current tenant evidence

The existing private evaluator now resolves the live actor's current verified tenant binding, academic ancestry, and applicable semester before consulting a candidate permission. A missing, inactive, foreign, superseded, or revoked tenant scope receives the same denial. Candidate permissions still cannot become effective. Existing academic clients and the existing teaching authorization endpoint retain their previous rules.

The focused preflight suite passed 24 assertions, including denial for all 443 catalog actions and preserving a legitimate legacy teaching capability. The database regression passed 66 suites and 2,028 assertions after two forward migrations over the verified 123-migration clean baseline. All checks ran in isolated local Supabase. See `20261130114200_bind_h13_preflight_to_verified_tenant.sql` and `h13_candidate_access_preflight.test.sql`.

The owner-gated role catalog and the server projection for exact hierarchy choices are verified below. Academic consumer cutover remains pending verified institutional evidence and live tenant bindings. No hosted schema, institutional decision, or deployed application changed.

## Bounded role catalog and hierarchy options

The role catalog grants a distinct read operation to the current System Owner with recent MFA. It lists definitions in one authority domain at a time, orders them by the immutable role code for pagination, and excludes the special ownership definition. No user, role assignment, or academic record is exposed. The existing My Access route fetches bounded pages and clears the dialog on an account change or expiry.

- The catalog suite has 14 pgTAP assertions. Separate genuine synthetic Auth and PostgREST checks verified recent MFA, keyset continuation, bounds, and denial to the former owner. The role hierarchy options suite has 11 assertions for the exact child, same-domain candidates, paging, and separately denied add or remove operations. Real Auth/PostgREST tests added a relationship, read it back, removed it, and checked the updated projection.
- The clean isolated database replay applied **126 migrations** and passed **67 suites and 2,042 assertions**. The subsequent hierarchy-options migration passed against that baseline with **68 suites and 2,053 assertions**. The final migration was verified as an upgrade.
- The final Flutter source for the role catalog passed **20 focused tests** and **1,229 full-suite tests with 3 skips**. Flutter analysis, custom lint and the design-resource check passed. Release Web and Android ARM64 builds passed with the existing lockfile. ADB showed no attached Android device, so native interaction remains unverified.
- Real Chromium exercised the [English desktop continuation](evidence/dynamic_authorization/role-catalog-page-two-1280-en-light.png) and [Arabic mobile role catalog](evidence/dynamic_authorization/role-catalog-390-ar-dark.png) against local Auth and PostgREST. A separate signed account received no catalog control. Only synthetic profiles and definitions appear in the captures.
- Source includes `20261130114300_authorization_role_catalog.sql`, `20261201000200_authorization_role_parent_options.sql`, their pgTAP suites, and `lib/features/authorization/presentation/platform_role_catalog_dialog.dart`. Verification logs and browser scripts are retained in the local verification workspace.

Local verification did not change hosted Supabase, designate a live owner, or activate an academic permission. The 21 institutional decisions are still unverified.

## Role hierarchy controls and applicant request history

The role catalog now connects exact same-domain parent choices to the existing audited add and remove commands. A label announces the intended parent role. The confirm dialog must complete before writing, and the server evaluates the current policy again for every change.

- The focused hierarchy Flutter checks passed 21 tests, including exact role arguments, cancellation, denied controls, and a 390 px widget at 200 percent text scale. The full suite passed **1,230 tests with 3 skips**. Analysis, custom lint, and design-resource checks passed. Release Web and Android ARM64 builds passed. ADB showed no attached device.
- Actual Chromium added a synthetic parent relationship, confirmed it via PostgREST readback, removed it, and confirmed absence on readback. Cancelling produced no write. Captures show the [English desktop relationship](evidence/dynamic_authorization/role-hierarchy-added-1280-en-light.png) and [Arabic mobile role options](evidence/dynamic_authorization/role-hierarchy-390-ar-dark.png).
- `20261201001700_h13_my_permission_request_history.sql` adds a bounded self-only summary over the existing request lifecycle. It reuses the existing state projection and validates that a cursor belongs to the current applicant. The summary omits reasons and internal policy or account identifiers. It does not expose review or approval actions.
- The updated request lifecycle suite passed 33 assertions, including nine focused projection checks. Actual signed Auth/PostgREST requests verified paging, revision and state, least-data responses, cross-account cursor denial, and anonymous denial. The full database regression passed **68 suites and 2,062 assertions** on the isolated 126-migration clean baseline plus two forward upgrades.
- The applicant history card is implemented. The final verification below distinguishes signed-browser functional checks from visual capture.

Hosted verification was read-only. The [migration plan](../../specs/HORUS_AUTHORIZATION_MIGRATION_PLAN.md#hosted-prerequisite-check-on-2026-12-01) records the missing term-scope prerequisite and unresolved migration identifiers.

## Applicant history UI and authenticated withdrawal

The My Access history shows the current applicant’s request states and dates in bounded, localized pages. Flutter clears the previous account’s records and resets the cursor on an identity change. The existing screen can still load on an older backend without the history RPC.

- The history Flutter source passed **22 focused tests** and **1,231 full-suite tests with 3 skips**. Analysis, custom lint, design-resource checks, and release Web and Android ARM64 builds passed. No Android device was attached. The [rendered Flutter history at 200 percent text scale](evidence/dynamic_authorization/permission-history-widget-200-percent.png) uses synthetic widget-fixture data.
- In the first release Chromium run, the signed applicant received submitted and draft requests through actual PostgREST. Another separately signed account saw an empty history in Arabic. The saved viewport did not show the history card, so those images were excluded. Follow-up viewport runs completed the HTML load without attaching the Flutter view. Using the bundled renderer for a local-only retry did not resolve that startup problem. Browser viewport capture stays pending. The performed browser and Flutter runs are recorded separately.
- `20261201002200_h13_own_permission_request_withdrawal.sql` exposes the existing applicant withdrawal transition and its append-only event. Real Auth/PostgREST denied a different account. Two simultaneous requests with the same operation key both returned revision two, and readback confirmed the withdrawn state. An initially observed HTTP 500 on a stale application revision was corrected to HTTP 409. Genuine PostgreSQL serialization failures retain their original handling.
- The final isolated database passed **68 suites and 2,068 assertions**. The lifecycle suite contributes 39 assertions, including six withdrawal checks. This database used 126 clean migrations and three verified forward upgrades. The applicant action has an API and requires Flutter confirmation and retry wiring.
- A read-only hosted comparison confirmed missing term scope and the private applicant request, event, and definition contracts. Hosted HORUS remained unchanged. All 21 institutional decisions remain unverified, and no grants were migrated or activated. No Git commit or push was made during this batch.
