-- A request assessment is an immutable recommendation or rejection. It cannot
-- publish a policy, record institutional approval, or issue a permission.
CREATE TABLE academic_authz.permission_request_assessments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  request_id uuid NOT NULL,
  request_revision integer NOT NULL,
  designation_id uuid NOT NULL REFERENCES academic_authz.source_reviewer_designations(id) ON DELETE RESTRICT,
  reviewer_user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  evidence_id uuid NOT NULL,
  outcome text NOT NULL CHECK (outcome IN ('recommend','reject')),
  operation_id uuid NOT NULL,
  recorded_at timestamptz NOT NULL DEFAULT statement_timestamp(),
  FOREIGN KEY (request_id,request_revision)
    REFERENCES academic_authz.permission_request_events(request_id,revision) ON DELETE RESTRICT,
  FOREIGN KEY (evidence_id,reviewer_user_id)
    REFERENCES academic_authz.authority_evidence(id,submitted_by) ON DELETE RESTRICT,
  UNIQUE (request_id,request_revision),
  UNIQUE (reviewer_user_id,operation_id)
);
CREATE INDEX permission_assessment_designation_idx ON academic_authz.permission_request_assessments(designation_id);
CREATE INDEX permission_assessment_evidence_idx ON academic_authz.permission_request_assessments(evidence_id,reviewer_user_id);
ALTER TABLE academic_authz.permission_request_assessments ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.permission_request_assessments FORCE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE academic_authz.permission_request_assessments
  FROM PUBLIC, anon, authenticated, service_role;
CREATE TRIGGER permission_assessment_immutable BEFORE UPDATE OR DELETE ON academic_authz.permission_request_assessments
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();
CREATE TRIGGER permission_assessment_live_reviewer BEFORE INSERT ON academic_authz.permission_request_assessments
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_revoked_source_reviewer();

CREATE FUNCTION academic_authz.assess_permission_request(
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
    OR v_definition.decision_code IS DISTINCT FROM v_designation_request.authority_decision_code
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
REVOKE ALL ON FUNCTION academic_authz.assess_permission_request(uuid,integer,uuid,uuid,text,uuid)
  FROM PUBLIC, anon, authenticated, service_role;
