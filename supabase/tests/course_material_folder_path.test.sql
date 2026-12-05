BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(11);

INSERT INTO auth.sessions(id,user_id,created_at,updated_at) VALUES
 ('75bb0000-0000-4000-8000-000000000001','d0000000-0000-4000-8000-000000000005',now(),now()),
 ('75bb0000-0000-4000-8000-000000000002','d0000000-0000-4000-8000-000000000008',now(),now()),
 ('75bb0000-0000-4000-8000-000000000003','d0000000-0000-4000-8000-000000000009',now(),now());
SELECT set_config('test.course','c1000000-0000-4000-8000-000000000001',true);

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"75bb0000-0000-4000-8000-000000000001"}',true);
SELECT set_config('test.root',public.create_course_material_folder(current_setting('test.course')::uuid,NULL,'Path root','student',
 'd0000000-0000-4000-8000-000000000008')::text,true);
SELECT set_config('test.child',public.create_course_material_folder(current_setting('test.course')::uuid,
 current_setting('test.root')::uuid,'Path child')::text,true);
SELECT set_config('test.leaf',public.create_course_material_folder(current_setting('test.course')::uuid,
 current_setting('test.child')::uuid,'Path leaf')::text,true);
SELECT set_config('test.legacy',public.create_academic_draft_folder(current_setting('test.course')::uuid,NULL,'Path legacy')::text,true);

SELECT extensions.is(
 (SELECT name FROM public.get_course_material_folder_path(current_setting('test.course')::uuid,current_setting('test.legacy')::uuid)),
 'Path legacy','the authorized owner can read an unassigned legacy root');

SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"75bb0000-0000-4000-8000-000000000002"}',true);
SELECT extensions.results_eq(
 $$ SELECT id, name, depth FROM public.get_course_material_folder_path(current_setting('test.course')::uuid,current_setting('test.leaf')::uuid) $$,
 $$ VALUES (current_setting('test.root')::uuid,'Path root'::text,0::bigint),
           (current_setting('test.child')::uuid,'Path child'::text,1::bigint),
           (current_setting('test.leaf')::uuid,'Path leaf'::text,2::bigint) $$,
 'eligible students receive only the authorized root-to-leaf path');
SELECT extensions.is(
 (SELECT count(*) FROM public.get_course_material_folder_path(current_setting('test.course')::uuid,current_setting('test.legacy')::uuid)),
 0::bigint,'legacy folder names stay private');
SELECT extensions.is(
 (SELECT count(*) FROM public.get_course_material_folder_path('c1000000-0000-4000-8000-000000000002',current_setting('test.leaf')::uuid)),
 0::bigint,'the same folder ID cannot be resolved in a different course');
SELECT extensions.is(
 (SELECT count(*) FROM public.get_course_material_folder_path(current_setting('test.course')::uuid,'75bb0000-0000-4000-8000-000000000004')),
 0::bigint,'unknown folders return no metadata');

SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000009","session_id":"75bb0000-0000-4000-8000-000000000003"}',true);
SELECT extensions.is(
 (SELECT count(*) FROM public.get_course_material_folder_path(current_setting('test.course')::uuid,current_setting('test.leaf')::uuid)),
 0::bigint,'another enrolled student cannot discover the private folder or its ancestors');
SELECT extensions.throws_ok(
 $$ SELECT id FROM private.academic_draft_folders LIMIT 1 $$,
 '42501','permission denied for schema private','the dedicated RPC does not grant direct folder-table access');
SELECT extensions.ok(NOT has_function_privilege('anon','public.get_course_material_folder_path(uuid,uuid)','EXECUTE')
 AND NOT has_function_privilege('service_role','public.get_course_material_folder_path(uuid,uuid)','EXECUTE'),
 'only the authenticated API role has the execute grant');

RESET ROLE;
UPDATE private.academic_draft_folders SET archived_at = statement_timestamp()
 WHERE id = current_setting('test.child')::uuid;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"75bb0000-0000-4000-8000-000000000002"}',true);
SELECT extensions.is(
 (SELECT count(*) FROM public.get_course_material_folder_path(current_setting('test.course')::uuid,current_setting('test.leaf')::uuid)),
 0::bigint,'archiving a parent hides the complete path');

RESET ROLE;
UPDATE private.academic_draft_folders SET archived_at = NULL
 WHERE id = current_setting('test.child')::uuid;
UPDATE private.academic_draft_folders SET parent_id = current_setting('test.leaf')::uuid
 WHERE id = current_setting('test.root')::uuid;
SET LOCAL ROLE authenticated;
SELECT extensions.is(
 (SELECT count(*) FROM public.get_course_material_folder_path(current_setting('test.course')::uuid,current_setting('test.leaf')::uuid)),
 0::bigint,'a corrupt ancestry cycle returns no metadata and terminates');

RESET ROLE;
DELETE FROM auth.sessions WHERE id='75bb0000-0000-4000-8000-000000000002';
SET LOCAL ROLE authenticated;
SELECT extensions.throws_ok(
 $$ SELECT * FROM public.get_course_material_folder_path(current_setting('test.course')::uuid,current_setting('test.leaf')::uuid) $$,
 '42501','AUTH_REQUEST_UNAVAILABLE','a revoked session cannot invoke path lookup');

RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
