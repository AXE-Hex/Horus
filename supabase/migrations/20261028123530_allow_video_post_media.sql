-- Enable the same common video formats accepted by chat/course storage for
-- post attachments. Keep the bucket private and preserve its existing size cap.
UPDATE storage.buckets
SET allowed_mime_types = ARRAY[
  'image/jpeg',
  'image/png',
  'image/webp',
  'image/gif',
  'video/mp4',
  'video/webm',
  'video/quicktime'
]
WHERE id = 'post_media';
