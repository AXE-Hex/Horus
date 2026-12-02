-- A proposal is immutable preparation for an institutional decision. Its
-- subject, resource, permission, time window and assessment are derived from
-- existing immutable request, definition and assessment revisions.
CREATE TABLE academic_authz.permission_grant_proposals (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  request_id uuid NOT NULL,
  request_revision integer NOT NULL,
  operation_id uuid NOT NULL,
  recorded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
  FOREIGN KEY (request_id, request_revision)
    REFERENCES academic_authz.permission_request_assessments(request_id, request_revision)
    ON DELETE RESTRICT,
  UNIQUE (request_id, request_revision),
  UNIQUE (request_id, operation_id)
);

ALTER TABLE academic_authz.permission_grant_proposals ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.permission_grant_proposals FORCE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE academic_authz.permission_grant_proposals
  FROM PUBLIC, anon, authenticated, service_role;
CREATE TRIGGER permission_grant_proposal_immutable
  BEFORE UPDATE OR DELETE ON academic_authz.permission_grant_proposals
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();

-- This is an advisory prerequisite for a future approval decision. No
-- result from this function expresses effective authorization.
CREATE FUNCTION academic_authz.permission_grant_proposal_prerequisite(
  p_request_id uuid, p_request_revision integer
) RETURNS text
LANGUAGE sql SECURITY INVOKER SET search_path = '' AS $$
  SELECT coalesce((
    SELECT CASE
      WHEN current_revision.revision <> event.revision OR event.action <> 'submit'
        THEN 'stale'
      WHEN event.requested_until <= clock_timestamp() THEN 'expired'
      WHEN assessment.outcome IS DISTINCT FROM 'recommend'
        OR reviewer_status.revoked IS DISTINCT FROM false
        OR designation_request.state IS DISTINCT FROM 'submitted'
        OR designation_request.college_id IS DISTINCT FROM definition.college_id
        OR designation_request.authority_decision_code IS DISTINCT FROM definition.decision_code
        OR designation.valid_from > clock_timestamp()
        OR designation.valid_until <= clock_timestamp()
        OR beneficiary.college_id IS DISTINCT FROM definition.college_id
        OR NOT beneficiary.is_active OR beneficiary.is_banned OR beneficiary.deleted_at IS NOT NULL
        OR account.deleted_at IS NOT NULL OR account.banned_until > clock_timestamp()
        OR event.requested_from < source.valid_from OR event.requested_until > source.valid_until
        OR academic_authz.permission_definition_review_state(definition.id) <> 'source_reviewed'
        THEN 'unavailable'
      ELSE 'awaiting_institutional_approval'
    END
    FROM academic_authz.permission_requests request
    JOIN academic_authz.permission_request_events event
      ON event.request_id = request.id AND event.revision = p_request_revision
    JOIN academic_authz.permission_request_current_revisions current_revision
      ON current_revision.request_id = request.id
    JOIN academic_authz.permission_definition_revisions definition
      ON definition.id = request.definition_revision_id
    JOIN public.profiles beneficiary ON beneficiary.id = request.requester_user_id
    JOIN auth.users account ON account.id = request.requester_user_id
    LEFT JOIN academic_authz.authority_source_versions source ON source.id = definition.source_version_id
    LEFT JOIN academic_authz.permission_request_assessments assessment
      ON assessment.request_id = event.request_id AND assessment.request_revision = event.revision
    LEFT JOIN academic_authz.source_reviewer_designations designation ON designation.id = assessment.designation_id
    LEFT JOIN academic_authz.reviewer_designation_requests designation_request
      ON designation_request.id = designation.request_id
    LEFT JOIN academic_authz.source_reviewer_status reviewer_status ON reviewer_status.designation_id = designation.id
    WHERE request.id = p_request_id
  ), 'unavailable');
$$;

CREATE FUNCTION academic_authz.record_own_permission_grant_proposal(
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

REVOKE ALL ON FUNCTION academic_authz.permission_grant_proposal_prerequisite(uuid, integer),
  academic_authz.record_own_permission_grant_proposal(uuid, integer, uuid)
  FROM PUBLIC, anon, authenticated, service_role;
