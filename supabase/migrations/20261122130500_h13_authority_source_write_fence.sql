BEGIN;

-- Restrictions and dependent writes share one row per exact source version.
-- The mutable revision fences stale transaction snapshots while source
-- documents, restrictions and authorization receipts stay append-only.
LOCK TABLE academic_authz.authority_source_versions,
  academic_authz.authority_source_restrictions IN SHARE ROW EXCLUSIVE MODE;

CREATE TABLE academic_authz.authority_source_restriction_revisions (
  source_version_id uuid PRIMARY KEY
    REFERENCES academic_authz.authority_source_versions(id) ON DELETE RESTRICT,
  revision bigint NOT NULL DEFAULT 0 CHECK (revision >= 0)
);
ALTER TABLE academic_authz.authority_source_restriction_revisions ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.authority_source_restriction_revisions FORCE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE academic_authz.authority_source_restriction_revisions
  FROM PUBLIC, anon, authenticated, service_role;

INSERT INTO academic_authz.authority_source_restriction_revisions(source_version_id, revision)
SELECT source.id, count(restriction.id)
FROM academic_authz.authority_source_versions source
LEFT JOIN academic_authz.authority_source_restrictions restriction ON restriction.source_version_id = source.id
GROUP BY source.id;

CREATE FUNCTION academic_authz.initialize_authority_source_restriction_revision()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
BEGIN
  INSERT INTO academic_authz.authority_source_restriction_revisions(source_version_id) VALUES (NEW.id);
  RETURN NEW;
END;
$$;

CREATE FUNCTION academic_authz.advance_authority_source_restriction_revision()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
BEGIN
  UPDATE academic_authz.authority_source_restriction_revisions
  SET revision = revision + 1 WHERE source_version_id = NEW.source_version_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'SOURCE_RESTRICTION_REVISION_UNAVAILABLE';
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER authority_source_restriction_revision_initialize
  AFTER INSERT ON academic_authz.authority_source_versions
  FOR EACH ROW EXECUTE FUNCTION academic_authz.initialize_authority_source_restriction_revision();
CREATE TRIGGER authority_source_restriction_revision_advance
  AFTER INSERT ON academic_authz.authority_source_restrictions
  FOR EACH ROW EXECUTE FUNCTION academic_authz.advance_authority_source_restriction_revision();

-- Called only from writes and their retries. Read-only historical predicates
-- retain their explicit timestamps and do not acquire this lock.
CREATE FUNCTION academic_authz.authority_source_available_for_write(p_source_version_id uuid)
RETURNS boolean LANGUAGE plpgsql VOLATILE SECURITY INVOKER SET search_path = '' AS $$
BEGIN
  PERFORM 1 FROM academic_authz.authority_source_restriction_revisions
  WHERE source_version_id = p_source_version_id FOR SHARE;
  IF NOT FOUND THEN
    RETURN false;
  END IF;

  -- At read committed the check uses a fresh snapshot after the lock wait.
  -- At repeatable read an updated fence aborts the stale transaction.
  RETURN academic_authz.authority_source_snapshot_in_window(p_source_version_id, clock_timestamp());
END;
$$;

REVOKE ALL ON FUNCTION academic_authz.initialize_authority_source_restriction_revision(),
  academic_authz.advance_authority_source_restriction_revision(),
  academic_authz.authority_source_available_for_write(uuid)
  FROM PUBLIC, anon, authenticated, service_role;

-- Preserve the original private signatures and add the fence before writes or receipt replay.
CREATE OR REPLACE FUNCTION academic_authz.assess_permission_request(
  p_request_id uuid, p_expected_revision integer, p_designation_id uuid,
  p_evidence_id uuid, p_outcome text, p_operation_id uuid
) RETURNS uuid LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_actor uuid := academic_authz.require_live_request_actor();
  v_designation_request academic_authz.reviewer_designation_requests;
  v_request academic_authz.permission_requests;
  v_definition academic_authz.permission_definition_revisions;
  v_event academic_authz.permission_request_events;
  v_existing academic_authz.permission_request_assessments;
  v_id uuid;
BEGIN
  IF p_request_id IS NULL OR p_expected_revision IS NULL OR p_expected_revision<1
    OR p_designation_id IS NULL OR p_evidence_id IS NULL OR p_operation_id IS NULL
    OR p_outcome IS NULL OR p_outcome NOT IN ('recommend','reject') THEN
    RAISE EXCEPTION USING ERRCODE='22023', MESSAGE='PERMISSION_ASSESSMENT_INVALID';
  END IF;
  SELECT r.* INTO v_designation_request
  FROM academic_authz.source_reviewer_designations d
  JOIN academic_authz.reviewer_designation_requests r ON r.id=d.request_id
  WHERE d.id=p_designation_id AND d.reviewer_user_id=v_actor AND r.state='submitted'
  FOR UPDATE OF r;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='PERMISSION_ASSESSMENT_UNAVAILABLE';
  END IF;
  SELECT * INTO v_request FROM academic_authz.permission_requests
    WHERE id=p_request_id AND requester_user_id<>v_actor FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='PERMISSION_ASSESSMENT_UNAVAILABLE';
  END IF;
  SELECT * INTO STRICT v_definition FROM academic_authz.permission_definition_revisions
    WHERE id=v_request.definition_revision_id;
  IF v_definition.author_user_id=v_actor OR v_definition.college_id<>v_designation_request.college_id
    OR v_definition.decision_code IS DISTINCT FROM v_designation_request.authority_decision_code THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='PERMISSION_ASSESSMENT_UNAVAILABLE';
  END IF;
  IF NOT academic_authz.authority_source_available_for_write(v_definition.source_version_id)
    OR academic_authz.permission_definition_review_state(v_definition.id)<>'source_reviewed'
    OR NOT EXISTS (
      SELECT 1
      FROM academic_authz.source_reviewer_designations d
      JOIN academic_authz.source_reviewer_status status ON status.designation_id=d.id AND NOT status.revoked
      JOIN academic_authz.authority_evidence proof ON proof.id=d.evidence_id
      JOIN academic_authz.authority_evidence assessment ON assessment.id=p_evidence_id
      WHERE d.id=p_designation_id AND d.valid_from<=clock_timestamp() AND clock_timestamp()<d.valid_until
        AND assessment.submitted_by=v_actor AND assessment.document_sha256<>proof.document_sha256
    ) THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='PERMISSION_ASSESSMENT_UNAVAILABLE';
  END IF;
  SELECT * INTO STRICT v_event FROM academic_authz.permission_request_events
    WHERE request_id=p_request_id ORDER BY revision DESC LIMIT 1;
  IF v_event.revision<>p_expected_revision OR v_event.action<>'submit'
    OR v_event.requested_until<=clock_timestamp() THEN
    RAISE EXCEPTION USING ERRCODE='40001', MESSAGE='PERMISSION_ASSESSMENT_STALE';
  END IF;
  INSERT INTO academic_authz.permission_request_assessments(
    request_id,request_revision,designation_id,reviewer_user_id,evidence_id,outcome,operation_id
  ) VALUES (p_request_id,p_expected_revision,p_designation_id,v_actor,p_evidence_id,p_outcome,p_operation_id)
  ON CONFLICT (request_id,request_revision) DO NOTHING RETURNING id INTO v_id;
  IF v_id IS NOT NULL THEN RETURN v_id; END IF;
  SELECT * INTO STRICT v_existing FROM academic_authz.permission_request_assessments
    WHERE request_id=p_request_id AND request_revision=p_expected_revision;
  IF (v_existing.designation_id,v_existing.reviewer_user_id,v_existing.evidence_id,v_existing.outcome,v_existing.operation_id)
    IS DISTINCT FROM (p_designation_id,v_actor,p_evidence_id,p_outcome,p_operation_id) THEN
    RAISE EXCEPTION USING ERRCODE='23505', MESSAGE='PERMISSION_ASSESSMENT_CONFLICT';
  END IF;
  RETURN v_existing.id;
END;
$$;

CREATE OR REPLACE FUNCTION academic_authz.record_own_permission_grant_proposal(
  p_request_id uuid, p_expected_revision integer, p_operation_id uuid
) RETURNS uuid
LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_actor uuid := academic_authz.require_live_request_actor();
  v_designation_id uuid;
  v_session_end timestamptz;
  v_existing academic_authz.permission_grant_proposals;
  v_id uuid;
BEGIN
  IF p_request_id IS NULL OR p_expected_revision IS NULL
     OR p_expected_revision < 1 OR p_operation_id IS NULL THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'GRANT_PROPOSAL_INVALID';
  END IF;

  -- Assessment, reviewer withdrawal and revocation already lock this
  -- designation request first. Use the same order before the applicant
  -- request. A changed status row also fences repeatable-read snapshots.
  SELECT designation.id INTO v_designation_id
  FROM academic_authz.permission_request_assessments assessment
  JOIN academic_authz.permission_requests request ON request.id = assessment.request_id
  JOIN academic_authz.source_reviewer_designations designation ON designation.id = assessment.designation_id
  JOIN academic_authz.reviewer_designation_requests designation_request
    ON designation_request.id = designation.request_id
  WHERE request.id = p_request_id AND request.requester_user_id = v_actor
    AND assessment.request_revision = p_expected_revision AND assessment.outcome = 'recommend'
    AND designation_request.state = 'submitted'
  FOR SHARE OF designation_request;
  IF NOT FOUND THEN
    -- Different revisions of one's own request still report a stale retry.
    IF EXISTS (
      SELECT 1 FROM academic_authz.permission_request_current_revisions current_revision
      JOIN academic_authz.permission_requests request ON request.id = current_revision.request_id
      WHERE request.id = p_request_id AND request.requester_user_id = v_actor
        AND current_revision.revision <> p_expected_revision
    ) THEN
      RAISE EXCEPTION USING ERRCODE = '40001', MESSAGE = 'GRANT_PROPOSAL_STALE';
    END IF;
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'GRANT_PROPOSAL_UNAVAILABLE';
  END IF;

  PERFORM 1 FROM academic_authz.source_reviewer_status
  WHERE designation_id = v_designation_id AND revoked IS FALSE FOR SHARE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'GRANT_PROPOSAL_UNAVAILABLE';
  END IF;

  PERFORM 1 FROM academic_authz.permission_requests
  WHERE id = p_request_id AND requester_user_id = v_actor FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'GRANT_PROPOSAL_UNAVAILABLE';
  END IF;

  -- Withdrawal advances this row. A concurrent stale snapshot must not
  -- record a proposal for the superseded submission.
  PERFORM 1 FROM academic_authz.permission_request_current_revisions
  WHERE request_id = p_request_id AND revision = p_expected_revision FOR SHARE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '40001', MESSAGE = 'GRANT_PROPOSAL_STALE';
  END IF;

  IF NOT academic_authz.authority_source_available_for_write((
    SELECT definition.source_version_id FROM academic_authz.permission_requests request
    JOIN academic_authz.permission_definition_revisions definition ON definition.id = request.definition_revision_id
    WHERE request.id = p_request_id
  )) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'GRANT_PROPOSAL_UNAVAILABLE';
  END IF;

  SELECT s.not_after INTO v_session_end
  FROM auth.sessions s
  JOIN auth.users u ON u.id = s.user_id
  JOIN public.profiles p ON p.id = u.id
  WHERE s.id = (auth.jwt()->>'session_id')::uuid AND s.user_id = v_actor
  FOR SHARE OF s, u, p;
  IF NOT FOUND OR (v_session_end IS NOT NULL AND v_session_end <= clock_timestamp())
     OR v_actor IS DISTINCT FROM academic_authz.require_live_request_actor()
     OR academic_authz.permission_grant_proposal_prerequisite(p_request_id, p_expected_revision)
          <> 'awaiting_institutional_approval' THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'GRANT_PROPOSAL_UNAVAILABLE';
  END IF;

  SELECT * INTO v_existing FROM academic_authz.permission_grant_proposals
  WHERE request_id = p_request_id AND request_revision = p_expected_revision;
  IF FOUND THEN
    IF v_existing.operation_id IS DISTINCT FROM p_operation_id THEN
      RAISE EXCEPTION USING ERRCODE = '23505', MESSAGE = 'GRANT_PROPOSAL_RETRY_CONFLICT';
    END IF;
    RETURN v_existing.id;
  END IF;

  INSERT INTO academic_authz.permission_grant_proposals (request_id, request_revision, operation_id)
  VALUES (p_request_id, p_expected_revision, p_operation_id) RETURNING id INTO v_id;
  RETURN v_id;
END;
$$;

CREATE OR REPLACE FUNCTION academic_authz.record_grant_decision_intake(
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
    IF NOT academic_authz.authority_source_available_for_write(v_scope.source_version_id) THEN
      RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'GRANT_DECISION_INTAKE_UNAVAILABLE';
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

COMMIT;
