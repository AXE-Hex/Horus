BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(14);
SELECT extensions.ok(NOT has_function_privilege('anon',
  'public.get_academic_draft_video_upload(uuid,uuid,uuid)','EXECUTE'),
  'anonymous actors cannot inspect video upload receipts');
SELECT extensions.ok(EXISTS (SELECT 1 FROM storage.buckets WHERE id='academic_video_staging'
  AND NOT public AND file_size_limit=52428800 AND allowed_mime_types=ARRAY['video/mp4']),
  'video staging is private, type- and size-bounded');
INSERT INTO auth.sessions(id,user_id,created_at,updated_at,not_after) VALUES
 ('f1500000-0000-4000-8000-000000000001','d0000000-0000-4000-8000-000000000005',now(),now(),now()+interval '1 day'),
 ('f1500000-0000-4000-8000-000000000002','d0000000-0000-4000-8000-000000000004',now(),now(),now()+interval '1 day');
SELECT set_config('test.course','c1000000-0000-4000-8000-000000000001',true);
SELECT set_config('test.file','f1500000-0000-4000-8000-000000000011',true);
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000005',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"f1500000-0000-4000-8000-000000000001"}',true);
SELECT set_config('test.folder',public.create_academic_draft_folder(current_setting('test.course')::uuid,NULL,'Private video test')::text,true);
SELECT extensions.throws_ok($$INSERT INTO storage.objects(bucket_id,name)
 VALUES ('academic_video_staging',current_setting('test.file'))$$,
 '42501',NULL,'unreserved uploads are denied');
SELECT extensions.is(public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
  current_setting('test.folder')::uuid,current_setting('test.file')::uuid,'Lecture video','video/mp4',7340032,repeat('a',64)),
  false,'valid reserved video is pending');
SELECT extensions.is(public.get_academic_draft_video_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.file')::uuid)->>'ready',
 'false','authorized owner reads a pending receipt');
SELECT extensions.throws_ok($$SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,'f1500000-0000-4000-8000-000000000012','Too large','video/mp4',52428801,repeat('b',64))$$,
 '23514',NULL,'video size cap is enforced in PostgreSQL');
SELECT extensions.throws_ok($$SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,'f1500000-0000-4000-8000-000000000014','Large image','image/png',5242881,repeat('b',64))$$,
 '23514',NULL,'images retain the original 5 MiB reservation limit');
SELECT extensions.lives_ok($$INSERT INTO storage.objects(bucket_id,name,metadata)
 VALUES ('academic_video_staging',current_setting('test.file'),'{"size":7340032,"mimetype":"video/mp4"}')$$,
 'the owner can store a quarantined upload');
SELECT extensions.is((SELECT count(*) FROM storage.objects WHERE bucket_id='academic_video_staging'
 AND name=current_setting('test.file')),0::bigint,'owner cannot read the unverified Storage object');
SELECT extensions.throws_ok($$SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.file')::uuid)$$,
 'PT409','ACADEMIC_DRAFT_OBJECT_UNCONFIRMED','quarantined bytes cannot be manually finalized');
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"f1500000-0000-4000-8000-000000000002"}',true);
SELECT extensions.throws_ok($$INSERT INTO storage.objects(bucket_id,name)
 VALUES ('academic_video_staging',current_setting('test.file'))$$,
 '42501',NULL,'another instructor cannot stage the owner''s video');
SELECT extensions.throws_ok($$SELECT public.get_academic_draft_video_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.file')::uuid)$$,
 '42501','ACADEMIC_FOLDER_UNAVAILABLE','another instructor cannot read the reservation');
RESET ROLE;
INSERT INTO storage.objects(bucket_id,name,metadata)
 VALUES ('academic_drafts',current_setting('test.file'),'{"size":7340032,"mimetype":"video/mp4"}');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000005',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"f1500000-0000-4000-8000-000000000001"}',true);
SELECT extensions.lives_ok($$SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.file')::uuid)$$,
 'trusted final bucket metadata permits finalization');
SELECT extensions.is(public.get_academic_draft_video_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.file')::uuid)->>'ready',
 'true','authorized owner reads the complete receipt');
RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
