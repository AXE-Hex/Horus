-- Lock the exact ancestry used by an immutable permission definition. This is
-- a private write prerequisite and never grants academic authority.
CREATE FUNCTION academic_authz.lock_permission_resource_scope(
  p_resource_type text, p_resource_id uuid, p_college_id uuid
) RETURNS boolean
LANGUAGE plpgsql VOLATILE SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_scope record;
BEGIN
  SELECT * INTO v_scope
  FROM academic_authz.resolve_academic_resource_ancestry(p_resource_type,p_resource_id) scope
  WHERE scope.college_id=p_college_id;
  IF NOT FOUND THEN
    RETURN false;
  END IF;

  -- Lock from the leaf toward the college and require each original edge.
  -- A concurrent change must leave the same active chain or fail closed.
  IF v_scope.course_sub_section_id IS NOT NULL THEN
    PERFORM 1 FROM public.course_sub_sections
    WHERE id=v_scope.course_sub_section_id AND section_id=v_scope.course_section_id FOR SHARE;
    IF NOT FOUND THEN RETURN false; END IF;
  END IF;
  IF v_scope.course_section_id IS NOT NULL THEN
    PERFORM 1 FROM public.course_sections
    WHERE id=v_scope.course_section_id AND course_id=v_scope.course_id FOR SHARE;
    IF NOT FOUND THEN RETURN false; END IF;
  END IF;
  IF v_scope.course_id IS NOT NULL THEN
    PERFORM 1 FROM public.courses
    WHERE id=v_scope.course_id AND department_id=v_scope.department_id AND is_active IS TRUE FOR SHARE;
    IF NOT FOUND THEN RETURN false; END IF;
  END IF;
  IF v_scope.department_id IS NOT NULL THEN
    PERFORM 1 FROM public.departments
    WHERE id=v_scope.department_id AND college_id=p_college_id AND is_active IS TRUE FOR SHARE;
    IF NOT FOUND THEN RETURN false; END IF;
  END IF;
  PERFORM 1 FROM public.colleges WHERE id=p_college_id AND is_active IS TRUE FOR SHARE;
  RETURN FOUND;
END;
$$;

REVOKE ALL ON FUNCTION academic_authz.lock_permission_resource_scope(text,uuid,uuid)
  FROM PUBLIC, anon, authenticated, service_role;

COMMENT ON FUNCTION academic_authz.lock_permission_resource_scope(text,uuid,uuid) IS
  'Private write precondition that locks an active academic resource and its exact college ancestry. This function does not authorize access.';

CREATE OR REPLACE FUNCTION academic_authz.check_permission_assessment_reviewer_scope()
RETURNS trigger
LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_designation_from timestamptz;
  v_designation_until timestamptz;
  v_recorded_at timestamptz;
  v_definition_id uuid;
  v_resource_type text;
  v_resource_id uuid;
  v_college_id uuid;
BEGIN
  SELECT designation.valid_from, designation.valid_until, definition.id,
    definition.resource_type, definition.resource_id, definition.college_id
    INTO v_designation_from, v_designation_until, v_definition_id,
      v_resource_type, v_resource_id, v_college_id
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

  IF NOT FOUND OR NOT academic_authz.lock_permission_resource_scope(
    v_resource_type,v_resource_id,v_college_id
  ) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'PERMISSION_ASSESSMENT_UNAVAILABLE';
  END IF;

  v_recorded_at := clock_timestamp();
  IF v_recorded_at < v_designation_from OR v_recorded_at >= v_designation_until
    OR academic_authz.permission_definition_review_state(v_definition_id)<>'source_reviewed' THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'PERMISSION_ASSESSMENT_UNAVAILABLE';
  END IF;

  NEW.recorded_at := v_recorded_at;
  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION academic_authz.check_grant_assessor_current_scope()
RETURNS trigger
LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_request_id uuid;
  v_request_revision integer;
  v_error text;
  v_resource_type text;
  v_resource_id uuid;
  v_college_id uuid;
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

  SELECT definition.resource_type, definition.resource_id, definition.college_id
    INTO v_resource_type, v_resource_id, v_college_id
  FROM academic_authz.permission_request_assessments assessment
  JOIN academic_authz.permission_requests request ON request.id=assessment.request_id
  JOIN academic_authz.permission_definition_revisions definition ON definition.id=request.definition_revision_id
  JOIN auth.users assessor_account ON assessor_account.id=assessment.reviewer_user_id
  JOIN public.profiles assessor ON assessor.id=assessor_account.id
  WHERE assessment.request_id=v_request_id AND assessment.request_revision=v_request_revision
  FOR SHARE OF assessor_account, assessor;
  IF NOT FOUND OR NOT academic_authz.lock_permission_resource_scope(
    v_resource_type,v_resource_id,v_college_id
  ) THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE=v_error;
  END IF;
  IF academic_authz.permission_grant_proposal_prerequisite(v_request_id,v_request_revision)
    <> 'awaiting_institutional_approval' THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE=v_error;
  END IF;
  RETURN NEW;
END;
$$;
