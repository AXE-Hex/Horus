-- Keep the existing calculation value and expose whether it has an official source.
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
    'has_official_gpa', v_snapshot.source_semester_gpa_id IS NOT NULL,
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
