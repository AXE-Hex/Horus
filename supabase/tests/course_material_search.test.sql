BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(15);
INSERT INTO auth.sessions(id,user_id,created_at,updated_at) VALUES
 ('75b40000-0000-4000-8000-000000000001','d0000000-0000-4000-8000-000000000005',now(),now()),
 ('75b40000-0000-4000-8000-000000000002','d0000000-0000-4000-8000-000000000008',now(),now()),
 ('75b40000-0000-4000-8000-000000000003','d0000000-0000-4000-8000-000000000009',now(),now());
SELECT set_config('test.course','c1000000-0000-4000-8000-000000000001',true);
SELECT set_config('test.document','75b40000-0000-4000-8000-000000000004',true);
SELECT set_config('test.image','75b40000-0000-4000-8000-000000000005',true);
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"75b40000-0000-4000-8000-000000000001"}',true);
SELECT set_config('test.shared',public.create_course_material_folder(current_setting('test.course')::uuid,NULL,'A material sample','course')::text,true);
SELECT set_config('test.scoped',public.create_course_material_folder(current_setting('test.course')::uuid,NULL,'Z material sample','student',
  'd0000000-0000-4000-8000-000000000008')::text,true);
SELECT public.create_academic_draft_folder(current_setting('test.course')::uuid,NULL,'Unscoped material sample');
SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,current_setting('test.scoped')::uuid,
  current_setting('test.document')::uuid,'Original source','text/plain',20,repeat('c',64));
SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,current_setting('test.scoped')::uuid,
  current_setting('test.image')::uuid,'A material image','image/png',40,repeat('d',64));
RESET ROLE;
INSERT INTO storage.objects(bucket_id,name,metadata) VALUES
 ('academic_drafts',current_setting('test.document'),'{"size":20,"mimetype":"text/plain"}'),
 ('academic_drafts',current_setting('test.image'),'{"size":40,"mimetype":"image/png"}');
SET LOCAL ROLE authenticated;
SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,current_setting('test.scoped')::uuid,current_setting('test.document')::uuid);
SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,current_setting('test.scoped')::uuid,current_setting('test.image')::uuid);
SELECT public.rename_academic_draft_file(current_setting('test.course')::uuid,current_setting('test.scoped')::uuid,
  current_setting('test.document')::uuid,'Original source','Z renamed material 100%');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"75b40000-0000-4000-8000-000000000002"}',true);
SELECT extensions.is((SELECT id::text FROM public.search_course_material_folders(current_setting('test.course')::uuid,NULL,
  'material SAMPLE','title',1,1)),current_setting('test.scoped'),'folder search is case-insensitive and precedes pagination');
SELECT extensions.is((SELECT count(*) FROM public.search_course_material_folders(current_setting('test.course')::uuid,NULL,
  'Unscoped','created',0,24)),0::bigint,'private legacy folder stays absent');
SELECT extensions.is((SELECT id::text FROM public.search_course_material_files(current_setting('test.course')::uuid,current_setting('test.scoped')::uuid,
  'material','title','all',1,1)),current_setting('test.document'),'file title sorting and paging use the visible name');
SELECT extensions.is((SELECT id::text FROM public.search_course_material_files(current_setting('test.course')::uuid,current_setting('test.scoped')::uuid,
  'material','recent','image',0,24)),current_setting('test.image'),'image filter excludes documents');
SELECT extensions.is((SELECT id::text FROM public.search_course_material_files(current_setting('test.course')::uuid,current_setting('test.scoped')::uuid,
  '%','modified','document',0,24)),current_setting('test.document'),'percent in a visible document title is literal');
SELECT extensions.is((SELECT id::text FROM public.search_course_material_files(current_setting('test.course')::uuid,current_setting('test.scoped')::uuid,
  '','size','all',0,1)),current_setting('test.image'),'largest file sorts first');
SELECT extensions.is((SELECT count(*) FROM public.list_course_material_files(current_setting('test.course')::uuid,current_setting('test.scoped')::uuid)),
  2::bigint,'the older list endpoint retains the authorized rows');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000009","session_id":"75b40000-0000-4000-8000-000000000003"}',true);
SELECT extensions.is((SELECT id::text FROM public.search_course_material_folders(current_setting('test.course')::uuid,NULL,
  'material SAMPLE','title',0,24)),current_setting('test.shared'),'other enrolled student sees only the shared root');
SELECT extensions.is((SELECT count(*) FROM public.search_course_material_files(current_setting('test.course')::uuid,current_setting('test.scoped')::uuid,
  'material','title','all',0,24)),0::bigint,'exact private folder and title cannot reveal files to another student');
SELECT extensions.throws_ok($q$SELECT * FROM public.search_course_material_files(current_setting('test.course')::uuid,current_setting('test.scoped')::uuid,
  '','recent','unsupported',0,24)$q$,'22023','ACADEMIC_FOLDER_PAGE_INVALID','unexpected filter is rejected');
SELECT extensions.throws_ok($q$SELECT * FROM public.search_course_material_folders(current_setting('test.course')::uuid,NULL,
  repeat('a',121),'title',0,24)$q$,'22023','ACADEMIC_FOLDER_PAGE_INVALID','oversized search is rejected');
SELECT extensions.ok(NOT has_function_privilege('anon','public.search_course_material_files(uuid,uuid,text,text,text,integer,integer)','EXECUTE')
  AND NOT has_function_privilege('anon','public.search_course_material_folders(uuid,uuid,text,text,integer,integer)','EXECUTE'),
  'both searchable endpoints reject anonymous execute');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"75b40000-0000-4000-8000-000000000001"}',true);
SELECT public.delete_course_material_file(current_setting('test.course')::uuid,current_setting('test.scoped')::uuid,
  current_setting('test.document')::uuid);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"75b40000-0000-4000-8000-000000000002"}',true);
SELECT extensions.is((SELECT count(*) FROM public.search_course_material_files(
  current_setting('test.course')::uuid,current_setting('test.scoped')::uuid,'material','title','document',0,24)),
  0::bigint,'removed documents disappear from search for their previous audience');
SELECT extensions.is((SELECT count(*) FROM public.list_course_material_files(
  current_setting('test.course')::uuid,current_setting('test.scoped')::uuid)),
  1::bigint,'the backward-compatible list retains the unaffected file');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008"}',true);
SELECT extensions.throws_ok($q$SELECT * FROM public.search_course_material_folders(
  current_setting('test.course')::uuid,NULL,'material','title',0,24)$q$,
  '42501','AUTH_REQUEST_UNAVAILABLE','search still requires a live authenticated session');
RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
