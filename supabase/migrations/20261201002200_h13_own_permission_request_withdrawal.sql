-- Reuse the applicant lifecycle and its revision and operation fences.
-- This endpoint can only withdraw a signed applicant's own request.
CREATE FUNCTION public.h13_withdraw_my_permission_request(
  p_request_id uuid, p_expected_revision integer, p_operation_id uuid
)
RETURNS integer
LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor uuid := academic_authz.require_live_request_actor();
  definition_id uuid;
BEGIN
  SELECT request.definition_revision_id INTO definition_id
  FROM academic_authz.permission_requests request
  WHERE request.id = p_request_id AND request.requester_user_id = actor;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'PERMISSION_REQUEST_UNAVAILABLE';
  END IF;

  RETURN academic_authz.change_own_permission_request(
    p_request_id, definition_id, 'withdraw', p_expected_revision, p_operation_id);
EXCEPTION WHEN serialization_failure THEN
  IF SQLERRM = 'PERMISSION_REQUEST_VERSION_CONFLICT' THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'PERMISSION_REQUEST_VERSION_CONFLICT';
  END IF;
  RAISE;
END;
$$;

REVOKE ALL ON FUNCTION public.h13_withdraw_my_permission_request(uuid,integer,uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.h13_withdraw_my_permission_request(uuid,integer,uuid)
  TO authenticated;
