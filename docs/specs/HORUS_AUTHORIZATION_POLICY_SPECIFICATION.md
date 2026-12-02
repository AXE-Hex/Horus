# HORUS authorization policy specification

For the first audited platform operations, the server resolves an active Auth session and the subject's current account state. It evaluates the registered operation against its latest immutable policy revision. The current platform ownership relation is the positive authority input. Any effective operation denial takes precedence. Unknown and unenforced operations fail closed.

Sensitive role creation also requires AAL2 in the signed session and a currently verified TOTP factor bound to that same database session. The initial step-up interval is five minutes from the Auth-recorded verification. The returned expiration is bounded by the live session's expiration when available. Removing the factor invalidates step-up even if a previously issued token still says AAL2.

Allow responses include a decision ID, evaluated operation, scope, policy version, and any expiration. Denials hide policy internals. An otherwise eligible owner can receive `step_up_required`. The API validates batch shape, preserves request order, and caps each batch at 32 operations.

Policies are data with explicit evaluator branches. No caller-provided policy or executable expression is evaluated. Broader academic attributes, tenant and resource relations, delegation chains, and approval conflict rules require exact protected operation bindings before cutover.

Transfer requests expire after 24 hours. Acceptance resolves the exact resource ID against the current owner revision and the intended recipient. Cancellation and acceptance take the same ownership lock before proceeding, and a denied or expired request cannot establish ownership. The scoped transfer evaluation delegates to the same server evaluator as the existing platform batch.

The [Supabase Auth MFA guide](https://supabase.com/docs/guides/auth/auth-mfa) describes the assurance levels used by the step-up check.
