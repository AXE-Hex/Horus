BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(14);
INSERT INTO auth.sessions (id,user_id,created_at,updated_at,not_after) VALUES
 ('f1430000-0000-4000-8000-000000000011','d0000000-0000-4000-8000-000000000005',now(),now(),now()+interval '1 day'),
 ('f1430000-0000-4000-8000-000000000012','d0000000-0000-4000-8000-000000000004',now(),now(),now()+interval '1 day'),
 ('f1430000-0000-4000-8000-000000000013','d0000000-0000-4000-8000-000000000008',now(),now(),now()+interval '1 day');
SELECT extensions.ok(NOT has_table_privilege('authenticated','private.academic_draft_folders','SELECT')
  AND NOT has_table_privilege('authenticated','private.academic_draft_folders','INSERT'),
  'draft folder table is inaccessible to clients');
SELECT extensions.ok(NOT has_function_privilege('anon',
  'public.create_academic_draft_folder(uuid,uuid,text)','EXECUTE'),
  'anonymous account cannot run folder command');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000005',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"f1430000-0000-4000-8000-000000000011"}',true);
SELECT set_config('test.draft_root',public.create_academic_draft_folder(
 'c1000000-0000-4000-8000-000000000001',NULL,'  Lectures  ')::text,true);
SELECT extensions.is((SELECT name FROM public.list_academic_draft_folders(
 'c1000000-0000-4000-8000-000000000001') WHERE id=current_setting('test.draft_root')::uuid),
 'Lectures','the assigned TA lists the normalized root name');
SELECT extensions.is(public.create_academic_draft_folder('c1000000-0000-4000-8000-000000000001',NULL,'lectures'),
 current_setting('test.draft_root')::uuid,'a repeated case-insensitive name reuses the root');
SELECT set_config('test.draft_child',public.create_academic_draft_folder(
 'c1000000-0000-4000-8000-000000000001',current_setting('test.draft_root')::uuid,'Week 01')::text,true);
SELECT extensions.is((SELECT parent_id FROM public.list_academic_draft_folders(
 'c1000000-0000-4000-8000-000000000001', current_setting('test.draft_root')::uuid)
 WHERE id=current_setting('test.draft_child')::uuid),current_setting('test.draft_root')::uuid,'nested folder persists under the selected parent');
SELECT extensions.throws_ok($sql$SELECT public.create_academic_draft_folder(
 'c1000000-0000-4000-8000-000000000001',NULL,'../../foreign')$sql$,
 '22023','ACADEMIC_FOLDER_NAME_INVALID','folder names are single safe segments');
SELECT extensions.throws_ok($sql$SELECT public.list_academic_draft_folders(
 'c1000000-0000-4000-8000-000000000001',NULL,0,101)$sql$,
 '22023','ACADEMIC_FOLDER_PAGE_INVALID','RPC rejects out-of-range pages');
SELECT extensions.throws_ok($sql$SELECT public.create_academic_draft_folder(
 'c1000000-0000-4000-8000-000000000003',NULL,'Other course')$sql$,
 '42501','ACADEMIC_FOLDER_UNAVAILABLE','an unrelated course grants no draft write');
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"f1430000-0000-4000-8000-000000000012"}',true);
SELECT extensions.is((SELECT count(*) FROM public.list_academic_draft_folders(
 'c1000000-0000-4000-8000-000000000001') WHERE id=current_setting('test.draft_root')::uuid),
 0::bigint,'another authorized instructor cannot list the TA draft');
SELECT extensions.throws_ok($sql$SELECT public.create_academic_draft_folder(
 'c1000000-0000-4000-8000-000000000001',current_setting('test.draft_root')::uuid,'Foreign parent')$sql$,
 '42501','ACADEMIC_FOLDER_UNAVAILABLE','a foreign parent grants no placement access');
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000008',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"f1430000-0000-4000-8000-000000000013"}',true);
SELECT extensions.throws_ok($sql$SELECT * FROM public.list_academic_draft_folders(
 'c1000000-0000-4000-8000-000000000001')$sql$,
 '42501','ACADEMIC_FOLDER_UNAVAILABLE','enrolled learner cannot browse drafts');
RESET ROLE;
SELECT extensions.is((SELECT count(*) FROM public.audit_logs
 WHERE table_name='academic_draft_folders' AND record_id=current_setting('test.draft_root')::uuid),
 1::bigint,'a duplicate create has exactly one receipt');
SELECT extensions.ok((SELECT NOT (new_data ? 'name') FROM public.audit_logs
 WHERE table_name='academic_draft_folders' AND record_id=current_setting('test.draft_root')::uuid),
 'audit records reference the folder without recording its name');
UPDATE public.teaching_assistants SET is_active=false WHERE id='c4000000-0000-4000-8000-000000000001';
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000005',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"f1430000-0000-4000-8000-000000000011"}',true);
SELECT extensions.throws_ok($sql$SELECT * FROM public.list_academic_draft_folders(
 'c1000000-0000-4000-8000-000000000001')$sql$,
 '42501','ACADEMIC_FOLDER_UNAVAILABLE','same session loses access after assignment ends');
RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
