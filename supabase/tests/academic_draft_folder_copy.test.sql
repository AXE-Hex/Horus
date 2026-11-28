BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(20);
SELECT extensions.ok(NOT has_function_privilege('anon',
 'public.copy_academic_draft_folder(uuid,uuid,uuid,uuid,text)', 'EXECUTE')
 AND NOT has_table_privilege('authenticated','private.academic_draft_folder_copies','SELECT'),
 'copy requires authorization and leaves private receipts unexposed');
INSERT INTO auth.sessions (id,user_id,created_at,updated_at,not_after) VALUES
 ('f1480000-0000-4000-8000-000000000001','d0000000-0000-4000-8000-000000000005',now(),now(),now()+interval '1 day'),
 ('f1480000-0000-4000-8000-000000000002','d0000000-0000-4000-8000-000000000004',now(),now(),now()+interval '1 day');
SELECT set_config('test.course','c1000000-0000-4000-8000-000000000001',true);
SELECT set_config('test.file','f1480000-0000-4000-8000-000000000011',true);
SELECT set_config('test.copy','f1480000-0000-4000-8000-000000000012',true);
SELECT set_config('test.other','f1480000-0000-4000-8000-000000000013',true);
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"f1480000-0000-4000-8000-000000000002"}',true);
SELECT set_config('test.foreign',public.create_academic_draft_folder(current_setting('test.course')::uuid,NULL,'Tree case faculty folder')::text,true);
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000005',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"f1480000-0000-4000-8000-000000000001"}',true);
SELECT set_config('test.source',public.create_academic_draft_folder(current_setting('test.course')::uuid,NULL,'Tree case source')::text,true);
SELECT set_config('test.child',public.create_academic_draft_folder(current_setting('test.course')::uuid,current_setting('test.source')::uuid,'Lecture notes')::text,true);
SELECT set_config('test.child2',public.create_academic_draft_folder(current_setting('test.course')::uuid,current_setting('test.child')::uuid,'Diagrams')::text,true);
SELECT set_config('test.target',public.create_academic_draft_folder(current_setting('test.course')::uuid,NULL,'Tree case target')::text,true);
SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.child2')::uuid,current_setting('test.file')::uuid,'Original drawing','image/png',84,repeat('a',64));
SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.child2')::uuid,gen_random_uuid(),'Still pending','image/png',84,repeat('b',64));
RESET ROLE;
INSERT INTO storage.objects(bucket_id,name,metadata)
 VALUES ('academic_drafts',current_setting('test.file'),'{"size":84,"mimetype":"image/png"}');
SET LOCAL ROLE authenticated;
SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,current_setting('test.child2')::uuid,current_setting('test.file')::uuid);
SELECT public.rename_academic_draft_file(current_setting('test.course')::uuid,current_setting('test.child2')::uuid,current_setting('test.file')::uuid,'Original drawing','Verified drawing');

SELECT extensions.throws_ok($$SELECT public.copy_academic_draft_folder(current_setting('test.course')::uuid,
 current_setting('test.source')::uuid,current_setting('test.foreign')::uuid,current_setting('test.copy')::uuid,'Course copy')$$,
 '42501','ACADEMIC_FOLDER_UNAVAILABLE','other owner destination denied');
SELECT extensions.throws_ok($$SELECT public.copy_academic_draft_folder(current_setting('test.course')::uuid,
 current_setting('test.source')::uuid,current_setting('test.child2')::uuid,current_setting('test.copy')::uuid,'Course copy')$$,
 'PT409','ACADEMIC_DRAFT_FOLDER_COPY_INTO_SOURCE','source descendants cannot be copy destinations');
SELECT extensions.is(public.copy_academic_draft_folder(current_setting('test.course')::uuid,
 current_setting('test.source')::uuid,current_setting('test.target')::uuid,current_setting('test.copy')::uuid,'Course copy'),
 current_setting('test.copy')::uuid,'owner copies folder tree into selected destination');
SELECT extensions.is((SELECT name FROM public.list_academic_draft_folders(current_setting('test.course')::uuid,
 current_setting('test.target')::uuid) WHERE id=current_setting('test.copy')::uuid),'Course copy','copied root takes the intended name');
SELECT set_config('test.copy_child',(SELECT id::text FROM public.list_academic_draft_folders(
 current_setting('test.course')::uuid,current_setting('test.copy')::uuid) WHERE name='Lecture notes'),true);
SELECT set_config('test.copy_leaf',(SELECT id::text FROM public.list_academic_draft_folders(
 current_setting('test.course')::uuid,current_setting('test.copy_child')::uuid) WHERE name='Diagrams'),true);
SELECT extensions.ok(current_setting('test.copy_child')::uuid <> current_setting('test.child')::uuid
 AND current_setting('test.copy_leaf')::uuid <> current_setting('test.child2')::uuid,'both nested levels retain their labels with independent IDs');
SELECT set_config('test.copy_file',(SELECT id::text FROM public.list_academic_draft_files(
 current_setting('test.course')::uuid,current_setting('test.copy_leaf')::uuid) WHERE title='Verified drawing'),true);
SELECT extensions.ok(current_setting('test.copy_file')::uuid <> current_setting('test.file')::uuid
 AND public.resolve_academic_draft_file_blob(current_setting('test.copy_file')::uuid)=current_setting('test.file')::uuid,
 'copied file has a new ID and resolves the verified original bytes');
SELECT extensions.is((SELECT count(*) FROM public.list_academic_draft_files(current_setting('test.course')::uuid,
 current_setting('test.copy_leaf')::uuid)),1::bigint,'pending uploads are omitted');
SELECT extensions.is(public.copy_academic_draft_folder(current_setting('test.course')::uuid,
 current_setting('test.source')::uuid,current_setting('test.target')::uuid,current_setting('test.copy')::uuid,'Course copy'),
 current_setting('test.copy')::uuid,'identical retry returns the original result');
SELECT extensions.throws_ok($$SELECT public.copy_academic_draft_folder(current_setting('test.course')::uuid,
 current_setting('test.source')::uuid,NULL,current_setting('test.copy')::uuid,'Course copy')$$,
 'PT409','ACADEMIC_DRAFT_COPY_CONFLICT','changed destination cannot reuse the receipt id');
SELECT extensions.throws_ok($$SELECT public.copy_academic_draft_folder(current_setting('test.course')::uuid,
 current_setting('test.source')::uuid,current_setting('test.target')::uuid,current_setting('test.other')::uuid,'course copy')$$,
 '23505',NULL,'existing sibling is never overwritten');
SELECT extensions.is((SELECT name FROM public.list_academic_draft_folders(current_setting('test.course')::uuid)
 WHERE id=current_setting('test.source')::uuid),'Tree case source','original source remains in the course root');
SELECT extensions.is((SELECT title FROM public.list_academic_draft_files(current_setting('test.course')::uuid,
 current_setting('test.child2')::uuid) WHERE id=current_setting('test.file')::uuid),
 'Verified drawing','original file remains in the source folder');
RESET ROLE;
SELECT extensions.is((SELECT count(*) FROM public.audit_logs WHERE record_id=current_setting('test.copy')::uuid
 AND new_data->>'operation'='copy' AND new_data->>'folder_count'='3' AND new_data->>'file_count'='1'
 AND NOT (new_data ? 'requested_name')),1::bigint,'one audit receipt records scoped counts without the private name');
UPDATE storage.objects SET metadata='{"size":85,"mimetype":"image/png"}'
 WHERE bucket_id='academic_drafts' AND name=current_setting('test.file');
SET LOCAL ROLE authenticated;
SELECT extensions.throws_ok($$SELECT public.copy_academic_draft_folder(current_setting('test.course')::uuid,
 current_setting('test.source')::uuid,NULL,current_setting('test.other')::uuid,'Missing evidence copy')$$,
 'PT409','ACADEMIC_DRAFT_OBJECT_UNCONFIRMED','inconsistent storage file causes complete rollback');
SELECT extensions.is((SELECT count(*) FROM public.list_academic_draft_folders(current_setting('test.course')::uuid)
 WHERE id=current_setting('test.other')::uuid),0::bigint,'no partial root is left after failure');
RESET ROLE;
INSERT INTO private.academic_draft_folders(course_id, owner_id, parent_id, name)
 SELECT current_setting('test.course')::uuid, 'd0000000-0000-4000-8000-000000000005',
  current_setting('test.source')::uuid, 'Size fixture '||n
 FROM generate_series(1,200) n;
SET LOCAL ROLE authenticated;
SELECT extensions.throws_ok($$SELECT public.copy_academic_draft_folder(current_setting('test.course')::uuid,
 current_setting('test.source')::uuid,NULL,current_setting('test.other')::uuid,'Oversized tree')$$,
 'PT413','ACADEMIC_DRAFT_FOLDER_COPY_LIMIT','large trees fail before any clone is written');
SELECT extensions.is((SELECT count(*) FROM public.list_academic_draft_folders(current_setting('test.course')::uuid)
 WHERE id=current_setting('test.other')::uuid),0::bigint,'oversized copy leaves no partial destination');

SELECT public.rename_academic_draft_folder(current_setting('test.course')::uuid,
 current_setting('test.copy')::uuid,'Course copy','Renamed course copy');
SELECT extensions.is(public.copy_academic_draft_folder(current_setting('test.course')::uuid,
 current_setting('test.source')::uuid,current_setting('test.target')::uuid,current_setting('test.copy')::uuid,'Course copy'),
 current_setting('test.copy')::uuid,'a renamed result retains its original copy receipt');
SELECT extensions.is((SELECT name FROM public.list_academic_draft_folders(current_setting('test.course')::uuid,
 current_setting('test.target')::uuid) WHERE id=current_setting('test.copy')::uuid),
 'Renamed course copy','retry leaves the renamed result in place');
RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
