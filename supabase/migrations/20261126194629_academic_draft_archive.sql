-- Archiving preserves identity, hierarchy, and the original private Storage objects.
ALTER TABLE private.academic_draft_folders ADD COLUMN archived_at timestamptz;
ALTER TABLE private.academic_draft_files
  ADD COLUMN archived_at timestamptz CHECK (archived_at IS NULL OR ready_at IS NOT NULL);
CREATE INDEX academic_draft_files_readable_blob_idx ON private.academic_draft_files
  ((coalesce(blob_file_id, id)), owner_id)
  WHERE ready_at IS NOT NULL AND archived_at IS NULL;

CREATE FUNCTION private.lock_academic_draft_tree(p_course_id uuid, p_actor_id uuid)
RETURNS void LANGUAGE sql VOLATILE SECURITY INVOKER SET search_path = '' AS $$
  SELECT pg_advisory_xact_lock(
    hashtextextended('academic-draft-tree:' || p_actor_id::text || ':' || p_course_id::text, 0))
$$;

CREATE FUNCTION private.academic_draft_folder_is_active(p_course_id uuid, p_folder_id uuid, p_owner_id uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  WITH RECURSIVE ancestry AS (
    SELECT folder.id, folder.parent_id, folder.archived_at
    FROM private.academic_draft_folders folder
    WHERE (folder.id, folder.course_id, folder.owner_id) = (p_folder_id, p_course_id, p_owner_id)
    UNION ALL
    SELECT parent.id, parent.parent_id, parent.archived_at
    FROM private.academic_draft_folders parent JOIN ancestry child ON child.parent_id = parent.id
    WHERE (parent.course_id, parent.owner_id) = (p_course_id, p_owner_id)
  )
  SELECT coalesce(bool_and(archived_at IS NULL), false) FROM ancestry
$$;

CREATE OR REPLACE FUNCTION private.require_owned_academic_draft_folder(p_course_id uuid, p_folder_id uuid)
RETURNS uuid LANGUAGE plpgsql STABLE SECURITY INVOKER SET search_path = '' AS $$
DECLARE actor_id uuid := private.require_academic_draft_folder_owner(p_course_id);
BEGIN
  IF NOT private.academic_draft_folder_is_active(p_course_id, p_folder_id, actor_id) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ACADEMIC_FOLDER_UNAVAILABLE';
  END IF;
  RETURN actor_id;
END;
$$;

CREATE FUNCTION private.validate_academic_draft_archive_batch(p_ids uuid[], p_archived boolean)
RETURNS void LANGUAGE plpgsql IMMUTABLE SECURITY INVOKER SET search_path = '' AS $$
BEGIN
  IF p_archived IS NULL OR p_ids IS NULL OR cardinality(p_ids) NOT BETWEEN 1 AND 50
    OR (SELECT count(DISTINCT id) FROM unnest(p_ids) AS selected(id)) <> cardinality(p_ids) THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_DRAFT_ARCHIVE_BATCH_INVALID';
  END IF;
END;
$$;

REVOKE ALL ON FUNCTION private.lock_academic_draft_tree(uuid, uuid),
  private.academic_draft_folder_is_active(uuid, uuid, uuid),
  private.validate_academic_draft_archive_batch(uuid[], boolean)
  FROM PUBLIC, anon, authenticated, service_role;

CREATE FUNCTION public.set_academic_draft_folders_archived(
  p_course_id uuid, p_parent_id uuid, p_ids uuid[], p_archived boolean
) RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_academic_draft_folder_owner(p_course_id);
  changed_count integer;
BEGIN
  PERFORM private.validate_academic_draft_archive_batch(p_ids, p_archived);
  PERFORM private.lock_academic_draft_tree(p_course_id, actor_id);
  PERFORM private.require_academic_draft_folder_owner(p_course_id);
  IF p_parent_id IS NOT NULL THEN
    PERFORM private.require_owned_academic_draft_folder(p_course_id, p_parent_id);
  END IF;

  IF (SELECT count(*) FROM private.academic_draft_folders entry
    WHERE (entry.course_id, entry.owner_id) = (p_course_id, actor_id)
      AND entry.parent_id IS NOT DISTINCT FROM p_parent_id AND entry.id = ANY(p_ids))
    <> cardinality(p_ids) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ACADEMIC_FOLDER_UNAVAILABLE';
  END IF;

  WITH changed AS (
    UPDATE private.academic_draft_folders SET archived_at =
      CASE WHEN p_archived THEN statement_timestamp() ELSE NULL END
    WHERE id = ANY(p_ids) AND (archived_at IS NOT NULL) IS DISTINCT FROM p_archived
    RETURNING id
  )
  INSERT INTO public.audit_logs (performed_by, action, table_name, record_id, new_data)
  SELECT actor_id, 'update', 'academic_draft_folders', changed.id,
    jsonb_build_object('course_id', p_course_id, 'parent_id', p_parent_id,
      'operation', CASE WHEN p_archived THEN 'archive' ELSE 'restore' END)
  FROM changed;
  GET DIAGNOSTICS changed_count = ROW_COUNT;
  RETURN changed_count;
END;
$$;

CREATE FUNCTION public.set_academic_draft_files_archived(
  p_course_id uuid, p_folder_id uuid, p_ids uuid[], p_archived boolean
) RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  changed_count integer;
BEGIN
  PERFORM private.validate_academic_draft_archive_batch(p_ids, p_archived);
  PERFORM private.lock_academic_draft_tree(p_course_id, actor_id);
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_folder_id);

  IF (SELECT count(*) FROM private.academic_draft_files entry
    WHERE (entry.course_id, entry.owner_id, coalesce(entry.placement_folder_id, entry.folder_id))
      = (p_course_id, actor_id, p_folder_id) AND entry.ready_at IS NOT NULL AND entry.id = ANY(p_ids))
    <> cardinality(p_ids) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ACADEMIC_DRAFT_UNAVAILABLE';
  END IF;

  WITH changed AS (
    UPDATE private.academic_draft_files SET archived_at =
      CASE WHEN p_archived THEN statement_timestamp() ELSE NULL END
    WHERE id = ANY(p_ids) AND (archived_at IS NOT NULL) IS DISTINCT FROM p_archived
    RETURNING id
  )
  INSERT INTO public.audit_logs (performed_by, action, table_name, record_id, new_data)
  SELECT actor_id, 'update', 'academic_draft_files', changed.id,
    jsonb_build_object('course_id', p_course_id, 'folder_id', p_folder_id,
      'operation', CASE WHEN p_archived THEN 'archive' ELSE 'restore' END)
  FROM changed;
  GET DIAGNOSTICS changed_count = ROW_COUNT;
  RETURN changed_count;
END;
$$;

CREATE OR REPLACE FUNCTION private.can_read_academic_draft_object(p_name text)
RETURNS boolean LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  principal uuid := (SELECT auth.uid());
  blob_id uuid;
  owned_course uuid;
BEGIN
  IF p_name IS NULL OR p_name !~ '^[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}$' THEN
    RETURN false;
  END IF;
  blob_id := p_name::uuid;
  SELECT file.course_id INTO owned_course FROM private.academic_draft_files file
  WHERE file.id = blob_id AND file.owner_id = principal AND file.ready_at IS NOT NULL
    AND file.blob_file_id IS NULL;
  IF NOT FOUND THEN RETURN false; END IF;
  PERFORM private.require_academic_draft_folder_owner(owned_course);

  -- Copies may still be active after the original entry is archived.
  RETURN EXISTS (SELECT 1 FROM private.academic_draft_files file
    WHERE coalesce(file.blob_file_id, file.id) = blob_id AND file.owner_id = principal
      AND file.course_id = owned_course AND file.ready_at IS NOT NULL AND file.archived_at IS NULL
      AND private.academic_draft_folder_is_active(owned_course,
        coalesce(file.placement_folder_id, file.folder_id), principal));
EXCEPTION WHEN insufficient_privilege OR SQLSTATE 'PT401' THEN RETURN false;
END;
$$;

CREATE OR REPLACE FUNCTION public.list_academic_draft_folders(
  p_course_id uuid, p_parent_id uuid DEFAULT NULL,
  p_offset integer DEFAULT 0, p_limit integer DEFAULT 50
)
RETURNS TABLE (id uuid, parent_id uuid, name text, created_at timestamptz)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE actor_id uuid := private.require_academic_draft_folder_owner(p_course_id);
BEGIN
  IF p_parent_id IS NOT NULL THEN
    PERFORM private.require_owned_academic_draft_folder(p_course_id, p_parent_id);
  END IF;
  IF p_offset IS NULL OR p_offset < 0 OR p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 100 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_FOLDER_PAGE_INVALID';
  END IF;
  RETURN QUERY
  SELECT folder.id, folder.parent_id, folder.name, folder.created_at
  FROM private.academic_draft_folders folder
  WHERE folder.course_id = p_course_id AND folder.owner_id = actor_id
    AND folder.parent_id IS NOT DISTINCT FROM p_parent_id AND folder.archived_at IS NULL
  ORDER BY lower(folder.name), folder.id
  OFFSET p_offset LIMIT p_limit;
END;
$$;

CREATE FUNCTION public.list_archived_academic_draft_folders(
  p_course_id uuid, p_parent_id uuid DEFAULT NULL,
  p_offset integer DEFAULT 0, p_limit integer DEFAULT 50
)
RETURNS TABLE (id uuid, parent_id uuid, name text, created_at timestamptz)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE actor_id uuid := private.require_academic_draft_folder_owner(p_course_id);
BEGIN
  IF p_parent_id IS NOT NULL THEN
    PERFORM private.require_owned_academic_draft_folder(p_course_id, p_parent_id);
  END IF;
  IF p_offset IS NULL OR p_offset < 0 OR p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 100 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_FOLDER_PAGE_INVALID';
  END IF;
  RETURN QUERY
  SELECT folder.id, folder.parent_id, folder.name, folder.created_at
  FROM private.academic_draft_folders folder
  WHERE folder.course_id = p_course_id AND folder.owner_id = actor_id
    AND folder.parent_id IS NOT DISTINCT FROM p_parent_id AND folder.archived_at IS NOT NULL
  ORDER BY lower(folder.name), folder.id
  OFFSET p_offset LIMIT p_limit;
END;
$$;

CREATE OR REPLACE FUNCTION public.list_academic_draft_files(
  p_course_id uuid, p_folder_id uuid, p_offset integer DEFAULT 0, p_limit integer DEFAULT 50
) RETURNS TABLE (id uuid, title text, mime_type text)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
BEGIN
  IF p_offset IS NULL OR p_offset < 0 OR p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 100 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_FOLDER_PAGE_INVALID';
  END IF;
  RETURN QUERY SELECT entry.id, coalesce(entry.display_title, entry.title), entry.mime_type
  FROM private.academic_draft_files entry
  WHERE (coalesce(entry.placement_folder_id, entry.folder_id), entry.course_id, entry.owner_id) = (p_folder_id, p_course_id, actor_id)
    AND entry.ready_at IS NOT NULL AND entry.archived_at IS NULL
  ORDER BY entry.ready_at DESC, entry.id OFFSET p_offset LIMIT p_limit;
END;
$$;

CREATE FUNCTION public.list_archived_academic_draft_files(
  p_course_id uuid, p_folder_id uuid, p_offset integer DEFAULT 0, p_limit integer DEFAULT 50
) RETURNS TABLE (id uuid, title text, mime_type text)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
BEGIN
  IF p_offset IS NULL OR p_offset < 0 OR p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 100 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_FOLDER_PAGE_INVALID';
  END IF;
  RETURN QUERY SELECT entry.id, coalesce(entry.display_title, entry.title), entry.mime_type
  FROM private.academic_draft_files entry
  WHERE (coalesce(entry.placement_folder_id, entry.folder_id), entry.course_id, entry.owner_id) = (p_folder_id, p_course_id, actor_id)
    AND entry.ready_at IS NOT NULL AND entry.archived_at IS NOT NULL
  ORDER BY entry.archived_at DESC, entry.id OFFSET p_offset LIMIT p_limit;
END;
$$;

CREATE OR REPLACE FUNCTION public.create_academic_draft_folder(
  p_course_id uuid, p_parent_id uuid, p_name text
) RETURNS uuid LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_academic_draft_folder_owner(p_course_id);
  folder_name text := btrim(p_name);
  folder_id uuid;
BEGIN
  IF folder_name IS NULL OR char_length(folder_name) NOT BETWEEN 1 AND 120
    OR folder_name IN ('.', '..') OR folder_name ~ '[[:cntrl:]]'
    OR strpos(folder_name, '/') > 0 OR strpos(folder_name, chr(92)) > 0
  THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_FOLDER_NAME_INVALID';
  END IF;
  PERFORM private.lock_academic_draft_tree(p_course_id, actor_id);
  PERFORM private.require_academic_draft_folder_owner(p_course_id);
  IF p_parent_id IS NOT NULL THEN
    PERFORM private.require_owned_academic_draft_folder(p_course_id, p_parent_id);
  END IF;

  INSERT INTO private.academic_draft_folders (course_id, owner_id, parent_id, name)
  VALUES (p_course_id, actor_id, p_parent_id, folder_name)
  ON CONFLICT (course_id, owner_id, parent_id, lower(name)) DO NOTHING
  RETURNING id INTO folder_id;
  IF folder_id IS NULL THEN
    SELECT folder.id INTO folder_id FROM private.academic_draft_folders folder
    WHERE folder.course_id = p_course_id AND folder.owner_id = actor_id
      AND folder.parent_id IS NOT DISTINCT FROM p_parent_id
      AND lower(folder.name) = lower(folder_name) AND folder.archived_at IS NULL;
    IF NOT FOUND THEN
      RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ACADEMIC_DRAFT_ARCHIVED_NAME';
    END IF;
    RETURN folder_id;
  END IF;

  INSERT INTO public.audit_logs (performed_by, action, table_name, record_id, new_data)
  VALUES (actor_id, 'create', 'academic_draft_folders', folder_id,
    jsonb_build_object('course_id', p_course_id, 'parent_id', p_parent_id));
  RETURN folder_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.rename_academic_draft_folder(
  p_course_id uuid, p_folder_id uuid, p_expected_name text, p_name text
) RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  current_name text;
  new_name text := btrim(p_name);
BEGIN
  PERFORM private.lock_academic_draft_tree(p_course_id, actor_id);
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  IF new_name IS NULL OR char_length(new_name) NOT BETWEEN 1 AND 120
    OR new_name IN ('.', '..') OR new_name ~ '[[:cntrl:]]'
    OR strpos(new_name, '/') > 0 OR strpos(new_name, chr(92)) > 0 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_FOLDER_NAME_INVALID';
  END IF;
  SELECT name INTO STRICT current_name FROM private.academic_draft_folders
    WHERE (id, course_id, owner_id) = (p_folder_id, p_course_id, actor_id)
    FOR UPDATE;
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  IF current_name = new_name THEN RETURN; END IF;
  IF current_name IS DISTINCT FROM p_expected_name THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ACADEMIC_DRAFT_NAME_CHANGED';
  END IF;

  UPDATE private.academic_draft_folders SET name = new_name WHERE id = p_folder_id;
  INSERT INTO public.audit_logs (performed_by, action, table_name, record_id, new_data)
  VALUES (actor_id, 'update', 'academic_draft_folders', p_folder_id,
    jsonb_build_object('course_id', p_course_id, 'operation', 'rename'));
END;
$$;

CREATE OR REPLACE FUNCTION public.rename_academic_draft_file(
  p_course_id uuid, p_folder_id uuid, p_file_id uuid, p_expected_title text, p_title text
) RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  current_title text;
  new_title text := btrim(p_title);
BEGIN
  PERFORM private.lock_academic_draft_tree(p_course_id, actor_id);
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  IF new_title IS NULL OR char_length(new_title) NOT BETWEEN 1 AND 120
    OR new_title ~ '[[:cntrl:]]' THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_DRAFT_TITLE_INVALID';
  END IF;
  SELECT coalesce(display_title, title) INTO current_title FROM private.academic_draft_files
    WHERE (id, coalesce(placement_folder_id, folder_id), course_id, owner_id) = (p_file_id, p_folder_id, p_course_id, actor_id)
      AND ready_at IS NOT NULL AND archived_at IS NULL FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ACADEMIC_DRAFT_UNAVAILABLE';
  END IF;
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  IF current_title = new_title THEN RETURN; END IF;
  IF current_title IS DISTINCT FROM p_expected_title THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ACADEMIC_DRAFT_NAME_CHANGED';
  END IF;

  UPDATE private.academic_draft_files SET display_title = new_title WHERE id = p_file_id;
  INSERT INTO public.audit_logs (performed_by, action, table_name, record_id, new_data)
  VALUES (actor_id, 'update', 'academic_draft_files', p_file_id,
    jsonb_build_object('course_id', p_course_id, 'folder_id', p_folder_id, 'operation', 'rename'));
END;
$$;

CREATE OR REPLACE FUNCTION public.move_academic_draft_file(
  p_course_id uuid, p_file_id uuid, p_expected_folder_id uuid, p_destination_id uuid
) RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_expected_folder_id);
  current_folder uuid;
  upload_folder uuid;
BEGIN
  PERFORM private.lock_academic_draft_tree(p_course_id, actor_id);
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_expected_folder_id);
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_destination_id);
  SELECT coalesce(placement_folder_id, folder_id), folder_id
  INTO current_folder, upload_folder FROM private.academic_draft_files
  WHERE (id, course_id, owner_id) = (p_file_id, p_course_id, actor_id)
    AND ready_at IS NOT NULL AND archived_at IS NULL FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ACADEMIC_DRAFT_UNAVAILABLE';
  END IF;
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_destination_id);

  IF current_folder = p_destination_id THEN RETURN; END IF;
  IF current_folder IS DISTINCT FROM p_expected_folder_id THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ACADEMIC_DRAFT_PLACEMENT_CHANGED';
  END IF;

  UPDATE private.academic_draft_files SET placement_folder_id =
    CASE WHEN p_destination_id = upload_folder THEN NULL ELSE p_destination_id END
  WHERE id = p_file_id;
  INSERT INTO public.audit_logs (performed_by, action, table_name, record_id, new_data)
  VALUES (actor_id, 'update', 'academic_draft_files', p_file_id,
     jsonb_build_object('operation', 'move', 'course_id', p_course_id,
       'source_folder_id', current_folder, 'destination_folder_id', p_destination_id));
END;
$$;

CREATE OR REPLACE FUNCTION public.copy_academic_draft_file(
  p_course_id uuid, p_source_folder_id uuid, p_source_file_id uuid,
  p_destination_id uuid, p_copy_id uuid
) RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_source_folder_id);
  source private.academic_draft_files%ROWTYPE;
  verified_blob_id uuid;
BEGIN
  PERFORM private.lock_academic_draft_tree(p_course_id, actor_id);
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_source_folder_id);
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_destination_id);
  IF p_copy_id IS NULL OR p_copy_id = p_source_file_id THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_DRAFT_COPY_ID_INVALID';
  END IF;
  IF private.is_academic_draft_copy_retry(p_copy_id, p_course_id, actor_id,
      p_source_file_id, p_destination_id) THEN RETURN p_copy_id; END IF;

  SELECT * INTO source FROM private.academic_draft_files
  WHERE (id, course_id, owner_id, coalesce(placement_folder_id, folder_id)) =
    (p_source_file_id, p_course_id, actor_id, p_source_folder_id)
    AND ready_at IS NOT NULL AND archived_at IS NULL FOR SHARE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ACADEMIC_DRAFT_UNAVAILABLE';
  END IF;
  verified_blob_id := coalesce(source.blob_file_id, source.id);
  PERFORM 1 FROM storage.objects object
  WHERE object.bucket_id = 'academic_drafts' AND object.name = verified_blob_id::text
    AND object.metadata->>'mimetype' = source.mime_type
    AND object.metadata->>'size' = source.byte_count::text FOR SHARE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ACADEMIC_DRAFT_OBJECT_UNCONFIRMED';
  END IF;
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_destination_id);

  INSERT INTO private.academic_draft_files (
    id, course_id, folder_id, owner_id, title, mime_type, byte_count, sha256,
    ready_at, copy_source_id, blob_file_id
  ) VALUES (
    p_copy_id, p_course_id, p_destination_id, actor_id,
    coalesce(source.display_title, source.title), source.mime_type, source.byte_count,
    source.sha256, clock_timestamp(), source.id, verified_blob_id
  ) ON CONFLICT (id) DO NOTHING;
  IF NOT FOUND THEN
    PERFORM private.is_academic_draft_copy_retry(p_copy_id, p_course_id, actor_id,
      p_source_file_id, p_destination_id);
    RETURN p_copy_id;
  END IF;

  INSERT INTO public.audit_logs (performed_by, action, table_name, record_id, new_data)
  VALUES (actor_id, 'create', 'academic_draft_files', p_copy_id,
    jsonb_build_object('operation', 'copy', 'course_id', p_course_id,
      'source_file_id', source.id, 'destination_folder_id', p_destination_id));
  RETURN p_copy_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.reserve_academic_draft_upload(
  p_course_id uuid, p_folder_id uuid, p_file_id uuid, p_title text,
  p_mime_type text, p_byte_count integer, p_sha256 text
) RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  entry private.academic_draft_files%ROWTYPE;
BEGIN
  PERFORM private.lock_academic_draft_tree(p_course_id, actor_id);
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  -- Serialize the quota check and reservation for this owner across devices.
  PERFORM pg_advisory_xact_lock(hashtextextended('academic-drafts:' || actor_id::text, 0));
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  SELECT * INTO entry FROM private.academic_draft_files WHERE id = p_file_id;
  IF FOUND THEN
    IF entry.copy_source_id IS NOT NULL THEN
      RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ACADEMIC_DRAFT_COPY_CONFLICT';
    END IF;
    IF (entry.course_id, entry.folder_id, entry.owner_id)
        IS DISTINCT FROM (p_course_id, p_folder_id, actor_id) THEN
      RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ACADEMIC_DRAFT_UNAVAILABLE';
    END IF;
    IF (entry.title, entry.mime_type, entry.byte_count, entry.sha256)
        IS DISTINCT FROM (p_title, p_mime_type, p_byte_count, p_sha256) THEN
      RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ACADEMIC_DRAFT_DESCRIPTOR_CHANGED';
    END IF;
    IF entry.archived_at IS NOT NULL THEN
      RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ACADEMIC_DRAFT_UNAVAILABLE';
    END IF;
    RETURN entry.ready_at IS NOT NULL;
  END IF;
  IF (SELECT count(*) FROM private.academic_draft_files file WHERE file.owner_id = actor_id
      AND file.copy_source_id IS NULL AND file.reserved_at >= statement_timestamp() - interval '1 hour') >= 20 THEN
    RAISE EXCEPTION USING ERRCODE = 'PT429', MESSAGE = 'ACADEMIC_DRAFT_UPLOAD_LIMIT';
  END IF;
  INSERT INTO private.academic_draft_files (id, course_id, folder_id, owner_id, title,
      mime_type, byte_count, sha256)
  VALUES (p_file_id, p_course_id, p_folder_id, actor_id, p_title, p_mime_type, p_byte_count, p_sha256);
  RETURN false;
END;
$$;

CREATE OR REPLACE FUNCTION public.finish_academic_draft_upload(p_course_id uuid, p_folder_id uuid, p_file_id uuid)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  entry private.academic_draft_files%ROWTYPE;
BEGIN
  PERFORM private.lock_academic_draft_tree(p_course_id, actor_id);
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  SELECT * INTO entry FROM private.academic_draft_files
  WHERE (id, course_id, folder_id, owner_id) = (p_file_id, p_course_id, p_folder_id, actor_id)
  FOR UPDATE;
  IF NOT FOUND OR entry.archived_at IS NOT NULL THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ACADEMIC_DRAFT_UNAVAILABLE';
  END IF;
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  IF entry.ready_at IS NOT NULL THEN RETURN; END IF;

  -- Storage writes to this bucket are restricted to the byte-validating server path.
  PERFORM 1 FROM storage.objects object
  WHERE object.bucket_id = 'academic_drafts' AND object.name = p_file_id::text
    AND object.metadata->>'mimetype' = entry.mime_type
    AND object.metadata->>'size' = entry.byte_count::text FOR SHARE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ACADEMIC_DRAFT_OBJECT_UNCONFIRMED';
  END IF;
  UPDATE private.academic_draft_files SET ready_at = clock_timestamp() WHERE id = entry.id;
  INSERT INTO public.audit_logs (performed_by, action, table_name, record_id, new_data)
  VALUES (actor_id, 'create', 'academic_draft_files', entry.id,
    jsonb_build_object('course_id', p_course_id, 'folder_id', p_folder_id));
END;
$$;

CREATE OR REPLACE FUNCTION public.copy_academic_draft_folder(
  p_course_id uuid, p_source_id uuid, p_destination_id uuid, p_copy_id uuid, p_name text
) RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_source_id);
  folder_name text := btrim(p_name);
  receipt private.academic_draft_folder_copies%ROWTYPE;
  folders private.academic_draft_folders[];
  files private.academic_draft_files[];
  identities jsonb;
  invalid_blob boolean;
BEGIN
  IF p_copy_id IS NULL OR p_copy_id = p_source_id THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_DRAFT_COPY_ID_INVALID';
  END IF;
  IF folder_name IS NULL OR char_length(folder_name) NOT BETWEEN 1 AND 120
    OR folder_name IN ('.', '..') OR folder_name ~ '[[:cntrl:]]'
    OR strpos(folder_name, '/') > 0 OR strpos(folder_name, chr(92)) > 0 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_FOLDER_NAME_INVALID';
  END IF;

  -- Serializes folder copy against moves and competing retries within this tree.
  PERFORM pg_advisory_xact_lock(
    hashtextextended('academic-draft-tree:' || actor_id::text || ':' || p_course_id::text, 0));
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_source_id);
  IF p_destination_id IS NOT NULL THEN
    PERFORM private.require_owned_academic_draft_folder(p_course_id, p_destination_id);
  END IF;
  SELECT * INTO receipt FROM private.academic_draft_folder_copies WHERE id = p_copy_id;
  IF FOUND THEN
    IF (receipt.course_id, receipt.owner_id, receipt.source_id, receipt.destination_id, receipt.requested_name)
      IS DISTINCT FROM (p_course_id, actor_id, p_source_id, p_destination_id, folder_name) THEN
      RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ACADEMIC_DRAFT_COPY_CONFLICT';
    END IF;
    RETURN receipt.id;
  END IF;

  -- Capture source labels, placements, and confirmed object descriptors in one snapshot.
  WITH RECURSIVE tree AS (
    SELECT source.* FROM private.academic_draft_folders source
      WHERE (source.id, source.course_id, source.owner_id) = (p_source_id, p_course_id, actor_id)
    UNION ALL
    SELECT child.* FROM private.academic_draft_folders child JOIN tree parent ON child.parent_id = parent.id
      WHERE (child.course_id, child.owner_id) = (p_course_id, actor_id) AND child.archived_at IS NULL
  ), bounded_folders AS MATERIALIZED (
    SELECT * FROM tree LIMIT 201
  ), bounded_files AS MATERIALIZED (
    SELECT file.* FROM bounded_folders folder JOIN private.academic_draft_files file
      ON (coalesce(file.placement_folder_id, file.folder_id), file.course_id, file.owner_id)
       = (folder.id, p_course_id, actor_id)
    WHERE file.ready_at IS NOT NULL AND file.archived_at IS NULL LIMIT 1001
  )
  SELECT
    (SELECT array_agg(folder) FROM bounded_folders folder),
    (SELECT array_agg(file) FROM bounded_files file),
    EXISTS (
      SELECT 1 FROM bounded_files file WHERE NOT EXISTS (
        SELECT 1 FROM storage.objects object WHERE object.bucket_id = 'academic_drafts'
          AND object.name = coalesce(file.blob_file_id, file.id)::text
          AND object.metadata->>'mimetype' = file.mime_type
          AND object.metadata->>'size' = file.byte_count::text
      )
    )
  INTO folders, files, invalid_blob;

  IF cardinality(folders) > 200 OR cardinality(files) > 1000 THEN
    RAISE EXCEPTION USING ERRCODE = 'PT413', MESSAGE = 'ACADEMIC_DRAFT_FOLDER_COPY_LIMIT';
  END IF;
  IF EXISTS (SELECT 1 FROM unnest(folders) folder WHERE folder.id = p_destination_id) THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ACADEMIC_DRAFT_FOLDER_COPY_INTO_SOURCE';
  END IF;
  IF invalid_blob THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ACADEMIC_DRAFT_OBJECT_UNCONFIRMED';
  END IF;

  SELECT jsonb_object_agg(folder.id,
    CASE WHEN folder.id = p_source_id THEN p_copy_id ELSE gen_random_uuid() END)
  INTO identities FROM unnest(folders) folder;
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_source_id);

  INSERT INTO private.academic_draft_folders (id, course_id, owner_id, parent_id, name)
  SELECT (identities->>folder.id::text)::uuid, p_course_id, actor_id,
    CASE WHEN folder.id = p_source_id THEN p_destination_id ELSE (identities->>folder.parent_id::text)::uuid END,
    CASE WHEN folder.id = p_source_id THEN folder_name ELSE folder.name END
  FROM unnest(folders) folder;

  INSERT INTO private.academic_draft_files (
    id, course_id, owner_id, folder_id, title, mime_type, byte_count, sha256,
    ready_at, copy_source_id, blob_file_id
  )
  SELECT gen_random_uuid(), p_course_id, actor_id,
    (identities->>coalesce(file.placement_folder_id, file.folder_id)::text)::uuid,
    coalesce(file.display_title, file.title), file.mime_type, file.byte_count, file.sha256,
    clock_timestamp(), file.id, coalesce(file.blob_file_id, file.id)
  FROM unnest(files) file;

  INSERT INTO private.academic_draft_folder_copies
    (id, course_id, owner_id, source_id, destination_id, requested_name)
  VALUES (p_copy_id, p_course_id, actor_id, p_source_id, p_destination_id, folder_name);
  INSERT INTO public.audit_logs (performed_by, action, table_name, record_id, new_data)
  VALUES (actor_id, 'create', 'academic_draft_folders', p_copy_id,
    jsonb_build_object('operation', 'copy', 'course_id', p_course_id,
      'source_folder_id', p_source_id, 'destination_folder_id', p_destination_id,
      'folder_count', cardinality(folders), 'file_count', coalesce(cardinality(files), 0)));
  RETURN p_copy_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.resolve_academic_draft_file_blob(p_file_id uuid)
RETURNS uuid LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE entry private.academic_draft_files%ROWTYPE;
BEGIN
  SELECT * INTO entry FROM private.academic_draft_files
  WHERE id = p_file_id AND owner_id = (SELECT auth.uid()) AND ready_at IS NOT NULL AND archived_at IS NULL;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ACADEMIC_DRAFT_UNAVAILABLE';
  END IF;
  PERFORM private.require_owned_academic_draft_folder(entry.course_id,
    coalesce(entry.placement_folder_id, entry.folder_id));
  RETURN coalesce(entry.blob_file_id, entry.id);
END;
$$;
REVOKE ALL ON FUNCTION public.set_academic_draft_folders_archived(uuid, uuid, uuid[], boolean),
  public.set_academic_draft_files_archived(uuid, uuid, uuid[], boolean),
  public.list_archived_academic_draft_folders(uuid, uuid, integer, integer),
  public.list_archived_academic_draft_files(uuid, uuid, integer, integer)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.set_academic_draft_folders_archived(uuid, uuid, uuid[], boolean),
  public.set_academic_draft_files_archived(uuid, uuid, uuid[], boolean),
  public.list_archived_academic_draft_folders(uuid, uuid, integer, integer),
  public.list_archived_academic_draft_files(uuid, uuid, integer, integer)
  TO authenticated;
