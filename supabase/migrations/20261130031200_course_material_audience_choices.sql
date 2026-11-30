-- Use the same live course scope required to create a material folder.
CREATE FUNCTION public.list_course_material_audience_choices(
  p_course_id uuid,
  p_audience text,
  p_search text DEFAULT '',
  p_offset integer DEFAULT 0,
  p_limit integer DEFAULT 25
)
RETURNS TABLE (subject_id uuid, label text)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  v_term_id uuid;
  v_college_id uuid;
  query text := lower(btrim(coalesce(p_search, '')));
BEGIN
  PERFORM private.require_academic_draft_folder_owner(p_course_id);
  IF p_audience IS NULL OR p_audience NOT IN ('section', 'group', 'student')
    OR char_length(query) > 120 OR p_offset IS NULL OR p_offset < 0
    OR p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 100 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'MATERIAL_AUDIENCE_QUERY_INVALID';
  END IF;

  SELECT course.semester_id, department.college_id INTO v_term_id, v_college_id
  FROM public.courses course
  JOIN public.departments department ON department.id = course.department_id
  JOIN public.semesters term ON term.id = course.semester_id AND term.is_active
  WHERE course.id = p_course_id;
  IF NOT FOUND THEN
    RETURN;
  END IF;

  RETURN QUERY
  SELECT choices.id, choices.name
  FROM (
    SELECT section.id, section.name
    FROM public.course_sections section
    WHERE p_audience = 'section'
      AND (section.course_id, section.semester_id) = (p_course_id, v_term_id)
    UNION ALL
    SELECT grp.id, grp.name
    FROM public.registration_groups grp
    WHERE p_audience = 'group'
      AND (grp.semester_id, grp.college_id) = (v_term_id, v_college_id)
      AND EXISTS (
        SELECT 1 FROM public.course_sections section
        WHERE (section.course_id, section.semester_id, section.registration_group_id)
          = (p_course_id, v_term_id, grp.id)
      )
    UNION ALL
    SELECT student.id, student.full_name
    FROM public.enrollments enrollment
    JOIN public.profiles student ON student.id = enrollment.student_id
    WHERE p_audience = 'student'
      AND (enrollment.course_id, enrollment.semester_id) = (p_course_id, v_term_id)
      AND enrollment.status = 'approved'
      AND private.course_material_student_is_enrolled(enrollment.student_id, p_course_id, v_term_id)
  ) choices
  WHERE query = '' OR strpos(lower(choices.name), query) > 0
  ORDER BY lower(choices.name), choices.id
  OFFSET p_offset LIMIT p_limit;
END;
$$;

REVOKE ALL ON FUNCTION public.list_course_material_audience_choices(uuid,text,text,integer,integer)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.list_course_material_audience_choices(uuid,text,text,integer,integer)
  TO authenticated;

CREATE FUNCTION public.can_create_course_material_folder(p_course_id uuid, p_parent_id uuid DEFAULT NULL)
RETURNS boolean LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor uuid := private.require_academic_draft_folder_owner(p_course_id);
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM public.courses course
    JOIN public.semesters term ON term.id = course.semester_id AND term.is_active
    WHERE course.id = p_course_id
  ) AND (
    p_parent_id IS NULL OR (
      private.academic_draft_folder_is_active(p_course_id, p_parent_id, actor)
      AND private.course_material_audience_root(p_parent_id, p_course_id, actor) IS NOT NULL
    )
  );
END;
$$;

REVOKE ALL ON FUNCTION public.can_create_course_material_folder(uuid,uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.can_create_course_material_folder(uuid,uuid)
  TO authenticated;
