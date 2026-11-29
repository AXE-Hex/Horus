-- Private still WebP drafts use the existing owner-scoped metadata and Storage APIs.
ALTER TABLE private.academic_draft_files
  DROP CONSTRAINT academic_draft_files_content_limit,
  ADD CONSTRAINT academic_draft_files_content_limit CHECK (
    (mime_type IN ('image/png', 'image/jpeg', 'image/webp', 'application/pdf')
      AND byte_count BETWEEN 1 AND 5242880)
    OR (mime_type = 'video/mp4' AND byte_count BETWEEN 1 AND 52428800)
    OR (mime_type IN ('text/plain', 'text/csv', 'text/markdown')
      AND byte_count BETWEEN 1 AND 524288)
  );

UPDATE storage.buckets
SET allowed_mime_types = array_append(allowed_mime_types, 'image/webp')
WHERE id = 'academic_drafts';
