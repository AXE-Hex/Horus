-- These relationships can support a future policy decision. They do not
-- activate a policy, expose a roster or give the caller academic privileges.
CREATE FUNCTION academic_authz.has_live_student_membership(
  p_resource_type text,
  p_resource_id uuid,
  p_semester_id uuid
) RETURNS boolean
LANGUAGE plpgsql STABLE SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_actor uuid := academic_authz.require_live_request_actor();
BEGIN
  RETURN EXISTS (
    SELECT 1
    FROM academic_authz.resolve_academic_resource_ancestry(p_resource_type,p_resource_id) target
    JOIN public.profiles actor ON actor.id=v_actor AND actor.college_id=target.college_id
    JOIN public.semesters term ON term.id=p_semester_id AND term.is_active IS TRUE
    WHERE target.course_id IS NOT NULL
      AND (
        SELECT count(*)=1 AND bool_and(e.status='approved')
        FROM public.enrollments e
        WHERE e.student_id=v_actor AND e.course_id=target.course_id AND e.semester_id=term.id
      )
      AND (target.course_section_id IS NULL OR EXISTS (
        SELECT 1
        FROM public.student_course_registrations course_registration
        CROSS JOIN LATERAL academic_authz.resolve_academic_term_scope(
          'course_sub_section',course_registration.course_sub_section_id,term.id) scoped
        JOIN public.student_registrations semester_registration
          ON semester_registration.student_id=v_actor AND semester_registration.semester_id=term.id
          AND semester_registration.registration_group_id=scoped.registration_group_id
          AND semester_registration.registration_section_id=scoped.registration_section_id
        WHERE course_registration.student_id=v_actor
          AND course_registration.semester_id=term.id
          AND course_registration.course_id=target.course_id
          AND course_registration.course_section_id=scoped.course_section_id
          AND scoped.course_id=target.course_id
          AND scoped.course_section_id=target.course_section_id
          AND (target.course_sub_section_id IS NULL OR scoped.course_sub_section_id=target.course_sub_section_id)
          AND NOT EXISTS (
            SELECT 1 FROM public.student_course_registrations other
            WHERE other.student_id=v_actor AND other.course_id=target.course_id
              AND other.semester_id=term.id AND other.id<>course_registration.id
          )
          AND NOT EXISTS (
            SELECT 1 FROM public.student_registrations other
            WHERE other.student_id=v_actor AND other.semester_id=term.id
              AND other.id<>semester_registration.id
          )
      ))
  );
END;
$$;
REVOKE ALL ON FUNCTION academic_authz.has_live_student_membership(text,uuid,uuid)
  FROM PUBLIC,anon,authenticated,service_role;
COMMENT ON FUNCTION academic_authz.has_live_student_membership(text,uuid,uuid) IS
 'Private current-session relationship evidence. Course membership requires one approved same-college enrollment in an active canonical term. Section/subsection additionally require exact consistent S1 cohort and roster FKs. Ambiguous, legacy text-only and withdrawn relationships do not qualify. No permission is issued.';
