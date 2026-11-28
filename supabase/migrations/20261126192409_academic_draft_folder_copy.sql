-- A receipt records the request even if its result is later renamed or moved.
CREATE TABLE private.academic_draft_folder_copies (
  id uuid PRIMARY KEY,
  course_id uuid NOT NULL,
  owner_id uuid NOT NULL,
  source_id uuid NOT NULL,
  destination_id uuid,
  requested_name text NOT NULL,
  FOREIGN KEY (id, course_id, owner_id)
    REFERENCES private.academic_draft_folders(id, course_id, owner_id) ON DELETE RESTRICT,
  FOREIGN KEY (source_id, course_id, owner_id)
    REFERENCES private.academic_draft_folders(id, course_id, owner_id) ON DELETE RESTRICT,
  FOREIGN KEY (destination_id, course_id, owner_id)
    REFERENCES private.academic_draft_folders(id, course_id, owner_id) ON DELETE RESTRICT
);
ALTER TABLE private.academic_draft_folder_copies ENABLE ROW LEVEL SECURITY;
ALTER TABLE private.academic_draft_folder_copies FORCE ROW LEVEL SECURITY;
REVOKE ALL ON private.academic_draft_folder_copies FROM PUBLIC, anon, authenticated, service_role;

CREATE FUNCTION public.copy_academic_draft_folder(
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
      WHERE (child.course_id, child.owner_id) = (p_course_id, actor_id)
  ), bounded_folders AS MATERIALIZED (
    SELECT * FROM tree LIMIT 201
  ), bounded_files AS MATERIALIZED (
    SELECT file.* FROM bounded_folders folder JOIN private.academic_draft_files file
      ON (coalesce(file.placement_folder_id, file.folder_id), file.course_id, file.owner_id)
       = (folder.id, p_course_id, actor_id)
    WHERE file.ready_at IS NOT NULL LIMIT 1001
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
REVOKE ALL ON FUNCTION public.copy_academic_draft_folder(uuid,uuid,uuid,uuid,text)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.copy_academic_draft_folder(uuid,uuid,uuid,uuid,text) TO authenticated;
