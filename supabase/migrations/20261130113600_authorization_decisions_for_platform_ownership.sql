-- The evaluator admits enforced operations only. No academic permission in
-- the proposed H13 catalog becomes effective through policy registration.
CREATE TABLE academic_authz.authorization_policy_versions (
  operation_code text NOT NULL CHECK (operation_code ~ '^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*){2,}$'),
  revision integer NOT NULL CHECK (revision > 0),
  domain_code text NOT NULL REFERENCES academic_authz.authority_domains(code) ON DELETE RESTRICT,
  enabled boolean NOT NULL DEFAULT false,
  recorded_at timestamptz NOT NULL DEFAULT statement_timestamp(),
  PRIMARY KEY (operation_code, revision)
);

CREATE TRIGGER authorization_policy_versions_append_only
  BEFORE UPDATE OR DELETE OR TRUNCATE ON academic_authz.authorization_policy_versions
  FOR EACH STATEMENT EXECUTE FUNCTION academic_authz.reject_provenance_mutation();

INSERT INTO academic_authz.authorization_policy_versions(operation_code, revision, domain_code, enabled)
VALUES ('platform.ownership.read_self', 1, 'platform', true);

CREATE TABLE academic_authz.platform_permission_denials (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  subject_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  operation_code text NOT NULL,
  policy_revision integer NOT NULL,
  active_from timestamptz NOT NULL DEFAULT statement_timestamp(),
  active_until timestamptz,
  revoked_at timestamptz,
  FOREIGN KEY (operation_code, policy_revision)
    REFERENCES academic_authz.authorization_policy_versions(operation_code, revision) ON DELETE RESTRICT,
  CHECK (isfinite(active_from)
    AND (active_until IS NULL OR (isfinite(active_until) AND active_until > active_from))
    AND (revoked_at IS NULL OR isfinite(revoked_at)))
);

CREATE INDEX platform_permission_denials_active_lookup
  ON academic_authz.platform_permission_denials(subject_id, operation_code, active_from)
  WHERE revoked_at IS NULL;

ALTER TABLE academic_authz.authorization_policy_versions ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.authorization_policy_versions FORCE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.platform_permission_denials ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.platform_permission_denials FORCE ROW LEVEL SECURITY;
REVOKE ALL ON academic_authz.authorization_policy_versions, academic_authz.platform_permission_denials
  FROM PUBLIC, anon, authenticated, service_role;

CREATE FUNCTION academic_authz.evaluate_authorization(p_actor uuid, p_operation text)
RETURNS TABLE (decision_id uuid, allowed boolean, reason_code text,
  operation_code text, scope_type text, policy_version integer, expires_at timestamptz)
LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  WITH current_policy AS (
    SELECT version.enabled, version.revision
    FROM academic_authz.authorization_policy_versions version
    WHERE version.operation_code = p_operation AND version.domain_code = 'platform'
      AND p_operation = 'platform.ownership.read_self'
    ORDER BY version.revision DESC
    LIMIT 1
  ), evaluated AS (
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
      ) AS eligible
    FROM (VALUES (1)) anchor(n)
    LEFT JOIN current_policy policy ON true
  )
  SELECT gen_random_uuid(), evaluated.eligible,
    CASE WHEN evaluated.eligible THEN 'allowed' ELSE 'access_unavailable' END,
    p_operation, CASE WHEN evaluated.eligible THEN 'platform' END,
    CASE WHEN evaluated.eligible THEN evaluated.revision END, NULL::timestamptz
  FROM evaluated
$$;

CREATE FUNCTION public.check_my_authorization(p_operations text[])
RETURNS TABLE (decision_id uuid, allowed boolean, reason_code text,
  operation_code text, scope_type text, policy_version integer, expires_at timestamptz)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE actor uuid := academic_authz.require_live_request_actor();
BEGIN
  IF p_operations IS NULL OR cardinality(p_operations) NOT BETWEEN 1 AND 32
    OR array_ndims(p_operations) <> 1 OR EXISTS (
      SELECT 1 FROM unnest(p_operations) operation
      WHERE operation IS NULL OR length(operation) > 160
        OR operation !~ '^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*){2,}$'
    ) THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'AUTHORIZATION_QUERY_INVALID';
  END IF;

  RETURN QUERY
    SELECT decision.*
    FROM unnest(p_operations) WITH ORDINALITY requested(code, position)
    CROSS JOIN LATERAL academic_authz.evaluate_authorization(actor, requested.code) decision
    ORDER BY requested.position;
END;
$$;

CREATE OR REPLACE FUNCTION public.get_my_platform_ownership()
RETURNS TABLE (role_code text, revision bigint)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE actor uuid := academic_authz.require_live_request_actor();
BEGIN
  RETURN QUERY SELECT 'system_owner'::text, ownership.revision
  FROM academic_authz.platform_ownership ownership
  WHERE ownership.owner_id = actor AND EXISTS (
    SELECT 1 FROM academic_authz.evaluate_authorization(actor, 'platform.ownership.read_self') decision
    WHERE decision.allowed
  );
END;
$$;

REVOKE ALL ON FUNCTION academic_authz.evaluate_authorization(uuid,text)
  FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.check_my_authorization(text[]) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.check_my_authorization(text[]) TO authenticated;
