-- Extend the existing private H13 preflight. A verified tenant binds scope
-- and does not approve a new academic action or change existing endpoints.
CREATE OR REPLACE FUNCTION academic_authz.preflight_candidate_academic_access(
  p_permission_key text, p_resource_type text, p_resource_id uuid,
  p_semester_id uuid DEFAULT NULL
) RETURNS TABLE (allowed boolean, reason_code text)
LANGUAGE plpgsql STABLE SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_actor uuid;
  v_reason text;
BEGIN
  BEGIN
    v_actor := academic_authz.require_live_request_actor();
  EXCEPTION WHEN insufficient_privilege THEN
    RETURN QUERY SELECT false, 'DENY_UNAUTHENTICATED'::text;
    RETURN;
  END;

  -- Resolve current tenant and resource evidence before looking up the
  -- action. Missing, foreign, revoked, and malformed scopes are equivalent.
  IF NOT EXISTS (
    SELECT 1 FROM academic_authz.resolve_trusted_academic_scope(
      v_actor, p_resource_type, p_resource_id, p_semester_id
    )
  ) THEN
    RETURN QUERY SELECT false, 'DENY_RESOURCE_SCOPE'::text;
    RETURN;
  END IF;

  SELECT CASE
    WHEN candidate.activation='DISABLED_UNTIL_RECONCILED' OR candidate.authority_source_status='NOT_VERIFIED'
      THEN 'DENY_POLICY_INACTIVE'
    ELSE 'DENY_NO_ENFORCEMENT_CONTRACT'
  END INTO v_reason
  FROM academic_authz.permission_catalog candidate WHERE candidate.permission_key=p_permission_key;

  RETURN QUERY SELECT false, coalesce(v_reason,'DENY_UNKNOWN_ACTION');
END;
$$;

COMMENT ON FUNCTION academic_authz.preflight_candidate_academic_access(text,text,uuid,uuid) IS
  'Private denial preflight for live request actors and a current verified tenant, resource and term. Does not authorize an academic operation.';
