-- The established live-reviewer trigger locks the session, account and
-- designation. Check the reviewer profile against the exact request at write
-- time, including an ON CONFLICT retry that would return a private receipt.
CREATE FUNCTION academic_authz.check_permission_assessment_reviewer_scope()
RETURNS trigger
LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_designation_from timestamptz;
  v_designation_until timestamptz;
  v_recorded_at timestamptz;
BEGIN
  SELECT designation.valid_from, designation.valid_until
    INTO v_designation_from, v_designation_until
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
  IF NOT FOUND OR v_recorded_at < v_designation_from OR v_recorded_at >= v_designation_until THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'PERMISSION_ASSESSMENT_UNAVAILABLE';
  END IF;

  NEW.recorded_at := v_recorded_at;
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION academic_authz.check_permission_assessment_reviewer_scope()
  FROM PUBLIC, anon, authenticated, service_role;

-- PostgreSQL fires same-kind triggers alphabetically, so the live-reviewer
-- trigger takes its existing locks before this scope check.
CREATE TRIGGER permission_assessment_reviewer_scope
  BEFORE INSERT ON academic_authz.permission_request_assessments
  FOR EACH ROW EXECUTE FUNCTION academic_authz.check_permission_assessment_reviewer_scope();

COMMENT ON FUNCTION academic_authz.check_permission_assessment_reviewer_scope() IS
  'Revalidates the live assessor college and exact designation window before recording or replaying a private assessment.';
