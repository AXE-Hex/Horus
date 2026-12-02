-- Keep a lockable status for both independent ways a designation ends.
-- The immutable revocation event and withdrawal receipt keep their own identity.
ALTER TABLE academic_authz.source_reviewer_status
  ADD COLUMN request_withdrawn boolean NOT NULL DEFAULT false;
UPDATE academic_authz.source_reviewer_status status
SET request_withdrawn=true
FROM academic_authz.source_reviewer_designations designation
JOIN academic_authz.reviewer_designation_requests request ON request.id=designation.request_id
WHERE status.designation_id=designation.id AND request.state='withdrawn';

CREATE FUNCTION academic_authz.fence_source_review_request_withdrawal()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
BEGIN
  UPDATE academic_authz.source_reviewer_status status SET request_withdrawn=true
  FROM academic_authz.source_reviewer_designations designation
  WHERE status.designation_id=designation.id AND designation.request_id=NEW.id
    AND NOT status.request_withdrawn;
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION academic_authz.fence_source_review_request_withdrawal()
  FROM PUBLIC, anon, authenticated, service_role;
CREATE TRIGGER reviewer_request_withdrawal_source_fence
  AFTER UPDATE OF state ON academic_authz.reviewer_designation_requests
  FOR EACH ROW WHEN (OLD.state='submitted' AND NEW.state='withdrawn')
  EXECUTE FUNCTION academic_authz.fence_source_review_request_withdrawal();

CREATE FUNCTION academic_authz.source_review_valid_at(
  p_source_version_id uuid,
  p_decision_code text,
  p_college_id uuid,
  p_at timestamptz
) RETURNS boolean
LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  SELECT EXISTS (
    SELECT 1
    FROM academic_authz.independent_source_reviews review
    JOIN academic_authz.authority_source_versions source ON source.id = review.source_version_id
      AND source.reviewed_by = review.reviewer_user_id
    JOIN academic_authz.authority_evidence original ON original.id = source.evidence_id
      AND original.document_sha256 = review.document_sha256
    JOIN public.colleges college ON college.id = source.college_id AND college.is_active IS TRUE
    JOIN academic_authz.source_reviewer_designations designation ON designation.id = review.designation_id
      AND designation.reviewer_user_id = review.reviewer_user_id
    JOIN academic_authz.source_reviewer_status status ON status.designation_id = designation.id
      AND status.revoked IS FALSE AND status.request_withdrawn IS FALSE
    JOIN academic_authz.reviewer_designation_requests request ON request.id = designation.request_id
      AND request.requester_user_id = review.reviewer_user_id
      AND request.authority_decision_code = review.decision_code
      AND request.college_id = source.college_id AND request.state = 'submitted'
    WHERE review.source_version_id = p_source_version_id
      AND review.decision_code = p_decision_code AND source.college_id = p_college_id
      AND review.outcome = 'confirmed'
      AND academic_authz.source_reviewer_account_in_scope(
        review.reviewer_user_id,source.college_id,p_at)
      AND designation.recorded_at <= review.recorded_at AND review.recorded_at <= p_at
      AND designation.valid_from <= review.recorded_at AND p_at < designation.valid_until
      AND academic_authz.authority_source_snapshot_in_window(source.id, p_at)
  );
$$;
REVOKE ALL ON FUNCTION academic_authz.source_review_valid_at(uuid,text,uuid,timestamptz)
  FROM PUBLIC, anon, authenticated, service_role;

CREATE OR REPLACE FUNCTION academic_authz.has_current_source_review(
  p_source_version_id uuid, p_decision_code text, p_college_id uuid
) RETURNS boolean
LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  SELECT academic_authz.source_review_valid_at(
    p_source_version_id,p_decision_code,p_college_id,statement_timestamp());
$$;

CREATE OR REPLACE FUNCTION academic_authz.authority_source_available_for_write(p_source_version_id uuid)
RETURNS boolean LANGUAGE plpgsql VOLATILE SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_college_id uuid;
  v_checked_at timestamptz;
BEGIN
  PERFORM 1 FROM academic_authz.authority_source_restriction_revisions
  WHERE source_version_id=p_source_version_id FOR SHARE;
  IF NOT FOUND THEN
    RETURN false;
  END IF;

  -- Do not lock a second application row while the caller holds the first.
  -- Revocation and withdrawal both update this status under the existing
  -- application lock. A repeatable-read caller with stale status must abort.
  PERFORM 1
  FROM academic_authz.authority_source_versions source
  JOIN academic_authz.independent_source_reviews review ON review.source_version_id=source.id
    AND review.reviewer_user_id=source.reviewed_by AND review.outcome='confirmed'
  JOIN academic_authz.source_reviewer_status status ON status.designation_id=review.designation_id
  WHERE source.id=p_source_version_id AND NOT status.revoked AND NOT status.request_withdrawn
  ORDER BY status.designation_id
  FOR SHARE OF status;
  IF NOT FOUND THEN
    RETURN false;
  END IF;

  SELECT source.college_id INTO v_college_id
  FROM academic_authz.authority_source_versions source
  JOIN auth.users account ON account.id=source.reviewed_by
  JOIN public.profiles reviewer ON reviewer.id=account.id
  JOIN public.colleges college ON college.id=source.college_id AND college.is_active IS TRUE
  WHERE source.id=p_source_version_id
  FOR SHARE OF account,reviewer,college;
  IF NOT FOUND THEN
    RETURN false;
  END IF;

  v_checked_at := clock_timestamp();
  RETURN EXISTS (
    SELECT 1 FROM academic_authz.independent_source_reviews review
    WHERE review.source_version_id=p_source_version_id
      AND academic_authz.source_review_valid_at(
        p_source_version_id,review.decision_code,v_college_id,v_checked_at)
  );
END;
$$;

CREATE OR REPLACE FUNCTION academic_authz.permission_definition_review_state(p_revision_id uuid)
RETURNS text LANGUAGE sql VOLATILE SECURITY INVOKER SET search_path = '' AS $$
  SELECT coalesce((
    SELECT CASE
      WHEN NOT EXISTS (
        SELECT 1 FROM academic_authz.resolve_academic_resource_ancestry(r.resource_type,r.resource_id) a
        WHERE a.college_id=r.college_id
      ) THEN 'unavailable'
      WHEN EXISTS (
        SELECT 1 FROM academic_authz.permission_definition_revisions later
        WHERE (later.permission_key,later.college_id,later.resource_type,later.resource_id)
          =(r.permission_key,r.college_id,r.resource_type,r.resource_id)
          AND later.revision>r.revision
      ) THEN 'superseded'
      WHEN academic_authz.source_review_valid_at(r.source_version_id,r.decision_code,r.college_id,clock_timestamp())
        AND EXISTS (
          SELECT 1 FROM academic_authz.independent_source_reviews review
          WHERE review.source_version_id=r.source_version_id AND review.decision_code=r.decision_code
            AND review.reviewer_user_id<>r.author_user_id
        ) THEN 'source_reviewed'
      ELSE 'draft'
    END
    FROM academic_authz.permission_definition_revisions r WHERE r.id=p_revision_id
  ),'unavailable');
$$;

CREATE OR REPLACE FUNCTION academic_authz.check_permission_assessment_reviewer_scope()
RETURNS trigger
LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_designation_from timestamptz;
  v_designation_until timestamptz;
  v_recorded_at timestamptz;
  v_definition_id uuid;
BEGIN
  SELECT designation.valid_from, designation.valid_until, definition.id
    INTO v_designation_from, v_designation_until, v_definition_id
  FROM academic_authz.source_reviewer_designations designation
  JOIN academic_authz.reviewer_designation_requests application
    ON application.id = designation.request_id AND application.state = 'submitted'
  JOIN academic_authz.permission_requests request ON request.id = NEW.request_id
  JOIN academic_authz.permission_definition_revisions definition
    ON definition.id = request.definition_revision_id
    AND definition.college_id = application.college_id
    AND definition.decision_code = application.authority_decision_code
  JOIN public.profiles reviewer
    ON reviewer.id = designation.reviewer_user_id
    AND reviewer.college_id = definition.college_id
  WHERE designation.id = NEW.designation_id
    AND designation.reviewer_user_id = NEW.reviewer_user_id
  FOR SHARE OF reviewer;

  v_recorded_at := clock_timestamp();
  IF NOT FOUND OR v_recorded_at < v_designation_from OR v_recorded_at >= v_designation_until
    OR academic_authz.permission_definition_review_state(v_definition_id)<>'source_reviewed' THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'PERMISSION_ASSESSMENT_UNAVAILABLE';
  END IF;

  NEW.recorded_at := v_recorded_at;
  RETURN NEW;
END;
$$;

