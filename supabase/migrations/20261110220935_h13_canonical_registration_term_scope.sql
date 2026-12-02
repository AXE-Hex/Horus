-- H13-03: a course default term cannot prove a section's actual registration
-- term. Reuse physical ancestry and add the precise S1 relationship checks.
CREATE FUNCTION academic_authz.resolve_academic_term_scope(
  p_resource_type text,
  p_resource_id uuid,
  p_semester_id uuid
)
RETURNS TABLE (
  college_id uuid,
  department_id uuid,
  course_id uuid,
  course_section_id uuid,
  course_sub_section_id uuid,
  registration_group_id uuid,
  registration_section_id uuid
)
LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  SELECT a.college_id,a.department_id,a.course_id,a.course_section_id,
         a.course_sub_section_id,rg.id,rs.id
  FROM academic_authz.resolve_academic_resource_ancestry(p_resource_type,p_resource_id) a
  JOIN public.courses c ON c.id=a.course_id
  JOIN public.semesters term ON term.id=p_semester_id AND term.is_active IS TRUE
  LEFT JOIN public.course_sections cs ON cs.id=a.course_section_id
  LEFT JOIN public.registration_groups rg
    ON rg.id=cs.registration_group_id AND rg.semester_id=term.id AND rg.college_id=a.college_id
  LEFT JOIN public.course_sub_sections css ON css.id=a.course_sub_section_id
  LEFT JOIN public.registration_sections rs
    ON rs.id=css.registration_section_id AND rs.group_id=rg.id
  WHERE (a.course_section_id IS NULL AND c.semester_id=term.id)
     OR (cs.semester_id=term.id AND rg.id IS NOT NULL
         AND (a.course_sub_section_id IS NULL OR rs.id IS NOT NULL));
$$;
REVOKE ALL ON FUNCTION academic_authz.resolve_academic_term_scope(text,uuid,uuid)
  FROM PUBLIC,anon,authenticated,service_role;
COMMENT ON FUNCTION academic_authz.resolve_academic_term_scope(text,uuid,uuid) IS
 'Internal scope evidence for course, section or subsection in one active semester. Section scopes require explicit S1 term/group FKs. Does not authorize any actor or action.';

CREATE OR REPLACE FUNCTION academic_authz.validate_teaching_assignment_claim()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_resource_type text := CASE WHEN NEW.course_sub_section_id IS NOT NULL THEN 'course_sub_section'
    WHEN NEW.course_section_id IS NOT NULL THEN 'course_section' ELSE 'course' END;
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM academic_authz.resolve_academic_term_scope(
      v_resource_type,
      coalesce(NEW.course_sub_section_id,NEW.course_section_id,NEW.course_id),
      NEW.semester_id) a
    WHERE a.college_id=NEW.college_id AND a.course_id=NEW.course_id
      AND a.course_section_id IS NOT DISTINCT FROM NEW.course_section_id
  ) THEN
    RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='RELATIONSHIP_SCOPE_OR_TERM_INVALID';
  END IF;
  PERFORM academic_authz.require_claim_source_window(
    NEW.source_version_id,NEW.college_id,NEW.claimed_from,NEW.claimed_until);
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION academic_authz.validate_teaching_assignment_claim()
  FROM PUBLIC,anon,authenticated,service_role;
