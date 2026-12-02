-- The advisory view requires a current assignment in the advisor's own
-- college, even when another responsibility grants broader academic reads.
CREATE FUNCTION public.get_assigned_advisor_action_plan(p_student_id uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY INVOKER SET search_path = ''
AS $$
DECLARE
  v_college_id uuid;
BEGIN
  SELECT p.college_id INTO v_college_id
  FROM public.profiles p
  WHERE p.id=(SELECT auth.uid());

  IF v_college_id IS NULL OR p_student_id IS NULL
     OR NOT public.has_permission('students.advise')
     OR NOT EXISTS (
       SELECT 1 FROM public.get_advisor_directory(v_college_id, true, false) student
       WHERE student.id=p_student_id
     )
  THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='ADVISOR_PLAN_UNAVAILABLE';
  END IF;

  RETURN (
    SELECT coalesce(jsonb_agg(
      jsonb_build_object(
        'id', plan.id,
        'student_id', plan.student_id,
        'semester', plan.semester,
        'semester_id', plan.semester_id,
        'year', plan.year,
        'course_id', plan.course_id,
        'status', plan.status,
        'grade_letter', plan.grade_letter,
        'notes', plan.notes,
        'created_at', plan.created_at,
        'courses', CASE WHEN course.id IS NOT NULL THEN jsonb_build_object(
          'name_en', course.name_en, 'name_ar', course.name_ar
        ) END
      ) ORDER BY plan.year, plan.created_at, plan.id
    ), '[]'::jsonb)
    FROM public.action_plan_items plan
    LEFT JOIN public.courses course ON course.id=plan.course_id
    WHERE plan.student_id=p_student_id
  );
END;
$$;

REVOKE ALL ON FUNCTION public.get_assigned_advisor_action_plan(uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.get_assigned_advisor_action_plan(uuid)
  TO authenticated;
