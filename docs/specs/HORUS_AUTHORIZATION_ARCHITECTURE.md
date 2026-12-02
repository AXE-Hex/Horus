# HORUS authorization architecture

PostgreSQL owns authorization decisions. Flutter requests a batch of decisions for the authenticated session, renders the resulting controls, and sends actions through restricted RPCs. Each migrated operation rechecks authorization in the database.

The existing private `academic_authz` schema owns the dynamic authority definitions, platform ownership, policy versions, denials, and H13 evidence. Platform, technical, and academic authority are separate. The `system_owner` designation confers only the platform operations registered in the evaluator. Academic appointment and evidence requirements continue to govern academic authority.

The Flutter authorization feature owns typed operation identifiers, a Supabase repository, and identity-scoped Riverpod presentation state. A missing RPC, denial, unavailable authentication context, and backend error have distinct behavior. The existing My Access route displays platform status separately from legacy academic role and permission labels. The existing authenticated router remains in use during the controlled cutover.

The first two operation integrations are self-inspection of platform ownership and creation of an inactive role definition. The evaluator handles both individual and batched decisions through the same policy function. Legacy operation consumers and cross-resource policy evaluation remain outside this implementation slice. Track remaining work in the [canonical task schedule](../../planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md).

The same evaluator now also enforces the two role-graph commands. The protected graph records same-domain relationships and a monotonic domain revision. A configured edge does not activate a role or copy a permission. The future evaluator must bind active assignments to trusted resource relationships before using the graph.
