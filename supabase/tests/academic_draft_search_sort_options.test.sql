BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(16);

INSERT INTO auth.sessions (id,user_id,created_at,updated_at,not_after) VALUES
 ('f16b0000-0000-4000-8000-000000000001','d0000000-0000-4000-8000-000000000005',now(),now(),now()+interval '1 day'),
 ('f16b0000-0000-4000-8000-000000000002','d0000000-0000-4000-8000-000000000004',now(),now(),now()+interval '1 day');
SELECT set_config('test.sort_course','c1000000-0000-4000-8000-000000000001',true);
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000005',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"f16b0000-0000-4000-8000-000000000001"}',true);
SELECT set_config('test.sort_parent', public.create_academic_draft_folder(
 current_setting('test.sort_course')::uuid,NULL,'Sort fixtures')::text,true);
SELECT set_config('test.sort_child', public.create_academic_draft_folder(
 current_setting('test.sort_course')::uuid,current_setting('test.sort_parent')::uuid,'Nested 100%')::text,true);
SELECT set_config('test.sort_second', public.create_academic_draft_folder(
 current_setting('test.sort_course')::uuid,current_setting('test.sort_parent')::uuid,'Alpha folder')::text,true);
RESET ROLE;

UPDATE private.academic_draft_folders SET created_at=now()-interval '1 day'
WHERE id=current_setting('test.sort_child')::uuid;
UPDATE private.academic_draft_folders SET created_at=now()-interval '2 days'
WHERE id=current_setting('test.sort_second')::uuid;
INSERT INTO private.academic_draft_files
  (id,course_id,folder_id,owner_id,title,mime_type,byte_count,sha256,reserved_at,ready_at,modified_at)
SELECT id::uuid,current_setting('test.sort_course')::uuid,current_setting('test.sort_parent')::uuid,
  'd0000000-0000-4000-8000-000000000005',title,mime,size,repeat('a',64),now()-age,now(),changed
FROM (VALUES
 ('f16b0000-0000-4000-8000-000000000011','Handout','application/pdf',20,interval '2 days',now()-interval '1 day'),
 ('f16b0000-0000-4000-8000-000000000012','Image','image/png',300,interval '1 day',NULL::timestamptz),
 ('f16b0000-0000-4000-8000-000000000013','Video','video/mp4',50,interval '3 days',now()-interval '3 days')
) data(id,title,mime,size,age,changed);

SELECT extensions.ok(
  NOT has_function_privilege('anon','public.search_academic_draft_folders(uuid,uuid,text,boolean,text,integer,integer)','EXECUTE')
  AND NOT has_function_privilege('service_role','public.search_academic_draft_folders(uuid,uuid,text,boolean,text,integer,integer)','EXECUTE'),
  'only authenticated actors can execute folder search'
);
SET LOCAL ROLE authenticated;
SELECT extensions.is((SELECT name FROM public.search_academic_draft_folders(
  current_setting('test.sort_course')::uuid,current_setting('test.sort_parent')::uuid,'%',false,'title',0,50)),
  'Nested 100%', 'literal search finds a child of the selected folder');
SELECT extensions.is((SELECT count(*) FROM public.search_academic_draft_folders(
  current_setting('test.sort_course')::uuid,NULL,'Nested',false,'title',0,50)),0::bigint,
  'a nested result does not appear at the root');
SELECT extensions.is((SELECT name FROM public.search_academic_draft_folders(
  current_setting('test.sort_course')::uuid,current_setting('test.sort_parent')::uuid,'',false,'title',1,1)),
  'Nested 100%', 'title sorting has a stable next page');
SELECT extensions.is((SELECT name FROM public.search_academic_draft_folders(
  current_setting('test.sort_course')::uuid,current_setting('test.sort_parent')::uuid,'',false,'created',0,1)),
  'Nested 100%', 'folder creation sort is newest first');
SELECT extensions.is((SELECT count(*) FROM public.search_academic_draft_folders(
  current_setting('test.sort_course')::uuid,current_setting('test.sort_parent')::uuid,'',true,'modified',0,50)),0::bigint,
  'archived and active folders do not mix');
SELECT extensions.is((SELECT title FROM public.search_academic_draft_files(
  current_setting('test.sort_course')::uuid,current_setting('test.sort_parent')::uuid,'',false,'created',0,1)),
  'Image', 'file creation sort is newest first');
SELECT extensions.is((SELECT title FROM public.search_academic_draft_files(
  current_setting('test.sort_course')::uuid,current_setting('test.sort_parent')::uuid,'',false,'modified',0,1)),
  'Handout', 'file modification sort places unknown history last');
SELECT extensions.is((SELECT title FROM public.search_academic_draft_files(
  current_setting('test.sort_course')::uuid,current_setting('test.sort_parent')::uuid,'',false,'size',0,1)),
  'Image', 'file size uses bytes');
SELECT extensions.is((SELECT title FROM public.search_academic_draft_files(
  current_setting('test.sort_course')::uuid,current_setting('test.sort_parent')::uuid,'',false,'type',0,1)),
  'Handout', 'file type uses the stored MIME type');
SELECT extensions.throws_ok($sql$SELECT public.search_academic_draft_folders(
  current_setting('test.sort_course')::uuid,current_setting('test.sort_parent')::uuid,'',false,'size',0,50)$sql$,
  '22023','ACADEMIC_DRAFT_SEARCH_INVALID','folders reject file-only sort criteria');
SELECT extensions.throws_ok($sql$SELECT public.search_academic_draft_folders(
  '00000000-0000-4000-8000-000000000099',current_setting('test.sort_parent')::uuid,'',false,'title',0,50)$sql$,
  '42501','ACADEMIC_FOLDER_UNAVAILABLE','cross-course folder search fails closed');

RESET ROLE;
UPDATE private.academic_draft_files SET title=title WHERE id='f16b0000-0000-4000-8000-000000000012';
SELECT extensions.ok((SELECT modified_at IS NULL FROM private.academic_draft_files
 WHERE id='f16b0000-0000-4000-8000-000000000012'),'a no-op keeps unknown modification history');
UPDATE private.academic_draft_files SET display_title='Updated' WHERE id='f16b0000-0000-4000-8000-000000000012';
SELECT extensions.ok((SELECT modified_at >= reserved_at FROM private.academic_draft_files
 WHERE id='f16b0000-0000-4000-8000-000000000012'),'a file edit records modification time');
SELECT extensions.ok((SELECT modified_at IS NOT NULL FROM private.academic_draft_folders
 WHERE id=current_setting('test.sort_child')::uuid),'a folder edit records modification time');

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"f16b0000-0000-4000-8000-000000000002"}',true);
SELECT extensions.throws_ok($sql$SELECT public.search_academic_draft_folders(
  current_setting('test.sort_course')::uuid,current_setting('test.sort_parent')::uuid,'',false,'title',0,50)$sql$,
  '42501','ACADEMIC_FOLDER_UNAVAILABLE','another assigned academic cannot search an owned folder');

RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
