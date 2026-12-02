-- Platform ownership can change only through a current, explicit, bilateral
-- transfer. The migration provisions no account and grants no academic authority.
CREATE TABLE academic_authz.platform_ownership_transfers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  source_owner_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  target_user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  source_revision bigint NOT NULL CHECK (source_revision > 0),
  requested_at timestamptz NOT NULL DEFAULT clock_timestamp(),
  expires_at timestamptz NOT NULL,
  state text NOT NULL DEFAULT 'requested'
    CHECK (state IN ('requested', 'accepted', 'cancelled', 'expired')),
  closed_at timestamptz,
  CHECK (source_owner_id <> target_user_id),
  CHECK (isfinite(expires_at) AND expires_at > requested_at),
  CHECK ((closed_at IS NULL) = (state = 'requested'))
);
CREATE UNIQUE INDEX platform_ownership_one_pending_transfer
  ON academic_authz.platform_ownership_transfers(source_revision)
  WHERE state = 'requested';
CREATE INDEX platform_ownership_target_history
  ON academic_authz.platform_ownership_transfers(target_user_id, requested_at DESC);

CREATE TABLE academic_authz.platform_ownership_transfer_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  transfer_id uuid NOT NULL REFERENCES academic_authz.platform_ownership_transfers(id) ON DELETE RESTRICT,
  actor_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  event_kind text NOT NULL CHECK (event_kind IN ('requested', 'accepted', 'cancelled', 'expired')),
  operation_code text NOT NULL,
  policy_revision integer NOT NULL,
  decision_id uuid NOT NULL,
  recorded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
  UNIQUE (transfer_id, event_kind),
  FOREIGN KEY (operation_code, policy_revision)
    REFERENCES academic_authz.authorization_policy_versions(operation_code, revision) ON DELETE RESTRICT
);
CREATE INDEX platform_ownership_transfer_events_actor_idx
  ON academic_authz.platform_ownership_transfer_events(actor_id);
CREATE TRIGGER platform_ownership_transfer_events_append_only
  BEFORE UPDATE OR DELETE OR TRUNCATE ON academic_authz.platform_ownership_transfer_events
  FOR EACH STATEMENT EXECUTE FUNCTION academic_authz.reject_provenance_mutation();

ALTER TABLE academic_authz.platform_ownership_transfers ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.platform_ownership_transfers FORCE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.platform_ownership_transfer_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.platform_ownership_transfer_events FORCE ROW LEVEL SECURITY;
REVOKE ALL ON academic_authz.platform_ownership_transfers, academic_authz.platform_ownership_transfer_events
  FROM PUBLIC, anon, authenticated, service_role;

ALTER TABLE academic_authz.platform_ownership_events
  DROP CONSTRAINT platform_ownership_events_event_kind_check,
  ADD COLUMN previous_owner_id uuid REFERENCES auth.users(id) ON DELETE RESTRICT,
  ADD CONSTRAINT platform_ownership_event_transition CHECK (
    (event_kind = 'initialized' AND revision = 1 AND previous_owner_id IS NULL)
    OR (event_kind = 'transferred' AND revision > 1 AND previous_owner_id IS NOT NULL AND previous_owner_id <> owner_id)
  );
CREATE INDEX platform_ownership_events_previous_owner_idx
  ON academic_authz.platform_ownership_events(previous_owner_id) WHERE previous_owner_id IS NOT NULL;

INSERT INTO academic_authz.authorization_policy_versions(operation_code, revision, domain_code, enabled)
VALUES
  ('platform.ownership.request_transfer', 1, 'platform', true),
  ('platform.ownership.cancel_transfer', 1, 'platform', true),
  ('platform.ownership.accept_transfer', 1, 'platform', true),
  ('platform.ownership.read_transfers', 1, 'platform', true);

CREATE FUNCTION academic_authz.is_active_platform_subject(p_subject uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  SELECT EXISTS (
    SELECT 1 FROM auth.users account JOIN public.profiles profile ON profile.id = account.id
    WHERE account.id = p_subject AND account.deleted_at IS NULL
      AND (account.email_confirmed_at IS NOT NULL OR account.phone_confirmed_at IS NOT NULL)
      AND (account.banned_until IS NULL OR account.banned_until <= statement_timestamp())
      AND profile.is_active IS TRUE AND profile.is_banned IS FALSE AND profile.deleted_at IS NULL
  )
$$;
REVOKE ALL ON FUNCTION academic_authz.is_active_platform_subject(uuid)
  FROM PUBLIC, anon, authenticated, service_role;

-- Scoped evaluation shares the same implementation and decision shape as the
-- existing platform batch. Exact transfer IDs are required for acceptance.
CREATE FUNCTION academic_authz.evaluate_authorization(p_actor uuid, p_operation text, p_resource_id uuid)
RETURNS TABLE (decision_id uuid, allowed boolean, reason_code text,
  operation_code text, scope_type text, policy_version integer, expires_at timestamptz)
LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  WITH current_policy AS (
    SELECT version.enabled, version.revision
    FROM academic_authz.authorization_policy_versions version
    WHERE version.operation_code = p_operation AND version.domain_code = 'platform'
      AND p_operation IN ('platform.ownership.read_self', 'platform.roles.create',
        'platform.roles.inherit', 'platform.roles.remove_inheritance',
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
REVOKE ALL ON FUNCTION academic_authz.evaluate_authorization(uuid,text,uuid)
  FROM PUBLIC, anon, authenticated, service_role;

CREATE OR REPLACE FUNCTION academic_authz.evaluate_authorization(p_actor uuid, p_operation text)
RETURNS TABLE (decision_id uuid, allowed boolean, reason_code text,
  operation_code text, scope_type text, policy_version integer, expires_at timestamptz)
LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  SELECT * FROM academic_authz.evaluate_authorization(p_actor, p_operation, NULL)
$$;

CREATE FUNCTION public.list_my_platform_ownership_transfers()
RETURNS TABLE (id uuid, direction text, state text, requested_at timestamptz, expires_at timestamptz)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE actor uuid := academic_authz.require_live_request_actor();
BEGIN
  IF NOT (SELECT allowed FROM academic_authz.evaluate_authorization(actor, 'platform.ownership.read_transfers')) THEN
    RETURN;
  END IF;
  RETURN QUERY SELECT transfer.id,
    CASE WHEN transfer.target_user_id = actor THEN 'incoming' ELSE 'outgoing' END,
    transfer.state, transfer.requested_at, transfer.expires_at
  FROM academic_authz.platform_ownership_transfers transfer
  WHERE actor IN (transfer.source_owner_id, transfer.target_user_id)
  ORDER BY transfer.requested_at DESC, transfer.id LIMIT 20;
END;
$$;

CREATE FUNCTION public.request_platform_ownership_transfer(p_target_user_id uuid)
RETURNS uuid LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor uuid := academic_authz.require_live_request_actor();
  decision record;
  revision bigint;
  pending academic_authz.platform_ownership_transfers%ROWTYPE;
  transfer_id uuid;
BEGIN
  -- All transfer writers lock ownership first and then a transfer row.
  SELECT ownership.revision INTO revision
  FROM academic_authz.platform_ownership ownership WHERE ownership.owner_id = actor FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'PLATFORM_TRANSFER_UNAVAILABLE';
  END IF;
  SELECT * INTO STRICT decision
    FROM academic_authz.require_platform_role_change(actor, 'platform.ownership.request_transfer');
  IF p_target_user_id IS NULL OR p_target_user_id = actor
    OR NOT academic_authz.is_active_platform_subject(p_target_user_id) THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'PLATFORM_TRANSFER_TARGET_INVALID';
  END IF;

  SELECT transfer.* INTO pending FROM academic_authz.platform_ownership_transfers transfer
  WHERE transfer.source_revision = revision AND transfer.state = 'requested' FOR UPDATE;
  IF FOUND THEN
    IF pending.expires_at > clock_timestamp() THEN
      IF pending.target_user_id = p_target_user_id THEN RETURN pending.id; END IF;
      RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'PLATFORM_TRANSFER_ALREADY_PENDING';
    END IF;
    UPDATE academic_authz.platform_ownership_transfers
      SET state = 'expired', closed_at = clock_timestamp() WHERE id = pending.id;
    INSERT INTO academic_authz.platform_ownership_transfer_events(
      transfer_id, actor_id, event_kind, operation_code, policy_revision, decision_id)
      VALUES (pending.id, actor, 'expired', 'platform.ownership.request_transfer',
        decision.policy_version, decision.decision_id);
  END IF;

  INSERT INTO academic_authz.platform_ownership_transfers(source_owner_id, target_user_id, source_revision, expires_at)
    VALUES (actor, p_target_user_id, revision, clock_timestamp() + interval '24 hours') RETURNING id INTO transfer_id;
  INSERT INTO academic_authz.platform_ownership_transfer_events(
    transfer_id, actor_id, event_kind, operation_code, policy_revision, decision_id)
    VALUES (transfer_id, actor, 'requested', 'platform.ownership.request_transfer',
      decision.policy_version, decision.decision_id);
  RETURN transfer_id;
END;
$$;

CREATE FUNCTION public.cancel_platform_ownership_transfer(p_transfer_id uuid)
RETURNS boolean LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor uuid := academic_authz.require_live_request_actor();
  decision record;
  revision bigint;
BEGIN
  SELECT ownership.revision INTO revision
  FROM academic_authz.platform_ownership ownership WHERE ownership.owner_id = actor FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'PLATFORM_TRANSFER_UNAVAILABLE';
  END IF;
  SELECT * INTO STRICT decision
    FROM academic_authz.require_platform_role_change(actor, 'platform.ownership.cancel_transfer');

  UPDATE academic_authz.platform_ownership_transfers transfer
    SET state = 'cancelled', closed_at = clock_timestamp()
    WHERE transfer.id = p_transfer_id AND transfer.source_revision = revision
      AND transfer.source_owner_id = actor AND transfer.state = 'requested';
  IF NOT FOUND THEN RETURN false; END IF;
  INSERT INTO academic_authz.platform_ownership_transfer_events(
    transfer_id, actor_id, event_kind, operation_code, policy_revision, decision_id)
    VALUES (p_transfer_id, actor, 'cancelled', 'platform.ownership.cancel_transfer',
      decision.policy_version, decision.decision_id);
  RETURN true;
END;
$$;

CREATE FUNCTION public.accept_platform_ownership_transfer(p_transfer_id uuid)
RETURNS bigint LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor uuid := academic_authz.require_live_request_actor();
  ownership academic_authz.platform_ownership%ROWTYPE;
  transfer academic_authz.platform_ownership_transfers%ROWTYPE;
  decision record;
  next_revision bigint;
BEGIN
  SELECT * INTO ownership FROM academic_authz.platform_ownership WHERE singleton FOR UPDATE;
  SELECT * INTO transfer FROM academic_authz.platform_ownership_transfers pending
    WHERE pending.id = p_transfer_id AND pending.target_user_id = actor FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'PLATFORM_TRANSFER_UNAVAILABLE';
  END IF;
  IF transfer.state = 'accepted' THEN RETURN transfer.source_revision + 1; END IF;

  LOCK TABLE academic_authz.authorization_policy_versions, academic_authz.platform_permission_denials IN SHARE MODE;
  PERFORM 1 FROM auth.sessions session
  JOIN auth.users account ON account.id = session.user_id
  JOIN public.profiles profile ON profile.id = account.id
  JOIN auth.mfa_factors factor ON factor.id = session.factor_id AND factor.user_id = session.user_id
  WHERE session.id = nullif(auth.jwt()->>'session_id', '')::uuid AND session.user_id = actor
  FOR SHARE OF session, account, profile, factor;
  IF NOT FOUND OR academic_authz.require_live_request_actor() <> actor THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'PLATFORM_TRANSFER_UNAVAILABLE';
  END IF;
  PERFORM 1 FROM auth.users account
  JOIN public.profiles profile ON profile.id = account.id
  WHERE account.id = ownership.owner_id FOR SHARE OF account, profile;
  SELECT * INTO decision FROM academic_authz.evaluate_authorization(
    actor, 'platform.ownership.accept_transfer', p_transfer_id);
  IF NOT coalesce(decision.allowed, false) OR decision.expires_at <= clock_timestamp() THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'PLATFORM_TRANSFER_UNAVAILABLE';
  END IF;

  next_revision := ownership.revision + 1;
  UPDATE academic_authz.platform_ownership SET owner_id = actor, revision = next_revision WHERE singleton;
  UPDATE academic_authz.platform_ownership_transfers
    SET state = 'accepted', closed_at = clock_timestamp() WHERE id = p_transfer_id;
  INSERT INTO academic_authz.platform_ownership_events(
    revision, event_kind, owner_id, previous_owner_id, approval_reference)
    VALUES (next_revision, 'transferred', actor, ownership.owner_id, p_transfer_id);
  INSERT INTO academic_authz.platform_ownership_transfer_events(
    transfer_id, actor_id, event_kind, operation_code, policy_revision, decision_id)
    VALUES (p_transfer_id, actor, 'accepted', 'platform.ownership.accept_transfer',
      decision.policy_version, decision.decision_id);
  RETURN next_revision;
END;
$$;

REVOKE ALL ON FUNCTION public.list_my_platform_ownership_transfers(),
  public.request_platform_ownership_transfer(uuid), public.cancel_platform_ownership_transfer(uuid),
  public.accept_platform_ownership_transfer(uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.list_my_platform_ownership_transfers(),
  public.request_platform_ownership_transfer(uuid), public.cancel_platform_ownership_transfer(uuid),
  public.accept_platform_ownership_transfer(uuid) TO authenticated;
