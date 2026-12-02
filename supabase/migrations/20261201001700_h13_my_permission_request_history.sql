-- Self-service history over the existing applicant lifecycle. Only a
-- summary is exposed, and neither listing nor pagination conveys authority.
CREATE INDEX permission_requests_owner_created_idx
  ON academic_authz.permission_requests(requester_user_id, created_at DESC, id DESC);

CREATE FUNCTION public.h13_list_my_permission_requests(
  p_after_request_id uuid DEFAULT NULL, p_limit integer DEFAULT 20
)
RETURNS TABLE (
  request_id uuid, permission_key text, revision integer, state text,
  requested_from timestamptz, requested_until timestamptz, created_at timestamptz
)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor uuid := academic_authz.require_live_request_actor();
  cursor_created_at timestamptz;
BEGIN
  IF p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 40 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'PERMISSION_REQUEST_FILTER_INVALID';
  END IF;

  IF p_after_request_id IS NOT NULL THEN
    SELECT request.created_at INTO cursor_created_at
    FROM academic_authz.permission_requests request
    WHERE request.id = p_after_request_id AND request.requester_user_id = actor;
    IF NOT FOUND THEN
      RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'PERMISSION_REQUEST_FILTER_INVALID';
    END IF;
  END IF;

  RETURN QUERY
  WITH owned_page AS MATERIALIZED (
    SELECT request.id, request.definition_revision_id, request.created_at
    FROM academic_authz.permission_requests request
    WHERE request.requester_user_id = actor
      AND (p_after_request_id IS NULL
        OR (request.created_at, request.id) < (cursor_created_at, p_after_request_id))
    ORDER BY request.created_at DESC, request.id DESC
    LIMIT p_limit
  )
  SELECT page.id, definition.permission_key, current.revision, current.state,
    current.requested_from, current.requested_until, page.created_at
  FROM owned_page page
  CROSS JOIN LATERAL academic_authz.get_own_permission_request(page.id) current
  JOIN academic_authz.permission_definition_revisions definition
    ON definition.id = page.definition_revision_id
  ORDER BY page.created_at DESC, page.id DESC;
END;
$$;

REVOKE ALL ON FUNCTION public.h13_list_my_permission_requests(uuid,integer)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.h13_list_my_permission_requests(uuid,integer) TO authenticated;
