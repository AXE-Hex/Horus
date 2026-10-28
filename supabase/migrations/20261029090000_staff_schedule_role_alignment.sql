-- Scope-preserving authorization repair for staff with multiple active roles.
-- No additional role permissions are granted by this migration.
-- All registration and schedule RPCs keep their existing call contracts.
--
-- Previous implementation selected get_my_role(), which returns only the
-- highest-priority assignment. A legitimate second assignment could not
-- authorize its own scoped operation. Evaluate EACH current assignment with
-- the permission granted to THAT role; never combine unrelated role grants.
CREATE OR REPLACE FUNCTION public.s1_can_manage_academic_scope(
  p_college_id uuid,
  p_department_id uuid DEFAULT NULL,
  p_course_id uuid DEFAULT NULL
)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public, auth
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.profiles actor
    JOIN public.user_roles ur ON ur.user_id = actor.id
    JOIN public.role_definitions rd ON rd.id = ur.role_id AND rd.is_active
    JOIN public.role_permissions rp ON rp.role_id = rd.id
    JOIN public.permissions perm ON perm.id = rp.permission_id
    WHERE actor.id = (SELECT auth.uid())
      AND actor.is_active AND NOT actor.is_banned
      AND actor.deleted_at IS NULL
      AND ur.granted_at <= now()
      AND (ur.expires_at IS NULL OR ur.expires_at > now())
      AND (
        (rd.code = 'dean'
          AND perm.code = 'courses.manage'
          AND actor.college_id = p_college_id)
        OR
        (rd.code = 'department_head'
          AND perm.code = 'courses.manage'
          AND actor.college_id = p_college_id
          AND actor.department_id = p_department_id)
        OR
        (rd.code = 'professor'
          AND perm.code = 'schedules.manage'
          AND p_course_id IS NOT NULL
          AND EXISTS (
            SELECT 1 FROM public.courses c
            WHERE c.id = p_course_id
              AND c.professor_id = actor.id
              AND c.department_id = p_department_id
          ))
      )
  );
$$;

REVOKE ALL ON FUNCTION public.s1_can_manage_academic_scope(uuid,uuid,uuid)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.s1_can_manage_academic_scope(uuid,uuid,uuid)
  TO authenticated;

-- Roster editing must never mark unapproved/pending students present.
-- Existing course assignment and recorded_by checks are retained.
ALTER POLICY attendance_insert_teacher ON public.attendance
  WITH CHECK (
    recorded_by = (SELECT auth.uid())
    AND public.has_permission('attendance.manage')
    AND public.can_teach_course(course_id)
    AND EXISTS (
      SELECT 1 FROM public.enrollments enrollment
      WHERE enrollment.student_id = attendance.student_id
        AND enrollment.course_id = attendance.course_id
        AND enrollment.status = 'approved'
    )
  );

-- A direct UPDATE or upsert-conflict path must satisfy the same enrollment
-- constraint; a hidden Flutter control cannot protect direct PostgREST calls.
ALTER POLICY attendance_update_teacher ON public.attendance
  USING (
    public.has_permission('attendance.manage')
    AND public.can_teach_course(course_id)
    AND EXISTS (
      SELECT 1 FROM public.enrollments enrollment
      WHERE enrollment.student_id = attendance.student_id
        AND enrollment.course_id = attendance.course_id
        AND enrollment.status = 'approved'
    )
  )
  WITH CHECK (
    public.has_permission('attendance.manage')
    AND public.can_teach_course(course_id)
    AND EXISTS (
      SELECT 1 FROM public.enrollments enrollment
      WHERE enrollment.student_id = attendance.student_id
        AND enrollment.course_id = attendance.course_id
        AND enrollment.status = 'approved'
    )
  );
