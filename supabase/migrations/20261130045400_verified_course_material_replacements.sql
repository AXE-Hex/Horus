-- Reserve the replacement intent before uploading. The previous entry remains
-- visible until its replacement is verified and both changes commit together.
CREATE TABLE private.course_material_replacements (
  upload_id uuid PRIMARY KEY,
  previous_file_id uuid NOT NULL,
  course_id uuid NOT NULL,
  folder_id uuid NOT NULL,
  owner_id uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
  completed_at timestamptz,
  CHECK (upload_id <> previous_file_id),
  FOREIGN KEY (previous_file_id, course_id, owner_id)
    REFERENCES private.academic_draft_files(id, course_id, owner_id) ON DELETE RESTRICT,
  FOREIGN KEY (folder_id, course_id, owner_id)
    REFERENCES private.academic_draft_folders(id, course_id, owner_id) ON DELETE RESTRICT
);
ALTER TABLE private.course_material_replacements ENABLE ROW LEVEL SECURITY;
ALTER TABLE private.course_material_replacements FORCE ROW LEVEL SECURITY;
REVOKE ALL ON private.course_material_replacements FROM PUBLIC, anon, authenticated, service_role;
CREATE INDEX course_material_replacements_owner_created
  ON private.course_material_replacements(owner_id, created_at);

CREATE FUNCTION public.prepare_course_material_replacement(
  p_course_id uuid, p_folder_id uuid, p_previous_file_id uuid, p_upload_id uuid
) RETURNS boolean LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor uuid := private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  receipt private.course_material_replacements%ROWTYPE;
BEGIN
  IF p_upload_id IS NULL OR p_upload_id = p_previous_file_id THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'MATERIAL_REPLACEMENT_INVALID';
  END IF;
  PERFORM private.lock_academic_draft_tree(p_course_id, actor);
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  IF private.course_material_audience_root(p_folder_id, p_course_id, actor) IS NULL THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'MATERIAL_FILE_UNAVAILABLE';
  END IF;

  SELECT * INTO receipt FROM private.course_material_replacements WHERE upload_id = p_upload_id;
  IF FOUND THEN
    IF (receipt.previous_file_id, receipt.course_id, receipt.folder_id, receipt.owner_id)
      IS DISTINCT FROM (p_previous_file_id, p_course_id, p_folder_id, actor) THEN
      RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'MATERIAL_FILE_UNAVAILABLE';
    END IF;
    RETURN receipt.completed_at IS NOT NULL;
  END IF;

  PERFORM 1 FROM private.academic_draft_files file
  WHERE (file.id, file.course_id, coalesce(file.placement_folder_id, file.folder_id), file.owner_id)
    = (p_previous_file_id, p_course_id, p_folder_id, actor)
    AND file.ready_at IS NOT NULL AND file.archived_at IS NULL
  FOR UPDATE;
  IF NOT FOUND OR EXISTS (SELECT 1 FROM private.academic_draft_files WHERE id = p_upload_id) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'MATERIAL_FILE_UNAVAILABLE';
  END IF;
  -- Match the existing verified upload rate limit per owner.
  PERFORM pg_advisory_xact_lock(hashtextextended('academic-drafts:' || actor::text, 0));
  IF (SELECT count(*) FROM private.course_material_replacements
      WHERE owner_id = actor AND created_at >= statement_timestamp() - interval '1 hour') >= 20 THEN
    RAISE EXCEPTION USING ERRCODE = 'PT429', MESSAGE = 'ACADEMIC_DRAFT_UPLOAD_LIMIT';
  END IF;

  INSERT INTO private.course_material_replacements(upload_id, previous_file_id, course_id, folder_id, owner_id)
    VALUES (p_upload_id, p_previous_file_id, p_course_id, p_folder_id, actor);
  RETURN false;
END;
$$;

CREATE FUNCTION private.finish_course_material_replacement()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  replacement private.course_material_replacements%ROWTYPE;
  original private.academic_draft_files%ROWTYPE;
BEGIN
  SELECT * INTO replacement FROM private.course_material_replacements WHERE upload_id = NEW.id;
  IF NOT FOUND THEN RETURN NEW; END IF;
  IF (NEW.course_id, NEW.folder_id, NEW.owner_id)
    IS DISTINCT FROM (replacement.course_id, replacement.folder_id, replacement.owner_id) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'MATERIAL_FILE_UNAVAILABLE';
  END IF;

  SELECT * INTO original FROM private.academic_draft_files file
  WHERE (file.id, file.course_id, coalesce(file.placement_folder_id, file.folder_id), file.owner_id)
    = (replacement.previous_file_id, replacement.course_id, replacement.folder_id, replacement.owner_id)
    AND file.ready_at IS NOT NULL AND file.archived_at IS NULL
  FOR UPDATE;
  IF NOT FOUND OR original.mime_type <> NEW.mime_type THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'MATERIAL_REPLACEMENT_SOURCE_CHANGED';
  END IF;

  UPDATE private.academic_draft_files SET archived_at = NEW.ready_at WHERE id = original.id;
  UPDATE private.academic_draft_files SET display_title = coalesce(original.display_title, original.title)
    WHERE id = NEW.id;
  UPDATE private.course_material_replacements SET completed_at = NEW.ready_at WHERE upload_id = NEW.id;
  INSERT INTO public.audit_logs(performed_by, action, table_name, record_id, new_data)
    VALUES (NEW.owner_id, 'update', 'academic_draft_files', original.id,
      jsonb_build_object('operation','replace', 'course_id',NEW.course_id,
        'folder_id',NEW.folder_id,'replacement_id',NEW.id));
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION private.finish_course_material_replacement() FROM PUBLIC, anon, authenticated, service_role;
CREATE TRIGGER finish_verified_course_material_replacement
  AFTER UPDATE OF ready_at ON private.academic_draft_files
  FOR EACH ROW WHEN (OLD.ready_at IS NULL AND NEW.ready_at IS NOT NULL)
  EXECUTE FUNCTION private.finish_course_material_replacement();

REVOKE ALL ON FUNCTION public.prepare_course_material_replacement(uuid,uuid,uuid,uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.prepare_course_material_replacement(uuid,uuid,uuid,uuid)
  TO authenticated;
