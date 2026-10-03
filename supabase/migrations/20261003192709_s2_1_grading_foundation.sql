-- S2-1: additive, server-authoritative grading foundation.
-- S2-2/3/4/5/6 workflows, GPA and Action Plans are intentionally not implemented.

CREATE SCHEMA private;
REVOKE ALL ON SCHEMA private FROM PUBLIC, anon, authenticated;

CREATE TYPE public.s2_grade_workflow_state AS ENUM
  ('DRAFT', 'SUBMITTED', 'RETURNED', 'PUBLISHED');
CREATE TYPE public.s2_grade_component_kind AS ENUM
  ('STANDARD', 'FINAL_EXAM');

CREATE TABLE public.s2_grading_policy_scopes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid REFERENCES public.colleges(id) ON DELETE RESTRICT,
  active_version_id uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (college_id)
);
CREATE UNIQUE INDEX s2_grading_policy_one_global_scope
  ON public.s2_grading_policy_scopes ((college_id IS NULL))
  WHERE college_id IS NULL;

CREATE TABLE public.s2_grading_policy_versions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  scope_id uuid NOT NULL REFERENCES public.s2_grading_policy_scopes(id) ON DELETE RESTRICT,
  version_number integer NOT NULL CHECK (version_number > 0),
  final_exam_minimum_ratio numeric NOT NULL
    CHECK (final_exam_minimum_ratio >= 0 AND final_exam_minimum_ratio <= 1),
  created_by uuid REFERENCES public.profiles(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (scope_id, version_number),
  UNIQUE (id, scope_id)
);
ALTER TABLE public.s2_grading_policy_scopes
  ADD CONSTRAINT s2_grading_policy_active_version_scope_fkey
  FOREIGN KEY (active_version_id, id)
  REFERENCES public.s2_grading_policy_versions(id, scope_id)
  ON DELETE RESTRICT DEFERRABLE INITIALLY DEFERRED;

CREATE TABLE public.s2_grading_policy_bands (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  policy_version_id uuid NOT NULL
    REFERENCES public.s2_grading_policy_versions(id) ON DELETE RESTRICT,
  grade_code text NOT NULL CHECK (grade_code IN
    ('A+', 'A', 'A-', 'B+', 'B', 'B-', 'C+', 'C', 'C-', 'D+', 'D', 'D-', 'F')),
  lower_score numeric NOT NULL CHECK (lower_score >= 0 AND lower_score < 100),
  upper_score numeric NOT NULL CHECK (upper_score > 0 AND upper_score <= 100),
  upper_inclusive boolean NOT NULL DEFAULT false,
  gpa_points numeric(3,2) NOT NULL CHECK (gpa_points BETWEEN 0 AND 4),
  CHECK (lower_score < upper_score),
  UNIQUE (policy_version_id, grade_code)
);
CREATE INDEX s2_grading_policy_bands_version_idx
  ON public.s2_grading_policy_bands(policy_version_id, lower_score);

CREATE TABLE public.s2_grading_policy_special_results (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  policy_version_id uuid NOT NULL
    REFERENCES public.s2_grading_policy_versions(id) ON DELETE RESTRICT,
  result_code text NOT NULL CHECK (result_code IN ('FR', 'ABS')),
  gpa_points numeric(3,2) NOT NULL CHECK (gpa_points = 0),
  UNIQUE (policy_version_id, result_code)
);
CREATE INDEX s2_grading_policy_special_results_version_idx
  ON public.s2_grading_policy_special_results(policy_version_id);

CREATE TABLE public.s2_grading_policy_term_pins (
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE RESTRICT,
  semester_id uuid NOT NULL REFERENCES public.semesters(id) ON DELETE RESTRICT,
  policy_scope_id uuid NOT NULL REFERENCES public.s2_grading_policy_scopes(id) ON DELETE RESTRICT,
  policy_version_id uuid NOT NULL,
  resolution_source text NOT NULL
    CHECK (resolution_source IN ('COLLEGE_OVERRIDE', 'UNIVERSITY_GLOBAL')),
  pinned_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  pinned_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (college_id, semester_id),
  UNIQUE (college_id, semester_id, policy_version_id),
  FOREIGN KEY (policy_version_id, policy_scope_id)
    REFERENCES public.s2_grading_policy_versions(id, scope_id) ON DELETE RESTRICT
);
CREATE INDEX s2_grading_policy_term_pins_version_idx
  ON public.s2_grading_policy_term_pins(policy_version_id);

CREATE TABLE public.s2_grading_contexts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  course_id uuid NOT NULL REFERENCES public.courses(id) ON DELETE RESTRICT,
  semester_id uuid NOT NULL REFERENCES public.semesters(id) ON DELETE RESTRICT,
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE RESTRICT,
  policy_version_id uuid NOT NULL,
  lead_professor_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  workflow_state public.s2_grade_workflow_state NOT NULL DEFAULT 'DRAFT',
  created_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (course_id, semester_id),
  UNIQUE (id, course_id, semester_id),
  UNIQUE (id, policy_version_id),
  FOREIGN KEY (college_id, semester_id, policy_version_id)
    REFERENCES public.s2_grading_policy_term_pins(college_id, semester_id, policy_version_id)
    ON DELETE RESTRICT
);
CREATE INDEX s2_grading_contexts_college_term_idx
  ON public.s2_grading_contexts(college_id, semester_id);
CREATE INDEX s2_grading_contexts_policy_idx
  ON public.s2_grading_contexts(policy_version_id);
CREATE INDEX s2_grading_contexts_lead_idx
  ON public.s2_grading_contexts(lead_professor_id, semester_id);

CREATE TABLE public.s2_grading_context_lead_events (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  context_id uuid NOT NULL REFERENCES public.s2_grading_contexts(id) ON DELETE RESTRICT,
  previous_lead_id uuid REFERENCES public.profiles(id) ON DELETE RESTRICT,
  new_lead_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  changed_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  changed_at timestamptz NOT NULL DEFAULT now(),
  CHECK (previous_lead_id IS DISTINCT FROM new_lead_id)
);
CREATE INDEX s2_grading_context_lead_events_context_idx
  ON public.s2_grading_context_lead_events(context_id, changed_at);

CREATE TABLE public.s2_grade_structures (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  context_id uuid NOT NULL REFERENCES public.s2_grading_contexts(id) ON DELETE RESTRICT,
  version_number integer NOT NULL CHECK (version_number > 0),
  is_current boolean NOT NULL DEFAULT true,
  created_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (context_id, version_number),
  UNIQUE (id, context_id)
);
CREATE UNIQUE INDEX s2_grade_structures_one_current
  ON public.s2_grade_structures(context_id) WHERE is_current;

CREATE TABLE public.s2_grade_components (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  context_id uuid NOT NULL,
  structure_id uuid NOT NULL,
  component_key text NOT NULL CHECK (btrim(component_key) <> ''),
  label_en text NOT NULL CHECK (btrim(label_en) <> ''),
  label_ar text NOT NULL CHECK (btrim(label_ar) <> ''),
  component_kind public.s2_grade_component_kind NOT NULL DEFAULT 'STANDARD',
  maximum_marks numeric NOT NULL CHECK (maximum_marks > 0 AND maximum_marks <= 100),
  display_order integer NOT NULL CHECK (display_order >= 0),
  created_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (structure_id, context_id)
    REFERENCES public.s2_grade_structures(id, context_id) ON DELETE RESTRICT,
  UNIQUE (structure_id, component_key),
  UNIQUE (id, context_id)
);
CREATE INDEX s2_grade_components_context_order_idx
  ON public.s2_grade_components(context_id, structure_id, display_order);
CREATE UNIQUE INDEX s2_grade_components_one_final_per_structure
  ON public.s2_grade_components(structure_id)
  WHERE component_kind = 'FINAL_EXAM';

CREATE TABLE public.s2_ta_component_grants (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  context_id uuid NOT NULL,
  component_id uuid NOT NULL,
  ta_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  granted_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  granted_at timestamptz NOT NULL DEFAULT now(),
  revoked_by uuid REFERENCES public.profiles(id) ON DELETE RESTRICT,
  revoked_at timestamptz,
  FOREIGN KEY (component_id, context_id)
    REFERENCES public.s2_grade_components(id, context_id) ON DELETE RESTRICT,
  CHECK ((revoked_at IS NULL) = (revoked_by IS NULL))
);
CREATE UNIQUE INDEX s2_ta_component_grants_one_active
  ON public.s2_ta_component_grants(context_id, ta_id, component_id)
  WHERE revoked_at IS NULL;
CREATE INDEX s2_ta_component_grants_ta_active_idx
  ON public.s2_ta_component_grants(ta_id, context_id, component_id)
  WHERE revoked_at IS NULL;

CREATE TABLE public.s2_academic_attempts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  enrollment_id uuid NOT NULL UNIQUE REFERENCES public.enrollments(id) ON DELETE RESTRICT,
  student_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  course_id uuid NOT NULL REFERENCES public.courses(id) ON DELETE RESTRICT,
  semester_id uuid NOT NULL REFERENCES public.semesters(id) ON DELETE RESTRICT,
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE RESTRICT,
  course_code_snapshot text NOT NULL,
  course_name_en_snapshot text NOT NULL,
  course_name_ar_snapshot text NOT NULL,
  credit_hours_snapshot integer NOT NULL CHECK (credit_hours_snapshot BETWEEN 1 AND 12),
  semester_code_snapshot text NOT NULL,
  semester_name_en_snapshot text NOT NULL,
  semester_name_ar_snapshot text NOT NULL,
  academic_year_snapshot text NOT NULL,
  course_section_id_snapshot uuid,
  course_sub_section_id_snapshot uuid,
  registration_group_id_snapshot uuid,
  registration_section_id_snapshot uuid,
  section_name_snapshot text,
  sub_section_name_snapshot text,
  grading_policy_version_id uuid
    REFERENCES public.s2_grading_policy_versions(id) ON DELETE RESTRICT,
  snapshot_source text NOT NULL
    CHECK (snapshot_source IN ('APPROVED_ENROLLMENT', 'LEGACY_CATALOG_BACKFILL')),
  snapshotted_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (id, course_id, semester_id),
  UNIQUE (id, grading_policy_version_id)
);
CREATE INDEX s2_academic_attempts_student_term_idx
  ON public.s2_academic_attempts(student_id, semester_id, course_id);
CREATE INDEX s2_academic_attempts_course_term_idx
  ON public.s2_academic_attempts(course_id, semester_id, student_id);
CREATE INDEX s2_academic_attempts_college_term_idx
  ON public.s2_academic_attempts(college_id, semester_id);

CREATE TABLE public.s2_grade_results (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  attempt_id uuid NOT NULL UNIQUE,
  context_id uuid NOT NULL,
  course_id uuid NOT NULL,
  semester_id uuid NOT NULL,
  policy_version_id uuid NOT NULL,
  created_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (attempt_id, course_id, semester_id)
    REFERENCES public.s2_academic_attempts(id, course_id, semester_id) ON DELETE RESTRICT,
  FOREIGN KEY (context_id, course_id, semester_id)
    REFERENCES public.s2_grading_contexts(id, course_id, semester_id) ON DELETE RESTRICT,
  FOREIGN KEY (context_id, policy_version_id)
    REFERENCES public.s2_grading_contexts(id, policy_version_id) ON DELETE RESTRICT,
  FOREIGN KEY (attempt_id, policy_version_id)
    REFERENCES public.s2_academic_attempts(id, grading_policy_version_id) ON DELETE RESTRICT
);
CREATE INDEX s2_grade_results_context_idx
  ON public.s2_grade_results(context_id, attempt_id);

CREATE FUNCTION private.s2_is_active_user(p_user_id uuid)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.profiles p
    WHERE p.id = p_user_id AND p.is_active AND NOT p.is_banned AND p.deleted_at IS NULL
  );
$$;

CREATE FUNCTION private.s2_user_has_permission(p_user_id uuid, p_permission text)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT private.s2_is_active_user(p_user_id) AND EXISTS (
    SELECT 1
    FROM public.user_roles ur
    JOIN public.role_definitions rd ON rd.id = ur.role_id AND rd.is_active
    JOIN public.role_permissions rp ON rp.role_id = rd.id
    JOIN public.permissions p ON p.id = rp.permission_id AND p.code = p_permission
    WHERE ur.user_id = p_user_id AND ur.granted_at <= pg_catalog.now()
      AND (ur.expires_at IS NULL OR ur.expires_at > pg_catalog.now())
  );
$$;

CREATE FUNCTION private.s2_is_assigned_professor(p_course_id uuid, p_semester_id uuid, p_user_id uuid)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.schedules s
    WHERE s.course_id = p_course_id AND s.semester_id = p_semester_id
      AND s.professor_id = p_user_id
  ) AND private.s2_user_has_permission(p_user_id, 'grades.manage');
$$;

CREATE FUNCTION private.s2_is_assigned_ta(p_course_id uuid, p_semester_id uuid, p_user_id uuid)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.schedules s
    WHERE s.course_id = p_course_id AND s.semester_id = p_semester_id
      AND s.teaching_assistant_id = p_user_id
  ) AND private.s2_user_has_permission(p_user_id, 'attendance.manage');
$$;

CREATE FUNCTION private.s2_validate_policy_version(p_version_id uuid)
RETURNS void
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_count integer;
  v_special integer;
  v_valid boolean;
BEGIN
  SELECT count(*) INTO v_count FROM public.s2_grading_policy_bands
  WHERE policy_version_id = p_version_id;
  SELECT count(*) INTO v_special FROM public.s2_grading_policy_special_results
  WHERE policy_version_id = p_version_id;

  IF v_count <> 13 OR v_special <> 2 THEN
    RAISE EXCEPTION 'grading policy requires all 13 numeric bands and FR/ABS special results'
      USING ERRCODE = '23514';
  END IF;

  IF EXISTS (
    SELECT 1 FROM unnest(ARRAY['A+','A','A-','B+','B','B-','C+','C','C-','D+','D','D-','F']) AS expected(code)
    WHERE NOT EXISTS (SELECT 1 FROM public.s2_grading_policy_bands b
      WHERE b.policy_version_id = p_version_id AND b.grade_code = expected.code)
  ) OR EXISTS (
    SELECT 1 FROM unnest(ARRAY['FR','ABS']) AS expected(code)
    WHERE NOT EXISTS (SELECT 1 FROM public.s2_grading_policy_special_results r
      WHERE r.policy_version_id = p_version_id AND r.result_code = expected.code
        AND r.gpa_points = 0)
  ) THEN
    RAISE EXCEPTION 'grading policy has missing canonical result codes'
      USING ERRCODE = '23514';
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.s2_grading_policy_bands b
    WHERE b.policy_version_id = p_version_id AND
      ((b.grade_code = 'F' AND (b.lower_score <> 0 OR b.upper_score <> 50 OR b.upper_inclusive))
       OR (b.grade_code <> 'F' AND b.lower_score < 50)
       OR (b.upper_inclusive IS DISTINCT FROM (b.grade_code = 'A+')))
  ) THEN
    RAISE EXCEPTION 'F must cover [0,50), and only A+ may include its upper bound'
      USING ERRCODE = '23514';
  END IF;

  SELECT count(*) = 13
     AND min(lower_score) = 0
     AND max(upper_score) = 100
     AND bool_and(CASE WHEN grade_code = 'F' THEN gpa_points = 0 ELSE true END)
     AND bool_and(coalesce(previous_upper = lower_score, true))
     AND bool_and(CASE WHEN row_number = 13 THEN upper_inclusive ELSE NOT upper_inclusive END)
    INTO v_valid
  FROM (
    SELECT b.lower_score, b.upper_score, b.upper_inclusive, b.grade_code, b.gpa_points,
           pg_catalog.lag(b.upper_score) OVER (ORDER BY b.lower_score) AS previous_upper,
           pg_catalog.row_number() OVER (ORDER BY b.lower_score) AS row_number
    FROM public.s2_grading_policy_bands b WHERE b.policy_version_id = p_version_id
  ) bands;

  IF NOT coalesce(v_valid, false) THEN
    RAISE EXCEPTION 'numeric grade bands must be continuous from 0 through 100 without overlap or gaps'
      USING ERRCODE = '23514';
  END IF;
END;
$$;

CREATE FUNCTION private.s2_reject_immutable_policy_change()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  RAISE EXCEPTION 'grading policy versions and bands are immutable; create a new version'
    USING ERRCODE = '55000';
END;
$$;
CREATE TRIGGER s2_grading_policy_versions_immutable
  BEFORE UPDATE OR DELETE ON public.s2_grading_policy_versions
  FOR EACH ROW EXECUTE FUNCTION private.s2_reject_immutable_policy_change();
CREATE TRIGGER s2_grading_policy_bands_immutable
  BEFORE UPDATE OR DELETE ON public.s2_grading_policy_bands
  FOR EACH ROW EXECUTE FUNCTION private.s2_reject_immutable_policy_change();
CREATE TRIGGER s2_grading_policy_special_results_immutable
  BEFORE UPDATE OR DELETE ON public.s2_grading_policy_special_results
  FOR EACH ROW EXECUTE FUNCTION private.s2_reject_immutable_policy_change();

CREATE FUNCTION private.s2_reject_term_pin_change()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  RAISE EXCEPTION 'grading policy term pins are immutable'
    USING ERRCODE = '55000';
END;
$$;
CREATE TRIGGER s2_grading_policy_term_pins_immutable
  BEFORE UPDATE OR DELETE ON public.s2_grading_policy_term_pins
  FOR EACH ROW EXECUTE FUNCTION private.s2_reject_term_pin_change();

CREATE FUNCTION private.s2_reject_attempt_history_change()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'academic attempt snapshots cannot be deleted'
      USING ERRCODE = '55000';
  END IF;
  IF (to_jsonb(NEW) - 'grading_policy_version_id') IS DISTINCT FROM
     (to_jsonb(OLD) - 'grading_policy_version_id')
     OR OLD.grading_policy_version_id IS NOT NULL
        AND NEW.grading_policy_version_id IS DISTINCT FROM OLD.grading_policy_version_id
     OR OLD.grading_policy_version_id IS NULL
        AND NEW.grading_policy_version_id IS NULL THEN
    RAISE EXCEPTION 'academic attempt snapshots are immutable'
      USING ERRCODE = '55000';
  END IF;
  RETURN NEW;
END;
$$;
CREATE TRIGGER s2_academic_attempts_immutable
  BEFORE UPDATE OR DELETE ON public.s2_academic_attempts
  FOR EACH ROW EXECUTE FUNCTION private.s2_reject_attempt_history_change();

CREATE FUNCTION private.s2_reject_published_context_change()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  IF OLD.workflow_state = 'PUBLISHED' AND NEW IS DISTINCT FROM OLD THEN
    RAISE EXCEPTION 'published grading contexts are immutable in S2'
      USING ERRCODE = '55000';
  END IF;
  RETURN NEW;
END;
$$;
CREATE TRIGGER s2_grading_context_published_immutable
  BEFORE UPDATE ON public.s2_grading_contexts
  FOR EACH ROW EXECUTE FUNCTION private.s2_reject_published_context_change();

CREATE FUNCTION private.s2_reject_result_mutation()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  RAISE EXCEPTION 'S2 result identity rows cannot be updated or deleted'
    USING ERRCODE = '55000';
END;
$$;
CREATE TRIGGER s2_grade_results_immutable
  BEFORE UPDATE OR DELETE ON public.s2_grade_results
  FOR EACH ROW EXECUTE FUNCTION private.s2_reject_result_mutation();

CREATE FUNCTION private.s2_capture_approved_enrollment()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_course public.courses%ROWTYPE;
  v_term public.semesters%ROWTYPE;
  v_college_id uuid;
  v_registration public.student_course_registrations%ROWTYPE;
  v_student_registration public.student_registrations%ROWTYPE;
  v_policy_id uuid;
BEGIN
  IF NEW.status <> 'approved' OR NEW.semester_id IS NULL THEN
    RETURN NEW;
  END IF;

  SELECT c.* INTO STRICT v_course FROM public.courses c WHERE c.id = NEW.course_id;
  SELECT s.* INTO STRICT v_term FROM public.semesters s WHERE s.id = NEW.semester_id;
  SELECT d.college_id INTO STRICT v_college_id
  FROM public.departments d WHERE d.id = v_course.department_id;

  SELECT scr.* INTO v_registration
  FROM public.student_course_registrations scr
  WHERE scr.student_id = NEW.student_id AND scr.course_id = NEW.course_id
    AND scr.semester_id = NEW.semester_id
  ORDER BY scr.registered_at DESC LIMIT 1;
  SELECT sr.* INTO v_student_registration
  FROM public.student_registrations sr
  WHERE sr.student_id = NEW.student_id AND sr.semester_id = NEW.semester_id
  ORDER BY sr.registered_at DESC LIMIT 1;

  SELECT gc.policy_version_id INTO v_policy_id
  FROM public.s2_grading_contexts gc
  WHERE gc.course_id = NEW.course_id AND gc.semester_id = NEW.semester_id;

  INSERT INTO public.s2_academic_attempts (
    enrollment_id, student_id, course_id, semester_id, college_id,
    course_code_snapshot, course_name_en_snapshot, course_name_ar_snapshot,
    credit_hours_snapshot, semester_code_snapshot, semester_name_en_snapshot,
    semester_name_ar_snapshot, academic_year_snapshot,
    course_section_id_snapshot, course_sub_section_id_snapshot,
    registration_group_id_snapshot, registration_section_id_snapshot,
    section_name_snapshot, sub_section_name_snapshot,
    grading_policy_version_id, snapshot_source
  ) VALUES (
    NEW.id, NEW.student_id, NEW.course_id, NEW.semester_id, v_college_id,
    v_course.code, v_course.name_en, v_course.name_ar, v_course.credit_hours,
    v_term.code, v_term.name_en, v_term.name_ar, v_term.academic_year,
    v_registration.course_section_id, v_registration.course_sub_section_id,
    v_student_registration.registration_group_id, v_student_registration.registration_section_id,
    v_registration.section_name, v_registration.sub_section_name,
    v_policy_id, CASE WHEN TG_OP = 'INSERT' THEN 'APPROVED_ENROLLMENT' ELSE 'APPROVED_ENROLLMENT' END
  ) ON CONFLICT (enrollment_id) DO NOTHING;

  IF EXISTS (SELECT 1 FROM public.s2_academic_attempts a
    WHERE a.enrollment_id = NEW.id AND
      (a.student_id, a.course_id, a.semester_id) IS DISTINCT FROM
      (NEW.student_id, NEW.course_id, NEW.semester_id)) THEN
    RAISE EXCEPTION 'approved enrollment identity cannot change after S2 attempt snapshot'
      USING ERRCODE = '55000';
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER s2_capture_approved_enrollment
  AFTER INSERT OR UPDATE OF status, semester_id, course_id, student_id
  ON public.enrollments FOR EACH ROW
  EXECUTE FUNCTION private.s2_capture_approved_enrollment();

-- Backfill only rows with a canonical term ID. Legacy string-only rows remain
-- outside S2 until they can be mapped without guessing.
INSERT INTO public.s2_academic_attempts (
  enrollment_id, student_id, course_id, semester_id, college_id,
  course_code_snapshot, course_name_en_snapshot, course_name_ar_snapshot,
  credit_hours_snapshot, semester_code_snapshot, semester_name_en_snapshot,
  semester_name_ar_snapshot, academic_year_snapshot,
  course_section_id_snapshot, course_sub_section_id_snapshot,
  registration_group_id_snapshot, registration_section_id_snapshot,
  section_name_snapshot, sub_section_name_snapshot, snapshot_source
)
SELECT e.id, e.student_id, e.course_id, e.semester_id, d.college_id,
       c.code, c.name_en, c.name_ar, c.credit_hours,
       s.code, s.name_en, s.name_ar, s.academic_year,
       scr.course_section_id, scr.course_sub_section_id,
       sr.registration_group_id, sr.registration_section_id,
       scr.section_name, scr.sub_section_name, 'LEGACY_CATALOG_BACKFILL'
FROM public.enrollments e
JOIN public.courses c ON c.id = e.course_id
JOIN public.departments d ON d.id = c.department_id
JOIN public.semesters s ON s.id = e.semester_id
LEFT JOIN LATERAL (
  SELECT r.course_section_id, r.course_sub_section_id, r.section_name, r.sub_section_name
  FROM public.student_course_registrations r
  WHERE r.student_id = e.student_id AND r.course_id = e.course_id
    AND r.semester_id = e.semester_id
  ORDER BY r.registered_at DESC LIMIT 1
) scr ON true
LEFT JOIN LATERAL (
  SELECT r.registration_group_id, r.registration_section_id
  FROM public.student_registrations r
  WHERE r.student_id = e.student_id AND r.semester_id = e.semester_id
  ORDER BY r.registered_at DESC LIMIT 1
) sr ON true
WHERE e.status = 'approved' AND e.semester_id IS NOT NULL;

CREATE FUNCTION public.create_s2_grading_policy_version(
  p_college_id uuid,
  p_final_exam_minimum_ratio numeric,
  p_bands jsonb,
  p_special_results jsonb
)
RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_scope_id uuid;
  v_version_id uuid;
  v_version_number integer;
  v_actor_college uuid;
BEGIN
  IF v_actor IS NULL OR NOT private.s2_is_active_user(v_actor) THEN
    RAISE EXCEPTION 'active authenticated identity required' USING ERRCODE = '42501';
  END IF;
  SELECT p.college_id INTO v_actor_college FROM public.profiles p WHERE p.id = v_actor;
  IF p_college_id IS NULL THEN
    IF v_actor_college IS NOT NULL OR NOT private.s2_user_has_permission(v_actor, 'colleges.manage') THEN
      RAISE EXCEPTION 'global grading policy requires global college-management scope'
        USING ERRCODE = '42501';
    END IF;
  ELSIF v_actor_college IS DISTINCT FROM p_college_id
      OR NOT private.s2_user_has_permission(v_actor, 'departments.manage') THEN
    RAISE EXCEPTION 'College grading policy requires matching scoped department-management permission'
      USING ERRCODE = '42501';
  END IF;
  IF p_final_exam_minimum_ratio IS NULL OR p_final_exam_minimum_ratio NOT BETWEEN 0 AND 1
     OR pg_catalog.jsonb_typeof(p_bands) <> 'array'
     OR pg_catalog.jsonb_typeof(p_special_results) <> 'array' THEN
    RAISE EXCEPTION 'invalid grading policy input' USING ERRCODE = '22023';
  END IF;

  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(
    'horus:s2-policy:' || coalesce(p_college_id::text, 'university-global'), 0));
  IF p_college_id IS NOT NULL THEN
    INSERT INTO public.s2_grading_policy_scopes(college_id)
    VALUES (p_college_id) ON CONFLICT (college_id) DO NOTHING;
  END IF;
  SELECT s.id INTO STRICT v_scope_id FROM public.s2_grading_policy_scopes s
  WHERE s.college_id IS NOT DISTINCT FROM p_college_id FOR UPDATE;
  SELECT coalesce(max(v.version_number), 0) + 1 INTO v_version_number
  FROM public.s2_grading_policy_versions v WHERE v.scope_id = v_scope_id;

  INSERT INTO public.s2_grading_policy_versions(scope_id, version_number,
    final_exam_minimum_ratio, created_by)
  VALUES (v_scope_id, v_version_number, p_final_exam_minimum_ratio, v_actor)
  RETURNING id INTO v_version_id;

  INSERT INTO public.s2_grading_policy_bands(
    policy_version_id, grade_code, lower_score, upper_score, upper_inclusive, gpa_points)
  SELECT v_version_id, b.grade_code, b.lower_score, b.upper_score, b.upper_inclusive, b.gpa_points
  FROM pg_catalog.jsonb_to_recordset(p_bands) AS b(
    grade_code text, lower_score numeric, upper_score numeric,
    upper_inclusive boolean, gpa_points numeric);

  INSERT INTO public.s2_grading_policy_special_results(policy_version_id, result_code, gpa_points)
  SELECT v_version_id, r.result_code, r.gpa_points
  FROM pg_catalog.jsonb_to_recordset(p_special_results) AS r(result_code text, gpa_points numeric);

  PERFORM private.s2_validate_policy_version(v_version_id);
  UPDATE public.s2_grading_policy_scopes SET active_version_id = v_version_id
  WHERE id = v_scope_id;
  RETURN v_version_id;
END;
$$;

CREATE FUNCTION public.create_s2_grading_context(p_course_id uuid, p_semester_id uuid, p_lead_professor_id uuid)
RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_course public.courses%ROWTYPE;
  v_college_id uuid;
  v_global_scope uuid;
  v_college_scope uuid;
  v_policy_scope uuid;
  v_policy_version uuid;
  v_college_active_version uuid;
  v_source text;
  v_context_id uuid;
  v_existing_context record;
BEGIN
  IF v_actor IS NULL OR NOT private.s2_is_active_user(v_actor)
     OR NOT public.can_manage_course(p_course_id) THEN
    RAISE EXCEPTION 'course-scoped course-management permission required'
      USING ERRCODE = '42501';
  END IF;
  SELECT c.* INTO STRICT v_course FROM public.courses c WHERE c.id = p_course_id;
  SELECT d.college_id INTO STRICT v_college_id FROM public.departments d
  WHERE d.id = v_course.department_id;
  IF NOT EXISTS (SELECT 1 FROM public.semesters s WHERE s.id = p_semester_id) THEN
    RAISE EXCEPTION 'canonical academic term not found' USING ERRCODE = '23503';
  END IF;
  IF NOT private.s2_is_assigned_professor(p_course_id, p_semester_id, p_lead_professor_id) THEN
    RAISE EXCEPTION 'designated Lead Professor must have an active grades permission and term-scoped course assignment'
      USING ERRCODE = '42501';
  END IF;

  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(
    'horus:s2-policy:university-global', 0));
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(
    'horus:s2-policy:' || v_college_id::text, 0));

  SELECT s.id, s.active_version_id INTO v_global_scope, v_policy_version
  FROM public.s2_grading_policy_scopes s WHERE s.college_id IS NULL FOR UPDATE;
  IF v_policy_version IS NULL THEN
    RAISE EXCEPTION 'University-global grading policy is not configured'
      USING ERRCODE = '55000';
  END IF;
  SELECT s.id, s.active_version_id INTO v_college_scope, v_college_active_version
  FROM public.s2_grading_policy_scopes s WHERE s.college_id = v_college_id FOR UPDATE;
  IF FOUND AND v_college_active_version IS NOT NULL THEN
    v_policy_scope := v_college_scope;
    v_policy_version := v_college_active_version;
    v_source := 'COLLEGE_OVERRIDE';
  ELSE
    v_policy_scope := v_global_scope;
    v_source := 'UNIVERSITY_GLOBAL';
  END IF;

  INSERT INTO public.s2_grading_policy_term_pins(
    college_id, semester_id, policy_scope_id, policy_version_id, resolution_source, pinned_by)
  VALUES (v_college_id, p_semester_id, v_policy_scope, v_policy_version, v_source, v_actor)
  ON CONFLICT (college_id, semester_id) DO NOTHING;
  SELECT pin.policy_version_id INTO STRICT v_policy_version
  FROM public.s2_grading_policy_term_pins pin
  WHERE pin.college_id = v_college_id AND pin.semester_id = p_semester_id
  FOR UPDATE;

  INSERT INTO public.s2_grading_contexts(
    course_id, semester_id, college_id, policy_version_id,
    lead_professor_id, created_by)
  VALUES (p_course_id, p_semester_id, v_college_id, v_policy_version,
          p_lead_professor_id, v_actor)
  ON CONFLICT (course_id, semester_id) DO NOTHING
  RETURNING id INTO v_context_id;

  IF v_context_id IS NULL THEN
    SELECT gc.id, gc.lead_professor_id INTO STRICT v_existing_context
    FROM public.s2_grading_contexts gc
    WHERE gc.course_id = p_course_id AND gc.semester_id = p_semester_id
    FOR UPDATE;
    IF v_existing_context.lead_professor_id IS DISTINCT FROM p_lead_professor_id THEN
      RAISE EXCEPTION 'grading context already exists; use explicit audited Lead reassignment'
        USING ERRCODE = '23505';
    END IF;
    RETURN v_existing_context.id;
  END IF;

  INSERT INTO public.s2_grading_context_lead_events(context_id, new_lead_id, changed_by)
  VALUES (v_context_id, p_lead_professor_id, v_actor);

  IF EXISTS (SELECT 1 FROM public.s2_academic_attempts a
    WHERE a.course_id = p_course_id AND a.semester_id = p_semester_id
      AND a.grading_policy_version_id IS NOT NULL
      AND a.grading_policy_version_id <> v_policy_version) THEN
    RAISE EXCEPTION 'existing attempt is pinned to a different grading policy version'
      USING ERRCODE = '55000';
  END IF;
  UPDATE public.s2_academic_attempts a
  SET grading_policy_version_id = v_policy_version
  WHERE a.course_id = p_course_id AND a.semester_id = p_semester_id
    AND a.grading_policy_version_id IS NULL;
  RETURN v_context_id;
END;
$$;

CREATE FUNCTION public.reassign_s2_grading_context_lead(p_context_id uuid, p_new_lead_id uuid)
RETURNS void
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_context public.s2_grading_contexts%ROWTYPE;
BEGIN
  SELECT gc.* INTO STRICT v_context FROM public.s2_grading_contexts gc
  WHERE gc.id = p_context_id FOR UPDATE;
  IF v_actor IS NULL OR NOT private.s2_is_active_user(v_actor)
     OR NOT public.can_manage_course(v_context.course_id) THEN
    RAISE EXCEPTION 'course-scoped course-management permission required'
      USING ERRCODE = '42501';
  END IF;
  IF v_context.workflow_state NOT IN ('DRAFT', 'RETURNED') THEN
    RAISE EXCEPTION 'Lead reassignment is allowed only while grading is editable'
      USING ERRCODE = '55000';
  END IF;
  IF NOT private.s2_is_assigned_professor(v_context.course_id, v_context.semester_id, p_new_lead_id) THEN
    RAISE EXCEPTION 'new Lead Professor must have active grades permission and term-scoped course assignment'
      USING ERRCODE = '42501';
  END IF;
  IF v_context.lead_professor_id = p_new_lead_id THEN RETURN; END IF;
  UPDATE public.s2_grading_contexts SET lead_professor_id = p_new_lead_id WHERE id = p_context_id;
  INSERT INTO public.s2_grading_context_lead_events(
    context_id, previous_lead_id, new_lead_id, changed_by)
  VALUES (p_context_id, v_context.lead_professor_id, p_new_lead_id, v_actor);
END;
$$;

CREATE FUNCTION public.grant_s2_ta_component(p_context_id uuid, p_component_id uuid, p_ta_id uuid)
RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_context public.s2_grading_contexts%ROWTYPE;
  v_grant_id uuid;
BEGIN
  SELECT gc.* INTO STRICT v_context FROM public.s2_grading_contexts gc
  WHERE gc.id = p_context_id FOR UPDATE;
  IF v_actor IS NULL OR NOT private.s2_is_active_user(v_actor)
     OR v_context.lead_professor_id <> v_actor
     OR NOT private.s2_user_has_permission(v_actor, 'grades.manage') THEN
    RAISE EXCEPTION 'only the authorized current Lead Professor may grant TA component access'
      USING ERRCODE = '42501';
  END IF;
  IF v_context.workflow_state NOT IN ('DRAFT', 'RETURNED') THEN
    RAISE EXCEPTION 'TA grants may change only while grading is editable'
      USING ERRCODE = '55000';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.s2_grade_components c
    JOIN public.s2_grade_structures s ON s.id = c.structure_id AND s.is_current
    WHERE c.id = p_component_id AND c.context_id = p_context_id) THEN
    RAISE EXCEPTION 'component does not belong to the current grading structure'
      USING ERRCODE = '23503';
  END IF;
  IF NOT private.s2_is_assigned_ta(v_context.course_id, v_context.semester_id, p_ta_id) THEN
    RAISE EXCEPTION 'TA requires an active term-scoped teaching assignment'
      USING ERRCODE = '42501';
  END IF;
  INSERT INTO public.s2_ta_component_grants(context_id, component_id, ta_id, granted_by)
  VALUES (p_context_id, p_component_id, p_ta_id, v_actor)
  RETURNING id INTO v_grant_id;
  RETURN v_grant_id;
END;
$$;

CREATE FUNCTION public.revoke_s2_ta_component(p_grant_id uuid)
RETURNS boolean
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_grant public.s2_ta_component_grants%ROWTYPE;
  v_lead uuid;
BEGIN
  SELECT g.* INTO STRICT v_grant FROM public.s2_ta_component_grants g
  WHERE g.id = p_grant_id FOR UPDATE;
  SELECT gc.lead_professor_id INTO STRICT v_lead
  FROM public.s2_grading_contexts gc WHERE gc.id = v_grant.context_id FOR UPDATE;
  IF v_actor IS NULL OR NOT private.s2_is_active_user(v_actor)
     OR v_lead <> v_actor OR NOT private.s2_user_has_permission(v_actor, 'grades.manage') THEN
    RAISE EXCEPTION 'only the authorized current Lead Professor may revoke TA component access'
      USING ERRCODE = '42501';
  END IF;
  IF v_grant.revoked_at IS NOT NULL THEN RETURN false; END IF;
  UPDATE public.s2_ta_component_grants
  SET revoked_by = v_actor, revoked_at = pg_catalog.now()
  WHERE id = p_grant_id AND revoked_at IS NULL;
  RETURN true;
END;
$$;

CREATE FUNCTION public.validate_s2_grade_structure(p_context_id uuid, p_structure_id uuid)
RETURNS boolean
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_context public.s2_grading_contexts%ROWTYPE;
  v_total numeric;
  v_count integer;
BEGIN
  SELECT gc.* INTO STRICT v_context FROM public.s2_grading_contexts gc
  WHERE gc.id = p_context_id;
  IF auth.uid() IS NULL OR NOT private.s2_is_active_user(auth.uid())
     OR NOT (v_context.lead_professor_id = auth.uid()
       AND private.s2_user_has_permission(auth.uid(), 'grades.manage')
       OR public.can_manage_course(v_context.course_id)) THEN
    RAISE EXCEPTION 'Lead Professor or scoped course manager required'
      USING ERRCODE = '42501';
  END IF;
  SELECT coalesce(sum(c.maximum_marks), 0), count(*)::integer
  INTO v_total, v_count
  FROM public.s2_grade_components c
  JOIN public.s2_grade_structures s ON s.id = c.structure_id AND s.is_current
  WHERE c.context_id = p_context_id AND c.structure_id = p_structure_id;
  IF NOT EXISTS (SELECT 1 FROM public.s2_grade_structures s
    WHERE s.id = p_structure_id AND s.context_id = p_context_id AND s.is_current)
     OR v_context.workflow_state NOT IN ('DRAFT', 'RETURNED') THEN
    RAISE EXCEPTION 'only the current structure in an editable workflow state can be validated'
      USING ERRCODE = '55000';
  END IF;
  IF v_count = 0 OR v_total <> 100 THEN
    RAISE EXCEPTION 'grading component maxima must total exactly 100; current total is %', v_total
      USING ERRCODE = '23514';
  END IF;
  RETURN true;
END;
$$;

CREATE FUNCTION public.s2_can_read_policy_version(p_version_id uuid)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT auth.uid() IS NOT NULL AND private.s2_is_active_user(auth.uid()) AND EXISTS (
    SELECT 1 FROM public.s2_grading_policy_versions v
    JOIN public.s2_grading_policy_scopes s ON s.id = v.scope_id
    JOIN public.profiles actor ON actor.id = auth.uid()
    WHERE v.id = p_version_id AND
      (s.college_id IS NULL OR actor.college_id = s.college_id
       OR actor.college_id IS NULL AND private.s2_user_has_permission(auth.uid(), 'colleges.manage'))
  );
$$;

CREATE FUNCTION public.s2_can_read_context(p_context_id uuid)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT auth.uid() IS NOT NULL AND private.s2_is_active_user(auth.uid()) AND EXISTS (
    SELECT 1 FROM public.s2_grading_contexts gc
    WHERE gc.id = p_context_id AND (
      public.can_manage_course(gc.course_id)
      OR gc.lead_professor_id = auth.uid()
        AND private.s2_user_has_permission(auth.uid(), 'grades.manage')
        AND private.s2_is_assigned_professor(gc.course_id, gc.semester_id, auth.uid())
      OR private.s2_is_assigned_professor(gc.course_id, gc.semester_id, auth.uid())
      OR private.s2_is_assigned_ta(gc.course_id, gc.semester_id, auth.uid())
        AND EXISTS (SELECT 1 FROM public.s2_ta_component_grants g
          WHERE g.context_id = gc.id AND g.ta_id = auth.uid() AND g.revoked_at IS NULL)
    )
  );
$$;

CREATE FUNCTION public.s2_can_read_ta_grant(p_grant_id uuid)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT auth.uid() IS NOT NULL AND private.s2_is_active_user(auth.uid()) AND EXISTS (
    SELECT 1 FROM public.s2_ta_component_grants g
    JOIN public.s2_grading_contexts gc ON gc.id = g.context_id
    WHERE g.id = p_grant_id AND (
      gc.lead_professor_id = auth.uid()
      OR public.can_manage_course(gc.course_id)
      OR g.ta_id = auth.uid()
        AND private.s2_is_assigned_ta(gc.course_id, gc.semester_id, auth.uid())
    )
  );
$$;

-- Public tables are locked down by default and exposed only through scoped reads
-- or narrow server-authoritative functions.
ALTER TABLE public.s2_grading_policy_scopes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grading_policy_scopes FORCE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grading_policy_versions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grading_policy_versions FORCE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grading_policy_bands ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grading_policy_bands FORCE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grading_policy_special_results ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grading_policy_special_results FORCE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grading_policy_term_pins ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grading_policy_term_pins FORCE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grading_contexts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grading_contexts FORCE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grading_context_lead_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grading_context_lead_events FORCE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grade_structures ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grade_structures FORCE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grade_components ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grade_components FORCE ROW LEVEL SECURITY;
ALTER TABLE public.s2_ta_component_grants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.s2_ta_component_grants FORCE ROW LEVEL SECURITY;
ALTER TABLE public.s2_academic_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.s2_academic_attempts FORCE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grade_results ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.s2_grade_results FORCE ROW LEVEL SECURITY;

CREATE POLICY s2_policy_scopes_read ON public.s2_grading_policy_scopes
  FOR SELECT TO authenticated USING (active_version_id IS NOT NULL
    AND public.s2_can_read_policy_version(active_version_id));
CREATE POLICY s2_policy_versions_read ON public.s2_grading_policy_versions
  FOR SELECT TO authenticated USING (public.s2_can_read_policy_version(id));
CREATE POLICY s2_policy_bands_read ON public.s2_grading_policy_bands
  FOR SELECT TO authenticated USING (public.s2_can_read_policy_version(policy_version_id));
CREATE POLICY s2_policy_special_read ON public.s2_grading_policy_special_results
  FOR SELECT TO authenticated USING (public.s2_can_read_policy_version(policy_version_id));
CREATE POLICY s2_contexts_read ON public.s2_grading_contexts
  FOR SELECT TO authenticated USING (public.s2_can_read_context(id));
CREATE POLICY s2_lead_events_read ON public.s2_grading_context_lead_events
  FOR SELECT TO authenticated USING (public.s2_can_read_context(context_id));
CREATE POLICY s2_grade_structures_read ON public.s2_grade_structures
  FOR SELECT TO authenticated USING (public.s2_can_read_context(context_id));
CREATE POLICY s2_grade_components_read ON public.s2_grade_components
  FOR SELECT TO authenticated USING (public.s2_can_read_context(context_id));
CREATE POLICY s2_ta_component_grants_read ON public.s2_ta_component_grants
  FOR SELECT TO authenticated USING (public.s2_can_read_ta_grant(id));

GRANT SELECT ON public.s2_grading_policy_scopes,
  public.s2_grading_policy_versions, public.s2_grading_policy_bands,
  public.s2_grading_policy_special_results, public.s2_grading_contexts,
  public.s2_grading_context_lead_events, public.s2_grade_structures,
  public.s2_grade_components, public.s2_ta_component_grants
TO authenticated;
REVOKE INSERT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER
  ON public.s2_grading_policy_scopes, public.s2_grading_policy_versions,
     public.s2_grading_policy_bands, public.s2_grading_policy_special_results,
     public.s2_grading_policy_term_pins, public.s2_grading_contexts,
     public.s2_grading_context_lead_events, public.s2_grade_structures,
     public.s2_grade_components, public.s2_ta_component_grants,
     public.s2_academic_attempts, public.s2_grade_results
FROM PUBLIC, anon, authenticated;
REVOKE SELECT ON public.s2_grading_policy_term_pins,
  public.s2_academic_attempts, public.s2_grade_results
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON FUNCTION public.create_s2_grading_policy_version(uuid,numeric,jsonb,jsonb),
  public.create_s2_grading_context(uuid,uuid,uuid),
  public.reassign_s2_grading_context_lead(uuid,uuid),
  public.grant_s2_ta_component(uuid,uuid,uuid),
  public.revoke_s2_ta_component(uuid),
  public.validate_s2_grade_structure(uuid,uuid),
  public.s2_can_read_policy_version(uuid), public.s2_can_read_context(uuid),
  public.s2_can_read_ta_grant(uuid)
FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_s2_grading_policy_version(uuid,numeric,jsonb,jsonb),
  public.create_s2_grading_context(uuid,uuid,uuid),
  public.reassign_s2_grading_context_lead(uuid,uuid),
  public.grant_s2_ta_component(uuid,uuid,uuid),
  public.revoke_s2_ta_component(uuid),
  public.validate_s2_grade_structure(uuid,uuid),
  public.s2_can_read_policy_version(uuid), public.s2_can_read_context(uuid),
  public.s2_can_read_ta_grant(uuid)
TO authenticated;

REVOKE ALL ON FUNCTION private.s2_is_active_user(uuid),
  private.s2_user_has_permission(uuid,text),
  private.s2_is_assigned_professor(uuid,uuid,uuid),
  private.s2_is_assigned_ta(uuid,uuid,uuid),
  private.s2_validate_policy_version(uuid),
  private.s2_reject_immutable_policy_change(), private.s2_reject_term_pin_change(),
  private.s2_reject_attempt_history_change(), private.s2_reject_published_context_change(),
  private.s2_reject_result_mutation(), private.s2_capture_approved_enrollment()
FROM PUBLIC, anon, authenticated;

-- Seed the approved University-global baseline policy. College overrides are
-- created only when an authorized scoped actor explicitly configures one.
INSERT INTO public.s2_grading_policy_scopes(college_id) VALUES (NULL);
WITH scope AS (
  SELECT id FROM public.s2_grading_policy_scopes WHERE college_id IS NULL
), version AS (
  INSERT INTO public.s2_grading_policy_versions(scope_id, version_number,
    final_exam_minimum_ratio, created_by)
  SELECT scope.id, 1, 0.40, NULL
  FROM scope
  RETURNING id, scope_id
)
INSERT INTO public.s2_grading_policy_bands(
  policy_version_id, grade_code, lower_score, upper_score, upper_inclusive, gpa_points)
SELECT version.id, b.grade_code, b.lower_score, b.upper_score, b.upper_inclusive, b.gpa_points
FROM version CROSS JOIN (VALUES
  ('A+',96::numeric,100::numeric,true,4.00::numeric),
  ('A',92,96,false,3.80), ('A-',88,92,false,3.60),
  ('B+',84,88,false,3.30), ('B',80,84,false,3.00), ('B-',76,80,false,2.70),
  ('C+',72,76,false,2.40), ('C',68,72,false,2.00), ('C-',64,68,false,1.70),
  ('D+',60,64,false,1.40), ('D',55,60,false,1.00), ('D-',50,55,false,0.70),
  ('F',0,50,false,0.00)
) AS b(grade_code,lower_score,upper_score,upper_inclusive,gpa_points);

INSERT INTO public.s2_grading_policy_special_results(policy_version_id, result_code, gpa_points)
SELECT v.id, r.result_code, 0
FROM public.s2_grading_policy_versions v
JOIN public.s2_grading_policy_scopes s ON s.id = v.scope_id AND s.college_id IS NULL
CROSS JOIN (VALUES ('FR'), ('ABS')) AS r(result_code)
WHERE v.version_number = 1;

SELECT private.s2_validate_policy_version(v.id)
FROM public.s2_grading_policy_versions v
JOIN public.s2_grading_policy_scopes s ON s.id = v.scope_id AND s.college_id IS NULL
WHERE v.version_number = 1;

UPDATE public.s2_grading_policy_scopes s
SET active_version_id = v.id
FROM public.s2_grading_policy_versions v
WHERE s.college_id IS NULL AND v.scope_id = s.id AND v.version_number = 1;

COMMENT ON TABLE public.s2_grading_policy_versions IS
  'Immutable, versioned S2 grading policy; active changes create a new version.';
COMMENT ON TABLE public.s2_grading_policy_term_pins IS
  'Pins the first resolved College override or University-global policy for a College + academic term.';
COMMENT ON TABLE public.s2_grading_contexts IS
  'One shared S2 grading context per canonical course + academic term, across all sections.';
COMMENT ON TABLE public.s2_academic_attempts IS
  'Immutable academic snapshot per approved enrollment with stable course, term, credit, section and policy reference.';
COMMENT ON TABLE public.s2_grade_results IS
  'One empty result foundation per approved attempt; no S2 mark-entry/publication workflow is enabled in S2-1.';
