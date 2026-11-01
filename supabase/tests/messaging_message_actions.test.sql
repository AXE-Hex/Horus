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

INSERT INTO public.messages(id,conversation_id,sender_id,content,created_at) VALUES
 ('b8400000-0000-4000-8000-000000000001','b8300000-0000-4000-8000-000000000001','b8000000-0000-4000-8000-000000000001','Original بحث message',now()),
 ('b8400000-0000-4000-8000-000000000002','b8300000-0000-4000-8000-000000000001','b8000000-0000-4000-8000-000000000005','Peer message',now()),
 ('b8400000-0000-4000-8000-000000000003','b8300000-0000-4000-8000-000000000001','b8000000-0000-4000-8000-000000000001','Old message',now()-interval '49 hours');
SELECT extensions.ok(NOT has_function_privilege('anon','public.chat_message_details(uuid,timestamptz)','EXECUTE'),'anonymous details denied');
SELECT extensions.ok(NOT has_function_privilege('authenticated','private.require_accessible_message(uuid,timestamptz)','EXECUTE'),'private helper not an API');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000001',true);
SELECT extensions.is((SELECT count(*) FROM public.search_chat_messages('b8300000-0000-4000-8000-000000000001','بحث')),1::bigint,'Arabic search uses persisted scoped content');
SELECT extensions.is((SELECT count(*) FROM public.search_chat_messages('b8300000-0000-4000-8000-000000000001','ORIGINAL')),1::bigint,'English search is case insensitive');
SELECT extensions.throws_ok($q$SELECT * FROM public.search_chat_messages('b8300000-0000-4000-8000-000000000001','message',0,101)$q$,'22023',NULL,'search page is bounded');
SELECT extensions.lives_ok($q$SELECT public.edit_chat_message('b8400000-0000-4000-8000-000000000001',now(),'Edited body','Original بحث message')$q$,'own edit persists');
SELECT extensions.ok((SELECT is_edited FROM public.messages WHERE id='b8400000-0000-4000-8000-000000000001'),'edited marker is server generated');
SELECT extensions.throws_ok($q$SELECT public.edit_chat_message('b8400000-0000-4000-8000-000000000001',now(),'Lost update','Original بحث message')$q$,'40001',NULL,'stale edit cannot overwrite concurrent content');
SELECT extensions.throws_ok($q$SELECT public.edit_chat_message('b8400000-0000-4000-8000-000000000002',now(),'Tampered','Peer message')$q$,'42501',NULL,'peer edit denied');
SELECT extensions.lives_ok($q$SELECT public.react_to_chat_message('b8400000-0000-4000-8000-000000000002',now(),'👍')$q$,'reaction persists');
SELECT extensions.lives_ok($q$SELECT public.react_to_chat_message('b8400000-0000-4000-8000-000000000002',now(),'❤️')$q$,'reaction replacement persists');
SELECT extensions.is((SELECT count(*) FROM public.message_reactions WHERE message_id='b8400000-0000-4000-8000-000000000002'),1::bigint,'replacement leaves one actor reaction');
SELECT extensions.throws_ok($q$SELECT public.react_to_chat_message('b8400000-0000-4000-8000-000000000002',now(),'unbounded')$q$,'22023',NULL,'invalid reaction rejected');
SELECT public.star_chat_message('b8400000-0000-4000-8000-000000000002',now(),true);
SELECT extensions.is(public.chat_message_details('b8400000-0000-4000-8000-000000000002',now())->>'starred','true','star read from authenticated database state');
SELECT extensions.throws_ok($q$SELECT public.delete_chat_message('b8400000-0000-4000-8000-000000000002',now(),true)$q$,'42501',NULL,'peer global delete denied');
SELECT extensions.throws_ok($q$SELECT public.delete_chat_message('b8400000-0000-4000-8000-000000000003',now()-interval '49 hours',true)$q$,'42501',NULL,'48 hour deadline enforced by RPC');
SELECT extensions.throws_ok($q$UPDATE public.messages SET deleted_at=now() WHERE id='b8400000-0000-4000-8000-000000000003'$q$,'42501',NULL,'legacy update cannot bypass deletion window');
SELECT extensions.throws_ok($q$DELETE FROM public.messages WHERE id='b8400000-0000-4000-8000-000000000003'$q$,'42501',NULL,'legacy hard delete cannot bypass deletion window');
SELECT extensions.lives_ok($q$INSERT INTO public.messages(conversation_id,sender_id,content,reply_to_id) VALUES('b8300000-0000-4000-8000-000000000001',auth.uid(),'Reply','b8400000-0000-4000-8000-000000000002')$q$,'reply to visible same-conversation parent allowed');

SELECT public.pin_chat_message('b8400000-0000-4000-8000-000000000001',now(),true);
SELECT extensions.is(public.chat_message_details('b8400000-0000-4000-8000-000000000001',now())->>'pinned','true','group creator pins existing message');
SELECT extensions.is((SELECT count(*) FROM public.chat_message_details_batch('b8300000-0000-4000-8000-000000000001',ARRAY['b8400000-0000-4000-8000-000000000001'::uuid])),1::bigint,'bounded batch exposes authorized metadata');
SELECT extensions.lives_ok($q$SELECT public.forward_chat_message('b8400000-0000-4000-8000-000000000001',now(),'b8300000-0000-4000-8000-000000000001')$q$,'member forwards permitted text');
SELECT extensions.is((SELECT count(*) FROM public.messages WHERE is_forwarded AND content='Edited body'),1::bigint,'forwarded copy is persisted and marked');
SELECT extensions.throws_ok($q$SELECT public.forward_chat_message('b8400000-0000-4000-8000-000000000001',now(),'b8300000-0000-4000-8000-000000000099')$q$,'42501',NULL,'forward to unauthorized destination denied');
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000005',true);
SELECT extensions.throws_ok($q$SELECT public.pin_chat_message('b8400000-0000-4000-8000-000000000001',now(),false)$q$,'42501',NULL,'ordinary group participant cannot unpin');
RESET ROLE;
UPDATE public.conversation_members SET is_admin=true WHERE conversation_id='b8300000-0000-4000-8000-000000000001' AND user_id='b8000000-0000-4000-8000-000000000005';
SET LOCAL ROLE authenticated;
SELECT extensions.lives_ok($q$SELECT public.pin_chat_message('b8400000-0000-4000-8000-000000000001',now(),false)$q$,'verified group admin may unpin');
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000001',true);
SELECT public.delete_chat_message('b8400000-0000-4000-8000-000000000002',now(),false);
SELECT extensions.is((SELECT count(*) FROM public.messages WHERE id='b8400000-0000-4000-8000-000000000002'),0::bigint,'delete for me removes server history visibility');
SELECT extensions.is((SELECT count(*) FROM public.search_chat_messages('b8300000-0000-4000-8000-000000000001','Peer message')),0::bigint,'personal deletion also excludes search');
SELECT extensions.throws_ok($q$SELECT public.chat_message_details('b8400000-0000-4000-8000-000000000002',now())$q$,'42501',NULL,'hidden message details denied');
SELECT public.delete_chat_message('b8400000-0000-4000-8000-000000000001',now(),true);
SELECT extensions.is((SELECT count(*) FROM public.messages WHERE id='b8400000-0000-4000-8000-000000000001'),0::bigint,'own recent message removed for everyone');
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000005',true);
SELECT extensions.is((SELECT count(*) FROM public.messages WHERE id='b8400000-0000-4000-8000-000000000002'),1::bigint,'delete for me preserves peer history');
SELECT extensions.is((SELECT count(*) FROM public.message_personal_state),0::bigint,'peer cannot enumerate private stars or hidden state');
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000003',true);
SELECT extensions.throws_ok($q$SELECT public.chat_message_details('b8400000-0000-4000-8000-000000000002',now())$q$,'42501',NULL,'nonmember metadata denied');
SELECT extensions.throws_ok($q$SELECT * FROM public.search_chat_messages('b8300000-0000-4000-8000-000000000001','message')$q$,'42501',NULL,'nonmember search denied');
SELECT extensions.throws_ok($q$SELECT public.star_chat_message('b8400000-0000-4000-8000-000000000002',now(),true)$q$,'42501',NULL,'nonmember star denied');
SELECT extensions.throws_ok($q$SELECT public.react_to_chat_message('b8400000-0000-4000-8000-000000000002',now(),'👍')$q$,'42501',NULL,'nonmember reaction denied');
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000006',true);
SELECT extensions.throws_ok($q$SELECT * FROM public.search_chat_messages('b8300000-0000-4000-8000-000000000001','message')$q$,'42501',NULL,'external role remains denied');
SELECT * FROM extensions.finish();
ROLLBACK;
