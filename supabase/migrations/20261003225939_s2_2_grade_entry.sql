-- S2-2: Course Workspace grade structure and teaching-staff mark entry.
-- Dean review/publication, student results, GPA, and Action Plans are deferred.

-- An assigned Professor's Course Workspace access is scoped to an actual
-- current-term schedule assignment, matching the S2 grading-context authority.
CREATE OR REPLACE FUNCTION public.can_access_course(p_course_id uuid)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
  SELECT public.get_my_role() IS NOT NULL AND EXISTS (
    SELECT 1 FROM public.courses c
    WHERE c.id = p_course_id AND (
      public.can_teach_course(c.id)
      OR public.can_manage_course(c.id)
      OR public.can_manage_department(c.department_id)
      OR EXISTS (
        SELECT 1 FROM public.schedules s
        JOIN public.semesters sem ON sem.id = s.semester_id
        WHERE s.course_id = c.id AND s.professor_id = (SELECT auth.uid())
          AND sem.is_current AND sem.is_active
          AND public.has_permission('grades.manage')
      )
      OR EXISTS (SELECT 1 FROM public.enrollments e
                 WHERE e.course_id = c.id AND e.student_id = (SELECT auth.uid())
                   AND e.status = 'approved' AND public.has_permission('courses.enroll'))
      OR EXISTS (SELECT 1 FROM public.enrollments e
                 WHERE e.course_id = c.id AND e.status = 'approved'
                   AND public.can_review_student(e.student_id))
    )
  );
$$;

ALTER TABLE public.s2_grade_components
  ADD CONSTRAINT s2_grade_component_maximum_scale_check
  CHECK (scale(maximum_marks) <= 2);
ALTER TABLE public.s2_grade_components
  ADD COLUMN updated_by uuid REFERENCES public.profiles(id) ON DELETE RESTRICT,
  ADD COLUMN updated_at timestamptz NOT NULL DEFAULT now();

ALTER TABLE public.s2_grade_results
  ADD CONSTRAINT s2_grade_results_id_attempt_context_unique
  UNIQUE (id, attempt_id, context_id);

ALTER TABLE public.s2_grading_contexts
  ADD COLUMN submitted_at timestamptz,
  ADD COLUMN submitted_by uuid REFERENCES public.profiles(id) ON DELETE RESTRICT;

CREATE TABLE public.s2_grade_component_marks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  result_id uuid NOT NULL,
  attempt_id uuid NOT NULL,
  context_id uuid NOT NULL,
  component_id uuid NOT NULL,
  mark numeric CHECK (mark IS NULL OR (mark >= 0 AND scale(mark) <= 2)),
  created_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  updated_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (attempt_id, component_id),
  FOREIGN KEY (result_id, attempt_id, context_id)
    REFERENCES public.s2_grade_results(id, attempt_id, context_id) ON DELETE RESTRICT,
  FOREIGN KEY (component_id, context_id)
    REFERENCES public.s2_grade_components(id, context_id) ON DELETE RESTRICT
);
CREATE INDEX s2_grade_component_marks_context_component_idx
  ON public.s2_grade_component_marks(context_id, component_id, attempt_id);

CREATE TABLE public.s2_grade_mark_events (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  mark_id uuid NOT NULL REFERENCES public.s2_grade_component_marks(id) ON DELETE RESTRICT,
  context_id uuid NOT NULL REFERENCES public.s2_grading_contexts(id) ON DELETE RESTRICT,
  attempt_id uuid NOT NULL REFERENCES public.s2_academic_attempts(id) ON DELETE RESTRICT,
  component_id uuid NOT NULL REFERENCES public.s2_grade_components(id) ON DELETE RESTRICT,
  previous_mark numeric,
  new_mark numeric,
  changed_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  changed_at timestamptz NOT NULL DEFAULT now(),
  CHECK (previous_mark IS NULL OR (previous_mark >= 0 AND scale(previous_mark) <= 2)),
  CHECK (new_mark IS NULL OR (new_mark >= 0 AND scale(new_mark) <= 2))
);
CREATE INDEX s2_grade_mark_events_context_idx
  ON public.s2_grade_mark_events(context_id, attempt_id, component_id, changed_at);

CREATE TABLE public.s2_grade_component_events (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  context_id uuid NOT NULL REFERENCES public.s2_grading_contexts(id) ON DELETE RESTRICT,
  component_id uuid NOT NULL,
  event_kind text NOT NULL CHECK (event_kind IN ('CREATED', 'UPDATED', 'DELETED')),
  before_snapshot jsonb,
  after_snapshot jsonb,
  changed_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  changed_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX s2_grade_component_events_context_idx
  ON public.s2_grade_component_events(context_id, changed_at);

CREATE TABLE public.s2_grade_absence_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  context_id uuid NOT NULL REFERENCES public.s2_grading_contexts(id) ON DELETE RESTRICT,
  attempt_id uuid NOT NULL REFERENCES public.s2_academic_attempts(id) ON DELETE RESTRICT,
  component_id uuid NOT NULL REFERENCES public.s2_grade_components(id) ON DELETE RESTRICT,
  action text NOT NULL CHECK (action IN ('RECORDED', 'CLEARED')),
  absence_event_id uuid REFERENCES public.s2_grade_absence_events(id) ON DELETE RESTRICT,
  changed_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  changed_at timestamptz NOT NULL DEFAULT now(),
  CHECK ((action = 'RECORDED' AND absence_event_id IS NULL)
      OR (action = 'CLEARED' AND absence_event_id IS NOT NULL)),
  UNIQUE (id, context_id, attempt_id, component_id)
);
CREATE UNIQUE INDEX s2_grade_absence_event_one_clear
  ON public.s2_grade_absence_events(absence_event_id)
  WHERE action = 'CLEARED';
CREATE INDEX s2_grade_absence_events_context_attempt_idx
  ON public.s2_grade_absence_events(context_id, attempt_id, component_id, changed_at);

CREATE TABLE public.s2_grade_workflow_events (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  context_id uuid NOT NULL REFERENCES public.s2_grading_contexts(id) ON DELETE RESTRICT,
  event_kind text NOT NULL CHECK (event_kind IN ('SUBMITTED', 'RESUBMITTED')),
  from_state public.s2_grade_workflow_state NOT NULL CHECK (from_state IN ('DRAFT', 'RETURNED')),
  to_state public.s2_grade_workflow_state NOT NULL DEFAULT 'SUBMITTED'
    CHECK (to_state = 'SUBMITTED'),
  changed_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  changed_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX s2_grade_workflow_events_context_idx
  ON public.s2_grade_workflow_events(context_id, changed_at);

CREATE FUNCTION private.s2_reject_grade_event_mutation()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  RAISE EXCEPTION 'S2 grade audit events are append-only' USING ERRCODE = '55000';
END;
$$;
CREATE TRIGGER s2_grade_mark_events_append_only
  BEFORE UPDATE OR DELETE ON public.s2_grade_mark_events
  FOR EACH ROW EXECUTE FUNCTION private.s2_reject_grade_event_mutation();
CREATE TRIGGER s2_grade_component_events_append_only
  BEFORE UPDATE OR DELETE ON public.s2_grade_component_events
  FOR EACH ROW EXECUTE FUNCTION private.s2_reject_grade_event_mutation();
CREATE TRIGGER s2_grade_absence_events_append_only
  BEFORE UPDATE OR DELETE ON public.s2_grade_absence_events
  FOR EACH ROW EXECUTE FUNCTION private.s2_reject_grade_event_mutation();
CREATE TRIGGER s2_grade_workflow_events_append_only
  BEFORE UPDATE OR DELETE ON public.s2_grade_workflow_events
  FOR EACH ROW EXECUTE FUNCTION private.s2_reject_grade_event_mutation();

CREATE FUNCTION private.s2_has_active_absence(
  p_context_id uuid, p_attempt_id uuid, p_component_id uuid)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.s2_grade_absence_events recorded
    WHERE recorded.context_id = p_context_id
      AND recorded.attempt_id = p_attempt_id
      AND recorded.component_id = p_component_id
      AND recorded.action = 'RECORDED'
      AND NOT EXISTS (
        SELECT 1 FROM public.s2_grade_absence_events cleared
        WHERE cleared.action = 'CLEARED'
          AND cleared.absence_event_id = recorded.id
      )
  );
$$;

CREATE FUNCTION private.s2_is_grade_lead(p_context_id uuid, p_actor uuid)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.s2_grading_contexts gc
    WHERE gc.id = p_context_id AND gc.lead_professor_id = p_actor
      AND private.s2_is_active_user(p_actor)
      AND private.s2_user_has_permission(p_actor, 'grades.manage')
      AND private.s2_is_assigned_professor(gc.course_id, gc.semester_id, p_actor)
  );
$$;

CREATE FUNCTION private.s2_can_edit_grade_component(
  p_context_id uuid, p_component_id uuid, p_actor uuid)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT private.s2_is_grade_lead(p_context_id, p_actor)
    OR EXISTS (
      SELECT 1 FROM public.s2_grading_contexts gc
      WHERE gc.id = p_context_id AND private.s2_is_active_user(p_actor)
        AND private.s2_user_has_permission(p_actor, 'grades.manage')
        AND private.s2_is_assigned_professor(gc.course_id, gc.semester_id, p_actor)
    )
    OR EXISTS (
      SELECT 1 FROM public.s2_grading_contexts gc
      JOIN public.s2_grade_components c ON c.context_id = gc.id
      JOIN public.s2_ta_component_grants g
        ON g.context_id = gc.id AND g.component_id = c.id
      WHERE gc.id = p_context_id AND c.id = p_component_id
        AND g.ta_id = p_actor AND g.revoked_at IS NULL
        AND private.s2_is_active_user(p_actor)
        AND private.s2_is_assigned_ta(gc.course_id, gc.semester_id, p_actor)
    );
$$;

CREATE FUNCTION private.s2_validate_grade_component(
  p_context_id uuid, p_component_id uuid, p_attempt_id uuid)
RETURNS void
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_context public.s2_grading_contexts%ROWTYPE;
BEGIN
  SELECT gc.* INTO STRICT v_context
  FROM public.s2_grading_contexts gc WHERE gc.id = p_context_id;
  IF NOT EXISTS (
    SELECT 1 FROM public.s2_grade_components c
    JOIN public.s2_grade_structures s ON s.id = c.structure_id AND s.is_current
    WHERE c.id = p_component_id AND c.context_id = p_context_id
  ) THEN
    RAISE EXCEPTION 'component is not in the current grading structure'
      USING ERRCODE = '23503';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.s2_academic_attempts a
    WHERE a.id = p_attempt_id AND a.course_id = v_context.course_id
      AND a.semester_id = v_context.semester_id
      AND a.grading_policy_version_id = v_context.policy_version_id
  ) THEN
    RAISE EXCEPTION 'student academic attempt is outside this grading context'
      USING ERRCODE = '42501';
  END IF;
END;
$$;

CREATE FUNCTION public.create_s2_grade_component(
  p_context_id uuid, p_component_key text, p_label_en text, p_label_ar text,
  p_component_kind public.s2_grade_component_kind, p_maximum_marks numeric,
  p_display_order integer)
RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_context public.s2_grading_contexts%ROWTYPE;
  v_structure_id uuid;
  v_component_id uuid;
  v_after jsonb;
BEGIN
  SELECT gc.* INTO STRICT v_context FROM public.s2_grading_contexts gc
  WHERE gc.id = p_context_id FOR UPDATE;
  IF NOT private.s2_is_grade_lead(p_context_id, v_actor) THEN
    RAISE EXCEPTION 'only the authorized Lead Professor may manage grade components'
      USING ERRCODE = '42501';
  END IF;
  IF v_context.workflow_state NOT IN ('DRAFT', 'RETURNED') THEN
    RAISE EXCEPTION 'grading structure is locked in the current workflow state'
      USING ERRCODE = '55000';
  END IF;
  IF p_maximum_marks IS NULL OR p_maximum_marks <= 0 OR p_maximum_marks > 100
      OR scale(p_maximum_marks) > 2 THEN
    RAISE EXCEPTION 'maximum mark must be greater than zero, at most 100, and use no more than two decimal places'
      USING ERRCODE = '22023';
  END IF;
  SELECT s.id INTO v_structure_id FROM public.s2_grade_structures s
  WHERE s.context_id = p_context_id AND s.is_current FOR UPDATE;
  IF v_structure_id IS NULL THEN
    INSERT INTO public.s2_grade_structures(context_id, version_number, created_by)
    SELECT p_context_id, coalesce(max(version_number), 0) + 1, v_actor
    FROM public.s2_grade_structures WHERE context_id = p_context_id
    RETURNING id INTO v_structure_id;
  END IF;
  INSERT INTO public.s2_grade_components(
    context_id, structure_id, component_key, label_en, label_ar,
    component_kind, maximum_marks, display_order, created_by, updated_by)
  VALUES (p_context_id, v_structure_id, p_component_key, p_label_en, p_label_ar,
    p_component_kind, p_maximum_marks, p_display_order, v_actor, v_actor)
  RETURNING id INTO v_component_id;
  SELECT to_jsonb(c) INTO v_after FROM public.s2_grade_components c
  WHERE c.id = v_component_id;
  INSERT INTO public.s2_grade_component_events(
    context_id, component_id, event_kind, after_snapshot, changed_by)
  VALUES (p_context_id, v_component_id, 'CREATED', v_after, v_actor);
  RETURN v_component_id;
END;
$$;

CREATE FUNCTION public.update_s2_grade_component(
  p_context_id uuid, p_component_id uuid, p_component_key text,
  p_label_en text, p_label_ar text, p_component_kind public.s2_grade_component_kind,
  p_maximum_marks numeric, p_display_order integer)
RETURNS void
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_context public.s2_grading_contexts%ROWTYPE;
  v_before jsonb;
  v_after jsonb;
BEGIN
  SELECT gc.* INTO STRICT v_context FROM public.s2_grading_contexts gc
  WHERE gc.id = p_context_id FOR UPDATE;
  IF NOT private.s2_is_grade_lead(p_context_id, v_actor) THEN
    RAISE EXCEPTION 'only the authorized Lead Professor may manage grade components'
      USING ERRCODE = '42501';
  END IF;
  IF v_context.workflow_state NOT IN ('DRAFT', 'RETURNED') THEN
    RAISE EXCEPTION 'grading structure is locked in the current workflow state'
      USING ERRCODE = '55000';
  END IF;
  IF p_maximum_marks IS NULL OR p_maximum_marks <= 0 OR p_maximum_marks > 100
      OR scale(p_maximum_marks) > 2 THEN
    RAISE EXCEPTION 'maximum mark must be greater than zero, at most 100, and use no more than two decimal places'
      USING ERRCODE = '22023';
  END IF;
  SELECT to_jsonb(c) INTO STRICT v_before FROM public.s2_grade_components c
  JOIN public.s2_grade_structures s ON s.id = c.structure_id AND s.is_current
  WHERE c.id = p_component_id AND c.context_id = p_context_id FOR UPDATE OF c;
  IF EXISTS (SELECT 1 FROM public.s2_grade_component_marks m
    WHERE m.component_id = p_component_id AND m.mark > p_maximum_marks) THEN
    RAISE EXCEPTION 'maximum mark cannot be reduced below an existing student mark'
      USING ERRCODE = '23514';
  END IF;
  IF p_component_kind::text IS DISTINCT FROM v_before->>'component_kind'
      AND (EXISTS (SELECT 1 FROM public.s2_grade_component_marks m WHERE m.component_id = p_component_id)
        OR EXISTS (SELECT 1 FROM public.s2_grade_absence_events e WHERE e.component_id = p_component_id)) THEN
    RAISE EXCEPTION 'component kind cannot change after student grade history exists'
      USING ERRCODE = '23514';
  END IF;
  UPDATE public.s2_grade_components SET
    component_key = p_component_key, label_en = p_label_en, label_ar = p_label_ar,
    component_kind = p_component_kind, maximum_marks = p_maximum_marks,
    display_order = p_display_order, updated_by = v_actor, updated_at = pg_catalog.now()
  WHERE id = p_component_id;
  SELECT to_jsonb(c) INTO v_after FROM public.s2_grade_components c
  WHERE c.id = p_component_id;
  INSERT INTO public.s2_grade_component_events(
    context_id, component_id, event_kind, before_snapshot, after_snapshot, changed_by)
  VALUES (p_context_id, p_component_id, 'UPDATED', v_before, v_after, v_actor);
END;
$$;

CREATE FUNCTION public.delete_s2_grade_component(p_context_id uuid, p_component_id uuid)
RETURNS void
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_context public.s2_grading_contexts%ROWTYPE;
  v_before jsonb;
BEGIN
  SELECT gc.* INTO STRICT v_context FROM public.s2_grading_contexts gc
  WHERE gc.id = p_context_id FOR UPDATE;
  IF NOT private.s2_is_grade_lead(p_context_id, v_actor) THEN
    RAISE EXCEPTION 'only the authorized Lead Professor may manage grade components'
      USING ERRCODE = '42501';
  END IF;
  IF v_context.workflow_state NOT IN ('DRAFT', 'RETURNED') THEN
    RAISE EXCEPTION 'grading structure is locked in the current workflow state'
      USING ERRCODE = '55000';
  END IF;
  SELECT to_jsonb(c) INTO STRICT v_before FROM public.s2_grade_components c
  JOIN public.s2_grade_structures s ON s.id = c.structure_id AND s.is_current
  WHERE c.id = p_component_id AND c.context_id = p_context_id FOR UPDATE OF c;
  IF EXISTS (SELECT 1 FROM public.s2_grade_component_marks m
      WHERE m.component_id = p_component_id)
      OR EXISTS (SELECT 1 FROM public.s2_grade_absence_events e
        WHERE e.component_id = p_component_id) THEN
    RAISE EXCEPTION 'component cannot be removed after student grade history exists'
      USING ERRCODE = '23503';
  END IF;
  DELETE FROM public.s2_grade_components WHERE id = p_component_id;
  INSERT INTO public.s2_grade_component_events(
    context_id, component_id, event_kind, before_snapshot, changed_by)
  VALUES (p_context_id, p_component_id, 'DELETED', v_before, v_actor);
END;
$$;

CREATE FUNCTION public.set_s2_grade_component_ta_grants(
  p_context_id uuid, p_component_id uuid, p_ta_ids uuid[])
RETURNS void
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_context public.s2_grading_contexts%ROWTYPE;
  v_ta_id uuid;
  v_desired uuid[] := coalesce(p_ta_ids, ARRAY[]::uuid[]);
BEGIN
  SELECT gc.* INTO STRICT v_context FROM public.s2_grading_contexts gc
  WHERE gc.id = p_context_id FOR UPDATE;
  IF NOT private.s2_is_grade_lead(p_context_id, v_actor) THEN
    RAISE EXCEPTION 'only the authorized Lead Professor may manage TA component access'
      USING ERRCODE = '42501';
  END IF;
  IF v_context.workflow_state NOT IN ('DRAFT', 'RETURNED') THEN
    RAISE EXCEPTION 'TA component access is locked in the current workflow state'
      USING ERRCODE = '55000';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.s2_grade_components c
      JOIN public.s2_grade_structures s ON s.id = c.structure_id AND s.is_current
      WHERE c.id = p_component_id AND c.context_id = p_context_id) THEN
    RAISE EXCEPTION 'component does not belong to the current grading structure'
      USING ERRCODE = '23503';
  END IF;
  IF array_position(v_desired, NULL) IS NOT NULL
      OR cardinality(v_desired) <> (SELECT count(DISTINCT x)::integer FROM unnest(v_desired) x) THEN
    RAISE EXCEPTION 'TA assignments must be a unique list of user identifiers'
      USING ERRCODE = '22023';
  END IF;
  FOREACH v_ta_id IN ARRAY v_desired LOOP
    IF NOT private.s2_is_active_user(v_ta_id)
        OR NOT private.s2_is_assigned_ta(v_context.course_id, v_context.semester_id, v_ta_id) THEN
      RAISE EXCEPTION 'each TA must have an active course and term teaching assignment'
        USING ERRCODE = '42501';
    END IF;
  END LOOP;
  UPDATE public.s2_ta_component_grants g
  SET revoked_by = v_actor, revoked_at = pg_catalog.now()
  WHERE g.context_id = p_context_id AND g.component_id = p_component_id
    AND g.revoked_at IS NULL AND NOT (g.ta_id = ANY(v_desired));
  INSERT INTO public.s2_ta_component_grants(context_id, component_id, ta_id, granted_by)
  SELECT p_context_id, p_component_id, desired.ta_id, v_actor
  FROM unnest(v_desired) AS desired(ta_id)
  WHERE NOT EXISTS (SELECT 1 FROM public.s2_ta_component_grants g
    WHERE g.context_id = p_context_id AND g.component_id = p_component_id
      AND g.ta_id = desired.ta_id AND g.revoked_at IS NULL);
END;
$$;

CREATE FUNCTION public.save_s2_grade_marks(
  p_context_id uuid, p_component_id uuid, p_entries jsonb)
RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_context public.s2_grading_contexts%ROWTYPE;
  v_component public.s2_grade_components%ROWTYPE;
  v_entry jsonb;
  v_attempt_id uuid;
  v_mark numeric;
  v_mark_id uuid;
  v_result_id uuid;
  v_previous numeric;
  v_changed integer := 0;
  v_has_previous boolean;
  v_seen_attempts uuid[] := ARRAY[]::uuid[];
BEGIN
  SELECT gc.* INTO STRICT v_context FROM public.s2_grading_contexts gc
  WHERE gc.id = p_context_id FOR UPDATE;
  SELECT c.* INTO STRICT v_component FROM public.s2_grade_components c
  JOIN public.s2_grade_structures s ON s.id = c.structure_id AND s.is_current
  WHERE c.id = p_component_id AND c.context_id = p_context_id FOR UPDATE OF c;
  IF NOT private.s2_can_edit_grade_component(p_context_id, p_component_id, v_actor) THEN
    RAISE EXCEPTION 'you do not have access to this grade component'
      USING ERRCODE = '42501';
  END IF;
  IF v_context.workflow_state NOT IN ('DRAFT', 'RETURNED') THEN
    RAISE EXCEPTION 'grading is locked in the current workflow state'
      USING ERRCODE = '55000';
  END IF;
  IF jsonb_typeof(p_entries) IS DISTINCT FROM 'array' OR jsonb_array_length(p_entries) < 1
      OR jsonb_array_length(p_entries) > 500 THEN
    RAISE EXCEPTION 'grade batch must contain between 1 and 500 student entries'
      USING ERRCODE = '22023';
  END IF;
  FOR v_entry IN SELECT value FROM jsonb_array_elements(p_entries)
  LOOP
    IF jsonb_typeof(v_entry->'attempt_id') <> 'string'
        OR NOT (v_entry ? 'mark') THEN
      RAISE EXCEPTION 'each grade entry requires an attempt_id and mark value'
        USING ERRCODE = '22023';
    END IF;
    BEGIN
      v_attempt_id := (v_entry->>'attempt_id')::uuid;
    EXCEPTION WHEN invalid_text_representation THEN
      RAISE EXCEPTION 'academic attempt identifier is invalid' USING ERRCODE = '22023';
    END;
    IF v_attempt_id = ANY(v_seen_attempts) THEN
      RAISE EXCEPTION 'a grade batch cannot contain the same academic attempt twice'
        USING ERRCODE = '22023';
    END IF;
    v_seen_attempts := array_append(v_seen_attempts, v_attempt_id);
    PERFORM private.s2_validate_grade_component(p_context_id, p_component_id, v_attempt_id);
    IF jsonb_typeof(v_entry->'mark') = 'null' THEN
      v_mark := NULL;
    ELSIF jsonb_typeof(v_entry->'mark') IN ('number', 'string') THEN
      v_mark := (v_entry->>'mark')::numeric;
      IF scale(v_mark) > 2 THEN
        RAISE EXCEPTION 'only two decimal places are allowed' USING ERRCODE = '22023';
      END IF;
      IF v_mark < 0 OR v_mark > v_component.maximum_marks THEN
        RAISE EXCEPTION 'mark must be between 0 and the component maximum'
          USING ERRCODE = '23514';
      END IF;
      IF v_component.component_kind = 'FINAL_EXAM'
          AND private.s2_has_active_absence(p_context_id, v_attempt_id, p_component_id) THEN
        RAISE EXCEPTION 'clear the active final-exam absence event before entering a numeric mark'
          USING ERRCODE = '23514';
      END IF;
    ELSE
      RAISE EXCEPTION 'mark must be an exact numeric value or null' USING ERRCODE = '22023';
    END IF;

    INSERT INTO public.s2_grade_results(attempt_id, context_id, course_id,
      semester_id, policy_version_id, created_by)
    VALUES (v_attempt_id, p_context_id, v_context.course_id,
      v_context.semester_id, v_context.policy_version_id, v_actor)
    ON CONFLICT (attempt_id) DO NOTHING;
    SELECT r.id INTO STRICT v_result_id FROM public.s2_grade_results r
    WHERE r.attempt_id = v_attempt_id AND r.context_id = p_context_id;

    SELECT m.id, m.mark INTO v_mark_id, v_previous
    FROM public.s2_grade_component_marks m
    WHERE m.attempt_id = v_attempt_id AND m.component_id = p_component_id
    FOR UPDATE;
    v_has_previous := FOUND;
    IF v_has_previous AND v_previous IS NOT DISTINCT FROM v_mark THEN
      CONTINUE;
    END IF;
    IF v_has_previous THEN
      UPDATE public.s2_grade_component_marks
      SET mark = v_mark, updated_by = v_actor, updated_at = pg_catalog.now()
      WHERE id = v_mark_id;
    ELSE
      INSERT INTO public.s2_grade_component_marks(
        result_id, attempt_id, context_id, component_id, mark, created_by, updated_by)
      VALUES (v_result_id, v_attempt_id, p_context_id, p_component_id,
        v_mark, v_actor, v_actor)
      RETURNING id INTO v_mark_id;
    END IF;
    INSERT INTO public.s2_grade_mark_events(
      mark_id, context_id, attempt_id, component_id, previous_mark, new_mark, changed_by)
    VALUES (v_mark_id, p_context_id, v_attempt_id, p_component_id,
      CASE WHEN v_has_previous THEN v_previous ELSE NULL END, v_mark, v_actor);
    v_changed := v_changed + 1;
  END LOOP;
  RETURN v_changed;
END;
$$;

CREATE FUNCTION public.record_s2_final_exam_absence(
  p_context_id uuid, p_attempt_id uuid, p_component_id uuid)
RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_context public.s2_grading_contexts%ROWTYPE;
  v_component public.s2_grade_components%ROWTYPE;
  v_event_id uuid;
BEGIN
  SELECT gc.* INTO STRICT v_context FROM public.s2_grading_contexts gc
  WHERE gc.id = p_context_id FOR UPDATE;
  IF NOT private.s2_is_grade_lead(p_context_id, v_actor) THEN
    RAISE EXCEPTION 'only the authorized Lead Professor may record final-exam absence'
      USING ERRCODE = '42501';
  END IF;
  IF v_context.workflow_state NOT IN ('DRAFT', 'RETURNED') THEN
    RAISE EXCEPTION 'final-exam absence is locked in the current workflow state'
      USING ERRCODE = '55000';
  END IF;
  SELECT c.* INTO STRICT v_component FROM public.s2_grade_components c
  JOIN public.s2_grade_structures s ON s.id = c.structure_id AND s.is_current
  WHERE c.id = p_component_id AND c.context_id = p_context_id FOR UPDATE OF c;
  IF v_component.component_kind <> 'FINAL_EXAM' THEN
    RAISE EXCEPTION 'absence events apply only to the typed final-exam component'
      USING ERRCODE = '23514';
  END IF;
  PERFORM private.s2_validate_grade_component(p_context_id, p_component_id, p_attempt_id);
  IF EXISTS (SELECT 1 FROM public.s2_grade_component_marks m
    WHERE m.attempt_id = p_attempt_id AND m.component_id = p_component_id AND m.mark IS NOT NULL) THEN
    RAISE EXCEPTION 'clear the numeric final-exam mark before recording an absence event'
      USING ERRCODE = '23514';
  END IF;
  IF private.s2_has_active_absence(p_context_id, p_attempt_id, p_component_id) THEN
    RAISE EXCEPTION 'an active final-exam absence event already exists'
      USING ERRCODE = '23505';
  END IF;
  INSERT INTO public.s2_grade_results(attempt_id, context_id, course_id,
    semester_id, policy_version_id, created_by)
  VALUES (p_attempt_id, p_context_id, v_context.course_id,
    v_context.semester_id, v_context.policy_version_id, v_actor)
  ON CONFLICT (attempt_id) DO NOTHING;
  INSERT INTO public.s2_grade_absence_events(
    context_id, attempt_id, component_id, action, changed_by)
  VALUES (p_context_id, p_attempt_id, p_component_id, 'RECORDED', v_actor)
  RETURNING id INTO v_event_id;
  RETURN v_event_id;
END;
$$;

CREATE FUNCTION public.save_s2_grade_mark_batch(p_context_id uuid, p_entries jsonb)
RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_entry jsonb;
  v_component_id uuid;
  v_seen text[] := ARRAY[]::text[];
  v_changed integer := 0;
  v_component record;
  v_group jsonb;
BEGIN
  IF jsonb_typeof(p_entries) IS DISTINCT FROM 'array'
      OR jsonb_array_length(p_entries) < 1 OR jsonb_array_length(p_entries) > 500 THEN
    RAISE EXCEPTION 'grade batch must contain between 1 and 500 entries'
      USING ERRCODE = '22023';
  END IF;
  FOR v_entry IN SELECT value FROM jsonb_array_elements(p_entries)
  LOOP
    IF jsonb_typeof(v_entry->'attempt_id') IS DISTINCT FROM 'string'
        OR jsonb_typeof(v_entry->'component_id') IS DISTINCT FROM 'string'
        OR NOT (v_entry ? 'mark') THEN
      RAISE EXCEPTION 'each grade entry requires attempt_id, component_id, and mark'
        USING ERRCODE = '22023';
    END IF;
    BEGIN
      v_component_id := (v_entry->>'component_id')::uuid;
      IF (v_entry->>'attempt_id')::uuid IS NULL THEN RAISE invalid_text_representation; END IF;
    EXCEPTION WHEN invalid_text_representation THEN
      RAISE EXCEPTION 'grade entry identifier is invalid' USING ERRCODE = '22023';
    END;
    IF ((v_entry->>'attempt_id') || '/' || v_component_id::text) = ANY(v_seen) THEN
      RAISE EXCEPTION 'a grade batch cannot contain the same attempt/component twice'
        USING ERRCODE = '22023';
    END IF;
    v_seen := array_append(v_seen, (v_entry->>'attempt_id') || '/' || v_component_id::text);
  END LOOP;
  FOR v_component IN
    SELECT DISTINCT (entry->>'component_id')::uuid AS component_id
    FROM jsonb_array_elements(p_entries) AS rows(entry)
  LOOP
    SELECT jsonb_agg(jsonb_build_object(
      'attempt_id', entry->>'attempt_id', 'mark', entry->'mark')) INTO v_group
    FROM jsonb_array_elements(p_entries) AS rows(entry)
    WHERE (entry->>'component_id')::uuid = v_component.component_id;
    v_changed := v_changed + public.save_s2_grade_marks(
      p_context_id, v_component.component_id, v_group);
  END LOOP;
  RETURN v_changed;
END;
$$;

CREATE FUNCTION public.clear_s2_final_exam_absence(
  p_context_id uuid, p_attempt_id uuid, p_component_id uuid)
RETURNS boolean
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_context public.s2_grading_contexts%ROWTYPE;
  v_component public.s2_grade_components%ROWTYPE;
  v_event_id uuid;
BEGIN
  SELECT gc.* INTO STRICT v_context FROM public.s2_grading_contexts gc
  WHERE gc.id = p_context_id FOR UPDATE;
  IF NOT private.s2_is_grade_lead(p_context_id, v_actor) THEN
    RAISE EXCEPTION 'only the authorized Lead Professor may clear final-exam absence'
      USING ERRCODE = '42501';
  END IF;
  IF v_context.workflow_state NOT IN ('DRAFT', 'RETURNED') THEN
    RAISE EXCEPTION 'final-exam absence is locked in the current workflow state'
      USING ERRCODE = '55000';
  END IF;
  PERFORM private.s2_validate_grade_component(p_context_id, p_component_id, p_attempt_id);
  SELECT c.* INTO STRICT v_component FROM public.s2_grade_components c
  WHERE c.id = p_component_id AND c.context_id = p_context_id FOR UPDATE;
  IF v_component.component_kind <> 'FINAL_EXAM' THEN
    RAISE EXCEPTION 'absence events apply only to the typed final-exam component'
      USING ERRCODE = '23514';
  END IF;
  SELECT recorded.id INTO v_event_id
  FROM public.s2_grade_absence_events recorded
  WHERE recorded.context_id = p_context_id AND recorded.attempt_id = p_attempt_id
    AND recorded.component_id = p_component_id AND recorded.action = 'RECORDED'
    AND NOT EXISTS (SELECT 1 FROM public.s2_grade_absence_events cleared
      WHERE cleared.action = 'CLEARED' AND cleared.absence_event_id = recorded.id)
  ORDER BY recorded.changed_at DESC LIMIT 1 FOR UPDATE;
  IF v_event_id IS NULL THEN RETURN false; END IF;
  INSERT INTO public.s2_grade_absence_events(
    context_id, attempt_id, component_id, action, absence_event_id, changed_by)
  VALUES (p_context_id, p_attempt_id, p_component_id, 'CLEARED', v_event_id, v_actor);
  RETURN true;
END;
$$;

CREATE FUNCTION private.s2_grade_context_preview(p_context_id uuid)
RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_context public.s2_grading_contexts%ROWTYPE;
  v_attempt record;
  v_components integer;
  v_missing integer;
  v_total numeric;
  v_final_mark numeric;
  v_final_max numeric;
  v_final_below boolean;
  v_abs boolean;
  v_code text;
  v_status text;
  v_rows jsonb := '[]'::jsonb;
BEGIN
  SELECT gc.* INTO STRICT v_context FROM public.s2_grading_contexts gc
  WHERE gc.id = p_context_id;
  SELECT count(*)::integer INTO v_components
  FROM public.s2_grade_components c
  JOIN public.s2_grade_structures s ON s.id = c.structure_id AND s.is_current
  WHERE c.context_id = p_context_id;

  FOR v_attempt IN
    SELECT a.id AS attempt_id, a.student_id
    FROM public.s2_academic_attempts a
    WHERE a.course_id = v_context.course_id AND a.semester_id = v_context.semester_id
    ORDER BY a.student_id
  LOOP
    SELECT count(*) FILTER (WHERE m.mark IS NULL
      AND NOT (c.component_kind = 'FINAL_EXAM'
        AND private.s2_has_active_absence(p_context_id, v_attempt.attempt_id, c.id)))::integer,
      coalesce(sum(m.mark), 0),
      max(m.mark) FILTER (WHERE c.component_kind = 'FINAL_EXAM'),
      max(c.maximum_marks) FILTER (WHERE c.component_kind = 'FINAL_EXAM'),
      bool_or(c.component_kind = 'FINAL_EXAM'
        AND private.s2_has_active_absence(p_context_id, v_attempt.attempt_id, c.id))
    INTO v_missing, v_total, v_final_mark, v_final_max, v_abs
    FROM public.s2_grade_components c
    JOIN public.s2_grade_structures s ON s.id = c.structure_id AND s.is_current
    LEFT JOIN public.s2_grade_component_marks m
      ON m.attempt_id = v_attempt.attempt_id AND m.component_id = c.id
    WHERE c.context_id = p_context_id;
    v_abs := coalesce(v_abs, false);
    v_status := 'READY';
    v_code := NULL;
    IF v_components = 0 OR v_missing > 0 THEN
      v_status := 'INCOMPLETE';
    ELSIF v_abs THEN
      v_status := 'ABS';
      v_code := 'ABS';
      v_total := NULL;
    ELSE
      v_final_below := v_final_max IS NOT NULL AND v_final_mark IS NOT NULL
        AND v_final_mark < (SELECT pv.final_exam_minimum_ratio * v_final_max
          FROM public.s2_grading_contexts gc
          JOIN public.s2_grading_policy_versions pv ON pv.id = gc.policy_version_id
          WHERE gc.id = p_context_id);
      IF v_final_below AND v_total < 50 THEN
        v_status := 'RESULT_PRECEDENCE_REQUIRED';
      ELSIF v_final_below THEN
        v_status := 'FR';
        v_code := 'FR';
      ELSE
        SELECT b.grade_code INTO v_code
        FROM public.s2_grading_contexts gc
        JOIN public.s2_grading_policy_bands b ON b.policy_version_id = gc.policy_version_id
        WHERE gc.id = p_context_id AND v_total >= b.lower_score
          AND (v_total < b.upper_score OR (b.upper_inclusive AND v_total = b.upper_score))
        LIMIT 1;
      END IF;
    END IF;
    v_rows := v_rows || jsonb_build_array(jsonb_build_object(
      'attempt_id', v_attempt.attempt_id,
      'student_id', v_attempt.student_id,
      'status', v_status,
      'numeric_total', CASE WHEN v_total IS NULL THEN NULL ELSE v_total::text END,
      'result_code', v_code
    ));
  END LOOP;
  RETURN v_rows;
END;
$$;

CREATE FUNCTION public.get_s2_grading_workspace(p_context_id uuid)
RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_context public.s2_grading_contexts%ROWTYPE;
  v_is_lead boolean;
  v_is_professor boolean;
  v_has_ta_access boolean;
  v_components jsonb;
  v_students jsonb;
  v_ta_assignments jsonb := '[]'::jsonb;
  v_preview jsonb := '[]'::jsonb;
BEGIN
  SELECT gc.* INTO STRICT v_context FROM public.s2_grading_contexts gc
  WHERE gc.id = p_context_id;
  v_is_lead := private.s2_is_grade_lead(p_context_id, v_actor);
  v_is_professor := private.s2_is_active_user(v_actor)
    AND private.s2_user_has_permission(v_actor, 'grades.manage')
    AND private.s2_is_assigned_professor(v_context.course_id, v_context.semester_id, v_actor);
  v_has_ta_access := EXISTS (
    SELECT 1 FROM public.s2_ta_component_grants g
    WHERE g.context_id = p_context_id AND g.ta_id = v_actor AND g.revoked_at IS NULL
  ) AND private.s2_is_assigned_ta(v_context.course_id, v_context.semester_id, v_actor);
  IF NOT v_is_lead AND NOT v_is_professor AND NOT v_has_ta_access THEN
    RAISE EXCEPTION 'you do not have access to this grading context'
      USING ERRCODE = '42501';
  END IF;
  SELECT coalesce(jsonb_agg(jsonb_build_object(
      'id', c.id, 'key', c.component_key, 'label_en', c.label_en,
      'label_ar', c.label_ar, 'kind', c.component_kind::text,
      'maximum_marks', c.maximum_marks::text, 'display_order', c.display_order,
      'ta_grants', CASE WHEN v_is_lead THEN coalesce((
        SELECT jsonb_agg(jsonb_build_object('id', g.id, 'ta_id', g.ta_id,
          'name_en', p.full_name, 'name_ar', p.full_name_ar) ORDER BY p.full_name)
        FROM public.s2_ta_component_grants g
        JOIN public.profiles p ON p.id = g.ta_id
        WHERE g.context_id = p_context_id AND g.component_id = c.id AND g.revoked_at IS NULL
      ), '[]'::jsonb) ELSE '[]'::jsonb END)
      ORDER BY c.display_order, c.id), '[]'::jsonb)
  INTO v_components
  FROM public.s2_grade_components c
  JOIN public.s2_grade_structures s ON s.id = c.structure_id AND s.is_current
  WHERE c.context_id = p_context_id
    AND (v_is_lead OR v_is_professor OR EXISTS (SELECT 1 FROM public.s2_ta_component_grants g
      WHERE g.context_id = p_context_id AND g.component_id = c.id
        AND g.ta_id = v_actor AND g.revoked_at IS NULL));

  SELECT coalesce(jsonb_agg(jsonb_build_object(
      'attempt_id', a.id, 'student_id', a.student_id,
      'name_en', p.full_name, 'name_ar', p.full_name_ar,
      'marks', coalesce((SELECT jsonb_object_agg(m.component_id::text,
        CASE WHEN m.mark IS NULL THEN NULL ELSE m.mark::text END)
        FROM public.s2_grade_component_marks m
        WHERE m.attempt_id = a.id AND m.context_id = p_context_id
          AND m.component_id IN (SELECT (c.value->>'id')::uuid
            FROM jsonb_array_elements(v_components) c)), '{}'::jsonb),
      'final_exam_absent', CASE WHEN v_is_lead THEN EXISTS (
        SELECT 1 FROM public.s2_grade_components c
        WHERE c.context_id = p_context_id AND c.component_kind = 'FINAL_EXAM'
          AND private.s2_has_active_absence(p_context_id, a.id, c.id)
      ) ELSE false END
    ) ORDER BY p.full_name, a.id), '[]'::jsonb)
  INTO v_students
  FROM public.s2_academic_attempts a
  JOIN public.profiles p ON p.id = a.student_id
  WHERE a.course_id = v_context.course_id AND a.semester_id = v_context.semester_id;

  IF v_is_lead THEN
    SELECT coalesce(jsonb_agg(jsonb_build_object(
        'ta_id', assignments.ta_id, 'name_en', assignments.name_en,
        'name_ar', assignments.name_ar) ORDER BY assignments.name_en), '[]'::jsonb)
    INTO v_ta_assignments
    FROM (
      SELECT p.id AS ta_id, p.full_name AS name_en, p.full_name_ar AS name_ar
      FROM public.schedules s
      JOIN public.profiles p ON p.id = s.teaching_assistant_id
      WHERE s.course_id = v_context.course_id AND s.semester_id = v_context.semester_id
        AND s.teaching_assistant_id IS NOT NULL
      UNION
      SELECT p.id AS ta_id, p.full_name AS name_en, p.full_name_ar AS name_ar
      FROM public.s2_ta_component_grants g
      JOIN public.profiles p ON p.id = g.ta_id
      WHERE g.context_id = p_context_id AND g.revoked_at IS NULL
    ) assignments;
    v_preview := private.s2_grade_context_preview(p_context_id);
  END IF;
  RETURN jsonb_build_object(
    'context_id', v_context.id,
    'course_id', v_context.course_id,
    'semester_id', v_context.semester_id,
    'policy_version_id', v_context.policy_version_id,
    'workflow_state', v_context.workflow_state::text,
    'is_lead', v_is_lead,
    'is_professor', v_is_professor,
    'ta_assignments', v_ta_assignments,
    'components', v_components,
    'students', v_students,
    'preview', v_preview
  );
END;
$$;

CREATE FUNCTION public.submit_s2_grading_context(p_context_id uuid)
RETURNS void
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_context public.s2_grading_contexts%ROWTYPE;
  v_structure_id uuid;
BEGIN
  SELECT gc.* INTO STRICT v_context FROM public.s2_grading_contexts gc
  WHERE gc.id = p_context_id FOR UPDATE;
  IF NOT private.s2_is_grade_lead(p_context_id, v_actor) THEN
    RAISE EXCEPTION 'only the authorized Lead Professor may submit grading'
      USING ERRCODE = '42501';
  END IF;
  IF v_context.workflow_state NOT IN ('DRAFT', 'RETURNED') THEN
    RAISE EXCEPTION 'grading context is not editable and cannot be submitted'
      USING ERRCODE = '55000';
  END IF;
  SELECT s.id INTO STRICT v_structure_id FROM public.s2_grade_structures s
  WHERE s.context_id = p_context_id AND s.is_current FOR UPDATE;
  PERFORM public.validate_s2_grade_structure(p_context_id, v_structure_id);
  IF EXISTS (
    SELECT 1 FROM public.s2_grade_components c
    JOIN public.s2_grade_structures s ON s.id = c.structure_id AND s.is_current
    JOIN public.s2_academic_attempts a
      ON a.course_id = v_context.course_id AND a.semester_id = v_context.semester_id
    LEFT JOIN public.s2_grade_component_marks m
      ON m.attempt_id = a.id AND m.component_id = c.id
    WHERE c.context_id = p_context_id
      AND (m.mark IS NULL AND NOT (c.component_kind = 'FINAL_EXAM'
           AND private.s2_has_active_absence(p_context_id, a.id, c.id))
        OR m.mark > c.maximum_marks
        OR (c.component_kind = 'FINAL_EXAM' AND m.mark IS NOT NULL
           AND private.s2_has_active_absence(p_context_id, a.id, c.id)))
  ) THEN
    RAISE EXCEPTION 'every student must have a valid mark for each component; final exam absence must be explicit'
      USING ERRCODE = '23514';
  END IF;
  IF EXISTS (SELECT 1 FROM public.s2_academic_attempts a
    WHERE a.course_id = v_context.course_id AND a.semester_id = v_context.semester_id
      AND a.grading_policy_version_id IS DISTINCT FROM v_context.policy_version_id) THEN
    RAISE EXCEPTION 'an academic attempt is not pinned to this grading policy'
      USING ERRCODE = '23514';
  END IF;
  INSERT INTO public.s2_grade_results(attempt_id, context_id, course_id,
    semester_id, policy_version_id, created_by)
  SELECT a.id, p_context_id, v_context.course_id, v_context.semester_id,
    v_context.policy_version_id, v_actor
  FROM public.s2_academic_attempts a
  WHERE a.course_id = v_context.course_id AND a.semester_id = v_context.semester_id
  ON CONFLICT (attempt_id) DO NOTHING;

  UPDATE public.s2_grading_contexts
  SET workflow_state = 'SUBMITTED', submitted_by = v_actor, submitted_at = pg_catalog.now()
  WHERE id = p_context_id;
  INSERT INTO public.s2_grade_workflow_events(
    context_id, event_kind, from_state, changed_by)
  VALUES (p_context_id,
    CASE WHEN v_context.workflow_state = 'RETURNED' THEN 'RESUBMITTED' ELSE 'SUBMITTED' END,
    v_context.workflow_state, v_actor);
END;
$$;

ALTER TABLE public.s2_grade_component_marks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grade_component_marks FORCE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grade_mark_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grade_mark_events FORCE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grade_component_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grade_component_events FORCE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grade_absence_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grade_absence_events FORCE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grade_workflow_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grade_workflow_events FORCE ROW LEVEL SECURITY;

REVOKE ALL ON public.s2_grade_component_marks, public.s2_grade_mark_events,
  public.s2_grade_component_events, public.s2_grade_absence_events,
  public.s2_grade_workflow_events FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION private.s2_has_active_absence(uuid,uuid,uuid),
  private.s2_is_grade_lead(uuid,uuid),
  private.s2_can_edit_grade_component(uuid,uuid,uuid),
  private.s2_validate_grade_component(uuid,uuid,uuid),
  private.s2_grade_context_preview(uuid),
  private.s2_reject_grade_event_mutation()
FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.create_s2_grade_component(uuid,text,text,text,public.s2_grade_component_kind,numeric,integer),
  public.update_s2_grade_component(uuid,uuid,text,text,text,public.s2_grade_component_kind,numeric,integer),
  public.delete_s2_grade_component(uuid,uuid),
  public.set_s2_grade_component_ta_grants(uuid,uuid,uuid[]),
  public.save_s2_grade_marks(uuid,uuid,jsonb),
  public.save_s2_grade_mark_batch(uuid,jsonb),
  public.record_s2_final_exam_absence(uuid,uuid,uuid),
  public.clear_s2_final_exam_absence(uuid,uuid,uuid),
  public.get_s2_grading_workspace(uuid),
  public.submit_s2_grading_context(uuid)
FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_s2_grade_component(uuid,text,text,text,public.s2_grade_component_kind,numeric,integer),
  public.update_s2_grade_component(uuid,uuid,text,text,text,public.s2_grade_component_kind,numeric,integer),
  public.delete_s2_grade_component(uuid,uuid),
  public.set_s2_grade_component_ta_grants(uuid,uuid,uuid[]),
  public.save_s2_grade_marks(uuid,uuid,jsonb),
  public.save_s2_grade_mark_batch(uuid,jsonb),
  public.record_s2_final_exam_absence(uuid,uuid,uuid),
  public.clear_s2_final_exam_absence(uuid,uuid,uuid),
  public.get_s2_grading_workspace(uuid),
  public.submit_s2_grading_context(uuid)
TO authenticated;
