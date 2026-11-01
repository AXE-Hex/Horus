BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.no_plan();
SELECT extensions.ok(EXISTS (
 SELECT 1 FROM pg_publication p JOIN pg_publication_rel r ON r.prpubid=p.oid
 WHERE p.pubname='supabase_realtime' AND r.prrelid='public.conversations'::regclass),
 'conversation changes remain in the existing Realtime publication');

INSERT INTO public.colleges(id,code,name_en,name_ar) VALUES
 ('b8100000-0000-4000-8000-000000000001','MSG-A','Messaging College A','Messaging College A'),
 ('b8100000-0000-4000-8000-000000000002','MSG-B','Messaging College B','Messaging College B');
INSERT INTO public.departments(id,college_id,code,name_en,name_ar) VALUES
 ('b8200000-0000-4000-8000-000000000001','b8100000-0000-4000-8000-000000000001','MSG-D1','Department One','Department One'),
 ('b8200000-0000-4000-8000-000000000002','b8100000-0000-4000-8000-000000000001','MSG-D2','Department Two','Department Two');
INSERT INTO auth.users(id,aud,role,email,raw_user_meta_data)
 SELECT ('b8000000-0000-4000-8000-'||lpad(i::text,12,'0'))::uuid,
 'authenticated','authenticated','college-message-'||i||'@example.invalid','{"full_name":"Message Fixture"}'::jsonb
 FROM generate_series(1,8) i;
UPDATE public.profiles SET college_id='b8100000-0000-4000-8000-000000000001',
 department_id='b8200000-0000-4000-8000-000000000001'
 WHERE id::text LIKE 'b8000000-%';
UPDATE public.profiles SET department_id='b8200000-0000-4000-8000-000000000002'
 WHERE id IN ('b8000000-0000-4000-8000-000000000002','b8000000-0000-4000-8000-000000000004');
UPDATE public.profiles SET full_name='Bilingual Peer',full_name_ar='طالب تجريبي'
 WHERE id='b8000000-0000-4000-8000-000000000002';
UPDATE public.profiles SET college_id='b8100000-0000-4000-8000-000000000002',department_id=NULL
 WHERE id='b8000000-0000-4000-8000-000000000005';
UPDATE public.profiles SET is_active=false WHERE id='b8000000-0000-4000-8000-000000000007';
DELETE FROM public.user_roles WHERE user_id::text LIKE 'b8000000-%';
INSERT INTO public.user_roles(user_id,role_id,granted_at,expires_at)
 SELECT v.id::uuid,r.id,now()-interval '2 days',CASE WHEN v.n=8 THEN now()-interval '1 day' END
 FROM (VALUES
 (1,'b8000000-0000-4000-8000-000000000001','regular_student'),
 (2,'b8000000-0000-4000-8000-000000000002','regular_student'),
 (3,'b8000000-0000-4000-8000-000000000003','professor'),
 (4,'b8000000-0000-4000-8000-000000000004','teaching_assistant'),
 (5,'b8000000-0000-4000-8000-000000000005','regular_student'),
 (6,'b8000000-0000-4000-8000-000000000006','guest'),
 (7,'b8000000-0000-4000-8000-000000000007','regular_student'),
 (8,'b8000000-0000-4000-8000-000000000008','professor')) v(n,id,role_code)
 JOIN public.role_definitions r ON r.code=v.role_code;
INSERT INTO public.conversations(id,created_by,title,is_group)
 VALUES ('b8300000-0000-4000-8000-000000000001','b8000000-0000-4000-8000-000000000001','Existing authorized group',true);
INSERT INTO public.conversation_members(conversation_id,user_id)
 VALUES ('b8300000-0000-4000-8000-000000000001','b8000000-0000-4000-8000-000000000001'),
 ('b8300000-0000-4000-8000-000000000001','b8000000-0000-4000-8000-000000000005');

INSERT INTO public.conversation_members(conversation_id,user_id) VALUES
 ('b8300000-0000-4000-8000-000000000001','b8000000-0000-4000-8000-000000000002');
INSERT INTO public.messages(id,conversation_id,sender_id,content,created_at) VALUES
 ('b8400000-0000-4000-8000-000000000001','b8300000-0000-4000-8000-000000000001','b8000000-0000-4000-8000-000000000001','Receipt fixture',now());
SELECT extensions.ok(EXISTS(SELECT 1 FROM pg_publication_tables WHERE pubname='supabase_realtime' AND tablename='message_receipt_signals'),'private owner-scoped signals are published');
SELECT extensions.ok(NOT EXISTS(SELECT 1 FROM pg_publication_tables WHERE pubname='supabase_realtime' AND tablename='message_receipts'),'actual per-recipient receipt records are not published');
SELECT extensions.ok(NOT has_table_privilege('authenticated','public.message_receipts','INSERT'),'clients cannot forge recipient targets');
SELECT extensions.ok(NOT has_table_privilege('authenticated','public.message_receipts','UPDATE'),'clients cannot forge receipt timestamps');
SELECT extensions.ok(NOT has_function_privilege('anon','public.acknowledge_chat_messages(uuid,jsonb,boolean,uuid)','EXECUTE'),'anonymous acknowledgement denied');
SELECT extensions.ok(NOT has_function_privilege('authenticated','private.chat_receipt_details(uuid,timestamptz)','EXECUTE'),'private receipt helper is not an API');
SELECT extensions.is((SELECT count(*) FROM public.message_receipts WHERE message_id='b8400000-0000-4000-8000-000000000001'),2::bigint,'send captures original eligible audience');
SELECT extensions.is((SELECT count(*) FROM public.message_receipts WHERE message_id='b8400000-0000-4000-8000-000000000001' AND delivered_at IS NOT NULL),0::bigint,'INSERT never means delivered');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000001',true);
SELECT extensions.is(public.chat_message_details('b8400000-0000-4000-8000-000000000001',now())->>'delivery_status','sent','sender initially sees sent only');
SELECT extensions.throws_ok($q$SELECT public.acknowledge_chat_messages('b8300000-0000-4000-8000-000000000001',jsonb_build_array(jsonb_build_object('id','b8400000-0000-4000-8000-000000000001','created_at',now())),false)$q$,'42501',NULL,'sender cannot acknowledge another recipient');
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000002',true);
SELECT set_config('horus_test.history_tuple',(SELECT ctid::text FROM public.conversations WHERE id='b8300000-0000-4000-8000-000000000001'),true);

SELECT public.acknowledge_chat_messages('b8300000-0000-4000-8000-000000000001',jsonb_build_array(jsonb_build_object('id','b8400000-0000-4000-8000-000000000001','created_at',now())),false);
SELECT extensions.is((SELECT ctid::text FROM public.conversations WHERE id='b8300000-0000-4000-8000-000000000001'),current_setting('horus_test.history_tuple'),'receipt acknowledgement never reloads conversation history');
SELECT extensions.is((SELECT count(*) FROM public.message_receipt_signals),1::bigint,'recipient sees only its own invalidation signal');
SELECT extensions.is((SELECT count(*) FROM public.message_receipts WHERE message_id='b8400000-0000-4000-8000-000000000001'),1::bigint,'recipient sees only own receipt');
SELECT extensions.ok((SELECT delivered_at IS NOT NULL AND read_at IS NULL FROM public.message_receipts),'delivery does not imply read');
SELECT set_config('horus_test.receipt_delivery',(SELECT delivered_at::text FROM public.message_receipts),true);
SELECT set_config('horus_test.receipt_signal',(SELECT revision::text FROM public.message_receipt_signals WHERE conversation_id='b8300000-0000-4000-8000-000000000001'),true);
SELECT public.acknowledge_chat_messages('b8300000-0000-4000-8000-000000000001',jsonb_build_array(jsonb_build_object('id','b8400000-0000-4000-8000-000000000001','created_at',now())),false);
SELECT extensions.is((SELECT delivered_at::text FROM public.message_receipts),current_setting('horus_test.receipt_delivery'),'retries retain first actual delivery timestamp');
SELECT extensions.is((SELECT revision::text FROM public.message_receipt_signals WHERE conversation_id='b8300000-0000-4000-8000-000000000001'),current_setting('horus_test.receipt_signal'),'no-op retries do not cause Realtime refresh loops');
SELECT extensions.throws_ok($q$SELECT public.chat_message_receipt_info('b8400000-0000-4000-8000-000000000001',now())$q$,'42501',NULL,'recipient cannot enumerate other recipients timestamps');
SELECT public.acknowledge_chat_messages('b8300000-0000-4000-8000-000000000001',jsonb_build_array(jsonb_build_object('id','b8400000-0000-4000-8000-000000000001','created_at',now())),true);
SELECT extensions.ok((SELECT read_at>=delivered_at FROM public.message_receipts),'read is server timestamped and never precedes delivery');
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000001',true);
SELECT extensions.is(public.chat_message_details('b8400000-0000-4000-8000-000000000001',now())->>'delivery_status','sent','one recipient read cannot claim all group recipients received');
SELECT extensions.is(jsonb_array_length(public.chat_message_receipt_info('b8400000-0000-4000-8000-000000000001',now())->'recipients'),2,'sender sees per-recipient group information');
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000005',true);
SELECT public.acknowledge_chat_messages('b8300000-0000-4000-8000-000000000001',jsonb_build_array(jsonb_build_object('id','b8400000-0000-4000-8000-000000000001','created_at',now())),false);
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000001',true);
SELECT extensions.is(public.chat_message_details('b8400000-0000-4000-8000-000000000001',now())->>'delivery_status','delivered','all recipients actually acknowledged delivery');
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000005',true);
SELECT public.acknowledge_chat_messages('b8300000-0000-4000-8000-000000000001',jsonb_build_array(jsonb_build_object('id','b8400000-0000-4000-8000-000000000001','created_at',now())),true);
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000001',true);
SELECT extensions.is(public.chat_message_details('b8400000-0000-4000-8000-000000000001',now())->>'delivery_status','read','all recipients actually acknowledged reading');
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000003',true);
SELECT extensions.is((SELECT count(*) FROM public.message_receipts WHERE message_id='b8400000-0000-4000-8000-000000000001'),0::bigint,'unrelated professor sees no receipts');
SELECT extensions.throws_ok($q$SELECT public.acknowledge_chat_messages('b8300000-0000-4000-8000-000000000001','[]'::jsonb,false)$q$,'42501',NULL,'nonmember acknowledgement denied');
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000006',true);
SELECT extensions.throws_ok($q$SELECT public.chat_message_receipt_info('b8400000-0000-4000-8000-000000000001',now())$q$,'42501',NULL,'external role receipt access denied');
RESET ROLE;
UPDATE public.messages SET receipts_tracked=false WHERE id='b8400000-0000-4000-8000-000000000001';
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000001',true);
SELECT extensions.is(public.chat_message_receipt_info('b8400000-0000-4000-8000-000000000001',now())->>'tracked','false','legacy history is explicitly distinguishable from tracked messages');
SELECT * FROM extensions.finish();
ROLLBACK;
