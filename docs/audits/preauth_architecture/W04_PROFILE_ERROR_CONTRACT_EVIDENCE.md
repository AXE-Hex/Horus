# W04 profile repository error contract — 2026-11-04

## Verified violations and correction

`getFullProfessorProfile` returned typed data but rethrew raw SDK failures outside the existing BaseRepository error guard. The installed PostgREST 2.7.0 parser also replaces some `maybeSingle` error codes with HTTP status strings. The canonical mapper previously classified the resulting 401/403/429 failures as unknown. The red run reproduced four failures (`/tmp/horus-v4-w04-professor-error-red.log`). Installed versions inspected: supabase_flutter 2.12.4 and postgrest 2.7.0; no upgrade or dependency edit.

The repository now maps errors through the existing AppErrorMapper while preserving the original stack and SDK cause. The mapper reuses its existing HTTP-status normalization only for three-digit numeric fallback codes; existing SQLSTATE and PGRST paths remain in place. No query, optional-details denial policy, returned data, authorization or backend behavior changed. Missing data remains nullable; denial/schema failures remain errors.

The older schema-failure test was intentionally migrated from the SDK exception type to the canonical AppException contract. It now additionally asserts the original PostgREST cause and SQLSTATE 42703 and checks diagnostic redaction. The failure assertion was strengthened, not removed. Existing optional-details 42501 fallback tests remain intact and pass.

## Verification

`flutter test --no-pub --reporter expanded test/core/error test/features/academic/professor_repository_compatibility_test.dart test/features/onboarding test/features/academic/course_file_repository_test.dart`: **26 passed**, exit 0 (`/tmp/horus-v4-w04-professor-error-green.log`). Analysis/custom lint clean. Real locked SDK queries use controlled HTTP responses; no deployed Auth/API/RLS or SQL verification is claimed. The SDK cause is diagnostic-only and must not be rendered or logged raw.

## Skills and primary references

The installed Supabase skill informed changelog/docs verification and preservation of grants/RLS; no hosted tool operations were performed. Native Supabase MCP documentation search was verified. Markdown-page fetches were unsupported by the web reader, so official HTML pages were used. [PostgREST error-code documentation](https://supabase.com/docs/guides/api/rest/postgrest-error-codes) confirms structured response codes; the exact fallback behavior was inspected in the installed SDK's `lib/src/postgrest_builder.dart`, lines 326–359. [Observability guidance](https://supabase.com/docs/guides/observability) was consulted without connecting project telemetry. The [changelog](https://supabase.com/changelog) and its [TLS notice](https://supabase.com/changelog/cbc-tls-ciphers-deprecated) were reviewed; no TLS, service or SDK configuration was changed, and live TLS compatibility is not certified here.

Codebase-design/clean-code-guard informed a single canonical error owner and unchanged query behavior. Test-guard informed real exception/model use, HTTP-only substitution and preservation of schema-failure diagnostics. Original sources/tests archived privately as `v4-staged/professor-error-contract-before-2026-11-04.tar.gz`.

The prior full snapshot passed 968 tests before the newer TA confirmation, staff-dialog and error-contract changes. No previous full pass is promoted to current-source completion. All global architecture/technology gates remain open.

## Source fingerprints

- `lib/features/academic/data/repositories/professor_repository.dart`: `328531bf3aeb8bebaf90e1c12894e73e14f4b452faae0c67fccbcf504523051e`
- `lib/core/error/app_error_mapper.dart`: `46202e3ff3717f26955f1413d863b33f0c3202a10cb814a54fbe6d8e4b73f75f`
- `test/features/academic/professor_repository_compatibility_test.dart`: `e4f421ad2f189c3f806af4bc6fc072a67cda6e4f819bc394f15659a54e7cc3e2`
- `test/core/error/app_error_mapper_test.dart`: `bff701935ce8a82fed9f428eea26cbb79bfba0b9c116a96005342cba17cb45fb`
