-- Copies retain independent titles and placement while referencing the same verified bytes.
ALTER TABLE private.academic_draft_files
  ADD COLUMN copy_source_id uuid,
  ADD COLUMN blob_file_id uuid,
  ADD UNIQUE (id, course_id, owner_id),
  ADD CHECK ((copy_source_id IS NULL) = (blob_file_id IS NULL)),
  ADD CHECK (copy_source_id IS NULL OR
    (ready_at IS NOT NULL AND copy_source_id <> id AND blob_file_id <> id)),
  ADD FOREIGN KEY (copy_source_id, course_id, owner_id)
    REFERENCES private.academic_draft_files(id, course_id, owner_id) ON DELETE RESTRICT,
  ADD FOREIGN KEY (blob_file_id, course_id, owner_id)
    REFERENCES private.academic_draft_files(id, course_id, owner_id) ON DELETE RESTRICT;

CREATE FUNCTION private.is_academic_draft_copy_retry(
  p_copy_id uuid, p_course_id uuid, p_owner_id uuid, p_source_id uuid, p_destination_id uuid
) RETURNS boolean LANGUAGE plpgsql STABLE SECURITY INVOKER SET search_path = '' AS $$
DECLARE existing private.academic_draft_files%ROWTYPE;
BEGIN
  SELECT * INTO existing FROM private.academic_draft_files WHERE id = p_copy_id;
  IF NOT FOUND THEN RETURN false; END IF;
  IF (existing.course_id, existing.owner_id, existing.copy_source_id, existing.folder_id)
      IS DISTINCT FROM (p_course_id, p_owner_id, p_source_id, p_destination_id) THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ACADEMIC_DRAFT_COPY_CONFLICT';
  END IF;
  RETURN true;
END;
$$;
REVOKE ALL ON FUNCTION private.is_academic_draft_copy_retry(uuid,uuid,uuid,uuid,uuid)
  FROM PUBLIC, anon, authenticated, service_role;

CREATE FUNCTION public.copy_academic_draft_file(
  p_course_id uuid, p_source_folder_id uuid, p_source_file_id uuid,
  p_destination_id uuid, p_copy_id uuid
) RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_source_folder_id);
  source private.academic_draft_files%ROWTYPE;
  verified_blob_id uuid;
BEGIN
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_destination_id);
  IF p_copy_id IS NULL OR p_copy_id = p_source_file_id THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_DRAFT_COPY_ID_INVALID';
  END IF;
  IF private.is_academic_draft_copy_retry(p_copy_id, p_course_id, actor_id,
      p_source_file_id, p_destination_id) THEN RETURN p_copy_id; END IF;

  SELECT * INTO source FROM private.academic_draft_files
  WHERE (id, course_id, owner_id, coalesce(placement_folder_id, folder_id)) =
    (p_source_file_id, p_course_id, actor_id, p_source_folder_id)
    AND ready_at IS NOT NULL FOR SHARE;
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

CREATE FUNCTION public.resolve_academic_draft_file_blob(p_file_id uuid)
RETURNS uuid LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE entry private.academic_draft_files%ROWTYPE;
BEGIN
  SELECT * INTO entry FROM private.academic_draft_files
  WHERE id = p_file_id AND owner_id = (SELECT auth.uid()) AND ready_at IS NOT NULL;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ACADEMIC_DRAFT_UNAVAILABLE';
  END IF;
  PERFORM private.require_owned_academic_draft_folder(entry.course_id,
    coalesce(entry.placement_folder_id, entry.folder_id));
  RETURN coalesce(entry.blob_file_id, entry.id);
END;
$$;

REVOKE ALL ON FUNCTION public.copy_academic_draft_file(uuid,uuid,uuid,uuid,uuid),
  public.resolve_academic_draft_file_blob(uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.copy_academic_draft_file(uuid,uuid,uuid,uuid,uuid),
  public.resolve_academic_draft_file_blob(uuid) TO authenticated;

-- Creating another folder entry does not consume the byte upload quota.
CREATE OR REPLACE FUNCTION public.reserve_academic_draft_upload(
  p_course_id uuid, p_folder_id uuid, p_file_id uuid, p_title text,
  p_mime_type text, p_byte_count integer, p_sha256 text
) RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  entry private.academic_draft_files%ROWTYPE;
BEGIN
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
