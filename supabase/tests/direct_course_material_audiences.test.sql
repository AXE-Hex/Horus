BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(61);
INSERT INTO auth.sessions(id,user_id,created_at,updated_at) VALUES
 ('75b00000-0000-4000-8000-000000000001','d0000000-0000-4000-8000-000000000005',now(),now()),
 ('75b00000-0000-4000-8000-000000000002','d0000000-0000-4000-8000-000000000008',now(),now()),
 ('75b00000-0000-4000-8000-000000000003','d0000000-0000-4000-8000-000000000012',now(),now()),
 ('75b00000-0000-4000-8000-000000000005','d0000000-0000-4000-8000-000000000009',now(),now());
SELECT set_config('test.course','c1000000-0000-4000-8000-000000000001',true);
SELECT set_config('test.material','75b00000-0000-4000-8000-000000000004',true);

INSERT INTO public.registration_groups(id,semester_id,college_id,name,capacity,created_by)
SELECT '75b00000-0000-4000-8000-000000000006','e1000000-0000-4000-8000-000000000001',
  college_id,'Direct test group',30,id
FROM public.profiles WHERE id='d0000000-0000-4000-8000-000000000004';
INSERT INTO public.registration_sections(id,group_id,name,capacity)
VALUES ('75b00000-0000-4000-8000-000000000007','75b00000-0000-4000-8000-000000000006','Direct subgroup',30);
UPDATE public.course_sections SET registration_group_id='75b00000-0000-4000-8000-000000000006'
WHERE id='c2000000-0000-4000-8000-000000000001';
UPDATE public.course_sub_sections SET registration_section_id='75b00000-0000-4000-8000-000000000007'
WHERE id='c3000000-0000-4000-8000-000000000001';
UPDATE public.student_course_registrations SET course_section_id='c2000000-0000-4000-8000-000000000001',
  course_sub_section_id='c3000000-0000-4000-8000-000000000001'
WHERE id='e3000000-0000-4000-8000-000000000001';
UPDATE public.student_registrations SET registration_group_id='75b00000-0000-4000-8000-000000000006',
  registration_section_id='75b00000-0000-4000-8000-000000000007'
WHERE id='e4000000-0000-4000-8000-000000000001';

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"75b00000-0000-4000-8000-000000000001"}',true);
SELECT extensions.results_eq(
  $$ SELECT subject_id FROM public.list_course_material_audience_choices(current_setting('test.course')::uuid,
    'section') WHERE subject_id='c2000000-0000-4000-8000-000000000001' $$,
  $$ VALUES ('c2000000-0000-4000-8000-000000000001'::uuid) $$,
  'assigned teacher can select the section in their course and current term');
SELECT extensions.results_eq(
  $$ SELECT subject_id, label FROM public.list_course_material_audience_choices(current_setting('test.course')::uuid,
    'group','DIRECT TEST GROUP') $$,
  $$ VALUES ('75b00000-0000-4000-8000-000000000006'::uuid,'Direct test group'::text) $$,
  'group search finds a group linked to the selected course');
SELECT extensions.is(
  (SELECT count(*) FROM public.list_course_material_audience_choices(current_setting('test.course')::uuid,
    'student') WHERE subject_id='d0000000-0000-4000-8000-000000000008'),
  1::bigint,'an approved enrollment is available exactly once');
SELECT extensions.is(
  (SELECT count(*) FROM public.list_course_material_audience_choices(current_setting('test.course')::uuid,
    'student') WHERE subject_id='d0000000-0000-4000-8000-000000000012'),
  0::bigint,'a student in a different course is absent from audience choices');
SELECT extensions.is(
  (SELECT count(*) FROM public.list_course_material_audience_choices(current_setting('test.course')::uuid,
    'student','',0,1)),
  1::bigint,'choice lookup obeys its page limit');
SELECT extensions.throws_ok($q$ SELECT * FROM public.list_course_material_audience_choices(
  current_setting('test.course')::uuid,'student','',0,101) $q$,
  '22023','MATERIAL_AUDIENCE_QUERY_INVALID','invalid page size is rejected');
SELECT extensions.throws_ok($q$ SELECT * FROM public.list_course_material_audience_choices(
  current_setting('test.course')::uuid,'course') $q$,
  '22023','MATERIAL_AUDIENCE_QUERY_INVALID','whole-course audience requires no individual detail lookup');
SELECT set_config('test.legacy',public.create_academic_draft_folder(current_setting('test.course')::uuid,NULL,'Unscoped fixture')::text,true);
SELECT set_config('test.visible',public.create_course_material_folder(current_setting('test.course')::uuid,NULL,'Direct fixture','course')::text,true);
SELECT set_config('test.named',public.create_course_material_folder(current_setting('test.course')::uuid,NULL,'Named fixture',
  'student','d0000000-0000-4000-8000-000000000009')::text,true);
SELECT set_config('test.section_scope',public.create_course_material_folder(current_setting('test.course')::uuid,NULL,'Section fixture',
  'section','c2000000-0000-4000-8000-000000000001')::text,true);
SELECT set_config('test.group_scope',public.create_course_material_folder(current_setting('test.course')::uuid,NULL,'Group fixture',
  'group','75b00000-0000-4000-8000-000000000006')::text,true);
SELECT set_config('test.child',public.create_course_material_folder(current_setting('test.course')::uuid,current_setting('test.visible')::uuid,'Week 1')::text,true);
SELECT extensions.ok(public.can_create_course_material_folder(current_setting('test.course')::uuid),
  'assigned teacher can create scoped roots in the active term');
SELECT extensions.ok(public.can_create_course_material_folder(current_setting('test.course')::uuid,
  current_setting('test.child')::uuid),'owner can add a nested folder under an active scoped folder');
SELECT extensions.ok(NOT public.can_create_course_material_folder(current_setting('test.course')::uuid,
  current_setting('test.legacy')::uuid),'legacy unscoped parent is unavailable to direct creation');
SELECT extensions.is(public.create_course_material_folder(current_setting('test.course')::uuid,NULL,'Direct fixture','course')::text,
  current_setting('test.visible'),'duplicate create retains one scoped root');
SELECT extensions.throws_ok($q$SELECT public.create_course_material_folder(current_setting('test.course')::uuid,NULL,'Unscoped fixture','course')$q$,
  'PT409','MATERIAL_FOLDER_NAME_IN_USE','a matching name never assigns scope to legacy content');
SELECT extensions.throws_ok($q$SELECT public.move_academic_draft_folder(current_setting('test.course')::uuid,current_setting('test.legacy')::uuid,NULL,current_setting('test.child')::uuid)$q$,
  '42501','MATERIAL_AUDIENCE_CHANGE_REQUIRED','legacy move cannot implicitly expose a private folder');
SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,current_setting('test.child')::uuid,
  current_setting('test.material')::uuid,'Test handout','text/plain',20,repeat('c',64));

SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"75b00000-0000-4000-8000-000000000002"}',true);
SELECT extensions.throws_ok($q$ SELECT * FROM public.list_course_material_audience_choices(
  current_setting('test.course')::uuid,'student') $q$,
  '42501','ACADEMIC_FOLDER_UNAVAILABLE','enrollment alone never grants access to audience lookup');
SELECT extensions.throws_ok($q$ SELECT public.can_create_course_material_folder(
  current_setting('test.course')::uuid) $q$, '42501','ACADEMIC_FOLDER_UNAVAILABLE',
  'enrolled student cannot add material folders');
SELECT extensions.ok(NOT has_function_privilege('anon',
  'public.can_create_course_material_folder(uuid,uuid)','EXECUTE'),
  'anonymous role has no create precheck grant');
SELECT extensions.ok(NOT has_function_privilege('anon',
  'public.list_course_material_audience_choices(uuid,text,text,integer,integer)','EXECUTE'),
  'anonymous role has no audience lookup grant');
SELECT extensions.is((SELECT name FROM public.list_course_material_folders(current_setting('test.course')::uuid)
  WHERE id=current_setting('test.visible')::uuid),'Direct fixture','enrolled student sees committed root immediately');
SELECT extensions.is((SELECT name FROM public.list_course_material_folders(current_setting('test.course')::uuid,current_setting('test.visible')::uuid)),
  'Week 1','nested folder inherits the course audience');
SELECT extensions.is((SELECT count(*) FROM public.list_course_material_folders(current_setting('test.course')::uuid)
  WHERE id=current_setting('test.legacy')::uuid),0::bigint,'legacy root stays invisible');
SELECT extensions.is((SELECT count(*) FROM public.list_course_material_files(current_setting('test.course')::uuid,current_setting('test.child')::uuid)),
  0::bigint,'an upload reservation is invisible');
SELECT extensions.is((SELECT count(*) FROM public.list_course_material_folders(current_setting('test.course')::uuid)
  WHERE id=current_setting('test.named')::uuid),0::bigint,'course enrollment does not reveal the folder addressed to another student');
SELECT extensions.is((SELECT count(*) FROM public.list_course_material_folders(current_setting('test.course')::uuid) WHERE id=current_setting('test.section_scope')::uuid),1::bigint,'the assigned section student sees its folder');
SELECT extensions.is((SELECT count(*) FROM public.list_course_material_folders(current_setting('test.course')::uuid) WHERE id=current_setting('test.group_scope')::uuid),1::bigint,'the assigned group student sees its folder');



RESET ROLE;
INSERT INTO storage.objects(bucket_id,name,metadata)
VALUES ('academic_drafts',current_setting('test.material'),'{"size":20,"mimetype":"text/plain"}');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"75b00000-0000-4000-8000-000000000001"}',true);
SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,current_setting('test.child')::uuid,current_setting('test.material')::uuid);

SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"75b00000-0000-4000-8000-000000000002"}',true);
SELECT extensions.is((SELECT title FROM public.list_course_material_files(current_setting('test.course')::uuid,current_setting('test.child')::uuid)),
  'Test handout','finalization exposes validated descriptor to the enrolled student');
SELECT extensions.is(public.resolve_course_material_blob(current_setting('test.material')::uuid)::text,current_setting('test.material'),
  'eligible reader resolves the exact blob');
SELECT extensions.is((SELECT count(*) FROM storage.objects WHERE bucket_id='academic_drafts' AND name=current_setting('test.material')),
  1::bigint,'eligible reader can select the private Storage object');

SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"75b00000-0000-4000-8000-000000000001"}',true);
SELECT public.rename_academic_draft_file(current_setting('test.course')::uuid,
  current_setting('test.child')::uuid,current_setting('test.material')::uuid,'Test handout','Corrected handout');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"75b00000-0000-4000-8000-000000000002"}',true);
SELECT extensions.is((SELECT title FROM public.list_course_material_files(current_setting('test.course')::uuid,
  current_setting('test.child')::uuid)), 'Corrected handout','authorized students see the updated display title');
SELECT extensions.is(public.resolve_course_material_blob(current_setting('test.material')::uuid)::text,
  current_setting('test.material'),'rename leaves the verified object reference intact');

SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"75b00000-0000-4000-8000-000000000001"}',true);
SELECT public.set_academic_draft_files_archived(current_setting('test.course')::uuid,
  current_setting('test.child')::uuid,ARRAY[current_setting('test.material')::uuid],true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"75b00000-0000-4000-8000-000000000002"}',true);
SELECT extensions.is((SELECT count(*) FROM public.list_course_material_files(current_setting('test.course')::uuid,
  current_setting('test.child')::uuid)),0::bigint,'archive removes the file from the student listing immediately');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"75b00000-0000-4000-8000-000000000001"}',true);
SELECT public.set_academic_draft_files_archived(current_setting('test.course')::uuid,
  current_setting('test.child')::uuid,ARRAY[current_setting('test.material')::uuid],false);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"75b00000-0000-4000-8000-000000000002"}',true);
SELECT extensions.is(public.resolve_course_material_blob(current_setting('test.material')::uuid)::text,
  current_setting('test.material'),'restoring returns the same protected object to the authorized audience');

SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"75b00000-0000-4000-8000-000000000001"}',true);
SELECT set_config('test.sibling',public.create_course_material_folder(current_setting('test.course')::uuid,
  current_setting('test.visible')::uuid,'Week 2')::text,true);
SELECT set_config('test.copy','75b00000-0000-4000-8000-000000000010',true);
SELECT public.move_academic_draft_file(current_setting('test.course')::uuid,current_setting('test.material')::uuid,
  current_setting('test.child')::uuid,current_setting('test.sibling')::uuid);
SELECT public.copy_academic_draft_file(current_setting('test.course')::uuid,current_setting('test.sibling')::uuid,
  current_setting('test.material')::uuid,current_setting('test.child')::uuid,current_setting('test.copy')::uuid);
SELECT extensions.is(public.copy_academic_draft_file(current_setting('test.course')::uuid,
  current_setting('test.sibling')::uuid,current_setting('test.material')::uuid,
  current_setting('test.child')::uuid,current_setting('test.copy')::uuid)::text,
  current_setting('test.copy'),'same-audience copy is idempotent on retry');
SELECT extensions.throws_ok($q$ SELECT public.move_academic_draft_file(current_setting('test.course')::uuid,
  current_setting('test.material')::uuid,current_setting('test.sibling')::uuid,current_setting('test.named')::uuid) $q$,
  '42501','MATERIAL_AUDIENCE_CHANGE_REQUIRED','moving a file across audience roots is denied');
SELECT extensions.throws_ok($q$ SELECT public.copy_academic_draft_file(current_setting('test.course')::uuid,
  current_setting('test.sibling')::uuid,current_setting('test.material')::uuid,current_setting('test.named')::uuid,
  '75b00000-0000-4000-8000-000000000011') $q$,
  '42501','MATERIAL_AUDIENCE_CHANGE_REQUIRED','copying a file across audience roots is denied');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"75b00000-0000-4000-8000-000000000002"}',true);
SELECT extensions.is((SELECT id::text FROM public.list_course_material_files(current_setting('test.course')::uuid,
  current_setting('test.sibling')::uuid)),current_setting('test.material'),
  'the moved file is immediately listed in its same-audience destination');
SELECT extensions.is(public.resolve_course_material_blob(current_setting('test.copy')::uuid)::text,
  current_setting('test.material'),'the authorized copy references the verified original Storage object');

SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"75b00000-0000-4000-8000-000000000001"}',true);
SELECT public.rename_academic_draft_folder(current_setting('test.course')::uuid,
  current_setting('test.child')::uuid,'Week 1','Reviewed week');
SELECT public.move_academic_draft_folder(current_setting('test.course')::uuid,current_setting('test.child')::uuid,
  current_setting('test.visible')::uuid,current_setting('test.sibling')::uuid);
SELECT extensions.throws_ok($q$ SELECT public.move_academic_draft_folder(current_setting('test.course')::uuid,
  current_setting('test.child')::uuid,current_setting('test.sibling')::uuid,current_setting('test.named')::uuid) $q$,
  '42501','MATERIAL_AUDIENCE_CHANGE_REQUIRED','moving a folder into another audience is denied');
SELECT set_config('test.folder_copy','75b00000-0000-4000-8000-000000000013',true);
SELECT public.copy_academic_draft_folder(current_setting('test.course')::uuid,current_setting('test.child')::uuid,
  current_setting('test.visible')::uuid,current_setting('test.folder_copy')::uuid,'Copied week');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"75b00000-0000-4000-8000-000000000002"}',true);
SELECT extensions.is((SELECT name FROM public.list_course_material_folders(current_setting('test.course')::uuid,
  current_setting('test.sibling')::uuid) WHERE id=current_setting('test.child')::uuid),
  'Reviewed week','nested folder rename and move preserve the authorized child identity');
SELECT extensions.is((SELECT name FROM public.list_course_material_folders(current_setting('test.course')::uuid,
  current_setting('test.visible')::uuid) WHERE id=current_setting('test.folder_copy')::uuid),
  'Copied week','a new nested folder copy retains the audience of its destination');
SELECT extensions.is((SELECT public.resolve_course_material_blob(id)::text FROM public.list_course_material_files(
  current_setting('test.course')::uuid,current_setting('test.folder_copy')::uuid)),
  current_setting('test.material'),'the copied folder retains the verified private file reference');

SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"75b00000-0000-4000-8000-000000000001"}',true);
SELECT public.set_academic_draft_folders_archived(current_setting('test.course')::uuid,
  NULL,ARRAY[current_setting('test.visible')::uuid],true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"75b00000-0000-4000-8000-000000000002"}',true);
SELECT extensions.is((SELECT count(*) FROM public.list_course_material_folders(current_setting('test.course')::uuid)
  WHERE id=current_setting('test.visible')::uuid),0::bigint,'archived roots are hidden from their previous audience');
SELECT extensions.throws_ok($q$ SELECT public.resolve_course_material_blob(current_setting('test.material')::uuid) $q$,
  '42501','MATERIAL_FILE_UNAVAILABLE','archiving a root prevents new links for its descendants');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"75b00000-0000-4000-8000-000000000001"}',true);
SELECT public.set_academic_draft_folders_archived(current_setting('test.course')::uuid,
  NULL,ARRAY[current_setting('test.visible')::uuid],false);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"75b00000-0000-4000-8000-000000000002"}',true);
SELECT extensions.is(public.resolve_course_material_blob(current_setting('test.material')::uuid)::text,
  current_setting('test.material'),'restoring the root returns the same authorized private object');

SELECT extensions.throws_ok($q$ SELECT public.delete_course_material_file(current_setting('test.course')::uuid,
  current_setting('test.sibling')::uuid,current_setting('test.material')::uuid) $q$,
  '42501','ACADEMIC_FOLDER_UNAVAILABLE','enrolled student cannot remove an authorized file');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"75b00000-0000-4000-8000-000000000001"}',true);
SELECT public.delete_course_material_file(current_setting('test.course')::uuid,
  current_setting('test.sibling')::uuid,current_setting('test.material')::uuid);
SELECT extensions.lives_ok($q$ SELECT public.delete_course_material_file(current_setting('test.course')::uuid,
  current_setting('test.sibling')::uuid,current_setting('test.material')::uuid) $q$,
  'retrying a removal is idempotent');
SELECT extensions.is((SELECT count(*) FROM public.list_archived_academic_draft_files(current_setting('test.course')::uuid,
  current_setting('test.sibling')::uuid)),0::bigint,'removed files do not appear in the archive');
SELECT extensions.throws_like($q$ SELECT public.set_academic_draft_files_archived(current_setting('test.course')::uuid,
  current_setting('test.sibling')::uuid,ARRAY[current_setting('test.material')::uuid],false) $q$,
  '%academic_material_deleted_not_restorable%','older clients cannot restore a removed file');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"75b00000-0000-4000-8000-000000000002"}',true);
SELECT extensions.throws_ok($q$ SELECT public.resolve_course_material_blob(current_setting('test.material')::uuid) $q$,
  '42501','MATERIAL_FILE_UNAVAILABLE','the removed original can no longer resolve a private link');
SELECT extensions.is(public.resolve_course_material_blob(current_setting('test.copy')::uuid)::text,
  current_setting('test.material'),'an independent authorized copy retains its private blob');

SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000012","session_id":"75b00000-0000-4000-8000-000000000003"}',true);
SELECT extensions.is((SELECT count(*) FROM public.list_course_material_files(current_setting('test.course')::uuid,current_setting('test.child')::uuid)),
  0::bigint,'student of a different course cannot see descriptors');
SELECT extensions.throws_ok($q$SELECT public.resolve_course_material_blob(current_setting('test.material')::uuid)$q$,
  '42501','MATERIAL_FILE_UNAVAILABLE','student of a different course cannot resolve the blob');
SELECT extensions.is((SELECT count(*) FROM storage.objects WHERE bucket_id='academic_drafts' AND name=current_setting('test.material')),
  0::bigint,'student of a different course has no Storage read access');

SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000009","session_id":"75b00000-0000-4000-8000-000000000005"}',true);
SELECT extensions.is((SELECT count(*) FROM public.list_course_material_folders(current_setting('test.course')::uuid)
  WHERE id=current_setting('test.named')::uuid),1::bigint,'the named eligible student sees their folder');
SELECT extensions.is((SELECT count(*) FROM public.list_course_material_folders(current_setting('test.course')::uuid) WHERE id=current_setting('test.section_scope')::uuid),0::bigint,'another enrolled student cannot see section-scoped material');
SELECT extensions.is((SELECT count(*) FROM public.list_course_material_folders(current_setting('test.course')::uuid) WHERE id=current_setting('test.group_scope')::uuid),0::bigint,'another enrolled student cannot see group-scoped material');


SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"75b00000-0000-4000-8000-000000000001"}',true);
SELECT extensions.is((SELECT name FROM public.list_course_material_folders(current_setting('test.course')::uuid)
  WHERE id=current_setting('test.legacy')::uuid),'Unscoped fixture','the owner retains private access in the unified browser');
SELECT extensions.ok(public.can_assign_legacy_course_material_audience(current_setting('test.course')::uuid,
  current_setting('test.legacy')::uuid),'unscoped legacy root is eligible for explicit assignment');
SELECT public.assign_legacy_course_material_audience(current_setting('test.course')::uuid,
  current_setting('test.legacy')::uuid,'student','d0000000-0000-4000-8000-000000000009');
SELECT extensions.lives_ok($q$ SELECT public.assign_legacy_course_material_audience(current_setting('test.course')::uuid,
  current_setting('test.legacy')::uuid,'student','d0000000-0000-4000-8000-000000000009') $q$,
  'retrying the same explicit assignment is idempotent');
SELECT extensions.throws_ok($q$ SELECT public.assign_legacy_course_material_audience(current_setting('test.course')::uuid,
  current_setting('test.legacy')::uuid,'course') $q$,'42501','MATERIAL_FOLDER_UNAVAILABLE',
  'the one-time assignment cannot broaden an existing audience');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"75b00000-0000-4000-8000-000000000002"}',true);
SELECT extensions.is((SELECT count(*) FROM public.list_course_material_folders(current_setting('test.course')::uuid)
  WHERE id=current_setting('test.legacy')::uuid),0::bigint,'an excluded enrolled student never sees the adopted legacy root');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000009","session_id":"75b00000-0000-4000-8000-000000000005"}',true);
SELECT extensions.is((SELECT name FROM public.list_course_material_folders(current_setting('test.course')::uuid)
  WHERE id=current_setting('test.legacy')::uuid),'Unscoped fixture','explicit assignment shares the existing root only with its named audience');

RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
