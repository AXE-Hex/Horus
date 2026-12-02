-- Trusted offline intake records separately verified institutional designations.
-- An applicant cannot create these records through any client or service API.
CREATE TABLE academic_authz.source_reviewer_designations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  request_id uuid NOT NULL,
  reviewer_user_id uuid NOT NULL,
  evidence_id uuid NOT NULL,
  recorded_by uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  valid_from timestamptz NOT NULL,
  valid_until timestamptz NOT NULL,
  recorded_at timestamptz NOT NULL DEFAULT statement_timestamp(),
  FOREIGN KEY (request_id, reviewer_user_id)
    REFERENCES academic_authz.reviewer_designation_requests(id, requester_user_id) ON DELETE RESTRICT,
  FOREIGN KEY (evidence_id, recorded_by)
    REFERENCES academic_authz.authority_evidence(id, submitted_by) ON DELETE RESTRICT,
  CHECK (reviewer_user_id <> recorded_by),
  CHECK (isfinite(recorded_at) AND isfinite(valid_from) AND isfinite(valid_until)
    AND valid_from < valid_until)
);
CREATE INDEX source_reviewer_designation_request_idx
  ON academic_authz.source_reviewer_designations(request_id, reviewer_user_id);
CREATE INDEX source_reviewer_designation_evidence_idx
  ON academic_authz.source_reviewer_designations(evidence_id, recorded_by);
CREATE INDEX source_reviewer_designation_recorder_idx
  ON academic_authz.source_reviewer_designations(recorded_by);

CREATE FUNCTION academic_authz.check_source_reviewer_designation()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
BEGIN
  PERFORM 1
  FROM academic_authz.reviewer_designation_requests r
  WHERE r.id = NEW.request_id AND r.requester_user_id = NEW.reviewer_user_id
    AND r.state = 'submitted'
  FOR UPDATE;
  IF NOT FOUND OR EXISTS (
    SELECT 1 FROM academic_authz.reviewer_designation_requests r
    JOIN academic_authz.authority_evidence application ON application.id = r.evidence_id
    JOIN academic_authz.authority_evidence designation ON designation.id = NEW.evidence_id
    WHERE r.id = NEW.request_id AND application.document_sha256 = designation.document_sha256
  ) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'SOURCE_DESIGNATION_UNAVAILABLE';
  END IF;
  NEW.recorded_at := clock_timestamp();
  RETURN NEW;
END;
$$;
CREATE TRIGGER source_reviewer_designation_check
  BEFORE INSERT ON academic_authz.source_reviewer_designations
  FOR EACH ROW EXECUTE FUNCTION academic_authz.check_source_reviewer_designation();
CREATE TRIGGER source_reviewer_designation_immutable
  BEFORE UPDATE OR DELETE ON academic_authz.source_reviewer_designations
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();
ALTER TABLE academic_authz.source_reviewer_designations ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.source_reviewer_designations FORCE ROW LEVEL SECURITY;

CREATE TABLE academic_authz.independent_source_reviews (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  source_version_id uuid NOT NULL REFERENCES academic_authz.authority_source_versions(id) ON DELETE RESTRICT,
  decision_code text NOT NULL REFERENCES academic_authz.authority_decision_requirements(decision_code) ON DELETE RESTRICT,
  designation_id uuid NOT NULL REFERENCES academic_authz.source_reviewer_designations(id) ON DELETE RESTRICT,
  reviewer_user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  review_evidence_id uuid NOT NULL,
  document_sha256 text NOT NULL CHECK (document_sha256 ~ '^[0-9a-f]{64}$'),
  outcome text NOT NULL CHECK (outcome IN ('confirmed', 'rejected')),
  operation_id uuid NOT NULL,
  recorded_at timestamptz NOT NULL CHECK (isfinite(recorded_at)),
  FOREIGN KEY (review_evidence_id, reviewer_user_id)
    REFERENCES academic_authz.authority_evidence(id, submitted_by) ON DELETE RESTRICT,
  UNIQUE (source_version_id, decision_code),
  UNIQUE (reviewer_user_id, operation_id)
);
CREATE INDEX independent_source_review_designation_idx
  ON academic_authz.independent_source_reviews(designation_id);
CREATE INDEX independent_source_review_decision_idx
  ON academic_authz.independent_source_reviews(decision_code);
CREATE INDEX independent_source_review_evidence_idx
  ON academic_authz.independent_source_reviews(review_evidence_id, reviewer_user_id);
CREATE TRIGGER independent_source_review_immutable
  BEFORE UPDATE OR DELETE ON academic_authz.independent_source_reviews
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();
ALTER TABLE academic_authz.independent_source_reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.independent_source_reviews FORCE ROW LEVEL SECURITY;

CREATE FUNCTION academic_authz.record_independent_source_review(
  p_source_version_id uuid,
  p_designation_id uuid,
  p_review_evidence_id uuid,
  p_document_sha256 text,
  p_outcome text,
  p_operation_id uuid
) RETURNS uuid
LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_actor uuid := academic_authz.require_live_request_actor();
  v_request academic_authz.reviewer_designation_requests;
  v_review academic_authz.independent_source_reviews;
  v_recorded_at timestamptz;
  v_review_id uuid;
BEGIN
  IF p_source_version_id IS NULL OR p_designation_id IS NULL OR p_review_evidence_id IS NULL
    OR p_document_sha256 IS NULL OR p_document_sha256 !~ '^[0-9a-f]{64}$'
    OR p_outcome IS NULL OR p_outcome NOT IN ('confirmed', 'rejected') OR p_operation_id IS NULL THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'SOURCE_REVIEW_INVALID';
  END IF;
  -- Withdrawal and review serialize on the same request row.
  SELECT r.* INTO v_request
  FROM academic_authz.source_reviewer_designations d
  JOIN academic_authz.reviewer_designation_requests r ON r.id = d.request_id
  WHERE d.id = p_designation_id AND d.reviewer_user_id = v_actor
  FOR UPDATE OF r;
  v_recorded_at := clock_timestamp();
  IF NOT FOUND OR v_request.state <> 'submitted' OR NOT EXISTS (
    SELECT 1 FROM academic_authz.source_reviewer_designations d
    JOIN academic_authz.authority_source_versions s ON s.id = p_source_version_id
      AND s.college_id = v_request.college_id
    JOIN public.colleges c ON c.id = s.college_id AND c.is_active IS TRUE
    JOIN academic_authz.authority_evidence original ON original.id = s.evidence_id
    JOIN academic_authz.authority_evidence designation ON designation.id = d.evidence_id
    JOIN academic_authz.authority_evidence application ON application.id = v_request.evidence_id
    JOIN academic_authz.authority_evidence report ON report.id = p_review_evidence_id
      AND report.submitted_by = v_actor
    WHERE d.id = p_designation_id AND d.valid_from <= v_recorded_at AND v_recorded_at < d.valid_until
      AND s.submitted_by <> v_actor
      AND s.submitted_by <> d.recorded_by
      AND original.document_sha256 = p_document_sha256
      AND original.document_sha256 <> designation.document_sha256
      AND original.document_sha256 <> application.document_sha256
      AND report.document_sha256 NOT IN (original.document_sha256, designation.document_sha256, application.document_sha256)
  ) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'SOURCE_REVIEW_UNAVAILABLE';
  END IF;
  INSERT INTO academic_authz.independent_source_reviews(
    source_version_id, decision_code, designation_id, reviewer_user_id, review_evidence_id,
    document_sha256, outcome, operation_id, recorded_at
  ) VALUES (
    p_source_version_id, v_request.authority_decision_code, p_designation_id, v_actor, p_review_evidence_id,
    p_document_sha256, p_outcome, p_operation_id, v_recorded_at
  ) ON CONFLICT (source_version_id, decision_code) DO NOTHING RETURNING id INTO v_review_id;
  IF v_review_id IS NOT NULL THEN RETURN v_review_id; END IF;
  SELECT * INTO STRICT v_review FROM academic_authz.independent_source_reviews
    WHERE source_version_id = p_source_version_id AND decision_code = v_request.authority_decision_code;
  IF (v_review.designation_id, v_review.reviewer_user_id, v_review.review_evidence_id,
      v_review.document_sha256, v_review.outcome, v_review.operation_id)
    IS DISTINCT FROM (p_designation_id, v_actor, p_review_evidence_id,
      p_document_sha256, p_outcome, p_operation_id) THEN
    RAISE EXCEPTION USING ERRCODE = '23505', MESSAGE = 'SOURCE_REVIEW_CONFLICT';
  END IF;
  RETURN v_review.id;
END;
$$;

REVOKE ALL ON TABLE academic_authz.source_reviewer_designations, academic_authz.independent_source_reviews
  FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION academic_authz.check_source_reviewer_designation(),
  academic_authz.record_independent_source_review(uuid,uuid,uuid,text,text,uuid)
  FROM PUBLIC, anon, authenticated, service_role;

COMMENT ON TABLE academic_authz.source_reviewer_designations IS
  'Private trusted intake for independently evidenced appointments. Scope comes from the exact application. No designations seeded.';
COMMENT ON TABLE academic_authz.independent_source_reviews IS
  'Immutable review attestations scoped to an exact source revision and decision. Confirmation does not activate authority, change the institutional register, or issue grants.';
