BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(21);

SELECT extensions.ok(
  (SELECT NOT public AND file_size_limit = 52428800
    AND allowed_mime_types = ARRAY[
      'image/png', 'image/jpeg', 'video/mp4', 'application/pdf',
      'text/plain', 'text/csv', 'text/markdown', 'image/webp'
    ]
   FROM storage.buckets WHERE id = 'academic_drafts'),
  'verified drafts share a private bucket with the exact approved MIME types and file ceiling'
);
SELECT extensions.ok(
  NOT has_table_privilege('authenticated', 'private.academic_draft_files', 'SELECT')
  AND NOT has_table_privilege('authenticated', 'private.academic_draft_files', 'INSERT')
  AND NOT has_function_privilege('anon', 'public.finish_academic_draft_upload(uuid,uuid,uuid)', 'EXECUTE'),
  'clients cannot bypass authorized commands or read the private descriptor'
);

INSERT INTO auth.sessions (id,user_id,created_at,updated_at,not_after) VALUES
 ('f1440000-0000-4000-8000-000000000001','d0000000-0000-4000-8000-000000000005',now(),now(),now()+interval '1 day'),
 ('f1440000-0000-4000-8000-000000000002','d0000000-0000-4000-8000-000000000004',now(),now(),now()+interval '1 day');
SELECT set_config('test.course','c1000000-0000-4000-8000-000000000001',true);
SELECT set_config('test.file','f1440000-0000-4000-8000-000000000011',true);
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000005',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"f1440000-0000-4000-8000-000000000001"}',true);
SELECT set_config('test.root',public.create_academic_draft_folder(current_setting('test.course')::uuid,NULL,'Verification root')::text,true);
SELECT set_config('test.folder',public.create_academic_draft_folder(current_setting('test.course')::uuid,current_setting('test.root')::uuid,'Week 01')::text,true);

SELECT set_config('test.pdf','f1440000-0000-4000-8000-000000000012',true);
SELECT extensions.throws_ok($sql$SELECT public.reserve_academic_draft_upload(
 current_setting('test.course')::uuid,current_setting('test.folder')::uuid,current_setting('test.pdf')::uuid,
 'Oversize PDF','application/pdf',5242881,repeat('a',64))$sql$,
 '23514',NULL,'PDFs cannot reserve bytes above the document limit');
SELECT extensions.throws_ok($sql$SELECT public.reserve_academic_draft_upload(
 current_setting('test.course')::uuid,current_setting('test.folder')::uuid,current_setting('test.pdf')::uuid,
 'Unsupported document','text/html',200,repeat('a',64))$sql$,
 '23514',NULL,'other document formats remain outside the private draft allowlist');
SELECT extensions.is(public.reserve_academic_draft_upload(
 current_setting('test.course')::uuid,current_setting('test.folder')::uuid,current_setting('test.pdf')::uuid,
 'Handout','application/pdf',5242880,repeat('a',64)),false,'an owned folder accepts a PDF at the document byte limit');
SELECT extensions.throws_ok($sql$INSERT INTO storage.objects (bucket_id,name,metadata)
 VALUES ('academic_drafts',current_setting('test.pdf'),'{"size":5242880,"mimetype":"application/pdf"}')$sql$,
 '42501',NULL,'a PDF owner still cannot bypass Edge byte verification');
SELECT extensions.is(public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.file')::uuid,'Diagram','image/png',84,repeat('a',64)),
 false,'assigned TA can reserve an upload in the selected folder');
SELECT extensions.is((SELECT count(*) FROM public.list_academic_draft_files(
 current_setting('test.course')::uuid,current_setting('test.folder')::uuid)),0::bigint,'pending attachment is invisible');
SELECT extensions.throws_ok($sql$SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.file')::uuid)$sql$,
 'PT409','ACADEMIC_DRAFT_OBJECT_UNCONFIRMED','committing a missing object is denied');
SELECT extensions.throws_ok($sql$SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.file')::uuid,'Diagram','image/png',84,repeat('b',64))$sql$,
 'PT409','ACADEMIC_DRAFT_DESCRIPTOR_CHANGED','same upload ID cannot accept different bytes');
SELECT extensions.throws_ok($sql$INSERT INTO storage.objects (bucket_id,name,metadata)
 VALUES ('academic_drafts',current_setting('test.file'),'{"size":84,"mimetype":"image/png"}')$sql$,
 '42501',NULL,'assigned uploader cannot bypass Edge validation through direct Storage insert');

RESET ROLE;
INSERT INTO storage.objects (bucket_id,name,metadata)
VALUES ('academic_drafts',current_setting('test.file'),'{"size":85,"mimetype":"image/png"}');
SET LOCAL ROLE authenticated;
SELECT extensions.is((SELECT count(*) FROM storage.objects WHERE bucket_id='academic_drafts'
 AND name=current_setting('test.file')),0::bigint,'unconfirmed object is unreadable even to owner');
SELECT extensions.throws_ok($sql$SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.file')::uuid)$sql$,
 'PT409','ACADEMIC_DRAFT_OBJECT_UNCONFIRMED','mismatched Storage length blocks finalization');
RESET ROLE;
UPDATE storage.objects SET metadata='{"size":84,"mimetype":"image/png"}'
WHERE bucket_id='academic_drafts' AND name=current_setting('test.file');
SET LOCAL ROLE authenticated;

SELECT extensions.lives_ok($sql$SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.file')::uuid)$sql$,'trusted object metadata finalizes the attachment');
SELECT extensions.is((SELECT title FROM public.list_academic_draft_files(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid) WHERE id=current_setting('test.file')::uuid),'Diagram','ready row appears in the selected nested folder');
SELECT extensions.is((SELECT count(*) FROM public.list_academic_draft_files(
 current_setting('test.course')::uuid,current_setting('test.root')::uuid)
 WHERE id=current_setting('test.file')::uuid),0::bigint,'the parent does not inherit its child attachment');
SELECT extensions.is((SELECT count(*) FROM storage.objects WHERE bucket_id='academic_drafts'
 AND name=current_setting('test.file')),1::bigint,'current owner can read the confirmed object');
SELECT extensions.lives_ok($sql$SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.file')::uuid)$sql$,'retry of the same finalization is idempotent');

SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"f1440000-0000-4000-8000-000000000002"}',true);
SELECT extensions.is((SELECT count(*) FROM storage.objects WHERE bucket_id='academic_drafts'
 AND name=current_setting('test.file')),0::bigint,'assigned professor cannot read the TA private file');

RESET ROLE;
SELECT extensions.is((SELECT count(*) FROM public.audit_logs
 WHERE table_name='academic_draft_files' AND record_id=current_setting('test.file')::uuid
 AND NOT (new_data ?| ARRAY['title','sha256','object_path'])),1::bigint,'a retry produces one audit receipt without private file details');
UPDATE public.teaching_assistants SET is_active=false WHERE id='c4000000-0000-4000-8000-000000000001';
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000005',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"f1440000-0000-4000-8000-000000000001"}',true);
SELECT extensions.is((SELECT count(*) FROM storage.objects WHERE bucket_id='academic_drafts'
 AND name=current_setting('test.file')),0::bigint,'same session loses Storage access after assignment revocation');

RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
