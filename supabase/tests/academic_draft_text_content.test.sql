BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(6);

SELECT extensions.ok((
  SELECT NOT public AND allowed_mime_types @> ARRAY['text/plain','text/csv','text/markdown']
    FROM storage.buckets WHERE id = 'academic_drafts'
), 'Storage recognizes all three MIME types without making the bucket public');

INSERT INTO auth.sessions (id,user_id,created_at,updated_at,not_after) VALUES
 ('f16c0000-0000-4000-8000-000000000001','d0000000-0000-4000-8000-000000000005',now(),now(),now()+interval '1 day');
SELECT set_config('test.text_course','c1000000-0000-4000-8000-000000000001',true);
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000005',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"f16c0000-0000-4000-8000-000000000001"}',true);
SELECT set_config('test.text_folder',public.create_academic_draft_folder(
  current_setting('test.text_course')::uuid,NULL,'Text fixtures')::text,true);
SELECT extensions.lives_ok($sql$SELECT public.reserve_academic_draft_upload(
  current_setting('test.text_course')::uuid,current_setting('test.text_folder')::uuid,
  'f16c0000-0000-4000-8000-000000000011','Text draft','text/plain',1,repeat('a',64))$sql$,
  'owner can reserve plain text');
SELECT extensions.lives_ok($sql$SELECT public.reserve_academic_draft_upload(
  current_setting('test.text_course')::uuid,current_setting('test.text_folder')::uuid,
  'f16c0000-0000-4000-8000-000000000012','CSV draft','text/csv',524288,repeat('a',64))$sql$,
  'owner can reserve CSV at the inclusive limit');
SELECT extensions.lives_ok($sql$SELECT public.reserve_academic_draft_upload(
  current_setting('test.text_course')::uuid,current_setting('test.text_folder')::uuid,
  'f16c0000-0000-4000-8000-000000000013','Markdown draft','text/markdown',128,repeat('a',64))$sql$,
  'owner can reserve Markdown');
SELECT extensions.throws_ok($sql$SELECT public.reserve_academic_draft_upload(
  current_setting('test.text_course')::uuid,current_setting('test.text_folder')::uuid,
  'f16c0000-0000-4000-8000-000000000014','Oversized text','text/plain',524289,repeat('a',64))$sql$,
  '23514',NULL,'database rejects oversized text independently of the Edge Function');
SELECT extensions.throws_ok($sql$SELECT public.reserve_academic_draft_upload(
  current_setting('test.text_course')::uuid,current_setting('test.text_folder')::uuid,
  'f16c0000-0000-4000-8000-000000000015','Unknown text','text/html',20,repeat('a',64))$sql$,
  '23514',NULL,'database rejects unapproved MIME types');

RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
