-- Expose the course aggregate only to an authorized course owner or manager.
-- Reuse the direct-materials enrollment rule so invalid and ambiguous records
-- never count as active enrollment on a course overview.
CREATE FUNCTION public.get_course_workspace_enrollment_count(p_course_id uuid)
RETURNS bigint
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := academic_authz.require_live_request_actor();
  term_id uuid;
BEGIN
  SELECT course.semester_id INTO term_id
  FROM public.courses course
  JOIN public.departments department ON department.id = course.department_id
  JOIN public.profiles actor ON actor.id = actor_id AND actor.college_id = department.college_id
  JOIN public.semesters term ON term.id = course.semester_id AND term.is_active
  WHERE course.id = p_course_id AND course.is_active
    AND (public.can_manage_course(course.id) OR (
      course.professor_id = actor_id AND public.can_teach_course(course.id)
      AND public.has_permission('grades.manage')
    ));

  IF term_id IS NULL THEN
    RETURN NULL;
  END IF;

  RETURN (
    SELECT count(DISTINCT enrollment.student_id)
    FROM public.enrollments enrollment
    WHERE enrollment.course_id = p_course_id
      AND enrollment.semester_id = term_id
      AND enrollment.status = 'approved'
      AND private.course_material_student_is_enrolled(enrollment.student_id, p_course_id, term_id)
  );
END;
$$;

REVOKE ALL ON FUNCTION public.get_course_workspace_enrollment_count(uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.get_course_workspace_enrollment_count(uuid) TO authenticated;
