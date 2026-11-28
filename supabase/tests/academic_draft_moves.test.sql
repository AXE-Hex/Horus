BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(17);
SELECT extensions.ok(NOT has_function_privilege('anon',
 'public.move_academic_draft_file(uuid,uuid,uuid,uuid)', 'EXECUTE'), 'anonymous callers cannot move files');

INSERT INTO auth.sessions (id,user_id,created_at,updated_at,not_after) VALUES
 ('f1460000-0000-4000-8000-000000000001','d0000000-0000-4000-8000-000000000005',now(),now(),now()+interval '1 day'),
 ('f1460000-0000-4000-8000-000000000002','d0000000-0000-4000-8000-000000000004',now(),now(),now()+interval '1 day');
SELECT set_config('test.course','c1000000-0000-4000-8000-000000000001',true);
SELECT set_config('test.file','f1460000-0000-4000-8000-000000000011',true);
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"f1460000-0000-4000-8000-000000000002"}',true);
SELECT set_config('test.foreign',public.create_academic_draft_folder(current_setting('test.course')::uuid,NULL,'Move case faculty folder')::text,true);
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000005',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"f1460000-0000-4000-8000-000000000001"}',true);
SELECT set_config('test.root',public.create_academic_draft_folder(current_setting('test.course')::uuid,NULL,'Move case A')::text,true);
SELECT set_config('test.child',public.create_academic_draft_folder(current_setting('test.course')::uuid,current_setting('test.root')::uuid,'Move case A1')::text,true);
SELECT set_config('test.other',public.create_academic_draft_folder(current_setting('test.course')::uuid,NULL,'Move case B')::text,true);

SELECT extensions.throws_ok($$SELECT public.move_academic_draft_folder(current_setting('test.course')::uuid,
 current_setting('test.root')::uuid,NULL,current_setting('test.root')::uuid)$$,
 'PT409','ACADEMIC_DRAFT_MOVE_CYCLE','folder cannot become its own parent');
SELECT extensions.throws_ok($$SELECT public.move_academic_draft_folder(current_setting('test.course')::uuid,
 current_setting('test.root')::uuid,NULL,current_setting('test.child')::uuid)$$,
 'PT409','ACADEMIC_DRAFT_MOVE_CYCLE','folder cannot be moved inside a descendant');
SELECT extensions.throws_ok($$SELECT public.move_academic_draft_folder(current_setting('test.course')::uuid,
 current_setting('test.root')::uuid,NULL,current_setting('test.foreign')::uuid)$$,
 '42501','ACADEMIC_FOLDER_UNAVAILABLE','folder cannot be moved to another owner in the same course');
SELECT extensions.lives_ok($$SELECT public.move_academic_draft_folder(current_setting('test.course')::uuid,
 current_setting('test.root')::uuid,NULL,current_setting('test.other')::uuid)$$,'folder moves within the same owner course');
SELECT extensions.is((SELECT id FROM public.list_academic_draft_folders(current_setting('test.course')::uuid,
 current_setting('test.other')::uuid) WHERE id=current_setting('test.root')::uuid),
 current_setting('test.root')::uuid,'the same folder ID appears under the destination');
SELECT extensions.is((SELECT id FROM public.list_academic_draft_folders(current_setting('test.course')::uuid,
 current_setting('test.root')::uuid) WHERE id=current_setting('test.child')::uuid),
 current_setting('test.child')::uuid,'descendants remain attached to the moved subtree');
SELECT extensions.throws_ok($$SELECT public.move_academic_draft_folder(current_setting('test.course')::uuid,
 current_setting('test.root')::uuid,NULL,NULL)$$,
 'PT409','ACADEMIC_DRAFT_PLACEMENT_CHANGED','out-of-date folder editor cannot overwrite a move');
SELECT extensions.lives_ok($$SELECT public.move_academic_draft_folder(current_setting('test.course')::uuid,
 current_setting('test.root')::uuid,NULL,current_setting('test.other')::uuid)$$,'same folder move retries idempotently');

SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.child')::uuid,current_setting('test.file')::uuid,'Move diagram','image/png',84,repeat('a',64));
SELECT extensions.throws_ok($$SELECT public.move_academic_draft_file(current_setting('test.course')::uuid,
 current_setting('test.file')::uuid,current_setting('test.child')::uuid,current_setting('test.other')::uuid)$$,
 '42501','ACADEMIC_DRAFT_UNAVAILABLE','pending files cannot be moved');
RESET ROLE;
INSERT INTO storage.objects(bucket_id,name,metadata)
 VALUES ('academic_drafts',current_setting('test.file'),'{"size":84,"mimetype":"image/png"}');
SET LOCAL ROLE authenticated;
SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.child')::uuid,current_setting('test.file')::uuid);
SELECT extensions.throws_ok($$SELECT public.move_academic_draft_file(current_setting('test.course')::uuid,
 current_setting('test.file')::uuid,current_setting('test.child')::uuid,current_setting('test.foreign')::uuid)$$,
 '42501','ACADEMIC_FOLDER_UNAVAILABLE','file cannot be moved to a same-course faculty member’s private folder');
SELECT extensions.lives_ok($$SELECT public.move_academic_draft_file(current_setting('test.course')::uuid,
 current_setting('test.file')::uuid,current_setting('test.child')::uuid,current_setting('test.other')::uuid)$$,'owner moves confirmed file');
SELECT extensions.is((SELECT id FROM public.list_academic_draft_files(current_setting('test.course')::uuid,
 current_setting('test.other')::uuid) WHERE id=current_setting('test.file')::uuid),
 current_setting('test.file')::uuid,'file ID persists in its new placement');
SELECT extensions.is((SELECT count(*) FROM public.list_academic_draft_files(current_setting('test.course')::uuid,
 current_setting('test.child')::uuid) WHERE id=current_setting('test.file')::uuid),0::bigint,'source listing no longer includes moved file');
SELECT extensions.lives_ok($$SELECT public.rename_academic_draft_file(current_setting('test.course')::uuid,
 current_setting('test.other')::uuid,current_setting('test.file')::uuid,'Move diagram','Moved diagram')$$,'rename follows current file placement');
SELECT extensions.is(public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.child')::uuid,current_setting('test.file')::uuid,'Move diagram','image/png',84,repeat('a',64)),
 true,'original upload descriptor remains valid after moving and renaming');
RESET ROLE;
SELECT extensions.is((SELECT count(*) FROM public.audit_logs WHERE record_id IN (
 current_setting('test.root')::uuid,current_setting('test.file')::uuid) AND new_data->>'operation'='move'),
 2::bigint,'move operations each write one scoped receipt, even when retried');
SELECT * FROM extensions.finish();
ROLLBACK;
