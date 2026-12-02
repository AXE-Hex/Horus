-- This internal predicate supplies one necessary provenance check for a future
-- policy evaluator. The decision register and activation defaults stay intact.
CREATE FUNCTION academic_authz.has_current_source_review(
  p_source_version_id uuid,
  p_decision_code text,
  p_college_id uuid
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
      AND status.revoked IS FALSE
    JOIN academic_authz.reviewer_designation_requests request ON request.id = designation.request_id
      AND request.requester_user_id = review.reviewer_user_id
      AND request.authority_decision_code = review.decision_code
      AND request.college_id = source.college_id AND request.state = 'submitted'
    WHERE review.source_version_id = p_source_version_id
      AND review.decision_code = p_decision_code AND source.college_id = p_college_id
      AND review.outcome = 'confirmed'
      AND designation.recorded_at <= review.recorded_at AND review.recorded_at <= statement_timestamp()
      AND designation.valid_from <= review.recorded_at AND statement_timestamp() < designation.valid_until
      AND academic_authz.authority_source_snapshot_in_window(source.id, statement_timestamp())
  );
$$;
REVOKE ALL ON FUNCTION academic_authz.has_current_source_review(uuid,text,uuid)
  FROM PUBLIC, anon, authenticated, service_role;
COMMENT ON FUNCTION academic_authz.has_current_source_review(uuid,text,uuid) IS
  'Checks current independent provenance for one source revision, decision and college. Actor authorization and institutional activation require their own explicit policy and approval.';
