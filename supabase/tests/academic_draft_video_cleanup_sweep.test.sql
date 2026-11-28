BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(13);

SELECT extensions.ok(
  NOT has_function_privilege('anon', 'public.next_academic_draft_video_cleanup()', 'EXECUTE'),
  'anonymous users cannot advance the sweep'
);
SELECT extensions.ok(
  NOT has_function_privilege('authenticated', 'public.next_academic_draft_video_cleanup()', 'EXECUTE'),
  'signed-in users cannot advance the sweep'
);
SELECT extensions.ok(
  NOT has_table_privilege('service_role', 'private.academic_draft_video_cleanup_cursor', 'UPDATE'),
  'the service can advance the scan only through its bounded function'
);
SELECT extensions.ok(
  has_function_privilege('service_role', 'public.next_academic_draft_video_cleanup()', 'EXECUTE'),
  'the service can request a sweep page'
);

INSERT INTO private.academic_draft_folders(id, course_id, owner_id, name)
VALUES ('f1520000-0000-4000-8000-000000000001', 'c1000000-0000-4000-8000-000000000001',
        'd0000000-0000-4000-8000-000000000005', 'Video sweep fixture');

INSERT INTO private.academic_draft_files (
  id, course_id, folder_id, owner_id, title, mime_type, byte_count, sha256, reserved_at, ready_at
)
SELECT fixture.id::uuid, 'c1000000-0000-4000-8000-000000000001',
  'f1520000-0000-4000-8000-000000000001', 'd0000000-0000-4000-8000-000000000005',
  fixture.title, fixture.mime, 20, repeat('a',64), now() - fixture.age, fixture.ready_at
FROM (VALUES
  ('f1520000-0000-4000-8000-000000000011', 'Expired', 'video/mp4', interval '25 hours', NULL::timestamptz),
  ('f1520000-0000-4000-8000-000000000012', 'Discarded', 'video/mp4', interval '1 hour', NULL),
  ('f1520000-0000-4000-8000-000000000013', 'In progress', 'video/mp4', interval '1 hour', NULL),
  ('f1520000-0000-4000-8000-000000000014', 'Ready', 'video/mp4', interval '25 hours', now()),
  ('f1520000-0000-4000-8000-000000000015', 'Referenced', 'video/mp4', interval '25 hours', NULL),
  ('f1520000-0000-4000-8000-000000000016', 'Image', 'image/png', interval '25 hours', NULL),
  ('f1520000-0000-4000-8000-000000000017', 'Reference', 'video/mp4', interval '1 hour', now())
) fixture(id, title, mime, age, ready_at);

UPDATE private.academic_draft_files
SET copy_source_id = 'f1520000-0000-4000-8000-000000000014',
    blob_file_id = 'f1520000-0000-4000-8000-000000000015'
WHERE id = 'f1520000-0000-4000-8000-000000000017';

INSERT INTO private.academic_draft_video_discards(file_id, course_id, folder_id, owner_id)
VALUES ('f1520000-0000-4000-8000-000000000012', 'c1000000-0000-4000-8000-000000000001',
  'f1520000-0000-4000-8000-000000000001', 'd0000000-0000-4000-8000-000000000005');

INSERT INTO storage.objects (bucket_id, name)
SELECT bucket.id, format('f1520000-0000-4000-8000-0000000000%s', item.number)
FROM (VALUES ('academic_drafts'), ('academic_video_staging')) bucket(id)
CROSS JOIN generate_series(11,18) item(number);

CREATE TEMP TABLE first_sweep AS SELECT * FROM public.next_academic_draft_video_cleanup();
SELECT extensions.set_eq(
  $$SELECT file_id FROM first_sweep WHERE bucket_id = 'academic_drafts'$$,
  $$VALUES ('f1520000-0000-4000-8000-000000000011'::uuid), ('f1520000-0000-4000-8000-000000000012'::uuid)$$,
  'final files require a terminal unreferenced video, excluding ready, active and unrelated objects'
);
SELECT extensions.set_eq(
  $$SELECT file_id FROM first_sweep WHERE bucket_id = 'academic_video_staging'$$,
  $$VALUES ('f1520000-0000-4000-8000-000000000011'::uuid), ('f1520000-0000-4000-8000-000000000012'::uuid),
    ('f1520000-0000-4000-8000-000000000014'::uuid)$$,
  'staging additionally allows the stale source of a ready video'
);
SELECT extensions.is(
  (SELECT count(*) FROM storage.objects WHERE name LIKE 'f1520000-%'),
  16::bigint, 'candidate selection leaves metadata and object deletion to Storage'
);
SELECT extensions.is(
  (SELECT count(*) FROM private.academic_draft_files WHERE id::text LIKE 'f1520000-%'),
  7::bigint, 'retains reservation identity, including terminal rows'
);
SELECT extensions.set_eq(
  $$SELECT * FROM public.next_academic_draft_video_cleanup()$$,
  $$SELECT * FROM first_sweep$$,
  'unremoved objects reappear on the next complete sweep'
);

INSERT INTO storage.objects (bucket_id, name)
SELECT 'academic_video_staging', '0-sweep-fixture-' || lpad(number::text, 3, '0')
FROM generate_series(1,55) number;
CREATE TEMP TABLE bounded_page AS SELECT * FROM public.next_academic_draft_video_cleanup();
SELECT extensions.is(
  (SELECT count(*) FROM bounded_page WHERE bucket_id = 'academic_video_staging'),
  0::bigint, 'inspects only the first fifty staging keys even when none are eligible'
);
SELECT extensions.is(
  (SELECT after_name FROM private.academic_draft_video_cleanup_cursor WHERE bucket_id = 'academic_video_staging'),
  '0-sweep-fixture-050', 'persists the last inspected key rather than the last deleted key'
);
SELECT extensions.set_eq(
  $$SELECT * FROM public.next_academic_draft_video_cleanup()$$,
  $$SELECT * FROM first_sweep$$,
  'the next call walks past unrelated keys and finds the eligible objects'
);
SELECT extensions.is(
  (SELECT after_name FROM private.academic_draft_video_cleanup_cursor WHERE bucket_id = 'academic_video_staging'),
  '', 'wraps the bucket cursor after the last page so later arrivals are found'
);
SELECT * FROM extensions.finish();
ROLLBACK;
