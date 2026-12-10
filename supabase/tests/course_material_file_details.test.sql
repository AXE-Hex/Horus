BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(11);

INSERT INTO auth.sessions(id,user_id,created_at,updated_at) VALUES
 ('df010000-0000-4000-8000-000000000001','d0000000-0000-4000-8000-000000000005',now(),now()),
 ('df010000-0000-4000-8000-000000000002','d0000000-0000-4000-8000-000000000008',now(),now()),
 ('df010000-0000-4000-8000-000000000003','d0000000-0000-4000-8000-000000000009',now(),now());
SELECT set_config('test.course','c1000000-0000-4000-8000-000000000001',true);
SELECT set_config('test.file','df020000-0000-4000-8000-000000000001',true);

SELECT extensions.ok(
  has_function_privilege('authenticated','public.get_course_material_file_details(uuid,uuid,uuid)','EXECUTE')
  AND NOT has_function_privilege('anon','public.get_course_material_file_details(uuid,uuid,uuid)','EXECUTE')
  AND NOT has_function_privilege('service_role','public.get_course_material_file_details(uuid,uuid,uuid)','EXECUTE'),
  'Only authenticated API callers may execute material details');

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"df010000-0000-4000-8000-000000000001"}',true);
SELECT set_config('test.root',public.create_course_material_folder(current_setting('test.course')::uuid,NULL,
  'Detail fixture','student','d0000000-0000-4000-8000-000000000008')::text,true);
SELECT set_config('test.child',public.create_course_material_folder(current_setting('test.course')::uuid,
  current_setting('test.root')::uuid,'Week 1')::text,true);
SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
  current_setting('test.child')::uuid,current_setting('test.file')::uuid,'Test handout','text/plain',20,repeat('c',64));
SELECT extensions.is((SELECT count(*) FROM public.get_course_material_file_details(current_setting('test.course')::uuid,
  current_setting('test.child')::uuid,current_setting('test.file')::uuid)),0::bigint,
  'The metadata endpoint ignores unfinished uploads');

RESET ROLE;
INSERT INTO storage.objects(bucket_id,name,metadata)
VALUES ('academic_drafts',current_setting('test.file'),'{"size":20,"mimetype":"text/plain"}');
SET LOCAL ROLE authenticated;
SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,
  current_setting('test.child')::uuid,current_setting('test.file')::uuid);
SELECT public.rename_academic_draft_file(current_setting('test.course')::uuid,current_setting('test.child')::uuid,
  current_setting('test.file')::uuid,'Test handout','Updated handout');

SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"df010000-0000-4000-8000-000000000002"}',true);
SELECT extensions.results_eq(
  $$ SELECT title,mime_type,byte_count,(available_at IS NOT NULL),modified_at>=available_at,audience_kind
      FROM public.get_course_material_file_details(current_setting('test.course')::uuid,
        current_setting('test.child')::uuid,current_setting('test.file')::uuid) $$,
  $$ VALUES ('Updated handout'::text,'text/plain'::text,20,true,true,'student'::text) $$,
  'The authorized student sees real timestamps and a safe summary of the inherited audience');
SELECT extensions.is((SELECT count(*) FROM public.get_course_material_file_details(current_setting('test.course')::uuid,
  current_setting('test.root')::uuid,current_setting('test.file')::uuid)),0::bigint,
  'The same root is insufficient when the file belongs to a child folder');
SELECT extensions.is((SELECT count(*) FROM public.get_course_material_file_details('df030000-0000-4000-8000-000000000001',
  current_setting('test.child')::uuid,current_setting('test.file')::uuid)),0::bigint,
  'A different course resolves no private metadata');
SELECT extensions.is((SELECT count(*) FROM public.get_course_material_file_details(current_setting('test.course')::uuid,
  current_setting('test.child')::uuid,'df030000-0000-4000-8000-000000000002')),0::bigint,
  'A nonexistent file resolves no metadata');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000009","session_id":"df010000-0000-4000-8000-000000000003"}',true);
SELECT extensions.is((SELECT count(*) FROM public.get_course_material_file_details(current_setting('test.course')::uuid,
  current_setting('test.child')::uuid,current_setting('test.file')::uuid)),0::bigint,
  'A different enrolled student cannot read metadata for a named audience');

SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"df010000-0000-4000-8000-000000000001"}',true);
SELECT public.set_academic_draft_files_archived(current_setting('test.course')::uuid,current_setting('test.child')::uuid,
  ARRAY[current_setting('test.file')::uuid],true);
SELECT extensions.is((SELECT count(*) FROM public.get_course_material_file_details(current_setting('test.course')::uuid,
  current_setting('test.child')::uuid,current_setting('test.file')::uuid)),0::bigint,
  'Even the owner does not get active details for an archived file');
SELECT public.set_academic_draft_files_archived(current_setting('test.course')::uuid,current_setting('test.child')::uuid,
  ARRAY[current_setting('test.file')::uuid],false);
SELECT extensions.is((SELECT title FROM public.get_course_material_file_details(current_setting('test.course')::uuid,
  current_setting('test.child')::uuid,current_setting('test.file')::uuid)),'Updated handout',
  'Restoring returns the exact authorized file metadata');
SELECT public.delete_course_material_file(current_setting('test.course')::uuid,current_setting('test.child')::uuid,
  current_setting('test.file')::uuid);
SELECT extensions.is((SELECT count(*) FROM public.get_course_material_file_details(current_setting('test.course')::uuid,
  current_setting('test.child')::uuid,current_setting('test.file')::uuid)),0::bigint,
  'A removed file is excluded from details');

RESET ROLE;
DELETE FROM auth.sessions WHERE id='df010000-0000-4000-8000-000000000002';
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"df010000-0000-4000-8000-000000000002"}',true);
SELECT extensions.throws_ok($$ SELECT * FROM public.get_course_material_file_details(current_setting('test.course')::uuid,
  current_setting('test.child')::uuid,current_setting('test.file')::uuid) $$,
  '42501','AUTH_REQUEST_UNAVAILABLE','A revoked session cannot call details');
SELECT * FROM extensions.finish();
ROLLBACK;
