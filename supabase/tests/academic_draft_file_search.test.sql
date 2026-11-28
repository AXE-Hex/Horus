BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(11);

SELECT extensions.ok(
  NOT has_function_privilege('anon', 'public.search_academic_draft_files(uuid,uuid,text,boolean,text,integer,integer)', 'EXECUTE')
  AND NOT has_function_privilege('service_role', 'public.search_academic_draft_files(uuid,uuid,text,boolean,text,integer,integer)', 'EXECUTE'),
  'search is restricted to authenticated actors'
);

INSERT INTO auth.sessions (id,user_id,created_at,updated_at,not_after) VALUES
 ('f15b0000-0000-4000-8000-000000000001','d0000000-0000-4000-8000-000000000005',now(),now(),now()+interval '1 day'),
 ('f15b0000-0000-4000-8000-000000000002','d0000000-0000-4000-8000-000000000004',now(),now(),now()+interval '1 day');
SELECT set_config('test.search_course','c1000000-0000-4000-8000-000000000001',true);

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000005',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"f15b0000-0000-4000-8000-000000000001"}',true);
SELECT set_config('test.search_folder',
 public.create_academic_draft_folder(current_setting('test.search_course')::uuid,NULL,'Search fixtures')::text,true);
SELECT set_config('test.search_other',
 public.create_academic_draft_folder(current_setting('test.search_course')::uuid,NULL,'Other search fixture')::text,true);
RESET ROLE;

INSERT INTO private.academic_draft_files
  (id,course_id,folder_id,owner_id,title,display_title,mime_type,byte_count,sha256,reserved_at,ready_at,archived_at)
SELECT item.id::uuid,current_setting('test.search_course')::uuid,item.folder::uuid,
  'd0000000-0000-4000-8000-000000000005',item.title,item.label,
  'image/png',1,repeat('a',64),now()-interval '2 hours',
  item.ready,item.archived
FROM (VALUES
  ('f15b0000-0000-4000-8000-000000000011',current_setting('test.search_folder'),'Zeta notebook','Alpha handout',now()-interval '1 hour',NULL::timestamptz),
  ('f15b0000-0000-4000-8000-000000000012',current_setting('test.search_folder'),'Lab 100%',NULL,now(),NULL),
  ('f15b0000-0000-4000-8000-000000000013',current_setting('test.search_folder'),'Archived handout',NULL,now(),now()),
  ('f15b0000-0000-4000-8000-000000000014',current_setting('test.search_folder'),'Pending handout',NULL,NULL,NULL),
  ('f15b0000-0000-4000-8000-000000000015',current_setting('test.search_other'),'Foreign handout',NULL,now(),NULL)
) AS item(id,folder,title,label,ready,archived);

SET LOCAL ROLE authenticated;
SELECT extensions.is((SELECT title FROM public.search_academic_draft_files(
 current_setting('test.search_course')::uuid,current_setting('test.search_folder')::uuid,
 '  HANDOUT ',false,'recent',0,50)), 'Alpha handout',
 'search uses the effective title and limits active ready results to the exact folder');
SELECT extensions.is((SELECT count(*) FROM public.search_academic_draft_files(
 current_setting('test.search_course')::uuid,current_setting('test.search_folder')::uuid,
 'Zeta',false,'title',0,50)),0::bigint,'the replaced title does not match');
SELECT extensions.is((SELECT title FROM public.search_academic_draft_files(
 current_setting('test.search_course')::uuid,current_setting('test.search_folder')::uuid,
 '%',false,'recent',0,50)),'Lab 100%','the query is interpreted as literal text');
SELECT extensions.is((SELECT title FROM public.search_academic_draft_files(
 current_setting('test.search_course')::uuid,current_setting('test.search_folder')::uuid,
 '',false,'title',0,1)),'Alpha handout','title sort orders the first page');
SELECT extensions.is((SELECT title FROM public.search_academic_draft_files(
 current_setting('test.search_course')::uuid,current_setting('test.search_folder')::uuid,
 '',false,'title',1,1)),'Lab 100%','title sort paginates the next file');
SELECT extensions.is((SELECT title FROM public.search_academic_draft_files(
 current_setting('test.search_course')::uuid,current_setting('test.search_folder')::uuid,
 '',false,'recent',0,1)),'Lab 100%','recent order uses the upload readiness time');
SELECT extensions.is((SELECT title FROM public.search_academic_draft_files(
 current_setting('test.search_course')::uuid,current_setting('test.search_folder')::uuid,
 'handout',true,'title',0,50)),'Archived handout','archive searches are isolated from active entries');
SELECT extensions.throws_ok($sql$SELECT public.search_academic_draft_files(
 current_setting('test.search_course')::uuid,current_setting('test.search_folder')::uuid,
 repeat('x',121),false,'recent',0,50)$sql$,'22023','ACADEMIC_DRAFT_SEARCH_INVALID','oversized queries fail validation');
SELECT extensions.throws_ok($sql$SELECT public.search_academic_draft_files(
 current_setting('test.search_course')::uuid,current_setting('test.search_folder')::uuid,
 '',false,'other',0,50)$sql$,'22023','ACADEMIC_DRAFT_SEARCH_INVALID','unknown sorting fails validation');

SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"f15b0000-0000-4000-8000-000000000002"}',true);
SELECT extensions.throws_ok($sql$SELECT public.search_academic_draft_files(
 current_setting('test.search_course')::uuid,current_setting('test.search_folder')::uuid,
 '',false,'recent',0,50)$sql$,'42501','ACADEMIC_FOLDER_UNAVAILABLE','the assigned professor cannot search a TA-owned folder');

RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
