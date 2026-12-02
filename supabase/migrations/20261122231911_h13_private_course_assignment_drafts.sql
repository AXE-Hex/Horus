-- Private preparation only. This migration confers no assignment permissions
-- and creates no Data API, publication, submission, or grading surface.
CREATE TABLE academic_authz.course_assignment_drafts (
  id uuid PRIMARY KEY,
  author_id uuid NOT NULL,
  college_id uuid NOT NULL,
  department_id uuid NOT NULL,
  course_id uuid NOT NULL,
  semester_id uuid NOT NULL,
  resource_type text NOT NULL CHECK (resource_type IN ('course','course_section','course_sub_section')),
  resource_id uuid NOT NULL,
  course_section_id uuid,
  course_sub_section_id uuid,
  registration_group_id uuid,
  registration_section_id uuid,
  revision integer NOT NULL CHECK (revision > 0),
  state text NOT NULL CHECK (state IN ('draft','discarded')),
  title text CHECK (length(btrim(title)) BETWEEN 1 AND 200),
  instructions text CHECK (octet_length(instructions) <= 64000),
  due_at timestamptz CHECK (isfinite(due_at)),
  updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
  CHECK ((resource_type='course' AND resource_id=course_id AND course_section_id IS NULL)
    OR (resource_type='course_section' AND course_section_id IS NOT NULL AND resource_id=course_section_id)
    OR (resource_type='course_sub_section' AND course_section_id IS NOT NULL
      AND course_sub_section_id IS NOT NULL AND resource_id=course_sub_section_id)),
  CHECK ((course_section_id IS NULL) = (registration_group_id IS NULL)),
  CHECK ((course_sub_section_id IS NULL) = (registration_section_id IS NULL)),
  CHECK ((resource_type='course_sub_section') = (course_sub_section_id IS NOT NULL)),
  CHECK (
    (state = 'draft' AND title IS NOT NULL)
    OR (state = 'discarded' AND title IS NULL AND instructions IS NULL AND due_at IS NULL)
  )
);
-- Academic IDs are snapshots so an unpublished draft cannot prevent the
-- normal deletion of a course, section, program term, or account.
CREATE INDEX course_assignment_drafts_author_scope_idx
  ON academic_authz.course_assignment_drafts (author_id, course_id, semester_id);

CREATE TABLE academic_authz.course_assignment_draft_events (
  draft_id uuid NOT NULL REFERENCES academic_authz.course_assignment_drafts(id) ON DELETE RESTRICT,
  revision integer NOT NULL CHECK (revision > 0),
  operation_id uuid NOT NULL,
  action text NOT NULL CHECK (action IN ('save','discard')),
  request_hash bytea NOT NULL CHECK (octet_length(request_hash) = 32),
  recorded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
  PRIMARY KEY (draft_id, revision),
  UNIQUE (draft_id, operation_id)
);
ALTER TABLE academic_authz.course_assignment_drafts ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.course_assignment_drafts FORCE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.course_assignment_draft_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.course_assignment_draft_events FORCE ROW LEVEL SECURITY;
REVOKE ALL ON academic_authz.course_assignment_drafts, academic_authz.course_assignment_draft_events
  FROM PUBLIC, anon, authenticated, service_role;
CREATE TRIGGER course_assignment_draft_event_immutable
  BEFORE UPDATE OR DELETE ON academic_authz.course_assignment_draft_events
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();

CREATE FUNCTION academic_authz.resolve_course_assignment_draft_scope(
  p_author uuid, p_resource_type text, p_resource_id uuid, p_semester_id uuid
) RETURNS TABLE (
  college_id uuid, department_id uuid, course_id uuid, course_section_id uuid,
  course_sub_section_id uuid, registration_group_id uuid, registration_section_id uuid
)
LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  SELECT scope.*
  FROM academic_authz.resolve_academic_term_scope(p_resource_type, p_resource_id, p_semester_id) scope
  JOIN public.courses course ON course.id=scope.course_id AND course.professor_id=p_author
  JOIN public.profiles author ON author.id=p_author AND author.college_id=scope.college_id
  WHERE p_resource_type IN ('course','course_section','course_sub_section');
$$;

CREATE FUNCTION academic_authz.record_course_assignment_draft(
  p_draft_id uuid, p_resource_type text, p_resource_id uuid, p_semester_id uuid,
  p_expected_revision integer, p_operation_id uuid, p_action text,
  p_title text DEFAULT NULL, p_instructions text DEFAULT NULL, p_due_at timestamptz DEFAULT NULL
) RETURNS integer
LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_author uuid := academic_authz.require_live_request_actor();
  v_scope record;
  v_after_lock record;
  v_existing academic_authz.course_assignment_drafts%ROWTYPE;
  v_event academic_authz.course_assignment_draft_events%ROWTYPE;
  v_session_end timestamptz;
  v_title text := btrim(p_title);
  v_hash bytea;
  v_revision integer;
BEGIN
  IF p_draft_id IS NULL OR p_resource_type IS NULL OR p_resource_id IS NULL
    OR p_semester_id IS NULL OR p_operation_id IS NULL
    OR p_expected_revision IS NULL OR p_expected_revision NOT BETWEEN 0 AND 2147483646
    OR p_action IS NULL OR p_action NOT IN ('save','discard')
    OR (p_action='save' AND (v_title IS NULL OR length(v_title) NOT BETWEEN 1 AND 200
      OR octet_length(p_instructions) > 64000 OR (p_due_at IS NOT NULL AND NOT isfinite(p_due_at))))
    OR (p_action='discard' AND (p_expected_revision=0 OR p_title IS NOT NULL
      OR p_instructions IS NOT NULL OR p_due_at IS NOT NULL)) THEN
    RAISE EXCEPTION USING ERRCODE='22023', MESSAGE='COURSE_ASSIGNMENT_DRAFT_INVALID';
  END IF;

  SELECT * INTO v_scope FROM academic_authz.resolve_course_assignment_draft_scope(
    v_author, p_resource_type, p_resource_id, p_semester_id);
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='COURSE_ASSIGNMENT_DRAFT_UNAVAILABLE';
  END IF;
  SELECT session.not_after INTO v_session_end
  FROM auth.sessions session
  JOIN auth.users account ON account.id=session.user_id
  JOIN public.profiles author ON author.id=account.id
  WHERE session.id=(auth.jwt()->>'session_id')::uuid AND session.user_id=v_author
  FOR SHARE OF session, account, author;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='COURSE_ASSIGNMENT_DRAFT_UNAVAILABLE';
  END IF;
  PERFORM 1 FROM public.courses WHERE id=v_scope.course_id FOR SHARE;
  PERFORM 1 FROM public.departments WHERE id=v_scope.department_id FOR SHARE;
  PERFORM 1 FROM public.colleges WHERE id=v_scope.college_id FOR SHARE;
  PERFORM 1 FROM public.semesters WHERE id=p_semester_id FOR SHARE;
  IF v_scope.course_section_id IS NOT NULL THEN
    PERFORM 1 FROM public.course_sections WHERE id=v_scope.course_section_id FOR SHARE;
    PERFORM 1 FROM public.registration_groups WHERE id=v_scope.registration_group_id FOR SHARE;
  END IF;
  IF v_scope.course_sub_section_id IS NOT NULL THEN
    PERFORM 1 FROM public.course_sub_sections WHERE id=v_scope.course_sub_section_id FOR SHARE;
    PERFORM 1 FROM public.registration_sections WHERE id=v_scope.registration_section_id FOR SHARE;
  END IF;
  SELECT * INTO v_after_lock FROM academic_authz.resolve_course_assignment_draft_scope(
    v_author, p_resource_type, p_resource_id, p_semester_id);
  IF NOT FOUND OR v_after_lock IS DISTINCT FROM v_scope
    OR v_session_end <= clock_timestamp()
    OR v_author IS DISTINCT FROM academic_authz.require_live_request_actor() THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='COURSE_ASSIGNMENT_DRAFT_UNAVAILABLE';
  END IF;

  -- Store only the latest content. Receipts retain the canonical input hash
  -- for exact retries, without adding duplicate copies of draft text.
  v_hash := sha256(convert_to(jsonb_build_array(p_action, v_title, p_instructions,
    extract(epoch FROM p_due_at))::text, 'UTF8'));
  IF p_expected_revision=0 THEN
    INSERT INTO academic_authz.course_assignment_drafts (
      id, author_id, college_id, department_id, course_id, semester_id, resource_type, resource_id,
      course_section_id, course_sub_section_id, registration_group_id, registration_section_id,
      revision, state, title, instructions, due_at
    ) VALUES (
      p_draft_id, v_author, v_scope.college_id, v_scope.department_id, v_scope.course_id, p_semester_id,
      p_resource_type, p_resource_id, v_scope.course_section_id, v_scope.course_sub_section_id,
      v_scope.registration_group_id, v_scope.registration_section_id, 1, 'draft', v_title, p_instructions, p_due_at
    ) ON CONFLICT (id) DO NOTHING RETURNING revision INTO v_revision;
  END IF;

  IF v_revision IS NULL THEN
    SELECT draft.* INTO v_existing FROM academic_authz.course_assignment_drafts draft
    WHERE draft.id=p_draft_id AND draft.author_id=v_author
      AND (draft.college_id,draft.department_id,draft.course_id,draft.semester_id,draft.resource_type,draft.resource_id)
        =(v_scope.college_id,v_scope.department_id,v_scope.course_id,p_semester_id,p_resource_type,p_resource_id)
      AND (draft.course_section_id,draft.course_sub_section_id,draft.registration_group_id,draft.registration_section_id)
        IS NOT DISTINCT FROM (v_scope.course_section_id,v_scope.course_sub_section_id,v_scope.registration_group_id,v_scope.registration_section_id)
    FOR UPDATE;
    IF NOT FOUND OR v_session_end <= clock_timestamp() THEN
      RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='COURSE_ASSIGNMENT_DRAFT_UNAVAILABLE';
    END IF;
    SELECT event.* INTO v_event FROM academic_authz.course_assignment_draft_events event
    WHERE event.draft_id=p_draft_id AND event.operation_id=p_operation_id;
    IF FOUND THEN
      IF v_event.revision<>p_expected_revision+1 OR v_event.request_hash IS DISTINCT FROM v_hash THEN
        RAISE EXCEPTION USING ERRCODE='23505', MESSAGE='COURSE_ASSIGNMENT_DRAFT_RETRY_CONFLICT';
      END IF;
      RETURN v_event.revision;
    END IF;
    IF v_existing.state<>'draft' OR v_existing.revision<>p_expected_revision THEN
      RAISE EXCEPTION USING ERRCODE='40001', MESSAGE='COURSE_ASSIGNMENT_DRAFT_STALE';
    END IF;
    UPDATE academic_authz.course_assignment_drafts AS draft
      SET revision=draft.revision+1,
          state=CASE WHEN p_action='discard' THEN 'discarded' ELSE 'draft' END,
          title=v_title, instructions=p_instructions, due_at=p_due_at, updated_at=clock_timestamp()
    WHERE draft.id=p_draft_id RETURNING draft.revision INTO v_revision;
  END IF;

  INSERT INTO academic_authz.course_assignment_draft_events (draft_id, revision, operation_id, action, request_hash)
  VALUES (p_draft_id, v_revision, p_operation_id, p_action, v_hash);
  RETURN v_revision;
END;
$$;

CREATE FUNCTION academic_authz.get_course_assignment_draft(p_draft_id uuid)
RETURNS TABLE (
  revision integer, state text, title text, instructions text, due_at timestamptz, updated_at timestamptz
)
LANGUAGE plpgsql STABLE SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_author uuid := academic_authz.require_live_request_actor();
BEGIN
  RETURN QUERY
  SELECT draft.revision, draft.state, draft.title, draft.instructions, draft.due_at, draft.updated_at
  FROM academic_authz.course_assignment_drafts draft
  CROSS JOIN LATERAL academic_authz.resolve_course_assignment_draft_scope(
    v_author, draft.resource_type, draft.resource_id, draft.semester_id) scope
  WHERE draft.id=p_draft_id AND draft.author_id=v_author
    AND (draft.college_id,draft.department_id,draft.course_id)=(scope.college_id,scope.department_id,scope.course_id)
    AND (draft.course_section_id,draft.course_sub_section_id,draft.registration_group_id,draft.registration_section_id)
      IS NOT DISTINCT FROM (scope.course_section_id,scope.course_sub_section_id,scope.registration_group_id,scope.registration_section_id);
END;
$$;

REVOKE ALL ON FUNCTION academic_authz.resolve_course_assignment_draft_scope(uuid,text,uuid,uuid),
  academic_authz.record_course_assignment_draft(uuid,text,uuid,uuid,integer,uuid,text,text,text,timestamptz),
  academic_authz.get_course_assignment_draft(uuid) FROM PUBLIC, anon, authenticated, service_role;
COMMENT ON FUNCTION academic_authz.record_course_assignment_draft(uuid,text,uuid,uuid,integer,uuid,text,text,text,timestamptz) IS
  'Internal provisional draft mechanics. Ownership and current course relationship are required. Grants no assignment or institutional powers.';
