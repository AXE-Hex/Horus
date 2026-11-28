-- Add bounded PDF drafts to the existing content-verifying private upload path.
ALTER TABLE private.academic_draft_files
  DROP CONSTRAINT academic_draft_files_content_limit,
  ADD CONSTRAINT academic_draft_files_content_limit CHECK (
    (mime_type IN ('image/png', 'image/jpeg', 'application/pdf')
      AND byte_count BETWEEN 1 AND 5242880)
    OR (mime_type = 'video/mp4' AND byte_count BETWEEN 1 AND 52428800)
  );

UPDATE storage.buckets
SET allowed_mime_types = array_append(allowed_mime_types, 'application/pdf')
WHERE id = 'academic_drafts'
  AND NOT ('application/pdf' = ANY(allowed_mime_types));
