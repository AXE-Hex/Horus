-- H13-02: pending applications only. Nothing here appoints a reviewer or grants
-- institutional power. No public RPC, client execute grant or legacy-role change.
CREATE TABLE academic_authz.reviewer_designation_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  requester_user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE RESTRICT,
  authority_decision_code text NOT NULL
    REFERENCES academic_authz.authority_decision_requirements(decision_code),
  evidence_id uuid NOT NULL,
  idempotency_key uuid NOT NULL,
  state text NOT NULL DEFAULT 'submitted' CHECK (state IN ('submitted','withdrawn')),
  revision integer NOT NULL DEFAULT 1 CHECK (revision > 0),
  withdrawal_key uuid,
  created_at timestamptz NOT NULL DEFAULT statement_timestamp(),
  updated_at timestamptz NOT NULL DEFAULT statement_timestamp(),
  FOREIGN KEY (evidence_id,requester_user_id)
    REFERENCES academic_authz.authority_evidence(id,submitted_by) ON DELETE RESTRICT,
  UNIQUE (requester_user_id,idempotency_key),
  UNIQUE (requester_user_id,withdrawal_key),
  UNIQUE (id,requester_user_id),
  CHECK ((state='submitted' AND revision=1 AND withdrawal_key IS NULL)
      OR (state='withdrawn' AND revision=2 AND withdrawal_key IS NOT NULL)),
  CHECK (isfinite(created_at) AND isfinite(updated_at) AND updated_at >= created_at)
);
CREATE INDEX reviewer_request_college_idx
  ON academic_authz.reviewer_designation_requests(college_id,state);
CREATE INDEX reviewer_request_decision_idx
  ON academic_authz.reviewer_designation_requests(authority_decision_code);
CREATE INDEX reviewer_request_evidence_idx
  ON academic_authz.reviewer_designation_requests(evidence_id,requester_user_id);
CREATE TABLE academic_authz.reviewer_request_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  request_id uuid NOT NULL,
  actor_user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  revision integer NOT NULL CHECK (revision > 0),
  event_kind text NOT NULL CHECK (event_kind IN ('submitted','withdrawn')),
  recorded_at timestamptz NOT NULL DEFAULT statement_timestamp(),
  FOREIGN KEY (request_id,actor_user_id)
    REFERENCES academic_authz.reviewer_designation_requests(id,requester_user_id),
  UNIQUE (request_id,revision)
);
CREATE INDEX reviewer_request_event_actor_idx
  ON academic_authz.reviewer_request_events(actor_user_id);
ALTER TABLE academic_authz.reviewer_designation_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.reviewer_designation_requests FORCE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.reviewer_request_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.reviewer_request_events FORCE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE academic_authz.reviewer_designation_requests,academic_authz.reviewer_request_events
  FROM PUBLIC,anon,authenticated,service_role;

-- Messaging's existing session helper also requires messaging eligibility; do
-- not make academic request identity depend on that unrelated feature policy.
CREATE FUNCTION academic_authz.require_live_request_actor()
RETURNS uuid LANGUAGE plpgsql STABLE SECURITY INVOKER SET search_path = '' AS $$
DECLARE v_actor uuid; v_session uuid;
BEGIN
  BEGIN
    v_actor := auth.uid();
    v_session := nullif(auth.jwt()->>'session_id','')::uuid;
  EXCEPTION WHEN invalid_text_representation THEN
    RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='AUTH_REQUEST_UNAVAILABLE';
  END;
  IF v_actor IS NULL OR v_session IS NULL OR NOT EXISTS (
    SELECT 1 FROM auth.sessions s
    JOIN auth.users u ON u.id=s.user_id
    JOIN public.profiles p ON p.id=u.id
    WHERE s.id=v_session AND s.user_id=v_actor
      AND (s.not_after IS NULL OR s.not_after>statement_timestamp())
      AND u.deleted_at IS NULL
      AND (u.banned_until IS NULL OR u.banned_until<=statement_timestamp())
      AND p.deleted_at IS NULL AND p.is_active IS TRUE AND p.is_banned IS FALSE
  ) THEN
    RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='AUTH_REQUEST_UNAVAILABLE';
  END IF;
  RETURN v_actor;
END;
$$;
CREATE FUNCTION academic_authz.guard_reviewer_request_change()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
BEGIN
  IF NEW.requester_user_id IS DISTINCT FROM academic_authz.require_live_request_actor() THEN
    RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='AUTH_REQUEST_UNAVAILABLE';
  END IF;
  IF TG_OP='INSERT' THEN
    IF NEW.state<>'submitted' OR NEW.revision<>1 OR NEW.withdrawal_key IS NOT NULL
      OR NOT EXISTS (SELECT 1 FROM public.colleges c WHERE c.id=NEW.college_id AND c.is_active IS TRUE) THEN
      RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='AUTH_REQUEST_UNAVAILABLE';
    END IF;
    NEW.created_at := statement_timestamp();
  ELSIF (NEW.id,NEW.requester_user_id,NEW.college_id,NEW.authority_decision_code,
         NEW.evidence_id,NEW.idempotency_key,NEW.created_at)
      IS DISTINCT FROM
        (OLD.id,OLD.requester_user_id,OLD.college_id,OLD.authority_decision_code,
         OLD.evidence_id,OLD.idempotency_key,OLD.created_at)
      OR OLD.state<>'submitted' OR NEW.state<>'withdrawn' OR NEW.revision<>OLD.revision+1 THEN
    RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='AUTH_REQUEST_TRANSITION_DENIED';
  END IF;
  NEW.updated_at := statement_timestamp();
  RETURN NEW;
END;
$$;
CREATE FUNCTION academic_authz.audit_reviewer_request_change()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
BEGIN
  INSERT INTO academic_authz.reviewer_request_events(request_id,actor_user_id,revision,event_kind)
    VALUES (NEW.id,academic_authz.require_live_request_actor(),NEW.revision,NEW.state);
  RETURN NEW;
END;
$$;
CREATE TRIGGER reviewer_request_guard BEFORE INSERT OR UPDATE
  ON academic_authz.reviewer_designation_requests
  FOR EACH ROW EXECUTE FUNCTION academic_authz.guard_reviewer_request_change();
CREATE TRIGGER reviewer_request_audit AFTER INSERT OR UPDATE
  ON academic_authz.reviewer_designation_requests
  FOR EACH ROW EXECUTE FUNCTION academic_authz.audit_reviewer_request_change();
CREATE TRIGGER reviewer_request_no_delete BEFORE DELETE
  ON academic_authz.reviewer_designation_requests
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();
CREATE TRIGGER reviewer_request_event_immutable BEFORE UPDATE OR DELETE
  ON academic_authz.reviewer_request_events
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();

CREATE FUNCTION academic_authz.submit_reviewer_designation_request(
  p_college_id uuid,p_decision_code text,p_evidence_id uuid,p_idempotency_key uuid
) RETURNS uuid LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE v_actor uuid := academic_authz.require_live_request_actor();
  v_id uuid; v_request academic_authz.reviewer_designation_requests;
BEGIN
  IF p_college_id IS NULL OR p_decision_code IS NULL OR p_evidence_id IS NULL OR p_idempotency_key IS NULL THEN
    RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='AUTH_REQUEST_INVALID';
  END IF;
  INSERT INTO academic_authz.reviewer_designation_requests(
    requester_user_id,college_id,authority_decision_code,evidence_id,idempotency_key)
    VALUES(v_actor,p_college_id,p_decision_code,p_evidence_id,p_idempotency_key)
    ON CONFLICT(requester_user_id,idempotency_key) DO NOTHING RETURNING id INTO v_id;
  IF v_id IS NOT NULL THEN RETURN v_id; END IF;
  SELECT * INTO STRICT v_request FROM academic_authz.reviewer_designation_requests
    WHERE requester_user_id=v_actor AND idempotency_key=p_idempotency_key;
  IF (v_request.college_id,v_request.authority_decision_code,v_request.evidence_id)
    IS DISTINCT FROM (p_college_id,p_decision_code,p_evidence_id) THEN
    RAISE EXCEPTION USING ERRCODE='23505',MESSAGE='AUTH_REQUEST_IDEMPOTENCY_CONFLICT';
  END IF;
  RETURN v_request.id;
END;
$$;
CREATE FUNCTION academic_authz.withdraw_reviewer_designation_request(
  p_request_id uuid,p_expected_revision integer,p_withdrawal_key uuid
) RETURNS uuid LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE v_actor uuid := academic_authz.require_live_request_actor();
  v_request academic_authz.reviewer_designation_requests;
BEGIN
  IF p_request_id IS NULL OR p_expected_revision IS NULL OR p_withdrawal_key IS NULL THEN
    RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='AUTH_REQUEST_INVALID';
  END IF;
  SELECT * INTO v_request FROM academic_authz.reviewer_designation_requests
    WHERE id=p_request_id AND requester_user_id=v_actor FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='AUTH_REQUEST_UNAVAILABLE';
  END IF;
  IF v_request.state='withdrawn' AND v_request.withdrawal_key=p_withdrawal_key
    AND p_expected_revision=v_request.revision-1 THEN RETURN v_request.id; END IF;
  IF v_request.state<>'submitted' OR v_request.revision<>p_expected_revision THEN
    RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='AUTH_REQUEST_VERSION_CONFLICT';
  END IF;
  UPDATE academic_authz.reviewer_designation_requests
    SET state='withdrawn',revision=revision+1,withdrawal_key=p_withdrawal_key
    WHERE id=v_request.id;
  RETURN v_request.id;
END;
$$;
REVOKE ALL ON FUNCTION academic_authz.require_live_request_actor(),
  academic_authz.guard_reviewer_request_change(),academic_authz.audit_reviewer_request_change(),
  academic_authz.submit_reviewer_designation_request(uuid,text,uuid,uuid),
  academic_authz.withdraw_reviewer_designation_request(uuid,integer,uuid)
  FROM PUBLIC,anon,authenticated,service_role;
COMMENT ON TABLE academic_authz.reviewer_designation_requests IS
 'Pending-only self-applications, never actual reviewer appointments. Formal review, designation and authority activation remain unavailable until independently verified official evidence and competence exist. No public client API.';
