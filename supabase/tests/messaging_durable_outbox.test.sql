BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.no_plan();
SELECT extensions.ok(EXISTS (
 SELECT 1 FROM pg_publication p JOIN pg_publication_rel r ON r.prpubid=p.oid
 WHERE p.pubname='supabase_realtime' AND r.prrelid='public.conversations'::regclass),
 'conversation changes remain in the existing Realtime publication');

INSERT INTO public.colleges(id,code,name_en,name_ar) VALUES
 ('b9100000-0000-4000-8000-000000000001','OUTBOX-A','Messaging College A','Messaging College A'),
 ('b9100000-0000-4000-8000-000000000002','OUTBOX-B','Messaging College B','Messaging College B');
INSERT INTO public.departments(id,college_id,code,name_en,name_ar) VALUES
 ('b9200000-0000-4000-8000-000000000001','b9100000-0000-4000-8000-000000000001','OUTBOX-D1','Department One','Department One'),
 ('b9200000-0000-4000-8000-000000000002','b9100000-0000-4000-8000-000000000001','OUTBOX-D2','Department Two','Department Two');
INSERT INTO auth.users(id,aud,role,email,raw_user_meta_data)
 SELECT ('b9000000-0000-4000-8000-'||lpad(i::text,12,'0'))::uuid,
 'authenticated','authenticated','college-message-'||i||'@example.invalid','{"full_name":"Message Fixture"}'::jsonb
 FROM generate_series(1,8) i;
UPDATE public.profiles SET college_id='b9100000-0000-4000-8000-000000000001',
 department_id='b9200000-0000-4000-8000-000000000001'
 WHERE id::text LIKE 'b9000000-%';
UPDATE public.profiles SET department_id='b9200000-0000-4000-8000-000000000002'
 WHERE id IN ('b9000000-0000-4000-8000-000000000002','b9000000-0000-4000-8000-000000000004');
UPDATE public.profiles SET full_name='Bilingual Peer',full_name_ar='طالب تجريبي'
 WHERE id='b9000000-0000-4000-8000-000000000002';
UPDATE public.profiles SET college_id='b9100000-0000-4000-8000-000000000002',department_id=NULL
 WHERE id='b9000000-0000-4000-8000-000000000005';
UPDATE public.profiles SET is_active=false WHERE id='b9000000-0000-4000-8000-000000000007';
DELETE FROM public.user_roles WHERE user_id::text LIKE 'b9000000-%';
INSERT INTO public.user_roles(user_id,role_id,granted_at,expires_at)
 SELECT v.id::uuid,r.id,now()-interval '2 days',CASE WHEN v.n=8 THEN now()-interval '1 day' END
 FROM (VALUES
 (1,'b9000000-0000-4000-8000-000000000001','regular_student'),
 (2,'b9000000-0000-4000-8000-000000000002','regular_student'),
 (3,'b9000000-0000-4000-8000-000000000003','professor'),
 (4,'b9000000-0000-4000-8000-000000000004','teaching_assistant'),
 (5,'b9000000-0000-4000-8000-000000000005','regular_student'),
 (6,'b9000000-0000-4000-8000-000000000006','guest'),
 (7,'b9000000-0000-4000-8000-000000000007','regular_student'),
 (8,'b9000000-0000-4000-8000-000000000008','professor')) v(n,id,role_code)
 JOIN public.role_definitions r ON r.code=v.role_code;
INSERT INTO public.conversations(id,created_by,title,is_group)
 VALUES ('b9300000-0000-4000-8000-000000000001','b9000000-0000-4000-8000-000000000001','Existing authorized group',true);
INSERT INTO public.conversation_members(conversation_id,user_id)
 VALUES ('b9300000-0000-4000-8000-000000000001','b9000000-0000-4000-8000-000000000001'),
 ('b9300000-0000-4000-8000-000000000001','b9000000-0000-4000-8000-000000000005');

INSERT INTO public.conversation_members(conversation_id,user_id) VALUES
 ('b9300000-0000-4000-8000-000000000001','b9000000-0000-4000-8000-000000000002');

SELECT extensions.ok(NOT has_function_privilege('anon','public.send_chat_message_once(uuid,uuid,text,uuid,uuid)','EXECUTE'),'anonymous queued sends denied');
SELECT extensions.ok(NOT has_table_privilege('authenticated','private.chat_send_operations','SELECT'),'retry ledger is not readable by clients');
SELECT extensions.ok(NOT has_table_privilege('authenticated','private.chat_send_operations','INSERT'),'retry ledger is not writable by clients');
SELECT extensions.ok((SELECT relrowsecurity AND relforcerowsecurity FROM pg_class WHERE oid='private.chat_send_operations'::regclass),'private retry ledger forces RLS');
INSERT INTO public.conversation_members(conversation_id,user_id) VALUES
 ('b9300000-0000-4000-8000-000000000001','b9000000-0000-4000-8000-000000000006');
INSERT INTO public.conversations(id,created_by,is_group) VALUES
 ('b9300000-0000-4000-8000-000000000002','b9000000-0000-4000-8000-000000000001',true);
INSERT INTO public.conversation_members(conversation_id,user_id) VALUES
 ('b9300000-0000-4000-8000-000000000002','b9000000-0000-4000-8000-000000000001');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','b9000000-0000-4000-8000-000000000001',true);
SELECT extensions.ok(public.chat_outbox_supported(),'eligible caller can negotiate outbox support');
SELECT set_config('horus_test.outbox.first',public.send_chat_message_once(
 'b9400000-0000-4000-8000-000000000001','b9300000-0000-4000-8000-000000000001',
 'First queued text','b9000000-0000-4000-8000-000000000001')::text,true);
SELECT set_config('horus_test.outbox.history',(SELECT ctid::text FROM public.conversations WHERE id='b9300000-0000-4000-8000-000000000001'),true);
SELECT extensions.is(public.send_chat_message_once(
 'b9400000-0000-4000-8000-000000000001','b9300000-0000-4000-8000-000000000001',
 'First queued text','b9000000-0000-4000-8000-000000000001')->>'id',
 current_setting('horus_test.outbox.first')::jsonb->>'id','acknowledgement-loss retry returns the same message');
SELECT extensions.is((SELECT count(*) FROM public.messages WHERE conversation_id='b9300000-0000-4000-8000-000000000001'),1::bigint,'retries never create duplicate messages');
SELECT extensions.is((SELECT ctid::text FROM public.conversations WHERE id='b9300000-0000-4000-8000-000000000001'),current_setting('horus_test.outbox.history'),'retry does not update inbox or emit another message signal');
SELECT extensions.is(current_setting('horus_test.outbox.first')::jsonb->>'sender_id','b9000000-0000-4000-8000-000000000001','server binds sender to authenticated identity');
SELECT extensions.ok((current_setting('horus_test.outbox.first')::jsonb->>'created_at')::timestamptz=now(),'creation time is server-authoritative');
SELECT extensions.is((SELECT count(*) FROM public.message_receipts WHERE message_id=(current_setting('horus_test.outbox.first')::jsonb->>'id')::uuid),2::bigint,'queued send preserves original eligible receipt audience');
SELECT extensions.throws_ok($q$SELECT public.send_chat_message_once('b9400000-0000-4000-8000-000000000001','b9300000-0000-4000-8000-000000000001','Changed payload','b9000000-0000-4000-8000-000000000001')$q$,'22023',NULL,'an operation cannot be reused for changed content');
SELECT extensions.throws_ok($q$SELECT public.send_chat_message_once('b9400000-0000-4000-8000-000000000002','b9300000-0000-4000-8000-000000000001','Text','b9000000-0000-4000-8000-000000000002')$q$,'42501',NULL,'stale expected actor is denied');
SELECT extensions.throws_ok($q$SELECT public.send_chat_message_once('b9400000-0000-4000-8000-000000000002','b9300000-0000-4000-8000-000000000001','Text',NULL)$q$,'42501',NULL,'missing expected actor is denied');
SELECT set_config('request.jwt.claim.sub','b9000000-0000-4000-8000-000000000003',true);
SELECT extensions.throws_ok($q$SELECT public.send_chat_message_once('b9400000-0000-4000-8000-000000000001','b9300000-0000-4000-8000-000000000001','First queued text','b9000000-0000-4000-8000-000000000003')$q$,'42501',NULL,'nonmember cannot query or replay another caller operation');
SELECT set_config('request.jwt.claim.sub','b9000000-0000-4000-8000-000000000006',true);
SELECT extensions.ok(NOT public.chat_outbox_supported(),'guest membership does not grant messaging eligibility');
SELECT extensions.throws_ok($q$SELECT public.send_chat_message_once('b9400000-0000-4000-8000-000000000001','b9300000-0000-4000-8000-000000000001','First queued text','b9000000-0000-4000-8000-000000000006')$q$,'42501',NULL,'guest cannot send despite a seeded group membership');
SELECT set_config('request.jwt.claim.sub','b9000000-0000-4000-8000-000000000001',true);
DELETE FROM public.messages WHERE id=(current_setting('horus_test.outbox.first')::jsonb->>'id')::uuid;
SELECT extensions.throws_ok($q$SELECT public.send_chat_message_once('b9400000-0000-4000-8000-000000000001','b9300000-0000-4000-8000-000000000001','First queued text','b9000000-0000-4000-8000-000000000001')$q$,'42501',NULL,'deleted message is never recreated by a lost acknowledgement retry');
SELECT extensions.is((SELECT count(*) FROM public.messages WHERE conversation_id='b9300000-0000-4000-8000-000000000001'),0::bigint,'deleted operation remains a tombstone');
SELECT set_config('horus_test.outbox.parent',public.send_chat_message_once('b9400000-0000-4000-8000-000000000002','b9300000-0000-4000-8000-000000000001','Parent','b9000000-0000-4000-8000-000000000001')::text,true);
SELECT extensions.is(public.send_chat_message_once('b9400000-0000-4000-8000-000000000003','b9300000-0000-4000-8000-000000000001','Reply','b9000000-0000-4000-8000-000000000001',(current_setting('horus_test.outbox.parent')::jsonb->>'id')::uuid)->>'reply_to_id',current_setting('horus_test.outbox.parent')::jsonb->>'id','queued reply uses existing protected parent relationship');
RESET ROLE;
DELETE FROM public.conversation_members WHERE conversation_id='b9300000-0000-4000-8000-000000000001' AND user_id='b9000000-0000-4000-8000-000000000001';
SET LOCAL ROLE authenticated;
SELECT extensions.throws_ok($q$SELECT public.send_chat_message_once('b9400000-0000-4000-8000-000000000002','b9300000-0000-4000-8000-000000000001','Parent','b9000000-0000-4000-8000-000000000001')$q$,'42501',NULL,'membership revocation blocks even a previously successful operation');
SELECT extensions.finish();
ROLLBACK;
