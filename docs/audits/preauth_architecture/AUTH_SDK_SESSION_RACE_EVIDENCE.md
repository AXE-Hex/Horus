# Historical Auth SDK race reproduction and approved repair — 2026-11-10

## Confirmed local failure (High client identity-isolation risk)

A standalone probe used the actual locked gotrue 2.20.0 GoTrueClient and external MockClient HTTP. It held the successful PUT /user response for account A, restored account B's session, then released A's response. The unchanged-session control preserved both user and token. The switched scenario preserved B's token but replaced its cached user with A. The process exited 1: **one control passed, one race failed**. Only Boolean outcomes were logged; synthetic fixture data and no real Auth server were used.

This confirms client session identity corruption, not a changed JWT, production data leak, server permission bypass or modification of B's password. Backend authorization remains authoritative. It can misidentify subsequent client state and must not be treated as production-ready identity isolation.

## Exact source and upstream evidence

- Locked `pubspec.lock` resolves gotrue 2.20.0; installed `supabase 2.10.6` pins that exact Auth version and `supabase_flutter 2.12.4` pins supabase 2.10.6. A standalone Auth update cannot satisfy those exact pins without overriding the supported bundle.
- Installed gotrue `lib/src/gotrue_client.dart`, updateUser lines 759–785: response handling copies the returned user into the current session without matching its account, then emits userUpdated.
- [Official upstream repair #1937](https://github.com/supabase/supabase-flutter/pull/1937) restricts that mutation/event to the matching session user. [Official gotrue changelog](https://pub.dev/packages/gotrue/changelog) identifies 2.27.3 as containing the fix. [Supabase Flutter changelog](https://pub.dev/packages/supabase_flutter/changelog) lists stable 2.18.3; exact resolution/build compatibility must still be verified.

## Authorization boundary and pending action

The owner prohibits unapproved dependency changes. `docs/ai/core/TECH_STACK.md`, Version and dependency policy, requires assessment and authorization first. No dependency, pub-cache source, auth backend or hosted service was changed. A focused approval request proposes the stable Supabase Flutter 2.18.3 SDK bundle and required transitive dependencies only, with compatibility review, unchanged app release version, full regression/build verification and preserved lockfile backup. Approval is pending. Do not describe the SDK issue as repaired.

A local SDK edit, ad hoc session-restoration workaround or broad JWT/RLS relaxation was deliberately not introduced. Those would hide the dependency defect or add unverified authentication behavior. Independent presentation lifecycle work continues. The private diagnostic remains an explicit failing security gate separate from the 1057 passing application tests; no existing test was removed, skipped or weakened.

## Reproduction

Run `dart --packages=.dart_tool/package_config.json <private-v4-staged>/auth_update_session_probe.dart` from the repository. The probe uses the already-installed SDK and HTTP package. An initial harness await on the SDK's synchronous dispose method was corrected before obtaining these behavioral results. No package installation or server connection occurs.

Private source and redacted log are retained in the protected v4-staged evidence folder. The probe is diagnostic evidence, not a permanent passing CI integration test. Once the approved SDK repair is integrated, promote the race to the application Auth-controller compatibility suite and verify same-owner refresh, changed account, logout and denied responses.

Skills applied: diagnosing-bugs (paired delayed-response probe), Supabase (current official contract/change review), code-security (session/JWT separation and no authorization bypass), test-guard (real SDK/session state and HTTP boundary). All repository-wide technology/architecture/SOLID closure remains open.

## Probe fingerprint

`auth_update_session_probe.dart`: `8e293af0d55464cee8765e2c4f2706a75499bb4247696fcdb96c61353a6b6c68`

## Owner-approved repair verified during H13 entry

The preceding pending-approval paragraphs are historical red evidence. The owner subsequently approved the targeted SDK bundle. Supabase Flutter 2.18.3 / gotrue 2.27.3 now pass the diagnostic and five real AuthController regressions, 113 focused checks, 1062 full Flutter tests, analysis/lint/generation and Android/Web builds. Detailed evidence: ../academic_authorization/H13_ENTRY_VERIFICATION.md. No hosted Auth changes, app version change or general V4 resumption.
