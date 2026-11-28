-- Keep a scoped discard receipt so a delayed reservation cannot resurrect an upload.
CREATE TABLE private.academic_draft_video_discards (
  file_id uuid NOT NULL,
  course_id uuid NOT NULL,
  folder_id uuid NOT NULL,
  owner_id uuid NOT NULL,
  discarded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
  PRIMARY KEY (file_id, course_id, folder_id, owner_id),
  FOREIGN KEY (folder_id, course_id, owner_id)
    REFERENCES private.academic_draft_folders(id, course_id, owner_id) ON DELETE RESTRICT
);
CREATE INDEX academic_draft_video_discards_owner_rate_idx
  ON private.academic_draft_video_discards(owner_id, discarded_at);
ALTER TABLE private.academic_draft_video_discards ENABLE ROW LEVEL SECURITY;
ALTER TABLE private.academic_draft_video_discards FORCE ROW LEVEL SECURITY;
REVOKE ALL ON private.academic_draft_video_discards FROM PUBLIC, anon, authenticated, service_role;

CREATE FUNCTION private.academic_draft_video_discarded(
  p_file_id uuid, p_course_id uuid, p_folder_id uuid, p_owner_id uuid
) RETURNS boolean LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  SELECT EXISTS (
    SELECT 1 FROM private.academic_draft_video_discards receipt
    WHERE (receipt.file_id, receipt.course_id, receipt.folder_id, receipt.owner_id) =
      (p_file_id, p_course_id, p_folder_id, p_owner_id)
  );
$$;
REVOKE ALL ON FUNCTION private.academic_draft_video_discarded(uuid,uuid,uuid,uuid)
  FROM PUBLIC, anon, authenticated, service_role;

CREATE FUNCTION public.discard_academic_draft_video_upload(
  p_course_id uuid, p_folder_id uuid, p_file_id uuid
) RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  entry private.academic_draft_files%ROWTYPE;
  owns_reservation boolean;
BEGIN
  IF p_file_id IS NULL THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_DRAFT_INVALID_FILE_ID';
  END IF;
  PERFORM private.lock_academic_draft_tree(p_course_id, actor_id);
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_folder_id);

  SELECT * INTO entry FROM private.academic_draft_files file
  WHERE (file.id, file.course_id, file.folder_id, file.owner_id) =
    (p_file_id, p_course_id, p_folder_id, actor_id) FOR UPDATE;
  owns_reservation := FOUND;
  IF owns_reservation AND (entry.mime_type <> 'video/mp4' OR entry.ready_at IS NOT NULL
      OR entry.copy_source_id IS NOT NULL OR entry.archived_at IS NOT NULL) THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ACADEMIC_DRAFT_NOT_DISCARDABLE';
  END IF;
  IF private.academic_draft_video_discarded(p_file_id, p_course_id, p_folder_id, actor_id) THEN
    RETURN owns_reservation;
  END IF;
  IF NOT owns_reservation THEN
    -- Bound new tombstones for delayed or unsettled requests.
    PERFORM pg_advisory_xact_lock(hashtextextended('academic-drafts:' || actor_id::text, 0));
    IF (SELECT count(*) FROM private.academic_draft_video_discards receipt
        WHERE receipt.owner_id = actor_id AND receipt.discarded_at >= clock_timestamp() - interval '1 hour') >= 20 THEN
      RAISE EXCEPTION USING ERRCODE = 'PT429', MESSAGE = 'ACADEMIC_DRAFT_UPLOAD_LIMIT';
    END IF;
  END IF;
  INSERT INTO private.academic_draft_video_discards (file_id, course_id, folder_id, owner_id)
  VALUES (p_file_id, p_course_id, p_folder_id, actor_id)
  ON CONFLICT DO NOTHING;
  IF FOUND THEN
    INSERT INTO public.audit_logs(performed_by, action, table_name, record_id, new_data)
    VALUES (actor_id, 'update', 'academic_draft_files', p_file_id, jsonb_build_object(
      'operation', 'discard_pending_video', 'course_id', p_course_id, 'folder_id', p_folder_id));
  END IF;
  -- Storage cleanup permission requires a matching, still-pending reservation.
  RETURN owns_reservation;
END;
$$;
REVOKE ALL ON FUNCTION public.discard_academic_draft_video_upload(uuid,uuid,uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.discard_academic_draft_video_upload(uuid,uuid,uuid)
  TO authenticated;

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
  IF private.academic_draft_video_discarded(p_file_id, p_course_id, p_folder_id, actor_id) THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ACADEMIC_DRAFT_DISCARDED';
  END IF;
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
  IF entry.mime_type = 'video/mp4' AND (
    private.academic_draft_video_discarded(p_file_id, p_course_id, p_folder_id, actor_id)
    OR entry.reserved_at <= clock_timestamp() - interval '24 hours'
  ) THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ACADEMIC_DRAFT_VIDEO_INACTIVE';
  END IF;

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

CREATE OR REPLACE FUNCTION private.can_stage_academic_draft_video(p_name text)
RETURNS boolean LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE entry private.academic_draft_files%ROWTYPE;
BEGIN
  IF p_name IS NULL OR p_name !~ '^[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}$' THEN
    RETURN false;
  END IF;
  SELECT * INTO entry FROM private.academic_draft_files file
  WHERE file.id = p_name::uuid AND file.owner_id = (SELECT auth.uid())
    AND file.mime_type = 'video/mp4' AND file.ready_at IS NULL AND file.archived_at IS NULL
    AND file.reserved_at > statement_timestamp() - interval '24 hours';
  IF NOT FOUND OR private.academic_draft_video_discarded(entry.id, entry.course_id, entry.folder_id, entry.owner_id) THEN
    RETURN false;
  END IF;
  RETURN private.require_owned_academic_draft_folder(entry.course_id, entry.folder_id) = entry.owner_id;
EXCEPTION WHEN insufficient_privilege OR SQLSTATE 'PT401' THEN RETURN false;
END;
$$;

CREATE OR REPLACE FUNCTION public.get_academic_draft_video_upload(p_course_id uuid, p_folder_id uuid, p_file_id uuid)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  entry private.academic_draft_files%ROWTYPE;
BEGIN
  SELECT * INTO entry FROM private.academic_draft_files file
  WHERE (file.id, file.course_id, file.folder_id, file.owner_id) =
    (p_file_id, p_course_id, p_folder_id, actor_id)
    AND file.mime_type = 'video/mp4' AND file.archived_at IS NULL
    AND file.copy_source_id IS NULL
    AND NOT private.academic_draft_video_discarded(file.id, file.course_id, file.folder_id, file.owner_id);
  IF NOT FOUND OR (entry.ready_at IS NULL AND
      entry.reserved_at <= statement_timestamp() - interval '24 hours') THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ACADEMIC_DRAFT_UNAVAILABLE';
  END IF;
  RETURN jsonb_build_object('byte_count', entry.byte_count, 'sha256', entry.sha256,
    'ready', entry.ready_at IS NOT NULL);
END;
$$;

-- The storage worker may remove a final object only for an irreversible,
-- unreferenced reservation. Preserving the row also prevents file ID reuse.
CREATE FUNCTION public.can_cleanup_academic_draft_video(
  p_course_id uuid, p_folder_id uuid, p_file_id uuid
) RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT EXISTS (
    SELECT 1 FROM private.academic_draft_files file
    WHERE (file.id, file.course_id, file.folder_id) = (p_file_id, p_course_id, p_folder_id)
      AND file.mime_type = 'video/mp4' AND file.ready_at IS NULL AND file.copy_source_id IS NULL
      AND (file.reserved_at <= statement_timestamp() - interval '24 hours'
        OR private.academic_draft_video_discarded(file.id, file.course_id, file.folder_id, file.owner_id))
      AND NOT EXISTS (
        SELECT 1 FROM private.academic_draft_files linked WHERE linked.copy_source_id = file.id
      )
  );
$$;
REVOKE ALL ON FUNCTION public.can_cleanup_academic_draft_video(uuid,uuid,uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.can_cleanup_academic_draft_video(uuid,uuid,uuid)
  TO service_role;
