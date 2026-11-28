BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(11);
INSERT INTO auth.sessions (id,user_id,created_at,updated_at,not_after) VALUES
 ('f1450000-0000-4000-8000-000000000001','d0000000-0000-4000-8000-000000000005',now(),now(),now()+interval '1 day'),
 ('f1450000-0000-4000-8000-000000000002','d0000000-0000-4000-8000-000000000004',now(),now(),now()+interval '1 day');
SELECT set_config('test.course','c1000000-0000-4000-8000-000000000001',true);
SELECT set_config('test.file','f1450000-0000-4000-8000-000000000011',true);
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000005',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"f1450000-0000-4000-8000-000000000001"}',true);
SELECT set_config('test.root',public.create_academic_draft_folder(current_setting('test.course')::uuid,NULL,'Original folder')::text,true);
SELECT set_config('test.child',public.create_academic_draft_folder(current_setting('test.course')::uuid,current_setting('test.root')::uuid,'Child folder')::text,true);
SELECT public.create_academic_draft_folder(current_setting('test.course')::uuid,NULL,'Existing sibling');
SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,current_setting('test.child')::uuid,current_setting('test.file')::uuid,'Original title','image/png',84,repeat('a',64));
SELECT extensions.throws_ok($sql$SELECT public.rename_academic_draft_file(current_setting('test.course')::uuid,
 current_setting('test.child')::uuid,current_setting('test.file')::uuid,'Original title','New title')$sql$,
 '42501','ACADEMIC_DRAFT_UNAVAILABLE','pending attachments cannot be renamed');
RESET ROLE;
INSERT INTO storage.objects(bucket_id,name,metadata)
  VALUES ('academic_drafts',current_setting('test.file'),'{"size":84,"mimetype":"image/png"}');
SET LOCAL ROLE authenticated;
SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,current_setting('test.child')::uuid,current_setting('test.file')::uuid);
SELECT extensions.lives_ok($sql$SELECT public.rename_academic_draft_folder(current_setting('test.course')::uuid,
 current_setting('test.root')::uuid,'Original folder','Updated folder')$sql$,'owner can rename without replacing folder ID');
SELECT extensions.is((SELECT name FROM public.list_academic_draft_folders(current_setting('test.course')::uuid)
 WHERE id=current_setting('test.root')::uuid),'Updated folder','folder retains ID with updated label');
SELECT extensions.is((SELECT name FROM public.list_academic_draft_folders(current_setting('test.course')::uuid,
 current_setting('test.root')::uuid) WHERE id=current_setting('test.child')::uuid),'Child folder','nested structure is preserved');
SELECT extensions.throws_ok($sql$SELECT public.rename_academic_draft_folder(current_setting('test.course')::uuid,
 current_setting('test.root')::uuid,'Updated folder','existing sibling')$sql$,
 '23505',NULL,'case-insensitive sibling collision fails without changing either folder');
SELECT extensions.throws_ok($sql$SELECT public.rename_academic_draft_folder(current_setting('test.course')::uuid,
 current_setting('test.root')::uuid,'Original folder','Stale editor')$sql$,
 'PT409','ACADEMIC_DRAFT_NAME_CHANGED','stale folder editor cannot overwrite a newer rename');

SELECT extensions.lives_ok($sql$SELECT public.rename_academic_draft_file(current_setting('test.course')::uuid,
 current_setting('test.child')::uuid,current_setting('test.file')::uuid,'Original title','Updated title')$sql$,
 'owner can rename a confirmed attachment within its folder');
SELECT extensions.is((SELECT title FROM public.list_academic_draft_files(current_setting('test.course')::uuid,
 current_setting('test.child')::uuid) WHERE id=current_setting('test.file')::uuid),'Updated title','same file appears under its new title');
SELECT extensions.is(public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.child')::uuid,current_setting('test.file')::uuid,'Original title','image/png',84,repeat('a',64)),
 true,'upload retry honors the original descriptor after rename');
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"f1450000-0000-4000-8000-000000000002"}',true);
SELECT extensions.throws_ok($sql$SELECT public.rename_academic_draft_file(current_setting('test.course')::uuid,
 current_setting('test.child')::uuid,current_setting('test.file')::uuid,'Updated title','Foreign editor')$sql$,
 '42501','ACADEMIC_FOLDER_UNAVAILABLE','same-course faculty member cannot rename a TA private attachment');
RESET ROLE;
SELECT extensions.is((SELECT count(*) FROM public.audit_logs
 WHERE record_id IN (current_setting('test.root')::uuid,current_setting('test.file')::uuid)
 AND new_data->>'operation'='rename' AND NOT (new_data ?| ARRAY['title','name'])),
 2::bigint,'rename audits record scope and omit private names');
SELECT * FROM extensions.finish();
ROLLBACK;
