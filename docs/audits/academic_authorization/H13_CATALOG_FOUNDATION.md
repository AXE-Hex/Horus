# H13 inactive catalog persistence and live UI discovery — 2026-11-10

The canonical source registers remain unchanged. The two new local migrations have not been deployed, and no effective privilege or official authority has been issued.

## Source catalog persistence

20261110064024_h13_inactive_source_catalogs.sql is generated deterministically from the validated supplied registers. It stores 443 inactive permission definitions / 28 domains, 140 unverified bilingual nominal labels, 10 separate inactive key candidates and 48 separate proposed resource-local labels in academic_authz. Eight import fingerprints bind the snapshot to all supplied registers. Titles do not become security roles. Template/key existence does not become approval. The 18 illustrative v1.3.1 key proposals remain unregistered and inactive pending semantic reconciliation.

All five catalog relations force RLS, deny client/service-role ACL access and retain immutable source snapshots. Constraints prohibit activating the source snapshots; future approved policy revisions must use separate reviewed contracts, never silently rewrite the source baseline. The original public.permissions / role_permissions / user_roles remain unchanged. These private catalogs are not an effective-permission cache or a competing frontend authority.

The renderer validates every source first, quotes values as data, reproduces the checked-in migration byte for byte and refuses overwriting nonempty migration history. Thirteen Python ingestion/render tests passed. New real local pgTAP suites: inactive catalogs 23 assertions and protected provenance 28 assertions, all passed with both migrations loaded in the same rolled-back transaction. The local baseline still has 51 applied migrations and no academic_authz schema after rollback. No Auth/API or hosted rollout acceptance is inferred from SQL tests.

## Current UI source discovery

The AST inventory scans all 357 non-generated first-party lib Dart files. It discovers routes, screen widgets, overlays, event/gesture/validator bindings, including disabled controls, and hashes the associated source. Four regression tests passed for nested route/overlay/control discovery, comments vs actual syntax, invalid source failure and refusal to overwrite earlier manual evidence. The first fixture asserted line 4 incorrectly; Dart starts the triple-quoted source at its first content line, so the correct line is 3. The source remains tested exactly, not ignored.

UI_SCREEN_ACTION_COVERAGE.csv is initial discovery evidence only: every entry is NOT_INSPECTED. UI_DISCOVERY.json holds exact counts. Dynamic route reachability, helper-wrapped overlays, provider/repository traces, actual capability mapping, backend enforcement and visual/runtime acceptance require manual/resolved-source review; the 443 candidate UI rows were not copied into a fake verified screen inventory. Refresh writes a new candidate file and must explicitly reconcile hashes before replacing reviewed entries.

Next: finish source-to-server action tracing and dimension normalization; implement safe independent lifecycle corrections under H13-16. Reserved authority activation remains blocked by missing institutional evidence.
