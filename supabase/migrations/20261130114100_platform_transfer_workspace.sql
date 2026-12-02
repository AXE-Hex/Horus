-- One narrow projection for My Access. Decisions still use the same
-- evaluator as the write commands and produce no unrelated account details.
CREATE FUNCTION public.get_my_platform_transfer_workspace()
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor uuid := academic_authz.require_live_request_actor();
  request_decision record;
  rows jsonb;
BEGIN
  SELECT * INTO request_decision FROM academic_authz.evaluate_authorization(
    actor, 'platform.ownership.request_transfer');
  SELECT coalesce(jsonb_agg(
    jsonb_build_object(
      'id', listed.id,
      'direction', listed.direction,
      'state', CASE WHEN listed.state = 'requested' AND listed.expires_at <= statement_timestamp()
        THEN 'expired' ELSE listed.state END,
      'expires_at', listed.expires_at,
      'allowed', coalesce(decision.allowed, false),
      'access_until', decision.expires_at,
      'step_up_required', coalesce(decision.reason_code = 'step_up_required', false)
    ) ORDER BY listed.requested_at DESC, listed.id
  ), '[]'::jsonb) INTO rows
  FROM public.list_my_platform_ownership_transfers() listed
  LEFT JOIN LATERAL academic_authz.evaluate_authorization(
    actor,
    CASE WHEN listed.direction = 'incoming' THEN 'platform.ownership.accept_transfer'
      ELSE 'platform.ownership.cancel_transfer' END,
    CASE WHEN listed.direction = 'incoming' THEN listed.id END
  ) decision ON listed.state = 'requested' AND listed.expires_at > statement_timestamp();

  RETURN jsonb_build_object(
    'request_allowed', coalesce(request_decision.allowed, false),
    'request_access_until', request_decision.expires_at,
    'request_step_up_required', coalesce(request_decision.reason_code = 'step_up_required', false),
    'transfers', rows
  );
END;
$$;

REVOKE ALL ON FUNCTION public.get_my_platform_transfer_workspace()
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.get_my_platform_transfer_workspace() TO authenticated;
