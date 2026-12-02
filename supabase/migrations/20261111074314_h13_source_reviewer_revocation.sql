-- Protected offline revocation intake can only narrow reviewer eligibility.
CREATE TABLE academic_authz.source_reviewer_revocations (
  designation_id uuid PRIMARY KEY
    REFERENCES academic_authz.source_reviewer_designations(id) ON DELETE RESTRICT,
  evidence_id uuid NOT NULL,
  recorded_by uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  recorded_at timestamptz NOT NULL DEFAULT statement_timestamp() CHECK (isfinite(recorded_at)),
  FOREIGN KEY (evidence_id, recorded_by)
    REFERENCES academic_authz.authority_evidence(id, submitted_by) ON DELETE RESTRICT
);
CREATE INDEX source_reviewer_revocation_evidence_idx
  ON academic_authz.source_reviewer_revocations(evidence_id, recorded_by);
CREATE INDEX source_reviewer_revocation_recorder_idx
  ON academic_authz.source_reviewer_revocations(recorded_by);
ALTER TABLE academic_authz.source_reviewer_revocations ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.source_reviewer_revocations FORCE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE academic_authz.source_reviewer_revocations
  FROM PUBLIC, anon, authenticated, service_role;

CREATE FUNCTION academic_authz.check_source_reviewer_revocation()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
BEGIN
  -- Use the same lock as review and withdrawal so an accepted review is
  -- ordered before revocation, or a later review sees the committed denial.
  PERFORM 1
  FROM academic_authz.source_reviewer_designations d
  JOIN academic_authz.reviewer_designation_requests r ON r.id = d.request_id
  JOIN academic_authz.authority_evidence appointment ON appointment.id = d.evidence_id
  JOIN academic_authz.authority_evidence revocation ON revocation.id = NEW.evidence_id
  WHERE d.id = NEW.designation_id AND d.reviewer_user_id <> NEW.recorded_by
    AND appointment.document_sha256 <> revocation.document_sha256
  FOR UPDATE OF r;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'SOURCE_REVOCATION_UNAVAILABLE';
  END IF;
  NEW.recorded_at := clock_timestamp();
  RETURN NEW;
END;
$$;

CREATE FUNCTION academic_authz.reject_revoked_source_reviewer()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
BEGIN
  IF NEW.reviewer_user_id IS DISTINCT FROM academic_authz.require_live_request_actor()
    OR EXISTS (
      SELECT 1 FROM academic_authz.source_reviewer_revocations
      WHERE designation_id = NEW.designation_id
    ) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'SOURCE_REVIEW_UNAVAILABLE';
  END IF;
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION academic_authz.check_source_reviewer_revocation(),
  academic_authz.reject_revoked_source_reviewer()
  FROM PUBLIC, anon, authenticated, service_role;
CREATE TRIGGER source_reviewer_revocation_check
  BEFORE INSERT ON academic_authz.source_reviewer_revocations
  FOR EACH ROW EXECUTE FUNCTION academic_authz.check_source_reviewer_revocation();
CREATE TRIGGER source_reviewer_revocation_immutable
  BEFORE UPDATE OR DELETE ON academic_authz.source_reviewer_revocations
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();
CREATE TRIGGER independent_source_review_live_reviewer
  BEFORE INSERT ON academic_authz.independent_source_reviews
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_revoked_source_reviewer();
