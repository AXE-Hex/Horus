-- Restrict role catalog discovery to a dedicated current policy and recent
-- MFA. The read model contains definitions only and conveys no assignments.
INSERT INTO academic_authz.authorization_policy_versions(
  operation_code, revision, domain_code, enabled)
VALUES ('platform.roles.read_catalog', 1, 'platform', true);

CREATE OR REPLACE FUNCTION academic_authz.evaluate_authorization(p_actor uuid, p_operation text, p_resource_id uuid)
RETURNS TABLE (decision_id uuid, allowed boolean, reason_code text,
  operation_code text, scope_type text, policy_version integer, expires_at timestamptz)
LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  WITH current_policy AS (
    SELECT version.enabled, version.revision
    FROM academic_authz.authorization_policy_versions version
    WHERE version.operation_code = p_operation AND version.domain_code = 'platform'
      AND p_operation IN ('platform.ownership.read_self', 'platform.roles.create',
        'platform.roles.inherit', 'platform.roles.remove_inheritance', 'platform.roles.read_catalog',
        'platform.ownership.request_transfer', 'platform.ownership.cancel_transfer',
        'platform.ownership.accept_transfer', 'platform.ownership.read_transfers')
    ORDER BY version.revision DESC LIMIT 1
  ), current_owner AS (
    SELECT ownership.owner_id, ownership.revision
    FROM academic_authz.platform_ownership ownership
    JOIN academic_authz.role_definitions definition
      ON definition.domain_code = 'platform' AND definition.code = 'system_owner' AND definition.is_active
  ), incoming AS (
    SELECT transfer.id, transfer.expires_at
    FROM academic_authz.platform_ownership_transfers transfer JOIN current_owner ownership
      ON transfer.source_owner_id = ownership.owner_id AND transfer.source_revision = ownership.revision
    WHERE transfer.target_user_id = p_actor AND transfer.state = 'requested'
      AND transfer.expires_at > statement_timestamp()
      AND academic_authz.is_active_platform_subject(ownership.owner_id)
  ), eligible AS (
    SELECT policy.revision,
      coalesce(policy.enabled, false)
      AND CASE p_operation
        WHEN 'platform.ownership.accept_transfer' THEN EXISTS (SELECT 1 FROM incoming WHERE id = p_resource_id)
        WHEN 'platform.ownership.read_transfers' THEN p_resource_id IS NULL
          AND (EXISTS (SELECT 1 FROM incoming) OR EXISTS (SELECT 1 FROM current_owner WHERE owner_id = p_actor))
        ELSE p_resource_id IS NULL AND EXISTS (SELECT 1 FROM current_owner WHERE owner_id = p_actor)
      END
      AND NOT EXISTS (
        SELECT 1 FROM academic_authz.platform_permission_denials denial
        WHERE denial.subject_id = p_actor AND denial.operation_code = p_operation
          AND denial.revoked_at IS NULL AND denial.active_from <= statement_timestamp()
          AND (denial.active_until IS NULL OR denial.active_until > statement_timestamp())
      ) AS base_allowed,
      p_operation NOT IN ('platform.ownership.read_self', 'platform.ownership.read_transfers') AS needs_step_up
    FROM (VALUES (1)) anchor(n) LEFT JOIN current_policy policy ON true
  ), evaluated AS (
    SELECT eligible.*,
      CASE WHEN eligible.base_allowed AND eligible.needs_step_up
        THEN academic_authz.platform_step_up_until(p_actor)
      END AS assured_until
    FROM eligible
  ), final_decision AS (
    SELECT evaluated.*,
      evaluated.base_allowed AND (NOT evaluated.needs_step_up OR
        evaluated.assured_until IS NOT NULL AND evaluated.assured_until > statement_timestamp()) AS allowed
    FROM evaluated
  )
  SELECT gen_random_uuid(), final_decision.allowed,
    CASE WHEN final_decision.allowed THEN 'allowed'
      WHEN base_allowed AND needs_step_up THEN 'step_up_required' ELSE 'access_unavailable' END,
    p_operation,
    CASE WHEN final_decision.allowed
      THEN CASE WHEN p_resource_id IS NULL THEN 'platform' ELSE 'ownership_transfer' END END,
    CASE WHEN final_decision.allowed THEN final_decision.revision END,
    CASE WHEN final_decision.allowed
      THEN least(final_decision.assured_until, (SELECT expires_at FROM incoming WHERE id = p_resource_id))
    END
  FROM final_decision
$$;

CREATE FUNCTION public.list_authorization_role_catalog(
  p_domain text, p_after_code text DEFAULT NULL, p_limit integer DEFAULT 25
)
RETURNS TABLE (role_id uuid, role_code text, is_active boolean)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE actor uuid := academic_authz.require_live_request_actor();
BEGIN
  IF NOT (SELECT allowed FROM academic_authz.evaluate_authorization(
    actor, 'platform.roles.read_catalog')) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'AUTHORIZATION_ROLE_UNAVAILABLE';
  END IF;

  IF p_domain IS NULL OR NOT EXISTS (
     SELECT 1 FROM academic_authz.authority_domains domain WHERE domain.code = p_domain
  ) OR p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 50
    OR (p_after_code IS NOT NULL AND p_after_code !~ '^[a-z][a-z0-9_]{1,62}$') THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'AUTHORIZATION_ROLE_FILTER_INVALID';
  END IF;

  RETURN QUERY SELECT definition.id, definition.code, definition.is_active
  FROM academic_authz.role_definitions definition
  WHERE definition.domain_code = p_domain AND definition.code <> 'system_owner'
    AND (p_after_code IS NULL OR definition.code > p_after_code)
  ORDER BY definition.code LIMIT p_limit;
END;
$$;

REVOKE ALL ON FUNCTION public.list_authorization_role_catalog(text,text,integer)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.list_authorization_role_catalog(text,text,integer)
  TO authenticated;
