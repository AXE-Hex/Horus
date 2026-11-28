BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(18);
SELECT extensions.ok(NOT has_function_privilege('anon',
 'public.resolve_academic_draft_file_blob(uuid)', 'EXECUTE'), 'anonymous users cannot resolve a private file');

INSERT INTO auth.sessions (id,user_id,created_at,updated_at,not_after) VALUES
 ('f1470000-0000-4000-8000-000000000001','d0000000-0000-4000-8000-000000000005',now(),now(),now()+interval '1 day'),
 ('f1470000-0000-4000-8000-000000000002','d0000000-0000-4000-8000-000000000004',now(),now(),now()+interval '1 day');
SELECT set_config('test.course','c1000000-0000-4000-8000-000000000001',true);
SELECT set_config('test.original','f1470000-0000-4000-8000-000000000011',true);
SELECT set_config('test.copy','f1470000-0000-4000-8000-000000000012',true);
SELECT set_config('test.second','f1470000-0000-4000-8000-000000000013',true);
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"f1470000-0000-4000-8000-000000000002"}',true);
SELECT set_config('test.foreign',public.create_academic_draft_folder(current_setting('test.course')::uuid,NULL,'Copy case faculty folder')::text,true);
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000005',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"f1470000-0000-4000-8000-000000000001"}',true);
SELECT set_config('test.source',public.create_academic_draft_folder(current_setting('test.course')::uuid,NULL,'Copy case source')::text,true);
SELECT set_config('test.destination',public.create_academic_draft_folder(current_setting('test.course')::uuid,NULL,'Copy case destination')::text,true);
SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.source')::uuid,current_setting('test.original')::uuid,'Original diagram','image/png',84,repeat('a',64));

SELECT extensions.throws_ok($$SELECT public.copy_academic_draft_file(current_setting('test.course')::uuid,
 current_setting('test.source')::uuid,current_setting('test.original')::uuid,current_setting('test.destination')::uuid,
 current_setting('test.copy')::uuid)$$,'42501','ACADEMIC_DRAFT_UNAVAILABLE','pending uploads cannot be copied');
RESET ROLE;
INSERT INTO storage.objects(bucket_id,name,metadata)
 VALUES ('academic_drafts',current_setting('test.original'),'{"size":84,"mimetype":"image/png"}');
SET LOCAL ROLE authenticated;
SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.source')::uuid,current_setting('test.original')::uuid);
SELECT extensions.throws_ok($$SELECT public.copy_academic_draft_file(current_setting('test.course')::uuid,
 current_setting('test.source')::uuid,current_setting('test.original')::uuid,current_setting('test.foreign')::uuid,
 current_setting('test.copy')::uuid)$$,'42501','ACADEMIC_FOLDER_UNAVAILABLE','copy destination is owner scoped');
SELECT extensions.throws_ok($$SELECT public.copy_academic_draft_file(current_setting('test.course')::uuid,
 current_setting('test.destination')::uuid,current_setting('test.original')::uuid,current_setting('test.source')::uuid,
 current_setting('test.copy')::uuid)$$,'42501','ACADEMIC_DRAFT_UNAVAILABLE','stale source placement cannot start copying');

SELECT extensions.is(public.copy_academic_draft_file(current_setting('test.course')::uuid,
 current_setting('test.source')::uuid,current_setting('test.original')::uuid,current_setting('test.destination')::uuid,
 current_setting('test.copy')::uuid),current_setting('test.copy')::uuid,'owner copies the ready image into a separate file ID');
SELECT extensions.is(public.copy_academic_draft_file(current_setting('test.course')::uuid,
 current_setting('test.source')::uuid,current_setting('test.original')::uuid,current_setting('test.destination')::uuid,
 current_setting('test.copy')::uuid),current_setting('test.copy')::uuid,'repeating the same command reuses the copy ID');
SELECT extensions.throws_ok($$SELECT public.copy_academic_draft_file(current_setting('test.course')::uuid,
 current_setting('test.source')::uuid,current_setting('test.original')::uuid,current_setting('test.source')::uuid,
 current_setting('test.copy')::uuid)$$,'PT409','ACADEMIC_DRAFT_COPY_CONFLICT','existing copy ID cannot be reused with a new target');
SELECT extensions.is(public.resolve_academic_draft_file_blob(current_setting('test.copy')::uuid),
 current_setting('test.original')::uuid,'new document resolves to verified original object');
SELECT extensions.is((SELECT count(*) FROM public.list_academic_draft_files(current_setting('test.course')::uuid,
 current_setting('test.source')::uuid) WHERE id=current_setting('test.original')::uuid),1::bigint,
 'original stays in its source folder');
SELECT public.rename_academic_draft_file(current_setting('test.course')::uuid,current_setting('test.destination')::uuid,
 current_setting('test.copy')::uuid,'Original diagram','Copied diagram');
SELECT extensions.is((SELECT title FROM public.list_academic_draft_files(current_setting('test.course')::uuid,
 current_setting('test.source')::uuid) WHERE id=current_setting('test.original')::uuid),
 'Original diagram','copy rename cannot change the original title');

SELECT extensions.is(public.copy_academic_draft_file(current_setting('test.course')::uuid,
 current_setting('test.destination')::uuid,current_setting('test.copy')::uuid,current_setting('test.destination')::uuid,
 current_setting('test.second')::uuid),current_setting('test.second')::uuid,'copying within the current folder is supported');
SELECT extensions.is(public.resolve_academic_draft_file_blob(current_setting('test.second')::uuid),
 current_setting('test.original')::uuid,'copying a copy preserves one canonical blob');
SELECT extensions.throws_ok($$SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.destination')::uuid,current_setting('test.copy')::uuid,'Original diagram','image/png',84,repeat('a',64))$$,
 'PT409','ACADEMIC_DRAFT_COPY_CONFLICT','copy ID cannot be reused as an uploaded object ID');
SELECT count(*) FROM (SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.source')::uuid,gen_random_uuid(),'Quota fixture','image/png',84,repeat('a',64))
 FROM generate_series(1,18)) uploaded;
SELECT extensions.is(public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.source')::uuid,gen_random_uuid(),'Last allowed upload','image/png',84,repeat('a',64)),
 false,'copy rows do not consume the raw file upload quota');
SELECT extensions.throws_ok($$SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.source')::uuid,gen_random_uuid(),'Over quota','image/png',84,repeat('a',64))$$,
 'PT429','ACADEMIC_DRAFT_UPLOAD_LIMIT','original raw file upload rate limit still applies');
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"f1470000-0000-4000-8000-000000000002"}',true);
SELECT extensions.throws_ok($$SELECT public.resolve_academic_draft_file_blob(current_setting('test.copy')::uuid)$$,
 '42501','ACADEMIC_DRAFT_UNAVAILABLE','another assigned faculty member cannot resolve the copy object');

RESET ROLE;
SELECT extensions.is((SELECT count(*) FROM public.audit_logs WHERE record_id=current_setting('test.copy')::uuid
 AND new_data->>'operation'='copy'),1::bigint,'retries write exactly one copy receipt');
SELECT extensions.is((SELECT count(*) FROM storage.objects WHERE bucket_id='academic_drafts'
 AND name IN (current_setting('test.original'),current_setting('test.copy'),current_setting('test.second'))),
 1::bigint,'copying does not create redundant storage objects');
SELECT * FROM extensions.finish();
ROLLBACK;
