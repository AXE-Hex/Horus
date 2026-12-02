BEGIN;

-- Serialize new protected writes with changes to the current definition.
-- Immutable revisions and their historical receipts remain unchanged.
LOCK TABLE academic_authz.permission_definition_revisions IN SHARE ROW EXCLUSIVE MODE;

CREATE TABLE academic_authz.permission_definition_heads (
  permission_key text NOT NULL,
  college_id uuid NOT NULL,
  resource_type text NOT NULL,
  resource_id uuid NOT NULL,
  revision integer NOT NULL,
  PRIMARY KEY (permission_key,college_id,resource_type,resource_id),
  FOREIGN KEY (permission_key,college_id,resource_type,resource_id,revision)
    REFERENCES academic_authz.permission_definition_revisions
      (permission_key,college_id,resource_type,resource_id,revision)
    ON DELETE RESTRICT
);

ALTER TABLE academic_authz.permission_definition_heads ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.permission_definition_heads FORCE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE academic_authz.permission_definition_heads
  FROM PUBLIC, anon, authenticated, service_role;

INSERT INTO academic_authz.permission_definition_heads
  (permission_key,college_id,resource_type,resource_id,revision)
SELECT permission_key,college_id,resource_type,resource_id,max(revision)
FROM academic_authz.permission_definition_revisions
GROUP BY permission_key,college_id,resource_type,resource_id;

CREATE FUNCTION academic_authz.advance_permission_definition_head()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
BEGIN
  INSERT INTO academic_authz.permission_definition_heads AS head
    (permission_key,college_id,resource_type,resource_id,revision)
  VALUES (NEW.permission_key,NEW.college_id,NEW.resource_type,NEW.resource_id,NEW.revision)
  ON CONFLICT (permission_key,college_id,resource_type,resource_id)
    DO UPDATE SET revision=EXCLUDED.revision WHERE head.revision=EXCLUDED.revision-1;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE='40001', MESSAGE='PERMISSION_REVISION_CONFLICT';
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER permission_definition_head_advance
  AFTER INSERT ON academic_authz.permission_definition_revisions
  FOR EACH ROW EXECUTE FUNCTION academic_authz.advance_permission_definition_head();

CREATE FUNCTION academic_authz.lock_current_permission_definition(p_definition_id uuid)
RETURNS boolean LANGUAGE plpgsql VOLATILE SECURITY INVOKER SET search_path = '' AS $$
BEGIN
  PERFORM 1
  FROM academic_authz.permission_definition_revisions definition
  JOIN academic_authz.permission_definition_heads head
    USING (permission_key,college_id,resource_type,resource_id,revision)
  WHERE definition.id=p_definition_id
  FOR SHARE OF head;
  RETURN FOUND;
END;
$$;

REVOKE ALL ON FUNCTION academic_authz.advance_permission_definition_head(),
  academic_authz.lock_current_permission_definition(uuid)
  FROM PUBLIC, anon, authenticated, service_role;

COMMENT ON FUNCTION academic_authz.lock_current_permission_definition(uuid) IS
  'Private guard for writes to an exact revision. A superseded or unknown revision cannot authorize a new write.';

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

  IF NOT academic_authz.lock_current_permission_definition(v_definition_id) THEN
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
  v_definition_id uuid;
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

  SELECT definition.resource_type, definition.resource_id, definition.college_id, definition.id
    INTO v_resource_type, v_resource_id, v_college_id, v_definition_id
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
  IF NOT academic_authz.lock_current_permission_definition(v_definition_id) THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE=v_error;
  END IF;
  IF academic_authz.permission_grant_proposal_prerequisite(v_request_id,v_request_revision)
    <> 'awaiting_institutional_approval' THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE=v_error;
  END IF;
  RETURN NEW;
END;
$$;

COMMIT;
