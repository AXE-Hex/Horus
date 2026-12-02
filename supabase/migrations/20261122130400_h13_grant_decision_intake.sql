-- Private documentary intake. A reported outcome is unverified evidence.
-- This migration seeds no decisions and creates no approval or issuance path.
CREATE TABLE academic_authz.grant_decision_intake_events (
  proposal_id uuid NOT NULL REFERENCES academic_authz.permission_grant_proposals(id) ON DELETE RESTRICT,
  revision integer NOT NULL CHECK (revision > 0),
  previous_revision integer GENERATED ALWAYS AS (nullif(revision - 1, 0)) STORED,
  recorded_by uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  operation_id uuid NOT NULL,
  action text NOT NULL CHECK (action IN ('attach', 'withdraw')),
  reported_outcome text CHECK (reported_outcome IN ('approve', 'reject')),
  evidence_id uuid,
  verification_state text NOT NULL DEFAULT 'unverified' CHECK (verification_state = 'unverified'),
  recorded_at timestamptz NOT NULL DEFAULT clock_timestamp() CHECK (isfinite(recorded_at)),
  PRIMARY KEY (proposal_id, revision),
  UNIQUE (proposal_id, operation_id),
  UNIQUE (proposal_id, revision, recorded_by),
  FOREIGN KEY (proposal_id, previous_revision, recorded_by)
    REFERENCES academic_authz.grant_decision_intake_events(proposal_id, revision, recorded_by) ON DELETE RESTRICT,
  FOREIGN KEY (evidence_id, recorded_by)
    REFERENCES academic_authz.authority_evidence(id, submitted_by) ON DELETE RESTRICT,
  CHECK (
    (action = 'attach' AND reported_outcome IS NOT NULL AND evidence_id IS NOT NULL)
    OR (action = 'withdraw' AND revision > 1 AND reported_outcome IS NULL AND evidence_id IS NULL)
  )
);
CREATE INDEX grant_decision_intake_recorder_idx
  ON academic_authz.grant_decision_intake_events(recorded_by);
CREATE INDEX grant_decision_intake_evidence_idx
  ON academic_authz.grant_decision_intake_events(evidence_id, recorded_by);
ALTER TABLE academic_authz.grant_decision_intake_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.grant_decision_intake_events FORCE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE academic_authz.grant_decision_intake_events
  FROM PUBLIC, anon, authenticated, service_role;
CREATE TRIGGER grant_decision_intake_immutable
  BEFORE UPDATE OR DELETE ON academic_authz.grant_decision_intake_events
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();

CREATE FUNCTION academic_authz.record_grant_decision_intake(
  p_proposal_id uuid, p_expected_revision integer, p_operation_id uuid,
  p_action text, p_evidence_id uuid DEFAULT NULL, p_reported_outcome text DEFAULT NULL
) RETURNS integer
LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_actor uuid := academic_authz.require_live_request_actor();
  v_scope record;
  v_session_end timestamptz;
  v_current academic_authz.grant_decision_intake_events;
  v_replay academic_authz.grant_decision_intake_events;
  v_revision integer;
BEGIN
  IF p_proposal_id IS NULL OR p_operation_id IS NULL OR p_expected_revision IS NULL
     OR p_expected_revision NOT BETWEEN 0 AND 2147483646
     OR p_action IS NULL OR p_action NOT IN ('attach', 'withdraw')
     OR (p_action = 'attach' AND (p_evidence_id IS NULL OR p_reported_outcome IS NULL
          OR p_reported_outcome NOT IN ('approve', 'reject')))
     OR (p_action = 'withdraw' AND (p_evidence_id IS NOT NULL OR p_reported_outcome IS NOT NULL)) THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'GRANT_DECISION_INTAKE_INVALID';
  END IF;

  SELECT request.id AS request_id, proposal.request_revision, definition.college_id,
         assessment.designation_id, assessment.evidence_id AS assessment_evidence_id,
         designation.evidence_id AS designation_evidence_id,
         source.evidence_id AS source_evidence_id, definition.source_version_id, definition.decision_code
    INTO v_scope
  FROM academic_authz.permission_grant_proposals proposal
  JOIN academic_authz.permission_requests request ON request.id = proposal.request_id
  JOIN academic_authz.permission_definition_revisions definition ON definition.id = request.definition_revision_id
  JOIN academic_authz.permission_request_assessments assessment
    ON assessment.request_id = proposal.request_id AND assessment.request_revision = proposal.request_revision
  JOIN academic_authz.source_reviewer_designations designation ON designation.id = assessment.designation_id
  JOIN academic_authz.authority_source_versions source ON source.id = definition.source_version_id
  JOIN public.profiles recorder ON recorder.id = v_actor AND recorder.college_id = definition.college_id
  WHERE proposal.id = p_proposal_id AND v_actor <> request.requester_user_id
    AND v_actor <> definition.author_user_id AND v_actor <> assessment.reviewer_user_id
    AND v_actor <> source.submitted_by AND v_actor IS DISTINCT FROM source.reviewed_by;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'GRANT_DECISION_INTAKE_UNAVAILABLE';
  END IF;

  IF p_action = 'attach' THEN
    -- Match the assessment/proposal lock order before locking the request.
    PERFORM 1 FROM academic_authz.source_reviewer_designations designation
    JOIN academic_authz.reviewer_designation_requests reviewer_request
      ON reviewer_request.id = designation.request_id
    WHERE designation.id = v_scope.designation_id AND reviewer_request.state = 'submitted'
    FOR SHARE OF reviewer_request;
    IF NOT FOUND THEN
      RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'GRANT_DECISION_INTAKE_UNAVAILABLE';
    END IF;

    PERFORM 1 FROM academic_authz.source_reviewer_status
    WHERE designation_id = v_scope.designation_id AND revoked IS FALSE FOR SHARE;
    IF NOT FOUND THEN
      RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'GRANT_DECISION_INTAKE_UNAVAILABLE';
    END IF;
  END IF;

  -- Serialize revision writers and order attachments against withdrawal.
  PERFORM 1 FROM academic_authz.permission_requests WHERE id = v_scope.request_id FOR UPDATE;
  IF p_action = 'attach' THEN
    PERFORM 1 FROM academic_authz.permission_request_current_revisions
    WHERE request_id = v_scope.request_id AND revision = v_scope.request_revision FOR SHARE;
    IF NOT FOUND THEN
      RAISE EXCEPTION USING ERRCODE = '40001', MESSAGE = 'GRANT_DECISION_INTAKE_STALE';
    END IF;
  END IF;

  SELECT s.not_after INTO v_session_end
  FROM auth.sessions s
  JOIN auth.users u ON u.id = s.user_id
  JOIN public.profiles p ON p.id = u.id
  WHERE s.id = (auth.jwt()->>'session_id')::uuid AND s.user_id = v_actor
    AND p.college_id = v_scope.college_id
  FOR SHARE OF s, u, p;
  IF NOT FOUND OR (v_session_end IS NOT NULL AND v_session_end <= clock_timestamp())
     OR v_actor IS DISTINCT FROM academic_authz.require_live_request_actor() THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'GRANT_DECISION_INTAKE_UNAVAILABLE';
  END IF;

  IF p_action = 'attach' AND (
    academic_authz.permission_grant_proposal_prerequisite(v_scope.request_id, v_scope.request_revision)
      <> 'awaiting_institutional_approval'
    OR NOT EXISTS (
      SELECT 1 FROM academic_authz.authority_evidence submitted
      WHERE submitted.id = p_evidence_id AND submitted.submitted_by = v_actor
        AND NOT EXISTS (
          SELECT 1 FROM academic_authz.authority_evidence earlier
          WHERE earlier.document_sha256 = submitted.document_sha256
            AND (earlier.id IN (v_scope.assessment_evidence_id, v_scope.source_evidence_id, v_scope.designation_evidence_id)
                 OR earlier.id IN (
                   SELECT review.review_evidence_id
                   FROM academic_authz.independent_source_reviews review
                   WHERE review.source_version_id = v_scope.source_version_id
                     AND review.decision_code = v_scope.decision_code
                 ))
        )
    )
  ) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'GRANT_DECISION_INTAKE_UNAVAILABLE';
  END IF;

  SELECT * INTO v_current FROM academic_authz.grant_decision_intake_events
  WHERE proposal_id = p_proposal_id ORDER BY revision DESC LIMIT 1;
  IF FOUND AND v_current.recorded_by <> v_actor THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'GRANT_DECISION_INTAKE_UNAVAILABLE';
  END IF;

  SELECT * INTO v_replay FROM academic_authz.grant_decision_intake_events
  WHERE proposal_id = p_proposal_id AND operation_id = p_operation_id;
  IF FOUND THEN
    IF (v_replay.revision, v_replay.action, v_replay.evidence_id, v_replay.reported_outcome)
      IS DISTINCT FROM (p_expected_revision + 1, p_action, p_evidence_id, p_reported_outcome) THEN
      RAISE EXCEPTION USING ERRCODE = '23505', MESSAGE = 'GRANT_DECISION_INTAKE_RETRY_CONFLICT';
    END IF;
    RETURN v_replay.revision;
  END IF;

  IF coalesce(v_current.revision, 0) <> p_expected_revision
     OR (p_action = 'withdraw' AND v_current.action IS DISTINCT FROM 'attach') THEN
    RAISE EXCEPTION USING ERRCODE = '40001', MESSAGE = 'GRANT_DECISION_INTAKE_STALE';
  END IF;

  INSERT INTO academic_authz.grant_decision_intake_events(
    proposal_id, revision, recorded_by, operation_id, action, evidence_id, reported_outcome
  ) VALUES (
    p_proposal_id, p_expected_revision + 1, v_actor, p_operation_id, p_action, p_evidence_id, p_reported_outcome
  ) ON CONFLICT DO NOTHING RETURNING revision INTO v_revision;
  IF v_revision IS NULL THEN
    RAISE EXCEPTION USING ERRCODE = '40001', MESSAGE = 'GRANT_DECISION_INTAKE_STALE';
  END IF;
  RETURN v_revision;
END;
$$;

CREATE FUNCTION academic_authz.get_own_grant_decision_intake(p_proposal_id uuid)
RETURNS TABLE (revision integer, state text, reported_outcome text, recorded_at timestamptz)
LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_actor uuid := academic_authz.require_live_request_actor();
BEGIN
  RETURN QUERY
  SELECT event.revision,
    CASE WHEN event.action = 'withdraw' THEN 'withdrawn'
         WHEN academic_authz.permission_grant_proposal_prerequisite(proposal.request_id, proposal.request_revision)
                <> 'awaiting_institutional_approval' THEN 'proposal_unavailable'
         ELSE event.verification_state END,
    event.reported_outcome, event.recorded_at
  FROM academic_authz.grant_decision_intake_events event
  JOIN academic_authz.permission_grant_proposals proposal ON proposal.id = event.proposal_id
  JOIN academic_authz.permission_requests request ON request.id = proposal.request_id
  JOIN academic_authz.permission_definition_revisions definition ON definition.id = request.definition_revision_id
  JOIN public.profiles recorder ON recorder.id = v_actor AND recorder.college_id = definition.college_id
  WHERE event.proposal_id = p_proposal_id AND event.recorded_by = v_actor
  ORDER BY event.revision DESC LIMIT 1;
END;
$$;

REVOKE ALL ON FUNCTION academic_authz.record_grant_decision_intake(uuid, integer, uuid, text, uuid, text),
  academic_authz.get_own_grant_decision_intake(uuid) FROM PUBLIC, anon, authenticated, service_role;
