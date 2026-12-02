-- An issued designation does not keep a reviewer eligible after transfer,
-- deactivation, or an Auth ban. Historical receipts remain immutable.
CREATE FUNCTION academic_authz.source_reviewer_account_in_scope(
  p_reviewer_id uuid, p_college_id uuid, p_at timestamptz
) RETURNS boolean
LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  SELECT EXISTS (
    SELECT 1 FROM auth.users account
    JOIN public.profiles reviewer ON reviewer.id=account.id
    WHERE account.id=p_reviewer_id AND reviewer.college_id=p_college_id
      AND reviewer.is_active IS TRUE AND reviewer.is_banned IS FALSE
      AND reviewer.deleted_at IS NULL AND account.deleted_at IS NULL
      AND (account.banned_until IS NULL OR account.banned_until<=p_at)
  );
$$;
REVOKE ALL ON FUNCTION academic_authz.source_reviewer_account_in_scope(uuid,uuid,timestamptz)
  FROM PUBLIC, anon, authenticated, service_role;

CREATE FUNCTION academic_authz.check_independent_source_reviewer_at_write()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_actor uuid := academic_authz.require_live_request_actor();
  v_designation record;
  v_session_end timestamptz;
  v_recorded_at timestamptz;
BEGIN
  -- Follow the existing request -> designation status -> actor lock order.
  SELECT request.college_id, designation.valid_from, designation.valid_until
  INTO v_designation
  FROM academic_authz.source_reviewer_designations designation
  JOIN academic_authz.reviewer_designation_requests request ON request.id=designation.request_id
    AND request.requester_user_id=v_actor AND request.state='submitted'
    AND request.authority_decision_code=NEW.decision_code
  JOIN academic_authz.authority_source_versions source ON source.id=NEW.source_version_id
    AND source.college_id=request.college_id
  JOIN public.colleges college ON college.id=request.college_id AND college.is_active IS TRUE
  WHERE designation.id=NEW.designation_id AND designation.reviewer_user_id=v_actor
  FOR SHARE OF request, college;
  IF NOT FOUND OR NEW.reviewer_user_id IS DISTINCT FROM v_actor THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='SOURCE_REVIEW_UNAVAILABLE';
  END IF;

  PERFORM 1 FROM academic_authz.source_reviewer_status
  WHERE designation_id=NEW.designation_id AND revoked IS FALSE FOR SHARE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='SOURCE_REVIEW_UNAVAILABLE';
  END IF;

  SELECT session.not_after INTO v_session_end
  FROM auth.sessions session
  JOIN auth.users account ON account.id=session.user_id
  JOIN public.profiles reviewer ON reviewer.id=account.id
  WHERE session.id=(auth.jwt()->>'session_id')::uuid AND session.user_id=v_actor
  FOR SHARE OF session,account,reviewer;
  v_recorded_at := clock_timestamp();
  IF NOT FOUND OR v_session_end<=v_recorded_at
    OR v_recorded_at<v_designation.valid_from OR v_recorded_at>=v_designation.valid_until
    OR NOT academic_authz.source_reviewer_account_in_scope(v_actor,v_designation.college_id,v_recorded_at) THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='SOURCE_REVIEW_UNAVAILABLE';
  END IF;
  NEW.recorded_at := v_recorded_at;
  RETURN NEW;
END;
$$;

-- Keep the shared assessment trigger on its existing row contract. Source
-- confirmations carry different scope fields and use their own write guard.
REVOKE ALL ON FUNCTION academic_authz.check_independent_source_reviewer_at_write()
  FROM PUBLIC, anon, authenticated, service_role;
DROP TRIGGER independent_source_review_live_reviewer ON academic_authz.independent_source_reviews;
CREATE TRIGGER independent_source_review_live_reviewer
  BEFORE INSERT ON academic_authz.independent_source_reviews
  FOR EACH ROW EXECUTE FUNCTION academic_authz.check_independent_source_reviewer_at_write();

CREATE OR REPLACE FUNCTION academic_authz.has_current_source_review(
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
      AND academic_authz.source_reviewer_account_in_scope(
        review.reviewer_user_id,source.college_id,statement_timestamp())
      AND designation.recorded_at <= review.recorded_at AND review.recorded_at <= statement_timestamp()
      AND designation.valid_from <= review.recorded_at AND statement_timestamp() < designation.valid_until
      AND academic_authz.authority_source_snapshot_in_window(source.id, statement_timestamp())
  );
$$;
-- Dependent mutations already lock the source restriction revision. The
-- reviewer account and college locks also order those writes against moves,
-- bans and college deactivation. Advisory reads remain lock-free.
CREATE OR REPLACE FUNCTION academic_authz.authority_source_available_for_write(p_source_version_id uuid)
RETURNS boolean LANGUAGE plpgsql VOLATILE SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_source record;
  v_checked_at timestamptz;
BEGIN
  PERFORM 1 FROM academic_authz.authority_source_restriction_revisions
  WHERE source_version_id=p_source_version_id FOR SHARE;
  IF NOT FOUND THEN
    RETURN false;
  END IF;

  SELECT source.reviewed_by,source.college_id INTO v_source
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
  RETURN academic_authz.authority_source_snapshot_in_window(p_source_version_id,v_checked_at)
    AND academic_authz.source_reviewer_account_in_scope(v_source.reviewed_by,v_source.college_id,v_checked_at);
END;
$$;
