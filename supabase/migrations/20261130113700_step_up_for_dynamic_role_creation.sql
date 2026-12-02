CREATE TABLE academic_authz.role_definition_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  role_id uuid NOT NULL REFERENCES academic_authz.role_definitions(id) ON DELETE RESTRICT,
  actor_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  operation_code text NOT NULL,
  policy_revision integer NOT NULL,
  decision_id uuid NOT NULL UNIQUE,
  recorded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
  FOREIGN KEY (operation_code, policy_revision)
    REFERENCES academic_authz.authorization_policy_versions(operation_code, revision) ON DELETE RESTRICT
);
CREATE INDEX role_definition_events_role_idx ON academic_authz.role_definition_events(role_id);
CREATE INDEX role_definition_events_actor_idx ON academic_authz.role_definition_events(actor_id);
CREATE TRIGGER role_definition_events_append_only
  BEFORE UPDATE OR DELETE OR TRUNCATE ON academic_authz.role_definition_events
  FOR EACH STATEMENT EXECUTE FUNCTION academic_authz.reject_provenance_mutation();
ALTER TABLE academic_authz.role_definition_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.role_definition_events FORCE ROW LEVEL SECURITY;
REVOKE ALL ON academic_authz.role_definition_events FROM PUBLIC, anon, authenticated, service_role;

INSERT INTO academic_authz.authorization_policy_versions(operation_code, revision, domain_code, enabled)
VALUES ('platform.roles.create', 1, 'platform', true);

-- Require both the issued AAL2 credential and a currently enrolled factor on
-- its live session. Token refresh alone cannot extend the verified TOTP time.
CREATE FUNCTION academic_authz.platform_step_up_until(p_actor uuid)
RETURNS timestamptz LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  SELECT least(max(claim.updated_at) + interval '5 minutes', session.not_after)
  FROM auth.sessions session
  JOIN auth.mfa_factors factor ON factor.id = session.factor_id AND factor.user_id = session.user_id
  JOIN auth.mfa_amr_claims claim ON claim.session_id = session.id
  WHERE session.user_id = p_actor
    AND session.id = nullif(auth.jwt()->>'session_id', '')::uuid
    AND auth.jwt()->>'aal' = 'aal2' AND session.aal = 'aal2'
    AND factor.status = 'verified' AND factor.factor_type = 'totp'
    AND claim.authentication_method = 'totp'
    AND claim.updated_at > statement_timestamp() - interval '5 minutes'
    AND claim.updated_at <= statement_timestamp()
  GROUP BY session.not_after
$$;
REVOKE ALL ON FUNCTION academic_authz.platform_step_up_until(uuid)
  FROM PUBLIC, anon, authenticated, service_role;

CREATE OR REPLACE FUNCTION academic_authz.evaluate_authorization(p_actor uuid, p_operation text)
RETURNS TABLE (decision_id uuid, allowed boolean, reason_code text,
  operation_code text, scope_type text, policy_version integer, expires_at timestamptz)
LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  WITH current_policy AS (
    SELECT version.enabled, version.revision
    FROM academic_authz.authorization_policy_versions version
    WHERE version.operation_code = p_operation AND version.domain_code = 'platform'
      AND p_operation IN ('platform.ownership.read_self', 'platform.roles.create')
    ORDER BY version.revision DESC
    LIMIT 1
  ), eligible AS (
    SELECT policy.revision,
      coalesce(policy.enabled, false) AND EXISTS (
        SELECT 1 FROM academic_authz.platform_ownership ownership
        JOIN academic_authz.role_definitions definition
          ON definition.domain_code = 'platform' AND definition.code = 'system_owner' AND definition.is_active
        WHERE ownership.owner_id = p_actor
      ) AND NOT EXISTS (
        SELECT 1 FROM academic_authz.platform_permission_denials denial
        WHERE denial.subject_id = p_actor AND denial.operation_code = p_operation
          AND denial.revoked_at IS NULL AND denial.active_from <= statement_timestamp()
          AND (denial.active_until IS NULL OR denial.active_until > statement_timestamp())
      ) AS base_allowed
    FROM (VALUES (1)) anchor(n)
    LEFT JOIN current_policy policy ON true
  ), evaluated AS (
    SELECT eligible.*,
      CASE WHEN eligible.base_allowed AND p_operation = 'platform.roles.create'
        THEN academic_authz.platform_step_up_until(p_actor)
      END AS assured_until
    FROM eligible
  ), final_decision AS (
    SELECT evaluated.*,
      evaluated.base_allowed AND (p_operation <> 'platform.roles.create'
        OR evaluated.assured_until > statement_timestamp()
        AND evaluated.assured_until IS NOT NULL) AS allowed
    FROM evaluated
  )
  SELECT gen_random_uuid(), final_decision.allowed,
    CASE WHEN final_decision.allowed THEN 'allowed'
      WHEN base_allowed AND p_operation = 'platform.roles.create' THEN 'step_up_required'
      ELSE 'access_unavailable' END,
    p_operation, CASE WHEN final_decision.allowed THEN 'platform' END,
    CASE WHEN final_decision.allowed THEN final_decision.revision END,
    CASE WHEN final_decision.allowed THEN final_decision.assured_until END
  FROM final_decision
$$;

-- This command creates an inactive definition only. It writes no assignments,
-- grants, role inheritance, or institutional evidence.
CREATE FUNCTION public.create_authorization_role(p_domain text, p_code text)
RETURNS uuid LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor uuid := academic_authz.require_live_request_actor();
  decision record;
  role_id uuid;
BEGIN
  PERFORM 1 FROM academic_authz.platform_ownership ownership
  WHERE ownership.owner_id = actor FOR SHARE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'AUTHORIZATION_ROLE_UNAVAILABLE';
  END IF;
  LOCK TABLE academic_authz.authorization_policy_versions, academic_authz.platform_permission_denials IN SHARE MODE;
  LOCK TABLE academic_authz.role_definitions IN SHARE ROW EXCLUSIVE MODE;

  PERFORM 1 FROM auth.sessions session
  JOIN auth.users account ON account.id = session.user_id
  JOIN public.profiles profile ON profile.id = account.id
  JOIN auth.mfa_factors factor ON factor.id = session.factor_id AND factor.user_id = session.user_id
  WHERE session.id = nullif(auth.jwt()->>'session_id', '')::uuid AND session.user_id = actor
  FOR SHARE OF session, account, profile, factor;
  IF NOT FOUND OR academic_authz.require_live_request_actor() <> actor THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'AUTHORIZATION_ROLE_UNAVAILABLE';
  END IF;
  SELECT * INTO decision FROM academic_authz.evaluate_authorization(actor, 'platform.roles.create');
  IF NOT coalesce(decision.allowed, false) OR decision.expires_at <= clock_timestamp() THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'AUTHORIZATION_ROLE_UNAVAILABLE';
  END IF;
  IF p_domain IS NULL OR NOT EXISTS (SELECT 1 FROM academic_authz.authority_domains item WHERE item.code = p_domain)
    OR p_code IS NULL OR p_code !~ '^[a-z][a-z0-9_]{1,62}$' OR p_code = 'system_owner' THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'AUTHORIZATION_ROLE_INVALID';
  END IF;

  INSERT INTO academic_authz.role_definitions(domain_code, code)
  VALUES (p_domain, p_code) ON CONFLICT (domain_code, code) DO NOTHING RETURNING id INTO role_id;
  IF role_id IS NULL THEN
    SELECT existing.id INTO STRICT role_id FROM academic_authz.role_definitions existing
    WHERE existing.domain_code = p_domain AND existing.code = p_code;
  ELSE
    INSERT INTO academic_authz.role_definition_events(role_id, actor_id, operation_code, policy_revision, decision_id)
    VALUES (role_id, actor, 'platform.roles.create', decision.policy_version, decision.decision_id);
  END IF;
  RETURN role_id;
END;
$$;

REVOKE ALL ON FUNCTION public.create_authorization_role(text,text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.create_authorization_role(text,text) TO authenticated;
