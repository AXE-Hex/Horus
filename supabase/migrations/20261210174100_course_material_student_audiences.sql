-- Preserve existing single audiences and authorize each selected student
-- through the same live enrollment and audience checks.
ALTER TABLE private.course_material_audiences
  DROP CONSTRAINT course_material_audiences_kind_check,
  DROP CONSTRAINT course_material_audiences_check,
  ADD CONSTRAINT course_material_audiences_kind_check
    CHECK (kind IN ('course','section','group','student','student_set')),
  ADD CONSTRAINT course_material_audiences_check
    CHECK ((kind IN ('course','student_set')) = (subject_id IS NULL));

CREATE TABLE private.course_material_student_targets (
  folder_id uuid NOT NULL REFERENCES private.course_material_audiences(folder_id) ON DELETE CASCADE,
  student_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  PRIMARY KEY (folder_id,student_id)
);
CREATE INDEX course_material_student_targets_student_idx
  ON private.course_material_student_targets(student_id);
ALTER TABLE private.course_material_student_targets ENABLE ROW LEVEL SECURITY;
ALTER TABLE private.course_material_student_targets FORCE ROW LEVEL SECURITY;
REVOKE ALL ON private.course_material_student_targets FROM PUBLIC, anon, authenticated, service_role;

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
            WHEN 'student_set' THEN EXISTS (
              SELECT 1
              FROM private.course_material_student_targets target
              WHERE (target.folder_id,target.student_id) = (a.folder_id,p_actor))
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

CREATE FUNCTION public.create_course_material_folder_for_students(
  p_course_id uuid, p_name text, p_student_ids uuid[]
) RETURNS TABLE (folder_id uuid, recipient_count integer)
LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor uuid := private.require_academic_draft_folder_owner(p_course_id);
  term uuid;
  folder uuid;
  students uuid[];
BEGIN
  IF array_ndims(p_student_ids) IS DISTINCT FROM 1 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'MATERIAL_RECIPIENTS_REQUIRED';
  END IF;
  IF array_position(p_student_ids, NULL::uuid) IS NOT NULL THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'MATERIAL_RECIPIENTS_REQUIRED';
  END IF;
  SELECT array_agg(DISTINCT candidate.id ORDER BY candidate.id) INTO students
  FROM unnest(p_student_ids) AS candidate(id);

  PERFORM private.lock_academic_draft_tree(p_course_id, actor);
  PERFORM private.require_academic_draft_folder_owner(p_course_id);
  term := private.require_course_material_audience(p_course_id, 'course', NULL);
  IF EXISTS (
    SELECT 1 FROM unnest(students) AS candidate(id)
    WHERE NOT private.course_material_student_is_enrolled(candidate.id, p_course_id, term)
  ) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'MATERIAL_AUDIENCE_UNAVAILABLE';
  END IF;

  SELECT f.id INTO folder FROM private.academic_draft_folders f
  WHERE f.course_id = p_course_id AND f.owner_id = actor AND f.parent_id IS NULL
    AND lower(f.name) = lower(btrim(p_name));
  IF FOUND THEN
    IF EXISTS (SELECT 1 FROM private.course_material_audiences a
      WHERE a.folder_id = folder AND a.kind = 'student_set' AND a.semester_id = term)
      AND private.academic_draft_folder_is_active(p_course_id, folder, actor)
      AND students = (SELECT array_agg(target.student_id ORDER BY target.student_id)
        FROM private.course_material_student_targets target WHERE target.folder_id = folder) THEN
      RETURN QUERY SELECT folder, cardinality(students);
      RETURN;
    END IF;
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'MATERIAL_FOLDER_NAME_IN_USE';
  END IF;

  folder := public.create_academic_draft_folder(p_course_id, NULL, p_name);
  INSERT INTO private.course_material_audiences(folder_id, course_id, owner_id, semester_id, kind)
    VALUES (folder, p_course_id, actor, term, 'student_set');
  INSERT INTO private.course_material_student_targets(folder_id, student_id)
    SELECT folder, candidate.id FROM unnest(students) AS candidate(id);
  INSERT INTO public.audit_logs(performed_by, action, table_name, record_id, new_data)
    VALUES (actor, 'create', 'course_material_audiences', folder,
      jsonb_build_object('course_id', p_course_id, 'term_id', term,
        'kind', 'student_set', 'recipient_count', cardinality(students)));
  RETURN QUERY SELECT folder, cardinality(students);
END;
$$;

REVOKE ALL ON FUNCTION public.create_course_material_folder_for_students(uuid,text,uuid[])
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.create_course_material_folder_for_students(uuid,text,uuid[])
  TO authenticated;

-- Keep the existing material-details audience category readable by older clients.
CREATE OR REPLACE FUNCTION public.get_course_material_file_details(
  p_course_id uuid, p_folder_id uuid, p_file_id uuid
) RETURNS TABLE (
  title text, mime_type text, byte_count integer,
  available_at timestamptz, modified_at timestamptz, audience_kind text
)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE actor uuid := academic_authz.require_live_request_actor();
BEGIN
  RETURN QUERY
  SELECT coalesce(file.display_title, file.title), file.mime_type, file.byte_count,
    file.ready_at, coalesce(file.modified_at, file.ready_at),
    CASE audience.kind WHEN 'student_set' THEN 'student' ELSE audience.kind END
  FROM private.academic_draft_files file
  LEFT JOIN private.course_material_audiences audience ON audience.folder_id =
    private.course_material_audience_root(p_folder_id, file.course_id, file.owner_id)
  WHERE (file.id, file.course_id, coalesce(file.placement_folder_id, file.folder_id))
      = (p_file_id, p_course_id, p_folder_id)
    AND file.archived_at IS NULL AND file.deleted_at IS NULL AND file.ready_at IS NOT NULL
    AND private.can_read_course_material_folder(p_folder_id, file.course_id, file.owner_id, actor);
END;
$$;

REVOKE ALL ON FUNCTION public.get_course_material_file_details(uuid,uuid,uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.get_course_material_file_details(uuid,uuid,uuid) TO authenticated;

-- Clients on older deployments retain the existing single-recipient form.
CREATE FUNCTION public.can_create_course_material_folder_for_students(p_course_id uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  SELECT public.can_create_course_material_folder(p_course_id, NULL)
$$;
REVOKE ALL ON FUNCTION public.can_create_course_material_folder_for_students(uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.can_create_course_material_folder_for_students(uuid)
  TO authenticated;
