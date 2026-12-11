BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(17);

INSERT INTO auth.sessions(id,user_id,created_at,updated_at) VALUES
 ('df110000-0000-4000-8000-000000000001','d0000000-0000-4000-8000-000000000005',now(),now()),
 ('df110000-0000-4000-8000-000000000002','d0000000-0000-4000-8000-000000000008',now(),now()),
 ('df110000-0000-4000-8000-000000000003','d0000000-0000-4000-8000-000000000009',now(),now()),
 ('df110000-0000-4000-8000-000000000004','d0000000-0000-4000-8000-000000000011',now(),now());
SELECT set_config('test.course','c1000000-0000-4000-8000-000000000001',true);
SELECT set_config('test.file','df120000-0000-4000-8000-000000000001',true);
SELECT set_config('test.first','d0000000-0000-4000-8000-000000000008',true);
SELECT set_config('test.second','d0000000-0000-4000-8000-000000000011',true);

SELECT extensions.ok(
  has_function_privilege('authenticated','public.create_course_material_folder_for_students(uuid,text,uuid[])','EXECUTE')
  AND NOT has_function_privilege('anon','public.create_course_material_folder_for_students(uuid,text,uuid[])','EXECUTE')
  AND NOT has_function_privilege('service_role','public.create_course_material_folder_for_students(uuid,text,uuid[])','EXECUTE'),
  'Only authenticated API callers may use the new create contract');
SELECT extensions.ok(
  NOT has_table_privilege('authenticated','private.course_material_student_targets','SELECT')
  AND NOT has_table_privilege('authenticated','private.course_material_student_targets','INSERT'),
  'API callers cannot read recipient IDs or write audience member rows directly');

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"df110000-0000-4000-8000-000000000001"}',true);
SELECT extensions.ok(public.can_create_course_material_folder_for_students(current_setting('test.course')::uuid),
  'A material author can discover the multiple-recipient contract');
SELECT set_config('test.root',result.folder_id::text,true),
       set_config('test.count',result.recipient_count::text,true)
FROM public.create_course_material_folder_for_students(current_setting('test.course')::uuid,
  'Two recipients',ARRAY[current_setting('test.first')::uuid,current_setting('test.first')::uuid,current_setting('test.second')::uuid]) result;
SELECT extensions.is(current_setting('test.count')::int,2,'The committed count contains distinct students');
SELECT extensions.is((SELECT folder_id::text FROM public.create_course_material_folder_for_students(
  current_setting('test.course')::uuid,'Two recipients',ARRAY[current_setting('test.second')::uuid,current_setting('test.first')::uuid])),
  current_setting('test.root'),'Reordering and retrying the same audience returns the original folder');
SELECT extensions.throws_ok($$ SELECT public.create_course_material_folder_for_students(current_setting('test.course')::uuid,
  'Two recipients',ARRAY[current_setting('test.first')::uuid,'d0000000-0000-4000-8000-000000000009'::uuid]) $$,
  'PT409','MATERIAL_FOLDER_NAME_IN_USE','Reusing a name cannot replace the original audience');
SELECT extensions.throws_ok($$ SELECT public.create_course_material_folder_for_students(current_setting('test.course')::uuid,
  'Invalid recipient set',ARRAY[current_setting('test.first')::uuid,'d0000000-0000-4000-8000-000000000012'::uuid]) $$,
  '42501','MATERIAL_AUDIENCE_UNAVAILABLE','A different course enrollment rejects the entire set');
SELECT extensions.throws_ok($$ SELECT public.create_course_material_folder_for_students(current_setting('test.course')::uuid,
  'Empty recipient set',ARRAY[]::uuid[]) $$,
  '22023','MATERIAL_RECIPIENTS_REQUIRED','An empty set never becomes course-wide');
SELECT extensions.throws_ok($$ SELECT public.create_course_material_folder(current_setting('test.course')::uuid,
  NULL,'Two recipients','student',current_setting('test.first')::uuid) $$,
  'PT409','MATERIAL_FOLDER_NAME_IN_USE','The legacy single-student RPC cannot claim a set with the same name');
SELECT set_config('test.child', public.create_course_material_folder(current_setting('test.course')::uuid,
  current_setting('test.root')::uuid,'Week one')::text,true);
SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
  current_setting('test.child')::uuid,current_setting('test.file')::uuid,'Shared handout','text/plain',20,repeat('d',64));

RESET ROLE;
INSERT INTO storage.objects(bucket_id,name,metadata)
VALUES ('academic_drafts',current_setting('test.file'),'{"size":20,"mimetype":"text/plain"}');
SET LOCAL ROLE authenticated;
SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,
  current_setting('test.child')::uuid,current_setting('test.file')::uuid);

SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"df110000-0000-4000-8000-000000000002"}',true);
SELECT extensions.throws_ok($$ SELECT public.can_create_course_material_folder_for_students(current_setting('test.course')::uuid) $$,
  '42501','ACADEMIC_FOLDER_UNAVAILABLE','A student cannot discover multiple-recipient authoring');
SELECT extensions.is((SELECT count(*) FROM public.get_course_material_folder_path(current_setting('test.course')::uuid,
  current_setting('test.child')::uuid)),2::bigint,'The first named student can open the inherited nested path');
SELECT extensions.is((SELECT audience_kind FROM public.get_course_material_file_details(current_setting('test.course')::uuid,
  current_setting('test.child')::uuid,current_setting('test.file')::uuid)),'student','The file details use the compatible student category');
SELECT extensions.is((SELECT count(*) FROM storage.objects WHERE bucket_id='academic_drafts' AND name=current_setting('test.file')),
  1::bigint,'The first recipient can access the private object');

SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000011","session_id":"df110000-0000-4000-8000-000000000004"}',true);
SELECT extensions.is(awaited.id::text,current_setting('test.file'),'The second recipient can see the same file')
FROM public.list_course_material_files(current_setting('test.course')::uuid,current_setting('test.child')::uuid) awaited;

SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000009","session_id":"df110000-0000-4000-8000-000000000003"}',true);
SELECT extensions.is((SELECT count(*) FROM public.get_course_material_folder_path(current_setting('test.course')::uuid,
  current_setting('test.child')::uuid)),0::bigint,'An unselected enrolled student cannot discover the parent or child');
SELECT extensions.is((SELECT count(*) FROM storage.objects WHERE bucket_id='academic_drafts' AND name=current_setting('test.file')),
  0::bigint,'An unselected student cannot read the private object');

RESET ROLE;
UPDATE public.enrollments SET status='cancelled'
WHERE student_id=current_setting('test.first')::uuid AND course_id=current_setting('test.course')::uuid;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"df110000-0000-4000-8000-000000000002"}',true);
SELECT extensions.is((SELECT count(*) FROM public.list_course_material_files(current_setting('test.course')::uuid,
  current_setting('test.child')::uuid)),0::bigint,'Removing enrollment revokes access even while the recipient row exists');
SELECT * FROM extensions.finish();
ROLLBACK;
