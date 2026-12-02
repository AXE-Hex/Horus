# HORUS authorization test matrix

| Coverage | Evidence |
| --- | --- |
| Ownership and private schema boundary | `supabase/tests/authority_domains_and_platform_ownership.test.sql` validates provisioning, session identity, account state, metadata isolation, and immutable history |
| Server decision contract | `supabase/tests/authorization_decisions_for_platform_ownership.test.sql` verifies deny-first behavior, policy revision, decision IDs, ordered batches, and operative denial |
| Elevated creation | `supabase/tests/step_up_for_dynamic_role_creation.test.sql` verifies fresh factor requirements, domain constraints, no privilege activation, idempotency, and immutable audit |
| Ownership concurrency | Observed blocking between two local database transactions, followed by one committed designation and a single event |
| Live Auth and PostgREST | Independent owner and academic sessions, denied anonymous/API access, real TOTP enrollment and verification, same-ID replay, and immediate rejection after factor removal |
| Flutter identity and presentation | `test/features/settings/my_access_screen_test.dart` covers account switching, owner display, authorized role creation, and validation, with responsive checks across four languages |

System-wide resource enforcement, effective academic grants, Realtime, and native acceptance remain open. The [acceptance report](../audits/academic_authorization/HORUS_AUTHORIZATION_ACCEPTANCE_REPORT.md) records exact run results.

The role graph suite `supabase/tests/same_domain_role_inheritance.test.sql` covers a transitive cycle, same-domain restrictions, direct table denial, no owner inheritance, idempotency, revision changes, and durable audit. Two observed concurrent opposite-edge checks and genuine MFA API verification support the runtime boundary.

The bilateral transfer suite covers inactive, anonymous, unrelated, expired, cancelled, and denied requests as well as successful acceptance and readback. Real TOTP was verified through Flutter and through independent sessions. Both outcomes of competing cancellation and acceptance were observed. Android release compilation is verified separately from device interaction.
