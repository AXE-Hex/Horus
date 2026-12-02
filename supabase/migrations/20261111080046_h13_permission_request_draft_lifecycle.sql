-- Applicant workflow only. Submitted events do not enter an approved state or
-- create a grant. A future reviewer must revalidate the pinned definition.
CREATE TABLE academic_authz.permission_requests (
  id uuid PRIMARY KEY,
  requester_user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  definition_revision_id uuid NOT NULL
    REFERENCES academic_authz.permission_definition_revisions(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT statement_timestamp()
);
CREATE INDEX permission_requests_owner_idx ON academic_authz.permission_requests(requester_user_id,id);
CREATE INDEX permission_requests_definition_idx ON academic_authz.permission_requests(definition_revision_id);

CREATE TABLE academic_authz.permission_request_events (
  request_id uuid NOT NULL REFERENCES academic_authz.permission_requests(id) ON DELETE RESTRICT,
  revision integer NOT NULL CHECK (revision>0),
  operation_id uuid NOT NULL,
  action text NOT NULL CHECK (action IN ('create','edit','submit','withdraw')),
  reason text NOT NULL CHECK (length(btrim(reason)) BETWEEN 1 AND 2000),
  requested_from timestamptz NOT NULL,
  requested_until timestamptz NOT NULL,
  recorded_at timestamptz NOT NULL DEFAULT statement_timestamp(),
  CHECK (isfinite(requested_from) AND isfinite(requested_until) AND requested_from<requested_until),
  CHECK ((action='create')=(revision=1)),
  PRIMARY KEY (request_id,revision),
  UNIQUE (request_id,operation_id)
);

ALTER TABLE academic_authz.permission_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.permission_requests FORCE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.permission_request_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.permission_request_events FORCE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE academic_authz.permission_requests, academic_authz.permission_request_events
  FROM PUBLIC, anon, authenticated, service_role;
CREATE TRIGGER permission_request_immutable BEFORE UPDATE OR DELETE ON academic_authz.permission_requests
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();
CREATE TRIGGER permission_request_event_immutable BEFORE UPDATE OR DELETE ON academic_authz.permission_request_events
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();

CREATE FUNCTION academic_authz.change_own_permission_request(
  p_request_id uuid, p_definition_revision_id uuid, p_action text,
  p_expected_revision integer, p_operation_id uuid, p_reason text DEFAULT NULL,
  p_requested_from timestamptz DEFAULT NULL, p_requested_until timestamptz DEFAULT NULL
) RETURNS integer
LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_actor uuid := academic_authz.require_live_request_actor();
  v_current academic_authz.permission_request_events;
  v_replay academic_authz.permission_request_events;
BEGIN
  IF p_request_id IS NULL OR p_definition_revision_id IS NULL OR p_operation_id IS NULL
    OR p_expected_revision IS NULL OR p_expected_revision NOT BETWEEN 0 AND 2147483646
    OR p_action IS NULL OR p_action NOT IN ('create','edit','submit','withdraw')
    OR (p_action='create')<>(p_expected_revision=0)
    OR (p_action IN ('create','edit') AND (
      p_reason IS NULL OR p_requested_from IS NULL OR p_requested_until IS NULL))
    OR (p_action IN ('submit','withdraw') AND (
      p_reason IS NOT NULL OR p_requested_from IS NOT NULL OR p_requested_until IS NOT NULL)) THEN
    RAISE EXCEPTION USING ERRCODE='22023', MESSAGE='PERMISSION_REQUEST_INVALID';
  END IF;
  IF p_action<>'withdraw' AND NOT EXISTS (
    SELECT 1 FROM academic_authz.permission_definition_revisions definition
    JOIN public.profiles actor ON actor.id=v_actor AND actor.college_id=definition.college_id
    WHERE definition.id=p_definition_revision_id
      AND academic_authz.permission_definition_review_state(definition.id) IN ('draft','source_reviewed')
  ) THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='PERMISSION_REQUEST_UNAVAILABLE';
  END IF;

  IF p_action='create' THEN
    INSERT INTO academic_authz.permission_requests(id,requester_user_id,definition_revision_id)
      VALUES(p_request_id,v_actor,p_definition_revision_id) ON CONFLICT DO NOTHING;
  END IF;
  PERFORM 1 FROM academic_authz.permission_requests
  WHERE id=p_request_id AND requester_user_id=v_actor AND definition_revision_id=p_definition_revision_id
  FOR UPDATE;
  IF NOT FOUND OR v_actor IS DISTINCT FROM academic_authz.require_live_request_actor() THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='PERMISSION_REQUEST_UNAVAILABLE';
  END IF;
  SELECT * INTO v_replay FROM academic_authz.permission_request_events
    WHERE request_id=p_request_id AND operation_id=p_operation_id;
  IF FOUND THEN
    IF v_replay.revision<>p_expected_revision+1 OR v_replay.action<>p_action
      OR (p_action IN ('create','edit') AND (v_replay.reason,v_replay.requested_from,v_replay.requested_until)
        IS DISTINCT FROM (p_reason,p_requested_from,p_requested_until)) THEN
      RAISE EXCEPTION USING ERRCODE='23505', MESSAGE='PERMISSION_REQUEST_RETRY_CONFLICT';
    END IF;
    RETURN v_replay.revision;
  END IF;

  SELECT * INTO v_current FROM academic_authz.permission_request_events
  WHERE request_id=p_request_id ORDER BY revision DESC LIMIT 1;
  IF coalesce(v_current.revision,0)<>p_expected_revision
    OR (p_action IN ('edit','submit') AND v_current.action NOT IN ('create','edit'))
    OR (p_action='withdraw' AND v_current.action NOT IN ('create','edit','submit')) THEN
    RAISE EXCEPTION USING ERRCODE='40001', MESSAGE='PERMISSION_REQUEST_VERSION_CONFLICT';
  END IF;
  IF p_action='submit' AND v_current.requested_until<=clock_timestamp() THEN
    RAISE EXCEPTION USING ERRCODE='22023', MESSAGE='PERMISSION_REQUEST_WINDOW_ENDED';
  END IF;
  INSERT INTO academic_authz.permission_request_events(
    request_id,revision,operation_id,action,reason,requested_from,requested_until
  ) VALUES (
    p_request_id,p_expected_revision+1,p_operation_id,p_action,coalesce(p_reason,v_current.reason),
    coalesce(p_requested_from,v_current.requested_from),coalesce(p_requested_until,v_current.requested_until)
  );
  RETURN p_expected_revision+1;
END;
$$;

CREATE FUNCTION academic_authz.get_own_permission_request(p_request_id uuid)
RETURNS TABLE (
  request_id uuid, definition_revision_id uuid, revision integer,
  state text, reason text, requested_from timestamptz, requested_until timestamptz
)
LANGUAGE plpgsql STABLE SECURITY INVOKER SET search_path = '' AS $$
DECLARE v_actor uuid := academic_authz.require_live_request_actor();
BEGIN
  RETURN QUERY
  SELECT request.id, request.definition_revision_id, latest.revision,
    CASE WHEN latest.action IN ('create','edit') THEN 'draft'
         WHEN latest.action='submit' AND latest.requested_until<=statement_timestamp() THEN 'expired'
         WHEN latest.action='submit' THEN 'submitted' ELSE 'withdrawn' END,
    latest.reason,latest.requested_from,latest.requested_until
  FROM academic_authz.permission_requests request
  CROSS JOIN LATERAL (
    SELECT * FROM academic_authz.permission_request_events event
    WHERE event.request_id=request.id ORDER BY event.revision DESC LIMIT 1
  ) latest
  WHERE request.id=p_request_id AND request.requester_user_id=v_actor;
END;
$$;
REVOKE ALL ON FUNCTION academic_authz.change_own_permission_request(uuid,uuid,text,integer,uuid,text,timestamptz,timestamptz),
  academic_authz.get_own_permission_request(uuid)
  FROM PUBLIC, anon, authenticated, service_role;
