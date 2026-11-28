BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(26);
SELECT extensions.ok(NOT has_function_privilege('anon',
 'public.set_academic_draft_files_archived(uuid,uuid,uuid[],boolean)','EXECUTE')
 AND NOT has_function_privilege('anon',
 'public.set_academic_draft_folders_archived(uuid,uuid,uuid[],boolean)','EXECUTE'),
 'anonymous callers cannot archive or restore drafts');
INSERT INTO auth.sessions(id,user_id,created_at,updated_at,not_after) VALUES
 ('f1490000-0000-4000-8000-000000000001','d0000000-0000-4000-8000-000000000005',now(),now(),now()+interval '1 day'),
 ('f1490000-0000-4000-8000-000000000002','d0000000-0000-4000-8000-000000000004',now(),now(),now()+interval '1 day');
SELECT set_config('test.course','c1000000-0000-4000-8000-000000000001',true);
SELECT set_config('test.one','f1490000-0000-4000-8000-000000000011',true);
SELECT set_config('test.two','f1490000-0000-4000-8000-000000000012',true);
SELECT set_config('test.copy','f1490000-0000-4000-8000-000000000013',true);
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000005',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"f1490000-0000-4000-8000-000000000001"}',true);
SELECT set_config('test.source',public.create_academic_draft_folder(current_setting('test.course')::uuid,NULL,'Archive case source')::text,true);
SELECT set_config('test.child',public.create_academic_draft_folder(current_setting('test.course')::uuid,current_setting('test.source')::uuid,'Week 01')::text,true);
SELECT set_config('test.alias',public.create_academic_draft_folder(current_setting('test.course')::uuid,NULL,'Archive case alias')::text,true);
SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.child')::uuid,current_setting('test.one')::uuid,'Diagram one','image/png',84,repeat('a',64));
SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.child')::uuid,current_setting('test.two')::uuid,'Diagram two','image/png',86,repeat('b',64));
RESET ROLE;
INSERT INTO storage.objects(bucket_id,name,metadata)
 VALUES ('academic_drafts',current_setting('test.one'),'{"size":84,"mimetype":"image/png"}'),
        ('academic_drafts',current_setting('test.two'),'{"size":86,"mimetype":"image/png"}');
SET LOCAL ROLE authenticated;
SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,current_setting('test.child')::uuid,current_setting('test.one')::uuid);
SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,current_setting('test.child')::uuid,current_setting('test.two')::uuid);
SELECT public.copy_academic_draft_file(current_setting('test.course')::uuid,current_setting('test.child')::uuid,
 current_setting('test.one')::uuid,current_setting('test.alias')::uuid,current_setting('test.copy')::uuid);
SELECT extensions.throws_ok($$SELECT public.set_academic_draft_files_archived(current_setting('test.course')::uuid,
 current_setting('test.child')::uuid,ARRAY[current_setting('test.one')::uuid,current_setting('test.one')::uuid],true)$$,
 '22023','ACADEMIC_DRAFT_ARCHIVE_BATCH_INVALID','duplicate IDs are rejected');
SELECT extensions.throws_ok($$SELECT public.set_academic_draft_files_archived(current_setting('test.course')::uuid,
 current_setting('test.child')::uuid,ARRAY[current_setting('test.one')::uuid,current_setting('test.copy')::uuid],true)$$,
 '42501','ACADEMIC_DRAFT_UNAVAILABLE','wrong placement rejects the entire batch');
SELECT extensions.is((SELECT count(*) FROM public.list_academic_draft_files(current_setting('test.course')::uuid,current_setting('test.child')::uuid)),
 2::bigint,'the rejected batch archives nothing');
SELECT extensions.is(public.set_academic_draft_files_archived(current_setting('test.course')::uuid,current_setting('test.child')::uuid,
 ARRAY[current_setting('test.one')::uuid,current_setting('test.two')::uuid],true),2,'two selected files archive atomically');
SELECT extensions.is(public.set_academic_draft_files_archived(current_setting('test.course')::uuid,current_setting('test.child')::uuid,
 ARRAY[current_setting('test.one')::uuid,current_setting('test.two')::uuid],true),0,'identical archive retry is idempotent');
SELECT extensions.is((SELECT count(*) FROM public.list_academic_draft_files(current_setting('test.course')::uuid,current_setting('test.child')::uuid)),
 0::bigint,'archived files are absent from active lists');
SELECT extensions.is((SELECT count(*) FROM public.list_archived_academic_draft_files(current_setting('test.course')::uuid,current_setting('test.child')::uuid)),
 2::bigint,'archive lists exactly the selected files');
SELECT extensions.throws_ok($$SELECT public.resolve_academic_draft_file_blob(current_setting('test.one')::uuid)$$,
 '42501','ACADEMIC_DRAFT_UNAVAILABLE','archived entry cannot resolve a preview');
SELECT extensions.throws_ok($$SELECT public.rename_academic_draft_file(current_setting('test.course')::uuid,
 current_setting('test.child')::uuid,current_setting('test.one')::uuid,'Diagram one','Changed')$$,
 '42501','ACADEMIC_DRAFT_UNAVAILABLE','archived entry cannot be edited');
SELECT extensions.is(public.resolve_academic_draft_file_blob(current_setting('test.copy')::uuid),
 current_setting('test.one')::uuid,'active copy still resolves to its verified blob');
SELECT extensions.is((SELECT count(*) FROM storage.objects WHERE bucket_id='academic_drafts' AND name=current_setting('test.one')),
 1::bigint,'archiving original keeps a blob with an active copy readable');
SELECT extensions.is((SELECT count(*) FROM storage.objects WHERE bucket_id='academic_drafts' AND name=current_setting('test.two')),
 0::bigint,'archiving the only file reference blocks subsequent Storage access');

SELECT extensions.is(public.set_academic_draft_folders_archived(current_setting('test.course')::uuid,NULL,
 ARRAY[current_setting('test.source')::uuid,current_setting('test.alias')::uuid],true),2,'bulk archive covers two sibling folder trees');
SELECT extensions.is((SELECT count(*) FROM public.list_archived_academic_draft_folders(current_setting('test.course')::uuid)
 WHERE id IN(current_setting('test.source')::uuid,current_setting('test.alias')::uuid)),
 2::bigint,'both archived roots appear in the archive');
SELECT extensions.throws_ok($$SELECT * FROM public.list_academic_draft_files(current_setting('test.course')::uuid,current_setting('test.child')::uuid)$$,
 '42501','ACADEMIC_FOLDER_UNAVAILABLE','archived ancestor blocks direct nested listing');
SELECT extensions.throws_ok($$SELECT public.create_academic_draft_folder(current_setting('test.course')::uuid,current_setting('test.child')::uuid,'Late folder')$$,
 '42501','ACADEMIC_FOLDER_UNAVAILABLE','archived subtree cannot accept new folders');
SELECT extensions.is((SELECT count(*) FROM storage.objects WHERE bucket_id='academic_drafts' AND name=current_setting('test.one')),
 0::bigint,'archiving the last active alias blocks storage');
SELECT extensions.throws_ok($$SELECT public.create_academic_draft_folder(current_setting('test.course')::uuid,NULL,'Archive case source')$$,
 'PT409','ACADEMIC_DRAFT_ARCHIVED_NAME','archived name cannot be returned as active creation');

SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"f1490000-0000-4000-8000-000000000002"}',true);
SELECT extensions.throws_ok($$SELECT public.set_academic_draft_folders_archived(current_setting('test.course')::uuid,NULL,
 ARRAY[current_setting('test.source')::uuid],false)$$,'42501','ACADEMIC_FOLDER_UNAVAILABLE','another instructor cannot restore a private folder');
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000005',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"f1490000-0000-4000-8000-000000000001"}',true);
SELECT extensions.is(public.set_academic_draft_folders_archived(current_setting('test.course')::uuid,NULL,
 ARRAY[current_setting('test.source')::uuid,current_setting('test.alias')::uuid],false),2,'owner restores both folder trees');
SELECT extensions.is((SELECT count(*) FROM public.list_archived_academic_draft_files(current_setting('test.course')::uuid,current_setting('test.child')::uuid)),
 2::bigint,'folder restore preserves independent file archive state');
SELECT extensions.is(public.set_academic_draft_files_archived(current_setting('test.course')::uuid,current_setting('test.child')::uuid,
 ARRAY[current_setting('test.one')::uuid,current_setting('test.two')::uuid],false),2,'owner restores both original IDs');
SELECT extensions.is((SELECT count(*) FROM public.list_academic_draft_files(current_setting('test.course')::uuid,current_setting('test.child')::uuid)
 WHERE id IN(current_setting('test.one')::uuid,current_setting('test.two')::uuid)),
 2::bigint,'original active file IDs and placement are restored');
SELECT extensions.is((SELECT count(*) FROM storage.objects WHERE bucket_id='academic_drafts'
 AND name IN(current_setting('test.one'),current_setting('test.two'))),2::bigint,'restored files keep their original verified storage objects');
RESET ROLE;
SELECT extensions.is((SELECT count(*) FROM public.audit_logs WHERE record_id IN(current_setting('test.one')::uuid,
 current_setting('test.two')::uuid,current_setting('test.source')::uuid,current_setting('test.alias')::uuid)
 AND new_data->>'operation' IN('archive','restore') AND NOT (new_data ?| ARRAY['name','title'])),
 8::bigint,'actual transitions leave exactly one audit event per item without private labels');
SELECT * FROM extensions.finish();
ROLLBACK;
