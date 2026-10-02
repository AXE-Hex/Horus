-- S1 forward-only registration and schedule foundation.
-- Production is not changed by this repository migration; it only replays in
-- environments that explicitly apply the migration.

-- Professors may build schedules only for courses assigned to them; every
-- schedule write also enforces this course-level scope in the RPC below.
INSERT INTO public.role_permissions(role_id, permission_id)
SELECT rd.id, p.id
FROM public.role_definitions rd
JOIN public.permissions p ON p.code = 'schedules.manage'
WHERE rd.code = 'professor'
ON CONFLICT DO NOTHING;

CREATE OR REPLACE FUNCTION public.horus_set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

CREATE TABLE public.registration_groups (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  semester_id uuid NOT NULL REFERENCES public.semesters(id) ON DELETE RESTRICT,
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE RESTRICT,
  name text NOT NULL CHECK (btrim(name) <> ''),
  capacity integer NOT NULL CHECK (capacity > 0),
  created_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (semester_id, college_id, name),
  UNIQUE (id, semester_id, college_id)
);
ALTER TABLE public.registration_groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.registration_groups FORCE ROW LEVEL SECURITY;
CREATE TRIGGER registration_groups_updated_at
  BEFORE UPDATE ON public.registration_groups
  FOR EACH ROW EXECUTE FUNCTION public.horus_set_updated_at();

CREATE TABLE public.registration_sections (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  group_id uuid NOT NULL REFERENCES public.registration_groups(id) ON DELETE RESTRICT,
  name text NOT NULL CHECK (btrim(name) <> ''),
  capacity integer NOT NULL CHECK (capacity > 0),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (group_id, name),
  UNIQUE (id, group_id)
);
ALTER TABLE public.registration_sections ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.registration_sections FORCE ROW LEVEL SECURITY;
CREATE INDEX registration_sections_group_idx
  ON public.registration_sections(group_id);

ALTER TABLE public.course_sections
  ADD COLUMN registration_group_id uuid,
  ADD CONSTRAINT course_sections_registration_group_fkey
    FOREIGN KEY (registration_group_id) REFERENCES public.registration_groups(id)
    ON DELETE RESTRICT;
ALTER TABLE public.course_sub_sections
  ADD COLUMN registration_section_id uuid,
  ADD CONSTRAINT course_sub_sections_registration_section_fkey
    FOREIGN KEY (registration_section_id) REFERENCES public.registration_sections(id)
    ON DELETE RESTRICT;
ALTER TABLE public.course_sections
  ADD CONSTRAINT course_sections_id_group_unique UNIQUE (id, registration_group_id);
ALTER TABLE public.course_sub_sections
  ADD CONSTRAINT course_sub_sections_id_registration_section_unique
    UNIQUE (id, registration_section_id);

CREATE TABLE public.registration_windows (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  semester_id uuid NOT NULL REFERENCES public.semesters(id) ON DELETE RESTRICT,
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE RESTRICT,
  department_id uuid REFERENCES public.departments(id) ON DELETE RESTRICT,
  course_id uuid REFERENCES public.courses(id) ON DELETE RESTRICT,
  opens_at timestamptz NOT NULL,
  closes_at timestamptz NOT NULL,
  is_published boolean NOT NULL DEFAULT false,
  created_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  updated_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (opens_at < closes_at),
  CHECK (course_id IS NULL OR department_id IS NOT NULL)
);
ALTER TABLE public.registration_windows ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.registration_windows FORCE ROW LEVEL SECURITY;
CREATE UNIQUE INDEX registration_windows_scope_unique
  ON public.registration_windows (
    semester_id, college_id,
    coalesce(department_id, '00000000-0000-0000-0000-000000000000'::uuid),
    coalesce(course_id, '00000000-0000-0000-0000-000000000000'::uuid)
  );
CREATE TRIGGER registration_windows_updated_at
  BEFORE UPDATE ON public.registration_windows
  FOR EACH ROW EXECUTE FUNCTION public.horus_set_updated_at();

CREATE TABLE public.registration_priority_bands (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid REFERENCES public.colleges(id) ON DELETE CASCADE,
  tier smallint NOT NULL CHECK (tier BETWEEN 1 AND 5),
  min_gpa numeric(4,2) NOT NULL CHECK (min_gpa BETWEEN 0 AND 4),
  opens_after interval NOT NULL CHECK (opens_after >= interval '0 seconds'),
  updated_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (college_id, tier)
);
CREATE UNIQUE INDEX registration_priority_bands_global_tier_unique
  ON public.registration_priority_bands(tier) WHERE college_id IS NULL;
ALTER TABLE public.registration_priority_bands ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.registration_priority_bands FORCE ROW LEVEL SECURITY;

INSERT INTO public.registration_priority_bands(college_id, tier, min_gpa, opens_after)
VALUES
  (NULL, 1, 3.50, interval '0 minutes'),
  (NULL, 2, 3.00, interval '10 minutes'),
  (NULL, 3, 2.50, interval '20 minutes'),
  (NULL, 4, 2.00, interval '30 minutes'),
  (NULL, 5, 0.00, interval '40 minutes');

CREATE TABLE public.registration_priority_publications (
  semester_id uuid NOT NULL REFERENCES public.semesters(id) ON DELETE RESTRICT,
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE RESTRICT,
  published_at timestamptz NOT NULL DEFAULT now(),
  published_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  PRIMARY KEY (semester_id, college_id)
);
ALTER TABLE public.registration_priority_publications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.registration_priority_publications FORCE ROW LEVEL SECURITY;

CREATE TABLE public.registration_priority_snapshots (
  semester_id uuid NOT NULL REFERENCES public.semesters(id) ON DELETE RESTRICT,
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE RESTRICT,
  student_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  source_semester_gpa_id uuid REFERENCES public.semester_gpa(id) ON DELETE SET NULL,
  cumulative_gpa numeric(4,2) NOT NULL CHECK (cumulative_gpa BETWEEN 0 AND 4),
  tier smallint NOT NULL CHECK (tier BETWEEN 1 AND 5),
  opens_after interval NOT NULL CHECK (opens_after >= interval '0 seconds'),
  captured_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (semester_id, student_id),
  FOREIGN KEY (semester_id, college_id)
    REFERENCES public.registration_priority_publications(semester_id, college_id)
    ON DELETE RESTRICT
);
ALTER TABLE public.registration_priority_snapshots ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.registration_priority_snapshots FORCE ROW LEVEL SECURITY;
CREATE INDEX registration_priority_snapshots_college_idx
  ON public.registration_priority_snapshots(semester_id, college_id, tier);

ALTER TABLE public.student_registrations
  ADD COLUMN registration_group_id uuid,
  ADD COLUMN registration_section_id uuid,
  ADD CONSTRAINT student_registrations_group_fkey
    FOREIGN KEY (registration_group_id) REFERENCES public.registration_groups(id)
    ON DELETE RESTRICT,
  ADD CONSTRAINT student_registrations_section_fkey
    FOREIGN KEY (registration_section_id) REFERENCES public.registration_sections(id)
    ON DELETE RESTRICT,
  ADD CONSTRAINT student_registrations_group_section_check
    CHECK ((registration_group_id IS NULL) = (registration_section_id IS NULL));

ALTER TABLE public.student_course_registrations
  ADD COLUMN course_section_id uuid,
  ADD COLUMN course_sub_section_id uuid,
  ADD CONSTRAINT student_course_registrations_section_fkey
    FOREIGN KEY (course_section_id) REFERENCES public.course_sections(id)
    ON DELETE RESTRICT,
  ADD CONSTRAINT student_course_registrations_sub_section_fkey
    FOREIGN KEY (course_sub_section_id) REFERENCES public.course_sub_sections(id)
    ON DELETE RESTRICT,
  ADD CONSTRAINT student_course_regs_section_pair_check
    CHECK ((course_section_id IS NULL) = (course_sub_section_id IS NULL));

ALTER TABLE public.schedules
  ADD COLUMN registration_group_id uuid REFERENCES public.registration_groups(id)
    ON DELETE RESTRICT,
  ADD COLUMN registration_section_id uuid REFERENCES public.registration_sections(id)
    ON DELETE RESTRICT,
  ADD COLUMN course_section_id uuid REFERENCES public.course_sections(id)
    ON DELETE RESTRICT,
  ADD COLUMN course_sub_section_id uuid REFERENCES public.course_sub_sections(id)
    ON DELETE RESTRICT,
  ADD COLUMN professor_id uuid REFERENCES public.profiles(id) ON DELETE RESTRICT,
  ADD COLUMN teaching_assistant_id uuid REFERENCES public.profiles(id) ON DELETE RESTRICT;
CREATE INDEX schedules_registration_group_time_idx
  ON public.schedules(semester_id, registration_group_id, day, start_time, end_time);
CREATE INDEX schedules_registration_section_time_idx
  ON public.schedules(registration_section_id, day, start_time, end_time);
CREATE INDEX student_course_regs_capacity_idx
  ON public.student_course_registrations(course_sub_section_id);
CREATE INDEX student_registrations_capacity_idx
  ON public.student_registrations(registration_section_id);

CREATE TABLE public.registration_capacity_events (
  section_id uuid PRIMARY KEY REFERENCES public.registration_sections(id)
    ON DELETE CASCADE,
  registered_count integer NOT NULL DEFAULT 0 CHECK (registered_count >= 0),
  capacity integer NOT NULL CHECK (capacity > 0),
  updated_at timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE public.registration_capacity_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.registration_capacity_events FORCE ROW LEVEL SECURITY;

CREATE VIEW public.registration_section_availability
WITH (security_invoker = true)
AS
SELECT s.id AS section_id, s.group_id, g.semester_id, g.college_id,
       g.name AS group_name, s.name AS section_name, s.capacity,
       coalesce(e.registered_count, 0) AS registered_count,
       greatest(s.capacity - coalesce(e.registered_count, 0), 0) AS available_seats
FROM public.registration_sections s
JOIN public.registration_groups g ON g.id = s.group_id
LEFT JOIN public.registration_capacity_events e ON e.section_id = s.id;

CREATE OR REPLACE FUNCTION public.s1_can_manage_academic_scope(
  p_college_id uuid, p_department_id uuid DEFAULT NULL, p_course_id uuid DEFAULT NULL
)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.profiles actor
    WHERE actor.id = (SELECT auth.uid()) AND actor.is_active
      AND NOT actor.is_banned AND actor.deleted_at IS NULL
      AND (
        (public.get_my_role()::text = 'dean'
          AND public.has_permission('courses.manage')
          AND actor.college_id = p_college_id)
        OR (public.get_my_role()::text = 'department_head'
          AND public.has_permission('courses.manage')
          AND actor.department_id = p_department_id
          AND actor.college_id = p_college_id)
        OR (public.get_my_role()::text = 'professor'
          AND public.has_permission('schedules.manage')
          AND p_course_id IS NOT NULL
          AND EXISTS (SELECT 1 FROM public.courses c
            WHERE c.id = p_course_id AND c.professor_id = actor.id
              AND c.department_id = p_department_id))
      )
  );
$$;

CREATE OR REPLACE FUNCTION public.s1_is_active_student_in_college(p_college_id uuid)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.profiles p
    WHERE p.id = (SELECT auth.uid())
      AND p.college_id = p_college_id
      AND p.is_active AND NOT p.is_banned AND p.deleted_at IS NULL
      AND public.has_permission('courses.enroll')
  );
$$;

CREATE OR REPLACE FUNCTION public.get_schedule_builder_courses(p_semester_id uuid)
RETURNS TABLE(id uuid, code text, name_en text, department_id uuid,
              professor_id uuid)
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
  SELECT c.id, c.code::text, c.name_en::text, c.department_id, c.professor_id
  FROM public.courses c
  JOIN public.departments d ON d.id = c.department_id
  JOIN public.semesters sm ON sm.id = p_semester_id AND sm.is_active
  WHERE c.is_active AND public.s1_can_manage_academic_scope(
    d.college_id, c.department_id, c.id)
  ORDER BY c.code;
$$;

CREATE OR REPLACE FUNCTION public.get_schedule_builder_groups(p_semester_id uuid)
RETURNS TABLE(id uuid, semester_id uuid, college_id uuid, name text, capacity integer)
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
  SELECT DISTINCT g.id, g.semester_id, g.college_id, g.name, g.capacity
  FROM public.registration_groups g
  WHERE g.semester_id = p_semester_id
    AND EXISTS (SELECT 1 FROM public.courses c
      JOIN public.departments d ON d.id = c.department_id
      WHERE d.college_id = g.college_id AND c.is_active
        AND public.s1_can_manage_academic_scope(
          d.college_id, c.department_id, c.id))
  ORDER BY g.name;
$$;

CREATE OR REPLACE FUNCTION public.get_schedule_builder_sections(p_group_id uuid)
RETURNS TABLE(id uuid, group_id uuid, name text, capacity integer)
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
  SELECT s.id, s.group_id, s.name, s.capacity
  FROM public.registration_sections s
  JOIN public.registration_groups g ON g.id = s.group_id
  WHERE g.id = p_group_id
    AND EXISTS (SELECT 1 FROM public.courses c
      JOIN public.departments d ON d.id = c.department_id
      WHERE d.college_id = g.college_id AND c.is_active
        AND public.s1_can_manage_academic_scope(
          d.college_id, c.department_id, c.id))
  ORDER BY s.name;
$$;

CREATE OR REPLACE FUNCTION public.get_schedule_builder_teaching_assistants(p_course_id uuid)
RETURNS TABLE(profile_id uuid, full_name text)
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
  SELECT ta.profile_id, p.full_name::text
  FROM public.teaching_assistants ta
  JOIN public.profiles p ON p.id = ta.profile_id
  JOIN public.courses c ON c.id = p_course_id
  JOIN public.departments d ON d.id = c.department_id
  WHERE (ta.course_id IS NULL OR ta.course_id = p_course_id) AND ta.is_active
    AND ta.professor_id = c.professor_id AND c.is_active
    AND public.s1_can_manage_academic_scope(
      d.college_id, c.department_id, c.id)
  ORDER BY p.full_name;
$$;

CREATE OR REPLACE FUNCTION public.get_registration_priority_bands(p_college_id uuid)
RETURNS TABLE(tier smallint, min_gpa numeric, opens_after_seconds integer)
LANGUAGE plpgsql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
BEGIN
  IF auth.uid() IS NULL OR public.get_my_role()::text <> 'dean'
     OR NOT public.s1_can_manage_academic_scope(p_college_id) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'forbidden';
  END IF;
  RETURN QUERY
  SELECT b.tier, b.min_gpa, extract(epoch FROM b.opens_after)::integer
  FROM public.registration_priority_bands b
  WHERE b.college_id = p_college_id OR (b.college_id IS NULL AND NOT EXISTS (
    SELECT 1 FROM public.registration_priority_bands own
    WHERE own.college_id = p_college_id))
  ORDER BY b.tier;
END;
$$;

CREATE OR REPLACE FUNCTION public.create_registration_group(
  p_semester_id uuid, p_college_id uuid, p_name text,
  p_capacity integer, p_section_names text[]
)
RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_group_id uuid;
  v_count integer;
  v_name text;
  v_base integer;
  v_remainder integer;
BEGIN
  IF v_actor IS NULL OR public.get_my_role()::text <> 'dean'
     OR NOT public.s1_can_manage_academic_scope(p_college_id) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'forbidden';
  END IF;
  IF p_name IS NULL OR btrim(p_name) = '' OR p_capacity < 1
     OR p_section_names IS NULL OR cardinality(p_section_names) < 1
     OR cardinality(p_section_names) > 20
     OR p_capacity < cardinality(p_section_names) THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'validation';
  END IF;
  IF EXISTS (SELECT 1 FROM unnest(p_section_names) n
      WHERE n IS NULL OR btrim(n) = '')
     OR (SELECT count(DISTINCT btrim(n)) FROM unnest(p_section_names) n)
        <> cardinality(p_section_names) THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'validation';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.semesters s
      WHERE s.id = p_semester_id AND s.is_active) THEN
    RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'course_unavailable';
  END IF;
  v_count := cardinality(p_section_names);
  v_base := p_capacity / v_count;
  v_remainder := p_capacity % v_count;
  INSERT INTO public.registration_groups
    (semester_id, college_id, name, capacity, created_by)
  VALUES (p_semester_id, p_college_id, btrim(p_name), p_capacity, v_actor)
  RETURNING id INTO v_group_id;
  FOR v_index IN 1..v_count LOOP
    v_name := btrim(p_section_names[v_index]);
    INSERT INTO public.registration_sections(group_id, name, capacity)
    VALUES (v_group_id, v_name, v_base + CASE WHEN v_index <= v_remainder THEN 1 ELSE 0 END);
  END LOOP;
  INSERT INTO public.registration_capacity_events(section_id, registered_count, capacity)
  SELECT id, 0, capacity FROM public.registration_sections WHERE group_id = v_group_id;
  RETURN v_group_id;
EXCEPTION WHEN unique_violation THEN
  RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'conflict';
END;
$$;

CREATE OR REPLACE FUNCTION public.set_registration_group_capacity(
  p_group_id uuid, p_capacity integer
)
RETURNS void
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
  v_group public.registration_groups%ROWTYPE;
  v_sections integer;
  v_index integer := 0;
  v_base integer;
  v_remainder integer;
  v_row record;
  v_occupied integer;
BEGIN
  SELECT * INTO v_group FROM public.registration_groups
  WHERE id = p_group_id FOR UPDATE;
  IF NOT FOUND OR public.get_my_role()::text <> 'dean'
     OR NOT public.s1_can_manage_academic_scope(v_group.college_id) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'forbidden';
  END IF;
  SELECT count(*) INTO v_sections FROM public.registration_sections
  WHERE group_id = p_group_id;
  SELECT count(*) INTO v_occupied FROM public.student_registrations
  WHERE registration_group_id = p_group_id;
  IF p_capacity < 1 OR p_capacity < v_sections OR p_capacity < v_occupied THEN
    RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'conflict';
  END IF;
  v_base := p_capacity / greatest(v_sections, 1);
  v_remainder := p_capacity % greatest(v_sections, 1);
  FOR v_row IN SELECT id FROM public.registration_sections
      WHERE group_id = p_group_id ORDER BY name, id FOR UPDATE
  LOOP
    v_index := v_index + 1;
    SELECT count(*) INTO v_occupied FROM public.student_registrations
    WHERE registration_section_id = v_row.id;
    IF v_occupied > v_base + (CASE WHEN v_index <= v_remainder THEN 1 ELSE 0 END) THEN
      RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'conflict';
    END IF;
    IF EXISTS (SELECT 1 FROM public.course_sub_sections css
        JOIN public.course_sections cs ON cs.id = css.section_id
        JOIN public.student_course_registrations scr
          ON scr.course_sub_section_id = css.id
        WHERE cs.registration_group_id = p_group_id
          AND css.registration_section_id = v_row.id
        GROUP BY css.id
        HAVING count(*) > v_base + (CASE WHEN v_index <= v_remainder THEN 1 ELSE 0 END)) THEN
      RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'conflict';
    END IF;
  END LOOP;
  UPDATE public.registration_groups SET capacity = p_capacity WHERE id = p_group_id;
  v_index := 0;
  FOR v_row IN SELECT id FROM public.registration_sections
      WHERE group_id = p_group_id ORDER BY name, id
  LOOP
    v_index := v_index + 1;
    UPDATE public.registration_sections
      SET capacity = v_base + CASE WHEN v_index <= v_remainder THEN 1 ELSE 0 END
      WHERE id = v_row.id;
  END LOOP;
  UPDATE public.course_sections SET max_students = p_capacity
    WHERE registration_group_id = p_group_id;
  UPDATE public.course_sub_sections css SET max_students = rs.capacity
  FROM public.registration_sections rs
  JOIN public.course_sections cs ON cs.registration_group_id = rs.group_id
  WHERE css.section_id = cs.id AND css.registration_section_id = rs.id
    AND rs.group_id = p_group_id;
  INSERT INTO public.registration_capacity_events(section_id, registered_count, capacity)
  SELECT rs.id, count(sr.student_id)::integer, rs.capacity
  FROM public.registration_sections rs
  LEFT JOIN public.student_registrations sr ON sr.registration_section_id = rs.id
  WHERE rs.group_id = p_group_id GROUP BY rs.id, rs.capacity
  ON CONFLICT (section_id) DO UPDATE SET
    registered_count = excluded.registered_count,
    capacity = excluded.capacity,
    updated_at = now();
END;
$$;

CREATE OR REPLACE FUNCTION public.set_registration_priority_bands(
  p_college_id uuid, p_bands jsonb
)
RETURNS void
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
  v_count integer;
  v_bad boolean;
BEGIN
  IF p_college_id IS NULL OR public.get_my_role()::text <> 'dean'
     OR NOT public.has_permission('courses.manage')
     OR NOT public.s1_can_manage_academic_scope(p_college_id) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'forbidden';
  END IF;
  IF jsonb_typeof(p_bands) <> 'array' THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'validation';
  END IF;
  SELECT count(*) INTO v_count FROM jsonb_array_elements(p_bands);
  IF v_count <> 5 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'validation';
  END IF;
  WITH parsed AS (
    SELECT (x->>'tier')::integer AS tier,
           (x->>'min_gpa')::numeric AS min_gpa,
           make_interval(secs => (x->>'opens_after_seconds')::double precision) AS opens_after
    FROM jsonb_array_elements(p_bands) x
  ), ordered AS (
    SELECT *, lag(min_gpa) OVER (ORDER BY tier) AS prior_min,
              lag(opens_after) OVER (ORDER BY tier) AS prior_offset
    FROM parsed
  )
  SELECT bool_or(tier NOT BETWEEN 1 AND 5 OR min_gpa NOT BETWEEN 0 AND 4
      OR opens_after < interval '0 seconds'
      OR (tier > 1 AND min_gpa >= prior_min)
      OR (tier > 1 AND opens_after < prior_offset))
    OR count(DISTINCT tier) <> 5
    OR min(tier) <> 1 OR max(tier) <> 5
    OR max(min_gpa) <> 4 AND bool_or(min_gpa > 4)
    OR (SELECT min_gpa FROM parsed WHERE tier = 5) <> 0
    INTO v_bad FROM ordered;
  IF coalesce(v_bad, true) THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'validation';
  END IF;
  DELETE FROM public.registration_priority_bands WHERE college_id = p_college_id;
  INSERT INTO public.registration_priority_bands
    (college_id, tier, min_gpa, opens_after, updated_by)
  SELECT p_college_id, (x->>'tier')::smallint, (x->>'min_gpa')::numeric,
         make_interval(secs => (x->>'opens_after_seconds')::double precision), auth.uid()
  FROM jsonb_array_elements(p_bands) x;
END;
$$;

CREATE OR REPLACE FUNCTION public.publish_registration_priority_snapshot(
  p_semester_id uuid, p_college_id uuid
)
RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_added integer;
BEGIN
  IF v_actor IS NULL OR public.get_my_role()::text <> 'dean'
     OR NOT public.s1_can_manage_academic_scope(p_college_id) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'forbidden';
  END IF;
  IF EXISTS (SELECT 1 FROM public.registration_windows w
      WHERE w.semester_id = p_semester_id AND w.college_id = p_college_id
        AND w.is_published AND w.opens_at <= clock_timestamp()) THEN
    RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'conflict';
  END IF;
  IF EXISTS (SELECT 1 FROM public.registration_priority_publications p
      WHERE p.semester_id = p_semester_id AND p.college_id = p_college_id) THEN
    RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'conflict';
  END IF;
  INSERT INTO public.registration_priority_publications
    (semester_id, college_id, published_by)
  VALUES (p_semester_id, p_college_id, v_actor)
  ON CONFLICT (semester_id, college_id) DO NOTHING;

  INSERT INTO public.registration_priority_snapshots
    (semester_id, college_id, student_id, source_semester_gpa_id,
     cumulative_gpa, tier, opens_after)
  SELECT p_semester_id, p_college_id, students.id, gpa.id,
         coalesce(gpa.cumulative_gpa, 0)::numeric(4,2), band.tier, band.opens_after
  FROM (
    SELECT DISTINCT p.id
    FROM public.profiles p
    JOIN public.user_roles ur ON ur.user_id = p.id
      AND ur.granted_at <= clock_timestamp()
      AND (ur.expires_at IS NULL OR ur.expires_at > clock_timestamp())
    JOIN public.role_permissions rp ON rp.role_id = ur.role_id
    JOIN public.permissions perm ON perm.id = rp.permission_id
      AND perm.code = 'courses.enroll'
    JOIN public.role_definitions rd ON rd.id = ur.role_id AND rd.is_active
    WHERE p.college_id = p_college_id AND p.is_active AND NOT p.is_banned
      AND p.deleted_at IS NULL
  ) students
  LEFT JOIN LATERAL (
    SELECT sg.id, sg.cumulative_gpa
    FROM public.semester_gpa sg
    LEFT JOIN public.semesters s ON s.id = sg.semester_id
    WHERE sg.student_id = students.id AND sg.is_official
    ORDER BY s.end_date DESC NULLS LAST, sg.updated_at DESC, sg.created_at DESC
    LIMIT 1
  ) gpa ON true
  JOIN LATERAL (
    SELECT b.tier, b.opens_after
    FROM public.registration_priority_bands b
    WHERE (b.college_id = p_college_id
       OR (b.college_id IS NULL AND NOT EXISTS (
         SELECT 1 FROM public.registration_priority_bands own
         WHERE own.college_id = p_college_id)))
      AND coalesce(gpa.cumulative_gpa, 0) >= b.min_gpa
    ORDER BY b.tier
    LIMIT 1
  ) band ON true
  ON CONFLICT (semester_id, student_id) DO NOTHING;
  GET DIAGNOSTICS v_added = ROW_COUNT;
  RETURN v_added;
END;
$$;

CREATE OR REPLACE FUNCTION public.save_registration_window(
  p_semester_id uuid, p_college_id uuid, p_department_id uuid,
  p_course_id uuid, p_opens_at timestamptz, p_closes_at timestamptz
)
RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_id uuid;
  v_department uuid;
BEGIN
  IF v_actor IS NULL OR p_opens_at IS NULL OR p_closes_at IS NULL
     OR p_opens_at >= p_closes_at THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'validation';
  END IF;
  IF p_course_id IS NOT NULL THEN
    SELECT c.department_id INTO v_department FROM public.courses c
    WHERE c.id = p_course_id;
    IF v_department IS NULL OR p_department_id IS DISTINCT FROM v_department THEN
      RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'validation';
    END IF;
  END IF;
  IF p_department_id IS NOT NULL AND NOT EXISTS (SELECT 1
      FROM public.departments d WHERE d.id = p_department_id
        AND d.college_id = p_college_id) THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'validation';
  END IF;
  IF NOT public.s1_can_manage_academic_scope(
       p_college_id, p_department_id, p_course_id) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'forbidden';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.semesters s
      WHERE s.id = p_semester_id AND s.is_active) THEN
    RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'course_unavailable';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.registration_priority_publications rp
      WHERE rp.semester_id = p_semester_id AND rp.college_id = p_college_id) THEN
    RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'course_unavailable';
  END IF;
  SELECT id INTO v_id FROM public.registration_windows w
  WHERE w.semester_id = p_semester_id AND w.college_id = p_college_id
    AND w.department_id IS NOT DISTINCT FROM p_department_id
    AND w.course_id IS NOT DISTINCT FROM p_course_id
  FOR UPDATE;
  IF v_id IS NULL THEN
    INSERT INTO public.registration_windows
      (semester_id, college_id, department_id, course_id, opens_at, closes_at,
       is_published, created_by, updated_by)
    VALUES (p_semester_id, p_college_id, p_department_id, p_course_id,
            p_opens_at, p_closes_at, true, v_actor, v_actor)
    RETURNING id INTO v_id;
  ELSE
    IF EXISTS (SELECT 1 FROM public.registration_windows old
        WHERE old.id = v_id AND old.opens_at <= clock_timestamp()) THEN
      RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'conflict';
    END IF;
    UPDATE public.registration_windows
      SET opens_at = p_opens_at, closes_at = p_closes_at,
          is_published = true, updated_by = v_actor
      WHERE id = v_id;
  END IF;
  RETURN v_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.get_my_registration_status(
  p_semester_id uuid, p_course_ids uuid[] DEFAULT '{}'::uuid[]
)
RETURNS jsonb
LANGUAGE plpgsql VOLATILE SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
  v_student uuid := auth.uid();
  v_college uuid;
  v_snapshot public.registration_priority_snapshots%ROWTYPE;
  v_open timestamptz;
  v_close timestamptz;
  v_now timestamptz := clock_timestamp();
BEGIN
  IF v_student IS NULL OR NOT public.has_permission('courses.enroll') THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'forbidden';
  END IF;
  SELECT college_id INTO v_college FROM public.profiles
  WHERE id = v_student AND is_active AND NOT is_banned AND deleted_at IS NULL;
  IF v_college IS NULL THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'forbidden';
  END IF;
  SELECT * INTO v_snapshot FROM public.registration_priority_snapshots
  WHERE semester_id = p_semester_id AND student_id = v_student
    AND college_id = v_college;
  IF cardinality(coalesce(p_course_ids, '{}'::uuid[])) = 0 THEN
    SELECT w.opens_at + coalesce(v_snapshot.opens_after, interval '0 seconds'),
           w.closes_at
      INTO v_open, v_close
    FROM public.registration_windows w
    WHERE w.semester_id = p_semester_id AND w.college_id = v_college
      AND w.department_id IS NULL AND w.course_id IS NULL AND w.is_published;
  ELSE
    WITH requested AS (
      SELECT DISTINCT unnest(p_course_ids) AS course_id
    ), windows AS (
      SELECT r.course_id, w.opens_at, w.closes_at
      FROM requested r
      JOIN public.courses c ON c.id = r.course_id
      JOIN public.departments d ON d.id = c.department_id
      LEFT JOIN LATERAL (
        SELECT rw.opens_at, rw.closes_at
        FROM public.registration_windows rw
        WHERE rw.semester_id = p_semester_id AND rw.college_id = v_college
          AND rw.is_published
          AND (rw.course_id = c.id OR rw.course_id IS NULL)
          AND (rw.department_id = d.id OR rw.department_id IS NULL)
        ORDER BY (rw.course_id IS NOT NULL) DESC,
                 (rw.department_id IS NOT NULL) DESC
        LIMIT 1
      ) w ON true
      WHERE d.college_id = v_college
    )
    SELECT max(w.opens_at) + coalesce(v_snapshot.opens_after, interval '0 seconds'),
           min(w.closes_at)
      INTO v_open, v_close
    FROM windows w
    WHERE w.opens_at IS NOT NULL;
    IF (SELECT count(DISTINCT x) FROM unnest(p_course_ids) x)
       <> (SELECT count(*) FROM public.courses c JOIN public.departments d
           ON d.id = c.department_id WHERE c.id = ANY(p_course_ids)
             AND d.college_id = v_college) THEN
      RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'forbidden';
    END IF;
  END IF;
  RETURN jsonb_build_object(
    'semester_id', p_semester_id,
    'cumulative_gpa', v_snapshot.cumulative_gpa,
    'priority_tier', v_snapshot.tier,
    'priority_opens_at', v_open,
    'registration_closes_at', v_close,
    'server_now', v_now,
    'status', CASE WHEN v_open IS NULL OR v_close IS NULL THEN 'unconfigured'
      WHEN v_now >= v_close THEN 'closed'
      WHEN v_now < v_open THEN 'priority_not_open'
      ELSE 'open' END
  );
END;
$$;

CREATE UNIQUE INDEX course_sections_course_group_unique
  ON public.course_sections(course_id, registration_group_id)
  WHERE registration_group_id IS NOT NULL;
CREATE UNIQUE INDEX course_sub_sections_course_section_unique
  ON public.course_sub_sections(section_id, registration_section_id)
  WHERE registration_section_id IS NOT NULL;

CREATE OR REPLACE FUNCTION public.s1_schedule_conflicts(
  p_schedule_id uuid, p_semester_id uuid, p_group_id uuid,
  p_section_id uuid, p_day public.day_of_week,
  p_start_time time, p_end_time time,
  p_professor_id uuid, p_teaching_assistant_id uuid, p_room text, p_building text
)
RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
  v_conflicts jsonb;
BEGIN
  SELECT coalesce(jsonb_agg(DISTINCT cause ORDER BY cause), '[]'::jsonb)
  INTO v_conflicts
  FROM (
    SELECT unnest(array_remove(ARRAY[
      CASE WHEN s.registration_group_id = p_group_id
        AND (p_section_id IS NULL OR s.registration_section_id IS NULL)
        THEN 'group:' || c.code || ':' || rg.name END,
      CASE WHEN p_section_id IS NOT NULL
        AND s.registration_section_id = p_section_id
        THEN 'section:' || c.code || ':' || rs.name END,
      CASE WHEN coalesce(s.professor_id, c.professor_id) = p_professor_id
        AND p_professor_id IS NOT NULL
        THEN 'professor:' || coalesce(pp.full_name, c.code) END,
      CASE WHEN s.teaching_assistant_id = p_teaching_assistant_id
        AND p_teaching_assistant_id IS NOT NULL
        THEN 'teaching_assistant:' || coalesce(tp.full_name, c.code) END,
      CASE WHEN p_room IS NOT NULL AND lower(btrim(s.room)) = lower(btrim(p_room))
        AND coalesce(lower(btrim(s.building)), '') = coalesce(lower(btrim(p_building)), '')
        THEN 'room:' || coalesce(s.building || ' ', '') || s.room END
    ], NULL)) AS cause
    FROM public.schedules s
    JOIN public.courses c ON c.id = s.course_id
    LEFT JOIN public.registration_groups rg ON rg.id = s.registration_group_id
    LEFT JOIN public.registration_sections rs ON rs.id = s.registration_section_id
    LEFT JOIN public.profiles pp ON pp.id = coalesce(s.professor_id, c.professor_id)
    LEFT JOIN public.profiles tp ON tp.id = s.teaching_assistant_id
    WHERE s.semester_id = p_semester_id AND s.day = p_day
      AND s.start_time < p_end_time AND s.end_time > p_start_time
      AND s.id IS DISTINCT FROM p_schedule_id
      AND (
        (s.registration_group_id = p_group_id
          AND (p_section_id IS NULL OR s.registration_section_id IS NULL))
        OR (p_section_id IS NOT NULL AND s.registration_section_id = p_section_id)
        OR (p_professor_id IS NOT NULL
            AND coalesce(s.professor_id, c.professor_id) = p_professor_id)
        OR (p_teaching_assistant_id IS NOT NULL
            AND s.teaching_assistant_id = p_teaching_assistant_id)
        OR (p_room IS NOT NULL AND lower(btrim(s.room)) = lower(btrim(p_room))
            AND coalesce(lower(btrim(s.building)), '') = coalesce(lower(btrim(p_building)), ''))
      )
  ) conflicts
  WHERE cause IS NOT NULL;
  RETURN v_conflicts;
END;
$$;

CREATE OR REPLACE FUNCTION public.preview_schedule_conflicts(
  p_course_id uuid, p_semester_id uuid, p_group_id uuid,
  p_section_id uuid, p_day public.day_of_week,
  p_start_time time, p_end_time time,
  p_professor_id uuid, p_teaching_assistant_id uuid, p_room text, p_building text
)
RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
  v_course public.courses%ROWTYPE;
  v_group public.registration_groups%ROWTYPE;
BEGIN
  SELECT * INTO v_course FROM public.courses WHERE id = p_course_id;
  SELECT * INTO v_group FROM public.registration_groups WHERE id = p_group_id;
  IF auth.uid() IS NULL OR v_course.id IS NULL OR v_group.id IS NULL
     OR v_group.semester_id <> p_semester_id
     OR NOT public.s1_can_manage_academic_scope(
       v_group.college_id, v_course.department_id, p_course_id)
     OR p_professor_id IS DISTINCT FROM v_course.professor_id THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'forbidden';
  END IF;
  IF p_section_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM public.registration_sections s
    WHERE s.id = p_section_id AND s.group_id = p_group_id) THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'validation';
  END IF;
  IF p_start_time IS NULL OR p_end_time IS NULL OR p_start_time >= p_end_time
     OR p_day IS NULL THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'validation';
  END IF;
  IF p_teaching_assistant_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM public.teaching_assistants ta
    WHERE ta.profile_id = p_teaching_assistant_id
      AND ta.professor_id = p_professor_id AND ta.is_active
      AND (ta.course_id IS NULL OR ta.course_id = p_course_id)) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'forbidden';
  END IF;
  RETURN public.s1_schedule_conflicts(
    NULL, p_semester_id, p_group_id, p_section_id, p_day,
    p_start_time, p_end_time, p_professor_id,
    p_teaching_assistant_id, p_room, p_building);
END;
$$;

CREATE OR REPLACE FUNCTION public.preview_schedule_time_slots(
  p_course_id uuid, p_semester_id uuid, p_group_id uuid,
  p_section_id uuid, p_day public.day_of_week,
  p_duration_minutes integer,
  p_professor_id uuid, p_teaching_assistant_id uuid,
  p_room text, p_building text
)
RETURNS TABLE(start_time time, end_time time, conflicts jsonb)
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
  v_course public.courses%ROWTYPE;
  v_group public.registration_groups%ROWTYPE;
BEGIN
  SELECT * INTO v_course FROM public.courses WHERE id = p_course_id;
  SELECT * INTO v_group FROM public.registration_groups WHERE id = p_group_id;
  IF auth.uid() IS NULL OR v_course.id IS NULL OR v_group.id IS NULL
     OR v_group.semester_id <> p_semester_id
     OR NOT public.s1_can_manage_academic_scope(
       v_group.college_id, v_course.department_id, p_course_id)
     OR p_professor_id IS DISTINCT FROM v_course.professor_id THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'forbidden';
  END IF;
  IF p_section_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM public.registration_sections s
    WHERE s.id = p_section_id AND s.group_id = p_group_id) THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'validation';
  END IF;
  IF p_day IS NULL OR p_duration_minutes NOT BETWEEN 15 AND 720 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'validation';
  END IF;
  IF p_teaching_assistant_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM public.teaching_assistants ta
    WHERE ta.profile_id = p_teaching_assistant_id
      AND ta.professor_id = p_professor_id AND ta.is_active
      AND (ta.course_id IS NULL OR ta.course_id = p_course_id)) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'forbidden';
  END IF;
  RETURN QUERY
  SELECT candidate.starts::time,
         (candidate.starts + make_interval(mins => p_duration_minutes))::time,
         public.s1_schedule_conflicts(
           NULL, p_semester_id, p_group_id, p_section_id, p_day,
           candidate.starts::time,
           (candidate.starts + make_interval(mins => p_duration_minutes))::time,
           p_professor_id, p_teaching_assistant_id, p_room, p_building)
  FROM generate_series(
    timestamp '2000-01-01 07:00:00',
    timestamp '2000-01-01 21:30:00', interval '30 minutes'
  ) AS candidate(starts)
  WHERE candidate.starts + make_interval(mins => p_duration_minutes)
        <= timestamp '2000-01-01 22:00:00'
  ORDER BY candidate.starts;
END;
$$;

CREATE OR REPLACE FUNCTION public.save_schedule_slot(
  p_schedule_id uuid, p_course_id uuid, p_semester_id uuid,
  p_group_id uuid, p_section_id uuid, p_day public.day_of_week,
  p_start_time time, p_end_time time, p_schedule_type text,
  p_professor_id uuid, p_teaching_assistant_id uuid,
  p_room text, p_building text
)
RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_course public.courses%ROWTYPE;
  v_group public.registration_groups%ROWTYPE;
  v_section public.registration_sections%ROWTYPE;
  v_course_section uuid;
  v_course_sub_section uuid;
  v_id uuid;
  v_conflicts jsonb;
  v_ta_ok boolean;
BEGIN
  IF v_actor IS NULL OR p_start_time IS NULL OR p_end_time IS NULL
     OR p_start_time >= p_end_time OR p_day IS NULL
     OR p_schedule_type NOT IN ('lecture', 'lab', 'tutorial', 'online') THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'validation';
  END IF;
  SELECT * INTO v_course FROM public.courses WHERE id = p_course_id;
  SELECT * INTO v_group FROM public.registration_groups WHERE id = p_group_id;
  IF NOT FOUND OR v_course.id IS NULL OR NOT v_course.is_active
     OR v_group.semester_id <> p_semester_id
     OR v_course.department_id IS NULL
     OR NOT EXISTS (SELECT 1 FROM public.departments d
         WHERE d.id = v_course.department_id AND d.college_id = v_group.college_id)
     OR NOT public.s1_can_manage_academic_scope(
         v_group.college_id, v_course.department_id, p_course_id) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'forbidden';
  END IF;
  IF p_professor_id IS DISTINCT FROM v_course.professor_id
     OR p_professor_id IS NULL THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'forbidden';
  END IF;
  IF p_section_id IS NOT NULL THEN
    SELECT * INTO v_section FROM public.registration_sections
      WHERE id = p_section_id AND group_id = p_group_id;
    IF NOT FOUND THEN
      RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'validation';
    END IF;
  END IF;
  IF p_teaching_assistant_id IS NOT NULL THEN
    SELECT EXISTS (SELECT 1 FROM public.teaching_assistants ta
      WHERE ta.profile_id = p_teaching_assistant_id
        AND ta.professor_id = p_professor_id AND ta.is_active
        AND (ta.course_id IS NULL OR ta.course_id = p_course_id)) INTO v_ta_ok;
    IF NOT v_ta_ok THEN
      RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'forbidden';
    END IF;
  END IF;
  -- Serialize schedule writes with each other and with the registration RPC.
  -- The builder is a low-volume workflow; one stable key avoids a race when a
  -- slot is moved across days while a student confirms their cohort.
  PERFORM pg_advisory_xact_lock(hashtextextended(
    'horus:s1:schedule-integrity', 0));
  v_conflicts := public.s1_schedule_conflicts(
    p_schedule_id, p_semester_id, p_group_id, p_section_id, p_day,
    p_start_time, p_end_time, p_professor_id,
    p_teaching_assistant_id, p_room, p_building);
  IF jsonb_array_length(v_conflicts) > 0 THEN
    RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'schedule_conflict',
      DETAIL = jsonb_build_object('conflicts', v_conflicts)::text;
  END IF;

  INSERT INTO public.course_sections
    (course_id, name, semester, semester_id, max_students, registration_group_id)
  VALUES (p_course_id, v_group.name,
          (SELECT code FROM public.semesters WHERE id = p_semester_id),
          p_semester_id, v_group.capacity, p_group_id)
  ON CONFLICT (course_id, registration_group_id) WHERE registration_group_id IS NOT NULL
  DO UPDATE SET max_students = excluded.max_students
  RETURNING id INTO v_course_section;

  INSERT INTO public.course_sub_sections
    (section_id, name, max_students, registration_section_id)
  SELECT v_course_section, rs.name, rs.capacity, rs.id
  FROM public.registration_sections rs WHERE rs.group_id = p_group_id
  ON CONFLICT (section_id, registration_section_id)
    WHERE registration_section_id IS NOT NULL
  DO UPDATE SET max_students = excluded.max_students;

  IF p_section_id IS NOT NULL THEN
    SELECT id INTO v_course_sub_section FROM public.course_sub_sections
    WHERE section_id = v_course_section AND registration_section_id = p_section_id;
  END IF;

  IF p_schedule_id IS NULL THEN
    INSERT INTO public.schedules
      (course_id, day, start_time, end_time, room, building, schedule_type,
       section_name, sub_section_name, semester, semester_id,
       registration_group_id, registration_section_id, course_section_id,
       course_sub_section_id, professor_id, teaching_assistant_id)
    VALUES (p_course_id, p_day, p_start_time, p_end_time, nullif(btrim(p_room), ''),
      nullif(btrim(p_building), ''), p_schedule_type, v_group.name,
      v_section.name, (SELECT code FROM public.semesters WHERE id = p_semester_id),
      p_semester_id, p_group_id, p_section_id, v_course_section,
      v_course_sub_section, p_professor_id, p_teaching_assistant_id)
    RETURNING id INTO v_id;
  ELSE
    IF NOT EXISTS (SELECT 1 FROM public.schedules old
        WHERE old.id = p_schedule_id AND public.s1_can_manage_academic_scope(
          (SELECT college_id FROM public.registration_groups WHERE id = old.registration_group_id),
          (SELECT department_id FROM public.courses WHERE id = old.course_id),
          old.course_id)) THEN
      RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'forbidden';
    END IF;
    UPDATE public.schedules SET
      course_id = p_course_id, day = p_day, start_time = p_start_time,
      end_time = p_end_time, room = nullif(btrim(p_room), ''),
      building = nullif(btrim(p_building), ''), schedule_type = p_schedule_type,
      section_name = v_group.name,
      sub_section_name = CASE WHEN p_section_id IS NULL THEN NULL ELSE v_section.name END,
      semester = (SELECT code FROM public.semesters WHERE id = p_semester_id),
      semester_id = p_semester_id, registration_group_id = p_group_id,
      registration_section_id = p_section_id, course_section_id = v_course_section,
      course_sub_section_id = v_course_sub_section, professor_id = p_professor_id,
      teaching_assistant_id = p_teaching_assistant_id
    WHERE id = p_schedule_id RETURNING id INTO v_id;
  END IF;
  RETURN v_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.delete_schedule_slot(p_schedule_id uuid)
RETURNS void
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
  v_semester_id uuid;
BEGIN
  SELECT s.semester_id INTO v_semester_id
  FROM public.schedules s
  WHERE s.id = p_schedule_id
    AND public.s1_can_manage_academic_scope(
      (SELECT g.college_id FROM public.registration_groups g
       WHERE g.id = s.registration_group_id),
      (SELECT c.department_id FROM public.courses c WHERE c.id = s.course_id),
      s.course_id);
  IF v_semester_id IS NULL THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'forbidden';
  END IF;
  PERFORM pg_advisory_xact_lock(hashtextextended(
    'horus:s1:schedule-integrity', 0));
  DELETE FROM public.schedules s WHERE s.id = p_schedule_id
    AND public.s1_can_manage_academic_scope(
      (SELECT g.college_id FROM public.registration_groups g
       WHERE g.id = s.registration_group_id),
      (SELECT c.department_id FROM public.courses c WHERE c.id = s.course_id),
      s.course_id);
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'forbidden';
  END IF;
END;
$$;

CREATE OR REPLACE FUNCTION public.confirm_student_registration(
  p_semester_id uuid, p_group_id uuid, p_section_id uuid, p_course_ids uuid[]
)
RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
  v_student uuid := auth.uid();
  v_profile public.profiles%ROWTYPE;
  v_snapshot public.registration_priority_snapshots%ROWTYPE;
  v_group public.registration_groups%ROWTYPE;
  v_section public.registration_sections%ROWTYPE;
  v_semester public.semesters%ROWTYPE;
  v_course record;
  v_course_section public.course_sections%ROWTYPE;
  v_course_sub_section public.course_sub_sections%ROWTYPE;
  v_window record;
  v_window_count integer := 0;
  v_min_open timestamptz;
  v_max_close timestamptz;
  v_now timestamptz;
  v_credits integer;
  v_max_credits integer;
  v_registered integer;
  v_selected_count integer;
  v_schedule_conflict boolean;
BEGIN
  IF v_student IS NULL OR NOT public.has_permission('courses.enroll') THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'unauthorized';
  END IF;
  PERFORM pg_advisory_xact_lock(hashtextextended(
    v_student::text || ':' || p_semester_id::text, 0));
  SELECT * INTO v_profile FROM public.profiles
  WHERE id = v_student AND is_active AND NOT is_banned AND deleted_at IS NULL;
  IF NOT FOUND OR v_profile.college_id IS NULL THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'forbidden';
  END IF;
  SELECT * INTO v_semester FROM public.semesters
  WHERE id = p_semester_id AND is_active;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'course_unavailable';
  END IF;
  PERFORM pg_advisory_xact_lock(hashtextextended(
    'horus:s1:schedule-integrity', 0));
  IF p_course_ids IS NULL OR cardinality(p_course_ids) = 0
     OR (SELECT count(DISTINCT id) FROM unnest(p_course_ids) id)
        <> cardinality(p_course_ids) THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'validation';
  END IF;
  IF EXISTS (SELECT 1 FROM public.student_registrations sr
      WHERE sr.student_id = v_student
        AND (sr.semester_id = p_semester_id OR sr.semester = v_semester.code)) THEN
    RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'already_registered';
  END IF;

  SELECT * INTO v_group FROM public.registration_groups
  WHERE id = p_group_id AND semester_id = p_semester_id
    AND college_id = v_profile.college_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'group_mismatch';
  END IF;
  SELECT * INTO v_section FROM public.registration_sections
  WHERE id = p_section_id AND group_id = p_group_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'section_mismatch';
  END IF;
  SELECT * INTO v_snapshot FROM public.registration_priority_snapshots
  WHERE semester_id = p_semester_id AND college_id = v_profile.college_id
    AND student_id = v_student;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'course_unavailable',
      DETAIL = 'Registration priority has not been published.';
  END IF;
  v_max_credits := CASE WHEN v_snapshot.cumulative_gpa < 2.00 THEN 12 ELSE 18 END;
  SELECT coalesce(sum(c.credit_hours), 0)::integer, count(*)::integer
    INTO v_credits, v_selected_count
  FROM public.courses c WHERE c.id = ANY(p_course_ids);
  IF v_selected_count <> cardinality(p_course_ids)
     OR EXISTS (SELECT 1 FROM public.courses c
       JOIN public.departments d ON d.id = c.department_id
       WHERE c.id = ANY(p_course_ids) AND d.college_id <> v_profile.college_id) THEN
    RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'course_unavailable';
  END IF;
  IF v_credits < 9 THEN
    RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'below_minimum_credits',
      DETAIL = jsonb_build_object('minimum', 9, 'selected', v_credits)::text;
  END IF;
  IF v_credits > v_max_credits THEN
    RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'above_maximum_credits',
      DETAIL = jsonb_build_object('maximum', v_max_credits, 'selected', v_credits)::text;
  END IF;

  FOR v_course IN
    SELECT c.id, c.credit_hours, c.is_active, c.department_id, d.college_id
    FROM public.courses c JOIN public.departments d ON d.id = c.department_id
    WHERE c.id = ANY(p_course_ids) ORDER BY c.id
  LOOP
    IF NOT v_course.is_active THEN
      RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'course_unavailable';
    END IF;
    SELECT * INTO v_course_section FROM public.course_sections cs
    WHERE cs.course_id = v_course.id
      AND cs.semester_id = p_semester_id
      AND cs.registration_group_id = p_group_id
      AND cs.name = v_group.name
    FOR UPDATE;
    IF NOT FOUND THEN
      RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'group_mismatch';
    END IF;
    SELECT * INTO v_course_sub_section FROM public.course_sub_sections css
    WHERE css.section_id = v_course_section.id
      AND css.registration_section_id = p_section_id
      AND css.name = v_section.name
    FOR UPDATE;
    IF NOT FOUND THEN
      RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'section_mismatch';
    END IF;
    IF NOT public.has_satisfied_course_prerequisites(v_student, v_course.id) THEN
      RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'prerequisite_missing',
        DETAIL = jsonb_build_object('course_id', v_course.id)::text;
    END IF;
    SELECT count(*) INTO v_registered FROM public.student_course_registrations r
    WHERE r.course_id = v_course.id AND r.semester_id = p_semester_id
      AND r.course_sub_section_id = v_course_sub_section.id;
    IF v_registered >= least(v_course_section.max_students,
                             v_course_sub_section.max_students,
                             v_group.capacity, v_section.capacity) THEN
      RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'section_full',
        DETAIL = jsonb_build_object('section_id', p_section_id)::text;
    END IF;

    SELECT w.opens_at + v_snapshot.opens_after AS opens_at, w.closes_at
      INTO v_window
    FROM public.registration_windows w
    WHERE w.semester_id = p_semester_id AND w.college_id = v_profile.college_id
      AND w.is_published
      AND (w.course_id = v_course.id OR w.course_id IS NULL)
      AND (w.department_id = v_course.department_id OR w.department_id IS NULL)
    ORDER BY (w.course_id IS NOT NULL) DESC,
             (w.department_id IS NOT NULL) DESC
    LIMIT 1;
    IF NOT FOUND THEN
      RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'registration_closed';
    END IF;
    v_window_count := v_window_count + 1;
    v_min_open := greatest(coalesce(v_min_open, v_window.opens_at), v_window.opens_at);
    v_max_close := least(coalesce(v_max_close, v_window.closes_at), v_window.closes_at);
    IF NOT EXISTS (SELECT 1 FROM public.schedules s
        WHERE s.course_id = v_course.id AND s.semester_id = p_semester_id
          AND s.registration_group_id = p_group_id
          AND (s.registration_section_id IS NULL
               OR s.registration_section_id = p_section_id)) THEN
      RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'schedule_data_invalid',
        DETAIL = jsonb_build_object('course_id', v_course.id)::text;
    END IF;
  END LOOP;
  IF v_window_count <> v_selected_count THEN
    RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'registration_closed';
  END IF;
  v_now := clock_timestamp();
  IF v_now >= v_max_close THEN
    RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'registration_closed',
      DETAIL = jsonb_build_object('closes_at', v_max_close)::text;
  END IF;
  IF v_now < v_min_open THEN
    RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'priority_window_not_open',
      DETAIL = jsonb_build_object('opens_at', v_min_open)::text;
  END IF;
  SELECT count(*) INTO v_registered FROM public.student_registrations sr
  WHERE sr.registration_group_id = p_group_id;
  IF v_registered >= v_group.capacity THEN
    RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'group_full';
  END IF;
  SELECT count(*) INTO v_registered FROM public.student_registrations sr
  WHERE sr.registration_section_id = p_section_id;
  IF v_registered >= v_section.capacity THEN
    RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'section_full',
      DETAIL = jsonb_build_object('section_id', p_section_id)::text;
  END IF;

  SELECT EXISTS (
    SELECT 1 FROM public.schedules a JOIN public.schedules b
      ON a.course_id < b.course_id
     AND a.semester_id = b.semester_id AND a.day = b.day
     AND a.start_time < b.end_time AND a.end_time > b.start_time
    WHERE a.semester_id = p_semester_id AND a.registration_group_id = p_group_id
      AND b.registration_group_id = p_group_id
      AND (a.registration_section_id IS NULL OR a.registration_section_id = p_section_id)
      AND (b.registration_section_id IS NULL OR b.registration_section_id = p_section_id)
      AND a.course_id = ANY(p_course_ids) AND b.course_id = ANY(p_course_ids)
  ) INTO v_schedule_conflict;
  IF v_schedule_conflict THEN
    RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'schedule_data_invalid';
  END IF;

  INSERT INTO public.student_registrations
    (student_id, semester, semester_id, section_name, sub_section_name,
     registration_group_id, registration_section_id)
  VALUES (v_student, v_semester.code, p_semester_id, v_group.name, v_section.name,
          p_group_id, p_section_id);

  FOR v_course IN
    SELECT c.id, c.professor_id, c.credit_hours, c.department_id
    FROM public.courses c WHERE c.id = ANY(p_course_ids) ORDER BY c.id
  LOOP
    SELECT * INTO v_course_section FROM public.course_sections cs
    WHERE cs.course_id = v_course.id AND cs.semester_id = p_semester_id
      AND cs.registration_group_id = p_group_id;
    SELECT * INTO v_course_sub_section FROM public.course_sub_sections css
    WHERE css.section_id = v_course_section.id
      AND css.registration_section_id = p_section_id;
    INSERT INTO public.student_course_registrations
      (student_id, course_id, semester, semester_id, section_name,
       sub_section_name, course_section_id, course_sub_section_id)
    VALUES (v_student, v_course.id, v_semester.code, p_semester_id,
      v_group.name, v_section.name, v_course_section.id, v_course_sub_section.id);
    INSERT INTO public.enrollments
      (student_id, course_id, status, semester, semester_id, enrolled_at, approved_at)
    VALUES (v_student, v_course.id, 'approved'::public.enrollment_status,
      v_semester.code, p_semester_id, v_now, v_now);
  END LOOP;
  RETURN jsonb_build_object(
    'status', 'registered', 'student_id', v_student, 'semester_id', p_semester_id,
    'group_id', p_group_id, 'section_id', p_section_id,
    'priority_tier', v_snapshot.tier, 'cumulative_gpa', v_snapshot.cumulative_gpa,
    'credits', v_credits, 'registered_at', v_now);
EXCEPTION
  WHEN unique_violation THEN
    RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = 'already_registered';
END;
$$;

CREATE OR REPLACE FUNCTION public.refresh_registration_capacity_event()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
DECLARE
  v_section_id uuid;
BEGIN
  v_section_id := coalesce(NEW.registration_section_id, OLD.registration_section_id);
  IF v_section_id IS NULL THEN RETURN NULL; END IF;
  INSERT INTO public.registration_capacity_events(section_id, registered_count, capacity)
  SELECT rs.id, count(sr.student_id)::integer, rs.capacity
  FROM public.registration_sections rs
  LEFT JOIN public.student_registrations sr ON sr.registration_section_id = rs.id
  WHERE rs.id = v_section_id
  GROUP BY rs.id, rs.capacity
  ON CONFLICT (section_id) DO UPDATE SET
    registered_count = excluded.registered_count,
    capacity = excluded.capacity,
    updated_at = now();
  RETURN NULL;
END;
$$;
CREATE TRIGGER student_registration_capacity_event
  AFTER INSERT OR UPDATE OR DELETE ON public.student_registrations
  FOR EACH ROW EXECUTE FUNCTION public.refresh_registration_capacity_event();

CREATE POLICY registration_groups_read_student_or_manager
  ON public.registration_groups FOR SELECT TO authenticated
  USING (
    public.s1_is_active_student_in_college(registration_groups.college_id)
    OR public.s1_can_manage_academic_scope(college_id)
  );
CREATE POLICY registration_sections_read_student_or_manager
  ON public.registration_sections FOR SELECT TO authenticated
  USING (EXISTS (SELECT 1 FROM public.registration_groups g
    WHERE g.id = group_id AND (
      public.s1_is_active_student_in_college(g.college_id)
      OR public.s1_can_manage_academic_scope(g.college_id))));
CREATE POLICY registration_windows_read_student_or_manager
  ON public.registration_windows FOR SELECT TO authenticated
  USING (
    public.s1_is_active_student_in_college(registration_windows.college_id)
    OR public.s1_can_manage_academic_scope(college_id, department_id, course_id)
  );
CREATE POLICY registration_priority_bands_read_scope
  ON public.registration_priority_bands FOR SELECT TO authenticated
  USING (college_id IS NULL OR public.s1_is_active_student_in_college(college_id));
CREATE POLICY registration_priority_snapshots_read_owner
  ON public.registration_priority_snapshots FOR SELECT TO authenticated
  USING (student_id = (SELECT auth.uid()) AND public.has_permission('courses.enroll'));
CREATE POLICY registration_capacity_events_read_college
  ON public.registration_capacity_events FOR SELECT TO authenticated
  USING (EXISTS (
    SELECT 1 FROM public.registration_sections rs
    JOIN public.registration_groups g ON g.id = rs.group_id
    WHERE rs.id = registration_capacity_events.section_id
      AND public.s1_is_active_student_in_college(g.college_id)));

DROP POLICY IF EXISTS sections_manage_scope ON public.course_sections;
DROP POLICY IF EXISTS subsections_manage_scope ON public.course_sub_sections;
DROP POLICY IF EXISTS schedules_manage_scope ON public.schedules;
DROP POLICY IF EXISTS student_registrations_write_owner ON public.student_registrations;
DROP POLICY IF EXISTS student_registrations_update_owner ON public.student_registrations;
DROP POLICY IF EXISTS student_registrations_delete_owner ON public.student_registrations;
DROP POLICY IF EXISTS student_course_regs_insert_owner ON public.student_course_registrations;
DROP POLICY IF EXISTS student_course_regs_update_owner ON public.student_course_registrations;
DROP POLICY IF EXISTS student_course_regs_delete_owner ON public.student_course_registrations;

REVOKE INSERT, UPDATE, DELETE ON public.student_registrations,
  public.student_course_registrations, public.course_sections,
  public.course_sub_sections, public.schedules FROM PUBLIC, anon, authenticated;
GRANT SELECT ON public.registration_groups, public.registration_sections,
  public.registration_windows, public.registration_priority_bands,
  public.registration_priority_snapshots, public.registration_capacity_events,
  public.registration_section_availability TO authenticated;
REVOKE ALL ON public.registration_priority_publications FROM PUBLIC, anon, authenticated;
REVOKE INSERT, UPDATE, DELETE ON public.registration_groups,
  public.registration_sections, public.registration_windows,
  public.registration_priority_bands, public.registration_priority_snapshots,
  public.registration_capacity_events FROM PUBLIC, anon, authenticated;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime')
     AND NOT EXISTS (SELECT 1 FROM pg_publication_tables
       WHERE pubname = 'supabase_realtime' AND schemaname = 'public'
         AND tablename = 'registration_capacity_events') THEN
    ALTER PUBLICATION supabase_realtime
      ADD TABLE public.registration_capacity_events;
  END IF;
END;
$$;

REVOKE ALL ON FUNCTION public.s1_can_manage_academic_scope(uuid, uuid, uuid)
  FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.s1_is_active_student_in_college(uuid)
  FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.get_schedule_builder_courses(uuid),
  public.get_schedule_builder_groups(uuid),
  public.get_schedule_builder_sections(uuid),
  public.get_schedule_builder_teaching_assistants(uuid),
  public.get_registration_priority_bands(uuid)
  FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.preview_schedule_time_slots(
  uuid, uuid, uuid, uuid, public.day_of_week, integer, uuid, uuid, text, text)
  FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.s1_schedule_conflicts(
  uuid, uuid, uuid, uuid, public.day_of_week, time, time, uuid, uuid, text, text)
  FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.refresh_registration_capacity_event()
  FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.create_registration_group(uuid, uuid, text, integer, text[]),
  public.set_registration_group_capacity(uuid, integer),
  public.set_registration_priority_bands(uuid, jsonb),
  public.publish_registration_priority_snapshot(uuid, uuid),
  public.save_registration_window(uuid, uuid, uuid, uuid, timestamptz, timestamptz),
  public.get_my_registration_status(uuid, uuid[]),
  public.get_registration_priority_bands(uuid),
  public.preview_schedule_conflicts(uuid, uuid, uuid, uuid, public.day_of_week,
    time, time, uuid, uuid, text, text),
  public.preview_schedule_time_slots(uuid, uuid, uuid, uuid, public.day_of_week,
    integer, uuid, uuid, text, text),
  public.save_schedule_slot(uuid, uuid, uuid, uuid, uuid, public.day_of_week,
    time, time, text, uuid, uuid, text, text),
  public.delete_schedule_slot(uuid),
  public.confirm_student_registration(uuid, uuid, uuid, uuid[])
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_registration_group(uuid, uuid, text, integer, text[]),
  public.set_registration_group_capacity(uuid, integer),
  public.set_registration_priority_bands(uuid, jsonb),
  public.publish_registration_priority_snapshot(uuid, uuid),
  public.save_registration_window(uuid, uuid, uuid, uuid, timestamptz, timestamptz),
  public.get_my_registration_status(uuid, uuid[]),
  public.preview_schedule_conflicts(uuid, uuid, uuid, uuid, public.day_of_week,
    time, time, uuid, uuid, text, text),
  public.preview_schedule_time_slots(uuid, uuid, uuid, uuid, public.day_of_week,
    integer, uuid, uuid, text, text),
  public.save_schedule_slot(uuid, uuid, uuid, uuid, uuid, public.day_of_week,
    time, time, text, uuid, uuid, text, text),
  public.delete_schedule_slot(uuid),
  public.confirm_student_registration(uuid, uuid, uuid, uuid[])
  TO authenticated;
GRANT EXECUTE ON FUNCTION public.s1_can_manage_academic_scope(uuid, uuid, uuid)
  TO authenticated;
GRANT EXECUTE ON FUNCTION public.s1_is_active_student_in_college(uuid)
  TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_schedule_builder_courses(uuid),
  public.get_schedule_builder_groups(uuid),
  public.get_schedule_builder_sections(uuid),
  public.get_schedule_builder_teaching_assistants(uuid),
  public.get_registration_priority_bands(uuid)
  TO authenticated;
