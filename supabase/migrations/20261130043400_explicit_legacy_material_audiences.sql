-- Keep existing unscoped folders visible only to their authorized owner.
-- Audience activation always requires selection for one existing root.
CREATE OR REPLACE FUNCTION private.can_read_course_material_folder(p_folder uuid, p_course uuid, p_owner uuid, p_actor uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  SELECT (
    p_actor = p_owner
    AND public.can_upload_storage_course_file(p_course::text)
    AND private.academic_draft_folder_is_active(p_course, p_folder, p_owner)
    AND EXISTS (
      SELECT 1 FROM public.courses course
      JOIN public.departments department ON department.id = course.department_id
      JOIN public.profiles actor ON actor.id = p_actor AND actor.college_id = department.college_id
      WHERE course.id = p_course AND course.is_active
    )
  ) OR EXISTS (
    SELECT 1 FROM private.course_material_audiences a
    JOIN public.courses course ON course.id = a.course_id AND course.is_active
    JOIN public.departments department ON department.id = course.department_id
    JOIN public.profiles viewer ON viewer.id = p_actor AND viewer.college_id = department.college_id
    WHERE a.folder_id = private.course_material_audience_root(p_folder, p_course, p_owner)
      AND private.academic_draft_folder_is_active(p_course, p_folder, p_owner)
      AND (
        (public.has_permission('courses.enroll')
          AND private.course_material_student_is_enrolled(p_actor, p_course, a.semester_id)
          AND CASE a.kind
            WHEN 'course' THEN true
            WHEN 'student' THEN a.subject_id = p_actor
            WHEN 'section' THEN EXISTS (
              SELECT 1 FROM public.student_course_registrations r
              JOIN public.course_sections section ON section.id = r.course_section_id
                AND section.course_id = a.course_id AND section.semester_id = a.semester_id
              WHERE (r.student_id, r.course_id, r.semester_id, r.course_section_id)
                = (p_actor, p_course, a.semester_id, a.subject_id)
              AND NOT EXISTS (
                SELECT 1 FROM public.student_course_registrations other
                WHERE (other.student_id, other.course_id, other.semester_id)
                  = (r.student_id, r.course_id, r.semester_id)
                  AND other.id <> r.id))
            WHEN 'group' THEN EXISTS (
              SELECT 1 FROM public.student_registrations r
              JOIN public.registration_groups grp ON grp.id = r.registration_group_id
                AND grp.college_id = department.college_id AND grp.semester_id = a.semester_id
              JOIN public.course_sections section ON section.registration_group_id = grp.id
                AND section.course_id = a.course_id AND section.semester_id = a.semester_id
              WHERE (r.student_id, r.semester_id, r.registration_group_id)
                = (p_actor, a.semester_id, a.subject_id)
              AND NOT EXISTS (
                SELECT 1 FROM public.student_registrations other
                WHERE (other.student_id, other.semester_id) = (r.student_id, r.semester_id)
                  AND other.id <> r.id))
            ELSE false
          END)
      )
  )
$$;

CREATE FUNCTION private.require_course_material_audience(
  p_course_id uuid, p_audience text, p_subject_id uuid
) RETURNS uuid LANGUAGE plpgsql VOLATILE SECURITY INVOKER SET search_path = '' AS $$
DECLARE target record;
BEGIN
  SELECT course.semester_id, department.college_id INTO target
    FROM public.courses course JOIN public.departments department ON department.id = course.department_id
    JOIN public.semesters term ON term.id = course.semester_id AND term.is_active
    WHERE course.id = p_course_id FOR SHARE OF course, department, term;
  IF NOT FOUND OR NOT coalesce(CASE p_audience
    WHEN 'course' THEN p_subject_id IS NULL
    WHEN 'section' THEN EXISTS (SELECT 1 FROM public.course_sections section
      WHERE (section.id, section.course_id, section.semester_id) = (p_subject_id, p_course_id, target.semester_id))
    WHEN 'group' THEN EXISTS (SELECT 1 FROM public.registration_groups grp
      JOIN public.course_sections section ON section.registration_group_id = grp.id
      WHERE (grp.id, grp.semester_id, grp.college_id, section.course_id, section.semester_id)
        = (p_subject_id, target.semester_id, target.college_id, p_course_id, target.semester_id))
    WHEN 'student' THEN private.course_material_student_is_enrolled(p_subject_id, p_course_id, target.semester_id)
    ELSE false END, false) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'MATERIAL_AUDIENCE_UNAVAILABLE';
  END IF;

  RETURN target.semester_id;
END;
$$;

REVOKE ALL ON FUNCTION private.require_course_material_audience(uuid,text,uuid)
  FROM PUBLIC, anon, authenticated, service_role;

CREATE OR REPLACE FUNCTION public.create_course_material_folder(
  p_course_id uuid, p_parent_id uuid, p_name text, p_audience text DEFAULT NULL, p_subject_id uuid DEFAULT NULL
) RETURNS uuid LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor uuid := private.require_academic_draft_folder_owner(p_course_id);
  term uuid;
  folder uuid;
BEGIN
  PERFORM private.lock_academic_draft_tree(p_course_id, actor);
  PERFORM private.require_academic_draft_folder_owner(p_course_id);
  IF p_parent_id IS NOT NULL THEN
    IF p_audience IS NOT NULL OR p_subject_id IS NOT NULL
      OR private.course_material_audience_root(p_parent_id, p_course_id, actor) IS NULL THEN
      RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'MATERIAL_FOLDER_UNAVAILABLE';
    END IF;
    RETURN public.create_academic_draft_folder(p_course_id, p_parent_id, p_name);
  END IF;

  term := private.require_course_material_audience(p_course_id, p_audience, p_subject_id);

  SELECT f.id INTO folder FROM private.academic_draft_folders f
  WHERE f.course_id = p_course_id AND f.owner_id = actor AND f.parent_id IS NULL
    AND lower(f.name) = lower(btrim(p_name));
  IF FOUND THEN
    IF EXISTS (SELECT 1 FROM private.course_material_audiences a
      WHERE a.folder_id = folder AND a.kind = p_audience AND a.semester_id = term
        AND a.subject_id IS NOT DISTINCT FROM p_subject_id)
      AND private.academic_draft_folder_is_active(p_course_id, folder, actor) THEN
      RETURN folder;
    END IF;
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'MATERIAL_FOLDER_NAME_IN_USE';
  END IF;

  folder := public.create_academic_draft_folder(p_course_id, NULL, p_name);
  INSERT INTO private.course_material_audiences(folder_id, course_id, owner_id, semester_id, kind, subject_id)
    VALUES (folder, p_course_id, actor, term, p_audience, p_subject_id);
  INSERT INTO public.audit_logs(performed_by, action, table_name, record_id, new_data)
    VALUES (actor, 'create', 'course_material_audiences', folder,
      jsonb_build_object('course_id', p_course_id, 'term_id', term, 'kind', p_audience));
  RETURN folder;
END;
$$;

CREATE FUNCTION public.can_assign_legacy_course_material_audience(p_course_id uuid, p_folder_id uuid)
RETURNS boolean LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE actor uuid := private.require_academic_draft_folder_owner(p_course_id);
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM private.academic_draft_folders folder
    JOIN public.courses course ON course.id = folder.course_id
    JOIN public.semesters term ON term.id = course.semester_id AND term.is_active
    WHERE (folder.id, folder.course_id, folder.owner_id) = (p_folder_id, p_course_id, actor)
      AND folder.parent_id IS NULL AND folder.archived_at IS NULL
      AND NOT EXISTS (
        SELECT 1 FROM private.course_material_audiences scope WHERE scope.folder_id = folder.id
      )
  );
END;
$$;

CREATE FUNCTION public.assign_legacy_course_material_audience(
  p_course_id uuid, p_folder_id uuid, p_audience text, p_subject_id uuid DEFAULT NULL
) RETURNS void LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor uuid := private.require_academic_draft_folder_owner(p_course_id);
  term uuid;
BEGIN
  PERFORM private.lock_academic_draft_tree(p_course_id, actor);
  term := private.require_course_material_audience(p_course_id, p_audience, p_subject_id);
  IF NOT public.can_assign_legacy_course_material_audience(p_course_id, p_folder_id) THEN
    IF EXISTS (
      SELECT 1 FROM private.course_material_audiences scope
      WHERE (scope.folder_id, scope.course_id, scope.owner_id, scope.semester_id, scope.kind)
        = (p_folder_id, p_course_id, actor, term, p_audience)
        AND scope.subject_id IS NOT DISTINCT FROM p_subject_id
    ) THEN
      RETURN;
    END IF;
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'MATERIAL_FOLDER_UNAVAILABLE';
  END IF;

  INSERT INTO private.course_material_audiences(folder_id, course_id, owner_id, semester_id, kind, subject_id)
    VALUES (p_folder_id, p_course_id, actor, term, p_audience, p_subject_id);
  INSERT INTO public.audit_logs(performed_by, action, table_name, record_id, new_data)
    VALUES (actor, 'create', 'course_material_audiences', p_folder_id,
      jsonb_build_object('operation','explicit_legacy_scope', 'course_id',p_course_id,
        'term_id',term, 'kind',p_audience));
END;
$$;

REVOKE ALL ON FUNCTION public.can_assign_legacy_course_material_audience(uuid,uuid),
  public.assign_legacy_course_material_audience(uuid,uuid,text,uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.can_assign_legacy_course_material_audience(uuid,uuid),
  public.assign_legacy_course_material_audience(uuid,uuid,text,uuid)
  TO authenticated;
