-- Attach verified audiences to new course material roots without moving existing blobs.
CREATE TABLE private.course_material_audiences (
  folder_id uuid PRIMARY KEY,
  course_id uuid NOT NULL,
  owner_id uuid NOT NULL,
  semester_id uuid NOT NULL REFERENCES public.semesters(id) ON DELETE RESTRICT,
  kind text NOT NULL CHECK (kind IN ('course', 'section', 'group', 'student')),
  subject_id uuid,
  FOREIGN KEY (folder_id, course_id, owner_id)
    REFERENCES private.academic_draft_folders(id, course_id, owner_id) ON DELETE RESTRICT,
  CHECK ((kind = 'course') = (subject_id IS NULL))
);
ALTER TABLE private.course_material_audiences ENABLE ROW LEVEL SECURITY;
ALTER TABLE private.course_material_audiences FORCE ROW LEVEL SECURITY;
REVOKE ALL ON private.course_material_audiences FROM PUBLIC, anon, authenticated, service_role;

CREATE FUNCTION private.course_material_audience_root(p_folder_id uuid, p_course_id uuid, p_owner_id uuid)
RETURNS uuid LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  WITH RECURSIVE ancestry AS (
    SELECT f.id, f.parent_id FROM private.academic_draft_folders f
    WHERE (f.id, f.course_id, f.owner_id) = (p_folder_id, p_course_id, p_owner_id)
    UNION
    SELECT f.id, f.parent_id FROM private.academic_draft_folders f
    JOIN ancestry child ON child.parent_id = f.id
    WHERE (f.course_id, f.owner_id) = (p_course_id, p_owner_id)
  )
  SELECT a.id FROM ancestry a JOIN private.course_material_audiences scope ON scope.folder_id = a.id
  WHERE a.parent_id IS NULL
$$;

CREATE FUNCTION private.course_material_student_is_enrolled(p_actor uuid, p_course uuid, p_term uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.courses course
    JOIN public.departments department ON department.id = course.department_id
    JOIN public.profiles student ON student.id = p_actor AND student.college_id = department.college_id
      AND student.is_active AND NOT student.is_banned AND student.deleted_at IS NULL
    JOIN public.semesters term ON term.id = p_term AND term.is_active
    WHERE course.id = p_course AND course.semester_id = term.id AND course.is_active
    AND (SELECT count(*) = 1 AND bool_and(enrollment.status = 'approved')
      FROM public.enrollments enrollment
      WHERE (enrollment.student_id, enrollment.course_id, enrollment.semester_id) = (p_actor, p_course, p_term))
  )
$$;

CREATE FUNCTION private.can_read_course_material_folder(p_folder uuid, p_course uuid, p_owner uuid, p_actor uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  SELECT EXISTS (
    SELECT 1 FROM private.course_material_audiences a
    JOIN public.courses course ON course.id = a.course_id AND course.is_active
    JOIN public.departments department ON department.id = course.department_id
    JOIN public.profiles viewer ON viewer.id = p_actor AND viewer.college_id = department.college_id
    WHERE a.folder_id = private.course_material_audience_root(p_folder, p_course, p_owner)
      AND private.academic_draft_folder_is_active(p_course, p_folder, p_owner)
      AND (
        (p_actor = p_owner AND public.can_upload_storage_course_file(p_course::text))
        OR (public.has_permission('courses.enroll')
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

CREATE FUNCTION public.create_course_material_folder(
  p_course_id uuid, p_parent_id uuid, p_name text, p_audience text DEFAULT NULL, p_subject_id uuid DEFAULT NULL
) RETURNS uuid LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor uuid := private.require_academic_draft_folder_owner(p_course_id);
  target record;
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

  SELECT f.id INTO folder FROM private.academic_draft_folders f
  WHERE f.course_id = p_course_id AND f.owner_id = actor AND f.parent_id IS NULL
    AND lower(f.name) = lower(btrim(p_name));
  IF FOUND THEN
    IF EXISTS (SELECT 1 FROM private.course_material_audiences a
      WHERE a.folder_id = folder AND a.kind = p_audience AND a.semester_id = target.semester_id
        AND a.subject_id IS NOT DISTINCT FROM p_subject_id)
      AND private.academic_draft_folder_is_active(p_course_id, folder, actor) THEN
      RETURN folder;
    END IF;
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'MATERIAL_FOLDER_NAME_IN_USE';
  END IF;

  folder := public.create_academic_draft_folder(p_course_id, NULL, p_name);
  INSERT INTO private.course_material_audiences(folder_id, course_id, owner_id, semester_id, kind, subject_id)
    VALUES (folder, p_course_id, actor, target.semester_id, p_audience, p_subject_id);
  INSERT INTO public.audit_logs(performed_by, action, table_name, record_id, new_data)
    VALUES (actor, 'create', 'course_material_audiences', folder,
      jsonb_build_object('course_id', p_course_id, 'term_id', target.semester_id, 'kind', p_audience));
  RETURN folder;
END;
$$;

CREATE FUNCTION public.list_course_material_folders(
  p_course_id uuid, p_parent_id uuid DEFAULT NULL, p_offset integer DEFAULT 0, p_limit integer DEFAULT 50
) RETURNS TABLE (id uuid, parent_id uuid, name text, created_at timestamptz)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE actor uuid := academic_authz.require_live_request_actor();
BEGIN
  IF p_offset IS NULL OR p_offset < 0 OR p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 100 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_FOLDER_PAGE_INVALID';
  END IF;
  RETURN QUERY SELECT f.id, f.parent_id, f.name, f.created_at
  FROM private.academic_draft_folders f
  WHERE f.course_id = p_course_id AND f.parent_id IS NOT DISTINCT FROM p_parent_id
    AND private.can_read_course_material_folder(f.id, f.course_id, f.owner_id, actor)
  ORDER BY lower(f.name), f.id OFFSET p_offset LIMIT p_limit;
END;
$$;

CREATE FUNCTION public.list_course_material_files(
  p_course_id uuid, p_folder_id uuid, p_offset integer DEFAULT 0, p_limit integer DEFAULT 50
) RETURNS TABLE (id uuid, title text, mime_type text, byte_count integer, ready_at timestamptz)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE actor uuid := academic_authz.require_live_request_actor();
BEGIN
  IF p_offset IS NULL OR p_offset < 0 OR p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 100 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_FOLDER_PAGE_INVALID';
  END IF;
  RETURN QUERY SELECT f.id, f.title, f.mime_type, f.byte_count, f.ready_at
  FROM private.academic_draft_files f
  WHERE f.course_id = p_course_id AND coalesce(f.placement_folder_id, f.folder_id) = p_folder_id
    AND f.archived_at IS NULL AND f.ready_at IS NOT NULL
    AND private.can_read_course_material_folder(p_folder_id, f.course_id, f.owner_id, actor)
  ORDER BY f.ready_at DESC, f.id OFFSET p_offset LIMIT p_limit;
END;
$$;

CREATE FUNCTION public.resolve_course_material_blob(p_file_id uuid)
RETURNS uuid LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE actor uuid := academic_authz.require_live_request_actor();
  blob uuid;
BEGIN
  SELECT coalesce(f.blob_file_id, f.id) INTO blob
  FROM private.academic_draft_files f
  WHERE f.id = p_file_id AND f.ready_at IS NOT NULL AND f.archived_at IS NULL
    AND private.can_read_course_material_folder(coalesce(f.placement_folder_id, f.folder_id), f.course_id, f.owner_id, actor);
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'MATERIAL_FILE_UNAVAILABLE'; END IF;
  RETURN blob;
END;
$$;

CREATE FUNCTION private.can_read_course_material_object(p_name text)
RETURNS boolean LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE actor uuid;
BEGIN
  IF p_name IS NULL OR p_name !~ '^[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}$' THEN RETURN false; END IF;
  actor := academic_authz.require_live_request_actor();
  RETURN EXISTS (
    SELECT 1 FROM private.academic_draft_files f
    WHERE coalesce(f.blob_file_id, f.id) = p_name::uuid AND f.ready_at IS NOT NULL AND f.archived_at IS NULL
      AND private.can_read_course_material_folder(coalesce(f.placement_folder_id, f.folder_id), f.course_id, f.owner_id, actor));
EXCEPTION WHEN insufficient_privilege OR SQLSTATE 'PT401' THEN RETURN false;
END;
$$;

-- Old move/copy endpoints must never silently admit unscoped material into a direct audience.
CREATE FUNCTION private.guard_course_material_folder_move()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
BEGIN
  IF NEW.parent_id IS DISTINCT FROM OLD.parent_id
    AND private.course_material_audience_root(OLD.id, OLD.course_id, OLD.owner_id)
      IS DISTINCT FROM private.course_material_audience_root(NEW.parent_id, NEW.course_id, NEW.owner_id) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'MATERIAL_AUDIENCE_CHANGE_REQUIRED';
  END IF;
  RETURN NEW;
END;
$$;
CREATE TRIGGER academic_material_folder_move_scope
  BEFORE UPDATE OF parent_id ON private.academic_draft_folders
  FOR EACH ROW EXECUTE FUNCTION private.guard_course_material_folder_move();

CREATE FUNCTION private.guard_course_material_file_placement()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE destination uuid;
  source_folder uuid;
BEGIN
  destination := private.course_material_audience_root(coalesce(NEW.placement_folder_id, NEW.folder_id), NEW.course_id, NEW.owner_id);
  IF TG_OP = 'INSERT' AND NEW.blob_file_id IS NULL THEN RETURN NEW; END IF;
  IF TG_OP = 'UPDATE' THEN
    source_folder := coalesce(OLD.placement_folder_id, OLD.folder_id);
  ELSE
    IF destination IS NULL THEN RETURN NEW; END IF;
    SELECT coalesce(f.placement_folder_id, f.folder_id) INTO source_folder
    FROM private.academic_draft_files f
    WHERE (f.id, f.course_id, f.owner_id) = (NEW.blob_file_id, NEW.course_id, NEW.owner_id);
  END IF;
  IF destination IS DISTINCT FROM private.course_material_audience_root(source_folder, NEW.course_id, NEW.owner_id) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'MATERIAL_AUDIENCE_CHANGE_REQUIRED';
  END IF;
  RETURN NEW;
END;
$$;
CREATE TRIGGER academic_material_file_placement_scope
  BEFORE INSERT OR UPDATE OF placement_folder_id ON private.academic_draft_files
  FOR EACH ROW EXECUTE FUNCTION private.guard_course_material_file_placement();

REVOKE ALL ON FUNCTION private.course_material_audience_root(uuid,uuid,uuid),
  private.course_material_student_is_enrolled(uuid,uuid,uuid),
  private.can_read_course_material_folder(uuid,uuid,uuid,uuid), private.can_read_course_material_object(text),
  private.guard_course_material_folder_move(), private.guard_course_material_file_placement(),
  public.create_course_material_folder(uuid,uuid,text,text,uuid), public.list_course_material_folders(uuid,uuid,integer,integer),
  public.list_course_material_files(uuid,uuid,integer,integer), public.resolve_course_material_blob(uuid)
FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.can_read_course_material_object(text),
  public.create_course_material_folder(uuid,uuid,text,text,uuid), public.list_course_material_folders(uuid,uuid,integer,integer),
  public.list_course_material_files(uuid,uuid,integer,integer), public.resolve_course_material_blob(uuid)
TO authenticated;
CREATE POLICY academic_course_material_scoped_objects ON storage.objects FOR SELECT TO authenticated
  USING (bucket_id = 'academic_drafts' AND private.can_read_course_material_object(name));
