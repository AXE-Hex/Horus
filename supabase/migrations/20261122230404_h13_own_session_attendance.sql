CREATE INDEX attendance_session_marks_student_idx
  ON academic_authz.attendance_session_marks (student_id, occurrence_id);

-- Match the existing owner-only attendance history boundary. Enrollment is
-- checked when a mark is recorded. Former students can still read their own
-- historical marks while they retain the existing attendance.read capability.
CREATE FUNCTION public.list_my_attendance_session_marks(
  p_course_id uuid DEFAULT NULL, p_offset integer DEFAULT 0, p_limit integer DEFAULT 50
) RETURNS TABLE (
  id uuid, course_id uuid, occurrence_date date, status public.attendance_status,
  start_time time, end_time time, course_code text, course_name_en text, course_name_ar text
)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  v_actor uuid := academic_authz.require_live_request_actor();
BEGIN
  IF public.has_permission('attendance.read') IS NOT TRUE THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ATTENDANCE_HISTORY_UNAVAILABLE';
  END IF;
  IF p_offset IS NULL OR p_offset < 0 OR p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 100 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ATTENDANCE_PAGE_INVALID';
  END IF;

  RETURN QUERY
  SELECT mark.id, occurrence.course_id, occurrence.occurrence_date, mark.status,
    (occurrence.starts_at AT TIME ZONE 'Africa/Cairo')::time,
    (occurrence.ends_at AT TIME ZONE 'Africa/Cairo')::time,
    course.code, course.name_en, course.name_ar
  FROM academic_authz.attendance_session_marks mark
  JOIN academic_authz.attendance_session_occurrences occurrence ON occurrence.id = mark.occurrence_id
  LEFT JOIN public.courses course ON course.id = occurrence.course_id
  WHERE mark.student_id = v_actor AND (p_course_id IS NULL OR occurrence.course_id = p_course_id)
  ORDER BY occurrence.occurrence_date DESC, occurrence.starts_at DESC, mark.id DESC
  LIMIT p_limit OFFSET p_offset;
END;
$$;

REVOKE ALL ON FUNCTION public.list_my_attendance_session_marks(uuid,integer,integer)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.list_my_attendance_session_marks(uuid,integer,integer) TO authenticated;

COMMENT ON FUNCTION public.list_my_attendance_session_marks(uuid,integer,integer) IS
  'Live, caller-owned exact attendance history without staff identity or roster information.';
