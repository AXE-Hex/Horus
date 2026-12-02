# H13 entry verification and approved SDK repair — 2026-11-10

V4 remains paused, resumable and incomplete. This evidence supports H13-00; it does not activate institutional authority or close the whole H13 baseline inventory.

## Approved narrow SDK repair

The owner approved exact supabase_flutter 2.18.3 and its required bundle only. The lockfile changed 12 required graph entries; gotrue is 2.27.3. Unrelated package versions and application release version 1.0.0-alpha.1+2 are preserved. The previous manifest/lockfile and affected test fixtures are backed up privately. Bootstrap named parameters use publishableKey with the same configured value.

The original real-SDK delayed-response probe failed on gotrue 2.20.0 and passes on 2.27.3. Five real AuthController/SDK HTTP-boundary scenarios cover unchanged identity, same-owner refresh, switched account, logout and denied update after switching. These are deterministic client-integration tests with synthetic HTTP, not evidence of hosted Auth behavior. Focused authentication/router/settings/recovery: 113 passed.

The first full run failed: 1019 passed / 43 failed. One synthetic WebSocket server used obsolete Phoenix object framing; 42 widget cases left deferred transport timers after async provider cancellation. Preserved first-failure logs. The fixture now speaks the installed SDK's positional protocol; explicit cancellation/transport shutdown drains provider cleanup without disabling timer invariants, changing SDK timeout defaults, removing tests or weakening assertions. All 45 affected messaging regressions pass. Production messaging and backend authorization logic are unchanged.

## Verified gates on the updated bundle

- Dart formatting, flutter analyze --no-pub, dart run custom_lint: exit 0.
- Architecture, centralized-resource and generated-code checks: exit 0; generated snapshots unchanged.
- flutter test --no-pub --reporter expanded: **1062 passed**, no failures.
- flutter build web --no-pub: exit 0, 77.60 seconds.
- flutter build apk --debug --no-pub: exit 0, 54.02 seconds.
- Both builds use existing loopback-only client fixtures. No privileged client credentials, publishing or deployment.
- Existing local SQL baseline: **24 suites / 908 assertions passed**, each rolled back in supabase_db_HorusPreauth20261103. All pgTAP plans matched; process errors and not-ok results are mandatory failures.

Exact commands, outcomes and private log paths are in SDK_VERIFICATION.json and SQL_BASELINE.json. Client tests/builds do not establish physical-device, hosted database, live Realtime or microphone acceptance. No new institutional authority or effective privilege has been issued.

## H13 source intake implementation

The new .github/scripts/check_authorization_catalog.py reads the original eight registers, validates uniqueness/counts, disabled defaults, finite zero grant caps, title non-entitlements, source semantics against the preserved master, candidate separation and four denial/conditional-allow proposals per canonical key. Ten regression tests cover source ingestion and tampering. CATALOG_VALIDATION.json records hashes and 1772 requirement-to-policy-alias mappings: key::SCENARIO and PERM-NNN-SUFFIX are different supplied ID formats, explicitly reconciled rather than rewritten.

All 443 keys / 28 domains, 140 titles, 48 resource-role candidates and 10 extra keys remain inactive. The four unresolved legacy target keys are registration.request, messages.conversation.view, courses.materials.view and registration.review. Template verified_keys means only key existence, never official approval. All 21 source decision entries remain externally unverified; DEC-020's historical BLoC proposal is superseded by current owner/root Riverpod-only instructions, not silently treated as an institutional decision.

## First bounded private database implementation

20261110062933_h13_private_authority_foundation.sql adds only academic_authz.authority_evidence and authority_source_versions, typed college/Auth FKs, immutable evidence/review snapshots, finite date ranges and non-self review proof constraints. ACLs and forced RLS deny direct access even for service_role; no new public RPC, Storage rule, Realtime channel, legacy role mutation or active source seed. Existing exposed schemas remain public/graphql_public.

The migration plus new SQL suite were executed together in one transaction and rolled back: **28 assertions passed**. This proves local constraints/ACL/RLS boundaries, not reviewer competence or an implemented approval/issuance workflow. No source can underwrite any runtime grant yet; revocation, authority bootstrap, safe workflow APIs and wider verified scope handling remain pending H13 tasks. The migration is not applied to hosted services or recorded in the local applied-history table.

Skills applied: diagnosing-bugs (red/green SDK and fixture probes), test-guard (real state, boundary fakes and retained assertions), Supabase (installed API/protocol/current official security docs), supabase-postgres-best-practices (private schema/least privilege/RLS/FKs/indexes), code-security (protected provenance and no title bootstrap), clean-code-guard (bounded contracts, no duplicate runtime authorization engine). No new skills/dependencies except the already approved SDK bundle.
