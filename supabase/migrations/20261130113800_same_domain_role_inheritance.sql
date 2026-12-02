-- Store role hierarchy structure in the canonical domain. An edge is
-- metadata for future scoped evaluation and cannot activate any permission.
ALTER TABLE academic_authz.authority_domains
  ADD COLUMN role_graph_revision bigint NOT NULL DEFAULT 0 CHECK (role_graph_revision >= 0);
ALTER TABLE academic_authz.role_definitions
  ADD CONSTRAINT authorization_roles_domain_identity UNIQUE (id, domain_code);

CREATE TABLE academic_authz.role_inheritance (
  child_role_id uuid NOT NULL,
  parent_role_id uuid NOT NULL,
  domain_code text NOT NULL,
  PRIMARY KEY (child_role_id, parent_role_id),
  FOREIGN KEY (child_role_id, domain_code)
    REFERENCES academic_authz.role_definitions(id, domain_code) ON DELETE RESTRICT,
  FOREIGN KEY (parent_role_id, domain_code)
    REFERENCES academic_authz.role_definitions(id, domain_code) ON DELETE RESTRICT,
  CHECK (child_role_id <> parent_role_id)
);
CREATE INDEX authorization_role_inheritance_parent_idx
  ON academic_authz.role_inheritance(parent_role_id, domain_code);
ALTER TABLE academic_authz.role_inheritance ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.role_inheritance FORCE ROW LEVEL SECURITY;
REVOKE ALL ON academic_authz.role_inheritance FROM PUBLIC, anon, authenticated, service_role;
ALTER TABLE academic_authz.role_definition_events
  ADD COLUMN parent_role_id uuid REFERENCES academic_authz.role_definitions(id) ON DELETE RESTRICT;
CREATE INDEX role_definition_events_parent_idx
  ON academic_authz.role_definition_events(parent_role_id) WHERE parent_role_id IS NOT NULL;

CREATE FUNCTION academic_authz.guard_role_inheritance_edge()
RETURNS trigger LANGUAGE plpgsql VOLATILE SECURITY INVOKER SET search_path = '' AS $$
BEGIN
  IF TG_OP = 'DELETE' THEN
    UPDATE academic_authz.authority_domains domain SET role_graph_revision = domain.role_graph_revision + 1
    WHERE domain.code = OLD.domain_code;
    RETURN OLD;
  END IF;
  IF NEW.child_role_id = NEW.parent_role_id
    OR EXISTS (
      SELECT 1 FROM academic_authz.role_definitions role
      WHERE role.id IN (NEW.child_role_id, NEW.parent_role_id) AND role.code = 'system_owner'
    ) THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'AUTHORIZATION_ROLE_BOUNDARY';
  END IF;

  -- A write to the domain revision prevents opposite edges from committing
  -- on stale snapshots, including under REPEATABLE READ.
  UPDATE academic_authz.authority_domains domain SET role_graph_revision = domain.role_graph_revision + 1
  WHERE domain.code = NEW.domain_code;
  IF EXISTS (
    WITH RECURSIVE ancestry(id) AS (
      SELECT NEW.parent_role_id
      UNION
      SELECT edge.parent_role_id FROM academic_authz.role_inheritance edge
      JOIN ancestry ON edge.child_role_id = ancestry.id
      WHERE edge.domain_code = NEW.domain_code
    )
    SELECT 1 FROM ancestry WHERE id = NEW.child_role_id
  ) THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'AUTHORIZATION_ROLE_INHERITANCE_CYCLE';
  END IF;
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION academic_authz.guard_role_inheritance_edge()
  FROM PUBLIC, anon, authenticated, service_role;
CREATE TRIGGER authorization_role_inheritance_guard
  BEFORE INSERT OR DELETE ON academic_authz.role_inheritance
  FOR EACH ROW EXECUTE FUNCTION academic_authz.guard_role_inheritance_edge();
CREATE TRIGGER authorization_role_inheritance_immutable
  BEFORE UPDATE OR TRUNCATE ON academic_authz.role_inheritance
  FOR EACH STATEMENT EXECUTE FUNCTION academic_authz.reject_provenance_mutation();

INSERT INTO academic_authz.authorization_policy_versions(operation_code, revision, domain_code, enabled)
VALUES ('platform.roles.inherit', 1, 'platform', true),
  ('platform.roles.remove_inheritance', 1, 'platform', true);

CREATE OR REPLACE FUNCTION academic_authz.evaluate_authorization(p_actor uuid, p_operation text)
RETURNS TABLE (decision_id uuid, allowed boolean, reason_code text,
  operation_code text, scope_type text, policy_version integer, expires_at timestamptz)
LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  WITH current_policy AS (
    SELECT version.enabled, version.revision
    FROM academic_authz.authorization_policy_versions version
    WHERE version.operation_code = p_operation AND version.domain_code = 'platform'
      AND p_operation IN ('platform.ownership.read_self', 'platform.roles.create', 'platform.roles.inherit',
        'platform.roles.remove_inheritance')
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
      CASE WHEN eligible.base_allowed AND p_operation <> 'platform.ownership.read_self'
        THEN academic_authz.platform_step_up_until(p_actor)
      END AS assured_until
    FROM eligible
  ), final_decision AS (
    SELECT evaluated.*,
      evaluated.base_allowed AND (p_operation = 'platform.ownership.read_self'
        OR evaluated.assured_until > statement_timestamp()
        AND evaluated.assured_until IS NOT NULL) AS allowed
    FROM evaluated
  )
  SELECT gen_random_uuid(), final_decision.allowed,
    CASE WHEN final_decision.allowed THEN 'allowed'
      WHEN base_allowed AND p_operation <> 'platform.ownership.read_self' THEN 'step_up_required'
      ELSE 'access_unavailable' END,
    p_operation, CASE WHEN final_decision.allowed THEN 'platform' END,
    CASE WHEN final_decision.allowed THEN final_decision.revision END,
    CASE WHEN final_decision.allowed THEN final_decision.assured_until END
  FROM final_decision
$$;

CREATE FUNCTION academic_authz.require_platform_role_change(p_actor uuid, p_operation text)
RETURNS TABLE (decision_id uuid, policy_version integer)
LANGUAGE plpgsql VOLATILE SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  decision record;
BEGIN
  PERFORM 1 FROM academic_authz.platform_ownership ownership
  WHERE ownership.owner_id = p_actor FOR SHARE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'AUTHORIZATION_ROLE_UNAVAILABLE';
  END IF;
  LOCK TABLE academic_authz.authorization_policy_versions, academic_authz.platform_permission_denials IN SHARE MODE;
  LOCK TABLE academic_authz.role_definitions IN SHARE ROW EXCLUSIVE MODE;

  PERFORM 1 FROM auth.sessions session
  JOIN auth.users account ON account.id = session.user_id
  JOIN public.profiles profile ON profile.id = account.id
  JOIN auth.mfa_factors factor ON factor.id = session.factor_id AND factor.user_id = session.user_id
  WHERE session.id = nullif(auth.jwt()->>'session_id', '')::uuid AND session.user_id = p_actor
  FOR SHARE OF session, account, profile, factor;
  IF NOT FOUND OR academic_authz.require_live_request_actor() <> p_actor THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'AUTHORIZATION_ROLE_UNAVAILABLE';
  END IF;
  SELECT * INTO decision FROM academic_authz.evaluate_authorization(p_actor, p_operation);
  IF NOT coalesce(decision.allowed, false) OR decision.expires_at <= clock_timestamp() THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'AUTHORIZATION_ROLE_UNAVAILABLE';
  END IF;
  RETURN QUERY SELECT decision.decision_id, decision.policy_version;
END;
$$;
REVOKE ALL ON FUNCTION academic_authz.require_platform_role_change(uuid,text)
  FROM PUBLIC, anon, authenticated, service_role;

CREATE OR REPLACE FUNCTION public.create_authorization_role(p_domain text, p_code text)
RETURNS uuid LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor uuid := academic_authz.require_live_request_actor();
  decision record;
  role_id uuid;
BEGIN
  SELECT * INTO STRICT decision
  FROM academic_authz.require_platform_role_change(actor, 'platform.roles.create');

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

CREATE FUNCTION public.set_authorization_role_parent(
  p_child_role_id uuid, p_parent_role_id uuid, p_inherited boolean
)
RETURNS boolean LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor uuid := academic_authz.require_live_request_actor();
  operation text := CASE WHEN p_inherited THEN 'platform.roles.inherit'
    ELSE 'platform.roles.remove_inheritance' END;
  decision record;
  edge_domain text;
  exists_before boolean;
BEGIN
  SELECT * INTO STRICT decision FROM academic_authz.require_platform_role_change(actor, operation);

  SELECT child.domain_code INTO edge_domain FROM academic_authz.role_definitions child
  JOIN academic_authz.role_definitions parent ON parent.domain_code = child.domain_code
  WHERE child.id = p_child_role_id AND parent.id = p_parent_role_id
    AND child.code <> 'system_owner' AND parent.code <> 'system_owner';
  IF NOT FOUND OR p_inherited IS NULL OR p_child_role_id = p_parent_role_id THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'AUTHORIZATION_ROLE_BOUNDARY';
  END IF;

  SELECT EXISTS (
    SELECT 1 FROM academic_authz.role_inheritance edge
    WHERE edge.child_role_id = p_child_role_id AND edge.parent_role_id = p_parent_role_id
  ) INTO exists_before;
  IF exists_before = p_inherited THEN RETURN false; END IF;

  IF p_inherited THEN
    INSERT INTO academic_authz.role_inheritance(child_role_id, parent_role_id, domain_code)
      VALUES (p_child_role_id, p_parent_role_id, edge_domain);
  ELSE
    DELETE FROM academic_authz.role_inheritance edge
    WHERE edge.child_role_id = p_child_role_id AND edge.parent_role_id = p_parent_role_id;
  END IF;
  INSERT INTO academic_authz.role_definition_events(role_id, parent_role_id, actor_id,
    operation_code, policy_revision, decision_id)
    VALUES (p_child_role_id, p_parent_role_id, actor, operation,
      decision.policy_version, decision.decision_id);
  RETURN true;
END;
$$;

REVOKE ALL ON FUNCTION public.set_authorization_role_parent(uuid,uuid,boolean)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.set_authorization_role_parent(uuid,uuid,boolean) TO authenticated;
