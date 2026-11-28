-- The exposed RPCs are invokers. Only the narrow private adapters cross RLS,
-- and both resolve the current session before touching the applicant's data.
CREATE INDEX reviewer_request_owner_history_idx
  ON academic_authz.reviewer_designation_requests(requester_user_id,created_at DESC,id DESC);

CREATE FUNCTION academic_authz.list_own_reviewer_requests(
  p_before_created_at timestamptz,p_before_id uuid,p_limit integer
) RETURNS TABLE (
  id uuid,college_id uuid,decision_code text,state text,revision integer,
  created_at timestamptz,updated_at timestamptz
)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE v_actor uuid := academic_authz.require_live_request_actor();
BEGIN
  IF p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 100
    OR (p_before_created_at IS NULL) <> (p_before_id IS NULL)
    OR (p_before_created_at IS NOT NULL AND NOT isfinite(p_before_created_at)) THEN
    RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='AUTH_REQUEST_INVALID_CURSOR';
  END IF;
  RETURN QUERY
    SELECT r.id,r.college_id,r.authority_decision_code,r.state,r.revision,r.created_at,r.updated_at
    FROM academic_authz.reviewer_designation_requests r
    WHERE r.requester_user_id=v_actor
      AND (p_before_id IS NULL OR (r.created_at,r.id)<(p_before_created_at,p_before_id))
    ORDER BY r.created_at DESC,r.id DESC
    LIMIT p_limit;
END;
$$;
CREATE FUNCTION academic_authz.withdraw_own_reviewer_request(
  p_request_id uuid,p_expected_revision integer,p_withdrawal_key uuid
) RETURNS uuid
LANGUAGE sql SECURITY DEFINER SET search_path = ''
BEGIN ATOMIC
  SELECT academic_authz.withdraw_reviewer_designation_request(
    p_request_id,p_expected_revision,p_withdrawal_key);
END;

-- Parsed SQL bodies bind the private functions by identity at creation. The
-- API caller needs EXECUTE on these two adapters, never private schema USAGE.
CREATE FUNCTION public.h13_list_my_reviewer_requests(
  p_before_created_at timestamptz DEFAULT NULL,
  p_before_id uuid DEFAULT NULL,
  p_limit integer DEFAULT 25
) RETURNS TABLE (
  id uuid,college_id uuid,decision_code text,state text,revision integer,
  created_at timestamptz,updated_at timestamptz
)
LANGUAGE sql STABLE SECURITY INVOKER SET search_path = ''
BEGIN ATOMIC
  SELECT * FROM academic_authz.list_own_reviewer_requests(p_before_created_at,p_before_id,p_limit);
END;
CREATE FUNCTION public.h13_withdraw_my_reviewer_request(
  p_request_id uuid,p_expected_revision integer,p_withdrawal_key uuid
) RETURNS uuid
LANGUAGE sql SECURITY INVOKER SET search_path = ''
BEGIN ATOMIC
  SELECT academic_authz.withdraw_own_reviewer_request(p_request_id,p_expected_revision,p_withdrawal_key);
END;
REVOKE ALL ON FUNCTION
  academic_authz.list_own_reviewer_requests(timestamptz,uuid,integer),
  academic_authz.withdraw_own_reviewer_request(uuid,integer,uuid),
  public.h13_list_my_reviewer_requests(timestamptz,uuid,integer),
  public.h13_withdraw_my_reviewer_request(uuid,integer,uuid)
  FROM PUBLIC,anon,authenticated,service_role;
GRANT EXECUTE ON FUNCTION
  academic_authz.list_own_reviewer_requests(timestamptz,uuid,integer),
  academic_authz.withdraw_own_reviewer_request(uuid,integer,uuid),
  public.h13_list_my_reviewer_requests(timestamptz,uuid,integer),
  public.h13_withdraw_my_reviewer_request(uuid,integer,uuid)
  TO authenticated;
COMMENT ON TABLE academic_authz.reviewer_designation_requests IS
 'Pending self-applications. Public invoker RPCs expose own history and withdrawal only. Evidence, submission and reviewer activation stay private.';
