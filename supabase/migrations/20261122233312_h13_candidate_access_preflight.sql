-- Initial H13 evaluation boundary. Known candidates remain denied until an
-- approved action policy and its enforcement contract are separately installed.
CREATE FUNCTION academic_authz.preflight_candidate_academic_access(
  p_permission_key text, p_resource_type text, p_resource_id uuid,
  p_semester_id uuid DEFAULT NULL
) RETURNS TABLE (allowed boolean, reason_code text)
LANGUAGE plpgsql STABLE SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_actor uuid;
  v_college_id uuid;
  v_reason text;
BEGIN
  BEGIN
    v_actor := academic_authz.require_live_request_actor();
  EXCEPTION WHEN insufficient_privilege THEN
    RETURN QUERY SELECT false, 'DENY_UNAUTHENTICATED'::text;
    RETURN;
  END;

  IF p_resource_type IN ('college','department') AND p_semester_id IS NULL THEN
    SELECT scope.college_id INTO v_college_id
    FROM academic_authz.resolve_academic_resource_ancestry(p_resource_type,p_resource_id) scope;
  ELSIF p_resource_type IN ('course','course_section','course_sub_section') AND p_semester_id IS NOT NULL THEN
    SELECT scope.college_id INTO v_college_id
    FROM academic_authz.resolve_academic_term_scope(p_resource_type,p_resource_id,p_semester_id) scope;
  END IF;

  -- This first resolver supports same-college scope only. Missing or inactive
  -- resources and another college deliberately yield the same outcome.
  IF v_college_id IS NULL OR NOT EXISTS (
    SELECT 1 FROM public.profiles actor WHERE actor.id=v_actor AND actor.college_id=v_college_id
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

REVOKE ALL ON FUNCTION academic_authz.preflight_candidate_academic_access(text,text,uuid,uuid)
  FROM PUBLIC, anon, authenticated, service_role;
COMMENT ON FUNCTION academic_authz.preflight_candidate_academic_access(text,text,uuid,uuid) IS
  'Private denial preflight for live request actors and exact scoped resources. Never delegates to legacy roles or authorizes an operation.';
