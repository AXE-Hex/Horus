-- H13 prerequisite: resolve real database ancestry, never authorize an actor.
-- Resource tags deliberately match existing physical models. Programs, course
-- offerings and private conversations require separate reconciled contracts.
-- No client may invoke this helper; future vetted operations must independently
-- verify session, authority, membership, time, policy and hard-denial conditions.
CREATE FUNCTION academic_authz.resolve_academic_resource_ancestry(
  p_resource_type text,
  p_resource_id uuid
)
RETURNS TABLE (
  college_id uuid,
  department_id uuid,
  course_id uuid,
  course_section_id uuid,
  course_sub_section_id uuid
)
LANGUAGE sql STABLE SECURITY INVOKER
SET search_path = ''
AS $$
  SELECT c.id,NULL::uuid,NULL::uuid,NULL::uuid,NULL::uuid
  FROM public.colleges c
  WHERE p_resource_type='college' AND c.id=p_resource_id AND c.is_active IS TRUE
  UNION ALL
  SELECT c.id,d.id,NULL::uuid,NULL::uuid,NULL::uuid
  FROM public.departments d
  JOIN public.colleges c ON c.id=d.college_id AND c.is_active IS TRUE
  WHERE p_resource_type='department' AND d.id=p_resource_id AND d.is_active IS TRUE
  UNION ALL
  SELECT c.id,d.id,o.id,NULL::uuid,NULL::uuid
  FROM public.courses o
  JOIN public.departments d ON d.id=o.department_id AND d.is_active IS TRUE
  JOIN public.colleges c ON c.id=d.college_id AND c.is_active IS TRUE
  WHERE p_resource_type='course' AND o.id=p_resource_id AND o.is_active IS TRUE
  UNION ALL
  SELECT c.id,d.id,o.id,s.id,NULL::uuid
  FROM public.course_sections s
  JOIN public.courses o ON o.id=s.course_id AND o.is_active IS TRUE
  JOIN public.departments d ON d.id=o.department_id AND d.is_active IS TRUE
  JOIN public.colleges c ON c.id=d.college_id AND c.is_active IS TRUE
  WHERE p_resource_type='course_section' AND s.id=p_resource_id
  UNION ALL
  SELECT c.id,d.id,o.id,s.id,sub.id
  FROM public.course_sub_sections sub
  JOIN public.course_sections s ON s.id=sub.section_id
  JOIN public.courses o ON o.id=s.course_id AND o.is_active IS TRUE
  JOIN public.departments d ON d.id=o.department_id AND d.is_active IS TRUE
  JOIN public.colleges c ON c.id=d.college_id AND c.is_active IS TRUE
  WHERE p_resource_type='course_sub_section' AND sub.id=p_resource_id;
$$;
REVOKE ALL ON FUNCTION academic_authz.resolve_academic_resource_ancestry(text,uuid)
 FROM PUBLIC,anon,authenticated,service_role;
COMMENT ON FUNCTION academic_authz.resolve_academic_resource_ancestry(text,uuid) IS
 'Internal FK ancestry only, not access permission. Unsupported, missing, inactive or disconnected resources yield no rows. No client-provided parent or title is trusted.';
