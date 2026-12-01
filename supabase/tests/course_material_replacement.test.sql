BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(18);
INSERT INTO auth.sessions(id,user_id,created_at,updated_at) VALUES
 ('75b10000-0000-4000-8000-000000000001','d0000000-0000-4000-8000-000000000005',now(),now()),
 ('75b10000-0000-4000-8000-000000000002','d0000000-0000-4000-8000-000000000008',now(),now());
SELECT set_config('test.course','c1000000-0000-4000-8000-000000000001',true);
SELECT set_config('test.original','75b10000-0000-4000-8000-000000000003',true);
SELECT set_config('test.revised','75b10000-0000-4000-8000-000000000004',true);
SELECT set_config('test.stale','75b10000-0000-4000-8000-000000000005',true);
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"75b10000-0000-4000-8000-000000000001"}',true);
SELECT set_config('test.folder',public.create_course_material_folder(current_setting('test.course')::uuid,NULL,'Replacement fixture','course')::text,true);
SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,current_setting('test.folder')::uuid,
  current_setting('test.original')::uuid,'Original notes','text/plain',20,repeat('c',64));
RESET ROLE;
INSERT INTO storage.objects(bucket_id,name,metadata) VALUES
 ('academic_drafts',current_setting('test.original'),'{"size":20,"mimetype":"text/plain"}'),
 ('academic_drafts',current_setting('test.revised'),'{"size":22,"mimetype":"text/plain"}'),
 ('academic_drafts',current_setting('test.stale'),'{"size":22,"mimetype":"text/plain"}');
SET LOCAL ROLE authenticated;
SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,current_setting('test.folder')::uuid,current_setting('test.original')::uuid);
SELECT public.rename_academic_draft_file(current_setting('test.course')::uuid,current_setting('test.folder')::uuid,
  current_setting('test.original')::uuid,'Original notes','Reviewed notes');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"75b10000-0000-4000-8000-000000000002"}',true);
SELECT extensions.throws_ok($q$ SELECT public.prepare_course_material_replacement(current_setting('test.course')::uuid,
  current_setting('test.folder')::uuid,current_setting('test.original')::uuid,current_setting('test.revised')::uuid) $q$,
  '42501','ACADEMIC_FOLDER_UNAVAILABLE','student cannot replace an accessible file');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"75b10000-0000-4000-8000-000000000001"}',true);
SELECT extensions.ok(NOT public.prepare_course_material_replacement(current_setting('test.course')::uuid,
  current_setting('test.folder')::uuid,current_setting('test.original')::uuid,current_setting('test.revised')::uuid),
  'prepared replacement awaits validation');
SELECT public.prepare_course_material_replacement(current_setting('test.course')::uuid,
  current_setting('test.folder')::uuid,current_setting('test.original')::uuid,current_setting('test.stale')::uuid);
SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,current_setting('test.folder')::uuid,
  current_setting('test.revised')::uuid,'Upload title','text/plain',22,repeat('d',64));
SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,current_setting('test.folder')::uuid,
  current_setting('test.stale')::uuid,'Stale upload','text/plain',22,repeat('e',64));
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"75b10000-0000-4000-8000-000000000002"}',true);
SELECT extensions.is((SELECT id::text FROM public.list_course_material_files(current_setting('test.course')::uuid,
  current_setting('test.folder')::uuid)),current_setting('test.original'),'old file remains visible before validation');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"75b10000-0000-4000-8000-000000000001"}',true);
SELECT extensions.is((SELECT count(*) FROM public.list_course_material_version_history(
  current_setting('test.course')::uuid,current_setting('test.folder')::uuid,current_setting('test.original')::uuid)),
  0::bigint,'incomplete replacement attempts never appear in the current file history');
SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,current_setting('test.folder')::uuid,current_setting('test.revised')::uuid);
SELECT extensions.ok(public.prepare_course_material_replacement(current_setting('test.course')::uuid,
  current_setting('test.folder')::uuid,current_setting('test.original')::uuid,current_setting('test.revised')::uuid),
  'an acknowledged replacement retry returns its completed receipt');
SELECT extensions.throws_ok($q$ SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,
  current_setting('test.folder')::uuid,current_setting('test.stale')::uuid) $q$,
  'PT409','MATERIAL_REPLACEMENT_SOURCE_CHANGED','a concurrent attempt cannot replace the already archived source');
SELECT extensions.is((SELECT id::text FROM public.list_archived_academic_draft_files(current_setting('test.course')::uuid,
  current_setting('test.folder')::uuid)),current_setting('test.original'),'old version remains in the owner archive');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"75b10000-0000-4000-8000-000000000002"}',true);
SELECT extensions.is((SELECT id::text FROM public.list_course_material_files(current_setting('test.course')::uuid,
  current_setting('test.folder')::uuid)),current_setting('test.revised'),'only the replacement becomes active');
SELECT extensions.is((SELECT title FROM public.list_course_material_files(current_setting('test.course')::uuid,
  current_setting('test.folder')::uuid)),'Reviewed notes','replacement preserves the active display title');
SELECT extensions.is(public.resolve_course_material_blob(current_setting('test.revised')::uuid)::text,
  current_setting('test.revised'),'student resolves the new verified object');
SELECT extensions.throws_ok($q$ SELECT public.resolve_course_material_blob(current_setting('test.stale')::uuid) $q$,
  '42501','MATERIAL_FILE_UNAVAILABLE','stale upload does not become visible');
SELECT extensions.throws_ok($q$ SELECT * FROM public.list_course_material_version_history(
  current_setting('test.course')::uuid,current_setting('test.folder')::uuid,current_setting('test.revised')::uuid) $q$,
  '42501','ACADEMIC_FOLDER_UNAVAILABLE','course audience cannot read owner-only replacement history');
SELECT extensions.ok(NOT has_function_privilege('anon',
  'public.list_course_material_version_history(uuid,uuid,uuid,integer,integer)','EXECUTE'),
  'anonymous callers cannot read history');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"75b10000-0000-4000-8000-000000000001"}',true);
SELECT extensions.is((SELECT id::text FROM public.list_course_material_version_history(
  current_setting('test.course')::uuid,current_setting('test.folder')::uuid,current_setting('test.revised')::uuid)),
  current_setting('test.original'),'only the completed revision contributes a previous file');
SELECT set_config('test.other_folder',public.create_course_material_folder(current_setting('test.course')::uuid,NULL,
  'Other scoped replacement fixture','course')::text,true);
SELECT extensions.throws_ok($q$ SELECT * FROM public.list_course_material_version_history(
  current_setting('test.course')::uuid,current_setting('test.other_folder')::uuid,current_setting('test.revised')::uuid) $q$,
  '42501','MATERIAL_FILE_UNAVAILABLE','another folder owned by the actor is an invalid scope');
SELECT set_config('test.third','75b10000-0000-4000-8000-000000000006',true);
SELECT public.prepare_course_material_replacement(current_setting('test.course')::uuid,current_setting('test.folder')::uuid,
  current_setting('test.revised')::uuid,current_setting('test.third')::uuid);
SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,current_setting('test.folder')::uuid,
  current_setting('test.third')::uuid,'Third upload','text/plain',22,repeat('f',64));
RESET ROLE;
INSERT INTO storage.objects(bucket_id,name,metadata) VALUES
 ('academic_drafts',current_setting('test.third'),'{"size":22,"mimetype":"text/plain"}');
SET LOCAL ROLE authenticated;
SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,current_setting('test.folder')::uuid,current_setting('test.third')::uuid);
SELECT extensions.results_eq($q$ SELECT id::text FROM public.list_course_material_version_history(
  current_setting('test.course')::uuid,current_setting('test.folder')::uuid,current_setting('test.third')::uuid) $q$,
  $q$ VALUES (current_setting('test.revised')), (current_setting('test.original')) $q$,
  'history follows completed predecessors from newest to oldest');
SELECT extensions.is((SELECT id::text FROM public.list_course_material_version_history(
  current_setting('test.course')::uuid,current_setting('test.folder')::uuid,current_setting('test.third')::uuid,1,1)),
  current_setting('test.original'),'history pages deterministically');
SELECT public.delete_course_material_file(current_setting('test.course')::uuid,current_setting('test.folder')::uuid,current_setting('test.original')::uuid);
SELECT extensions.is((SELECT id::text FROM public.list_course_material_version_history(
  current_setting('test.course')::uuid,current_setting('test.folder')::uuid,current_setting('test.third')::uuid)),
  current_setting('test.revised'),'deleted versions are omitted without hiding the rest of the chain');

RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
