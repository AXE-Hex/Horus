-- Reuse canonical S1 membership for caller checks and trusted session rosters.
CREATE FUNCTION academic_authz.student_matches_live_membership(
  p_student_id uuid,
  p_resource_type text,
  p_resource_id uuid,
  p_semester_id uuid
) RETURNS boolean
LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  SELECT EXISTS (
    SELECT 1
    FROM academic_authz.resolve_academic_resource_ancestry(p_resource_type,p_resource_id) target
    JOIN public.profiles actor ON actor.id=p_student_id AND actor.college_id=target.college_id
      AND actor.is_active AND NOT actor.is_banned AND actor.deleted_at IS NULL
    JOIN auth.users account ON account.id=actor.id AND account.deleted_at IS NULL
      AND (account.banned_until IS NULL OR account.banned_until<=statement_timestamp())
    JOIN public.semesters term ON term.id=p_semester_id AND term.is_active IS TRUE
    WHERE target.course_id IS NOT NULL
      AND (
        SELECT count(*)=1 AND bool_and(e.status='approved')
        FROM public.enrollments e
        WHERE e.student_id=p_student_id AND e.course_id=target.course_id AND e.semester_id=term.id
      )
      AND (target.course_section_id IS NULL OR EXISTS (
        SELECT 1
        FROM public.student_course_registrations course_registration
        CROSS JOIN LATERAL academic_authz.resolve_academic_term_scope(
          'course_sub_section',course_registration.course_sub_section_id,term.id) scoped
        JOIN public.student_registrations semester_registration
          ON semester_registration.student_id=p_student_id AND semester_registration.semester_id=term.id
          AND semester_registration.registration_group_id=scoped.registration_group_id
          AND semester_registration.registration_section_id=scoped.registration_section_id
        WHERE course_registration.student_id=p_student_id
          AND course_registration.semester_id=term.id
          AND course_registration.course_id=target.course_id
          AND course_registration.course_section_id=scoped.course_section_id
          AND scoped.course_id=target.course_id
          AND scoped.course_section_id=target.course_section_id
          AND (target.course_sub_section_id IS NULL OR scoped.course_sub_section_id=target.course_sub_section_id)
          AND NOT EXISTS (
            SELECT 1 FROM public.student_course_registrations other
            WHERE other.student_id=p_student_id AND other.course_id=target.course_id
              AND other.semester_id=term.id AND other.id<>course_registration.id
          )
          AND NOT EXISTS (
            SELECT 1 FROM public.student_registrations other
            WHERE other.student_id=p_student_id AND other.semester_id=term.id
              AND other.id<>semester_registration.id
          )
      ))
  );
$$;

CREATE OR REPLACE FUNCTION academic_authz.has_live_student_membership(
  p_resource_type text, p_resource_id uuid, p_semester_id uuid
) RETURNS boolean
LANGUAGE plpgsql STABLE SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_actor uuid := academic_authz.require_live_request_actor();
BEGIN
  RETURN academic_authz.student_matches_live_membership(
    v_actor, p_resource_type, p_resource_id, p_semester_id);
END;
$$;

CREATE FUNCTION academic_authz.resolve_staff_attendance_session(
  p_schedule_id uuid, p_occurrence_date date,
  p_required boolean DEFAULT true, p_checked_at timestamptz DEFAULT statement_timestamp()
)
RETURNS TABLE (
  schedule_id uuid, course_id uuid, semester_id uuid, college_id uuid,
  course_section_id uuid, course_sub_section_id uuid,
  starts_at timestamptz, ends_at timestamptz
)
LANGUAGE plpgsql STABLE SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_actor uuid := academic_authz.require_live_request_actor();
BEGIN
  RETURN QUERY
  SELECT slot.id, slot.course_id, slot.semester_id, scope.college_id,
         slot.course_section_id, slot.course_sub_section_id,
         (p_occurrence_date + slot.start_time) AT TIME ZONE 'Africa/Cairo',
         (p_occurrence_date + slot.end_time) AT TIME ZONE 'Africa/Cairo'
  FROM public.schedules slot
  JOIN public.semesters term ON term.id = slot.semester_id AND term.is_active
  CROSS JOIN LATERAL academic_authz.resolve_academic_term_scope(
    CASE WHEN slot.course_sub_section_id IS NULL THEN 'course_section'
         ELSE 'course_sub_section' END,
    coalesce(slot.course_sub_section_id, slot.course_section_id), slot.semester_id
  ) scope
  JOIN public.profiles actor ON actor.id = v_actor AND actor.college_id = scope.college_id
  WHERE slot.id = p_schedule_id
    AND slot.course_section_id IS NOT NULL
    AND (slot.sub_section_name IS NULL OR slot.course_sub_section_id IS NOT NULL)
    AND scope.course_id = slot.course_id
    AND scope.course_section_id = slot.course_section_id
    AND pg_catalog.isfinite(p_occurrence_date)
    AND p_occurrence_date BETWEEN term.start_date AND term.end_date
    AND extract(isodow FROM p_occurrence_date)::integer =
      pg_catalog.array_position(pg_catalog.enum_range(NULL::public.day_of_week), slot.day)
    AND public.can_teach_course(slot.course_id)
    AND EXISTS (
      SELECT 1
      FROM public.user_roles membership
      JOIN public.role_definitions role ON role.id = membership.role_id AND role.is_active
      JOIN public.role_permissions link ON link.role_id = role.id
      JOIN public.permissions permission ON permission.id = link.permission_id
      WHERE membership.user_id = v_actor
        AND membership.granted_at <= p_checked_at
        AND (membership.expires_at IS NULL OR membership.expires_at > p_checked_at)
        AND permission.code = 'attendance.manage'
        AND ((role.code IN ('professor', 'lecturer') AND slot.professor_id = v_actor)
          OR (role.code = 'teaching_assistant' AND slot.teaching_assistant_id = v_actor
            AND EXISTS (
              SELECT 1 FROM public.teaching_assistants assignment
              WHERE assignment.profile_id = v_actor AND assignment.course_id = slot.course_id
                AND assignment.is_active
            )))
    );

  IF NOT FOUND AND p_required THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ATTENDANCE_SESSION_UNAVAILABLE';
  END IF;
END;
$$;

CREATE FUNCTION academic_authz.list_staff_attendance_session_roster(
  p_schedule_id uuid, p_occurrence_date date
)
RETURNS TABLE (student_id uuid, full_name text, full_name_ar text)
LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  SELECT student.id, student.full_name, student.full_name_ar
  FROM academic_authz.resolve_staff_attendance_session(p_schedule_id, p_occurrence_date) scope
  JOIN public.enrollments enrollment
    ON enrollment.course_id = scope.course_id AND enrollment.semester_id = scope.semester_id
    AND enrollment.status = 'approved'
  JOIN public.profiles student ON student.id = enrollment.student_id
  WHERE academic_authz.student_matches_live_membership(
    student.id,
    CASE WHEN scope.course_sub_section_id IS NULL THEN 'course_section'
         ELSE 'course_sub_section' END,
    coalesce(scope.course_sub_section_id, scope.course_section_id),
    scope.semester_id)
  ORDER BY student.full_name, student.id;
$$;

REVOKE ALL ON FUNCTION academic_authz.student_matches_live_membership(uuid,text,uuid,uuid),
  academic_authz.resolve_staff_attendance_session(uuid,date,boolean,timestamptz),
  academic_authz.list_staff_attendance_session_roster(uuid,date)
  FROM PUBLIC, anon, authenticated, service_role;

COMMENT ON FUNCTION academic_authz.resolve_staff_attendance_session(uuid,date,boolean,timestamptz) IS
  'Private exact assigned timetable occurrence. Cairo wall times use the canonical term and S1 section identities.';
COMMENT ON FUNCTION academic_authz.list_staff_attendance_session_roster(uuid,date) IS
  'Private staff roster for one assigned occurrence, checked against current singular approved S1 membership.';
