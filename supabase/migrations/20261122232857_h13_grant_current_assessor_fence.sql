-- This is an advisory prerequisite for a future approval decision. No
-- result from this function expresses effective authorization.
CREATE OR REPLACE FUNCTION academic_authz.permission_grant_proposal_prerequisite(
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
        OR assessor.college_id IS DISTINCT FROM definition.college_id
        OR assessor.is_active IS DISTINCT FROM TRUE OR assessor.is_banned IS DISTINCT FROM FALSE
        OR assessor.deleted_at IS NOT NULL OR assessor_account.id IS NULL
        OR assessor_account.deleted_at IS NOT NULL OR assessor_account.banned_until > clock_timestamp()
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
    LEFT JOIN public.profiles assessor ON assessor.id = assessment.reviewer_user_id
    LEFT JOIN auth.users assessor_account ON assessor_account.id = assessment.reviewer_user_id
    LEFT JOIN academic_authz.source_reviewer_designations designation ON designation.id = assessment.designation_id
    LEFT JOIN academic_authz.reviewer_designation_requests designation_request
      ON designation_request.id = designation.request_id
    LEFT JOIN academic_authz.source_reviewer_status reviewer_status ON reviewer_status.designation_id = designation.id
    WHERE request.id = p_request_id
  ), 'unavailable');
$$;

-- The originating commands lock request, designation, source and acting
-- principal. Lock the previously recorded assessor too, then re-read the
-- prerequisite after any wait. Withdrawal of already filed evidence does
-- not require the recommendation to remain eligible.
CREATE FUNCTION academic_authz.check_grant_assessor_current_scope()
RETURNS trigger
LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_request_id uuid;
  v_request_revision integer;
  v_error text;
BEGIN
  IF TG_TABLE_NAME = 'permission_grant_proposals' THEN
    v_request_id := NEW.request_id;
    v_request_revision := NEW.request_revision;
    v_error := 'GRANT_PROPOSAL_UNAVAILABLE';
  ELSE
    SELECT proposal.request_id, proposal.request_revision INTO v_request_id, v_request_revision
    FROM academic_authz.permission_grant_proposals proposal WHERE proposal.id=NEW.proposal_id;
    v_error := 'GRANT_DECISION_INTAKE_UNAVAILABLE';
  END IF;

  PERFORM 1
  FROM academic_authz.permission_request_assessments assessment
  JOIN auth.users assessor_account ON assessor_account.id=assessment.reviewer_user_id
  JOIN public.profiles assessor ON assessor.id=assessor_account.id
  WHERE assessment.request_id=v_request_id AND assessment.request_revision=v_request_revision
  FOR SHARE OF assessor_account, assessor;
  IF NOT FOUND OR academic_authz.permission_grant_proposal_prerequisite(v_request_id,v_request_revision)
    <> 'awaiting_institutional_approval' THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE=v_error;
  END IF;
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION academic_authz.check_grant_assessor_current_scope()
  FROM PUBLIC, anon, authenticated, service_role;
CREATE TRIGGER grant_proposal_current_assessor
  BEFORE INSERT ON academic_authz.permission_grant_proposals
  FOR EACH ROW EXECUTE FUNCTION academic_authz.check_grant_assessor_current_scope();
CREATE TRIGGER grant_intake_current_assessor
  BEFORE INSERT ON academic_authz.grant_decision_intake_events
  FOR EACH ROW WHEN (NEW.action='attach')
  EXECUTE FUNCTION academic_authz.check_grant_assessor_current_scope();
COMMENT ON FUNCTION academic_authz.check_grant_assessor_current_scope() IS
  'Serializes grant preparation with current assessor college and account changes; supplies no approval or grant authority.';
