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
SELECT extensions.ok(NOT has_function_privilege('anon','public.open_college_direct_conversation(uuid)','EXECUTE'),'anonymous cannot create conversations');
SELECT extensions.ok(NOT has_function_privilege('anon','public.search_college_message_people(text,uuid,text,integer,integer)','EXECUTE'),'anonymous cannot search college directory');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000001',true);
SELECT extensions.is((SELECT count(*) FROM public.search_college_message_people()),3::bigint,'directory includes only eligible same-college peers');
SELECT extensions.is((SELECT count(*) FROM public.search_college_message_people('Peer')),1::bigint,'English search');
SELECT extensions.is((SELECT count(*) FROM public.search_college_message_people('طالب')),1::bigint,'Arabic search');
SELECT extensions.is((SELECT count(*) FROM public.search_college_message_people(p_role=>'professor')),1::bigint,'role filter');
SELECT extensions.is((SELECT count(*) FROM public.search_college_message_people(p_department_id=>'b8200000-0000-4000-8000-000000000002')),2::bigint,'department filter');
SELECT extensions.is((SELECT count(*) FROM public.search_college_message_people(p_offset=>1,p_limit=>1)),1::bigint,'bounded pagination');
SELECT extensions.throws_ok($sql$SELECT * FROM public.search_college_message_people(p_limit=>101)$sql$,'22023',NULL,'reject oversized pages');
SELECT set_config('horus_test.direct_id',public.open_college_direct_conversation('b8000000-0000-4000-8000-000000000002')::text,true);
SELECT extensions.is(public.open_college_direct_conversation('b8000000-0000-4000-8000-000000000002')::text,current_setting('horus_test.direct_id'),'repeat open reuses exact pair');
SELECT extensions.is((SELECT count(*) FROM public.conversation_members WHERE conversation_id=current_setting('horus_test.direct_id')::uuid),2::bigint,'atomic pair has both memberships');
SELECT extensions.throws_ok($sql$SELECT public.open_college_direct_conversation('b8000000-0000-4000-8000-000000000005')$sql$,'42501',NULL,'cross-college creation denied');
SELECT extensions.throws_ok($sql$SELECT public.open_college_direct_conversation('b8000000-0000-4000-8000-000000000006')$sql$,'42501',NULL,'guest peer denied');
SELECT extensions.throws_ok($sql$SELECT public.open_college_direct_conversation('b8000000-0000-4000-8000-000000000007')$sql$,'42501',NULL,'inactive peer denied');
SELECT extensions.throws_ok($sql$SELECT public.open_college_direct_conversation('b8000000-0000-4000-8000-000000000008')$sql$,'42501',NULL,'expired peer denied');
SELECT extensions.throws_ok($sql$SELECT public.open_college_direct_conversation('b8000000-0000-4000-8000-000000000001')$sql$,'42501',NULL,'self conversation denied');
SELECT extensions.throws_ok($sql$INSERT INTO public.conversation_members(conversation_id,user_id) VALUES(current_setting('horus_test.direct_id')::uuid,'b8000000-0000-4000-8000-000000000005')$sql$,'42501',NULL,'direct membership write cannot bypass college boundary');
INSERT INTO public.messages(conversation_id,sender_id,content) VALUES(current_setting('horus_test.direct_id')::uuid,'b8000000-0000-4000-8000-000000000001','Persistent message with emoji 🎓');
SELECT extensions.is((SELECT last_message FROM public.conversations WHERE id=current_setting('horus_test.direct_id')::uuid),
 'Persistent message with emoji 🎓','committed message updates the conversation preview');
SELECT extensions.ok((SELECT last_message_at IS NOT NULL FROM public.conversations WHERE id=current_setting('horus_test.direct_id')::uuid),
 'conversation preview records the actual message timestamp');
-- Older persisted history makes a client-clock acknowledgement detectable.
RESET ROLE;
UPDATE public.messages SET content=content,created_at=now()-interval '1 minute'
WHERE conversation_id=current_setting('horus_test.direct_id')::uuid;
UPDATE public.conversation_members SET last_read_at=now()-interval '2 minutes'
WHERE conversation_id=current_setting('horus_test.direct_id')::uuid;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000002',true);
SELECT extensions.is(public.open_college_direct_conversation('b8000000-0000-4000-8000-000000000001')::text,current_setting('horus_test.direct_id'),'reversed pair reuses same conversation');
SELECT extensions.is((SELECT count(*) FROM public.messages WHERE conversation_id=current_setting('horus_test.direct_id')::uuid AND content='Persistent message with emoji 🎓'),1::bigint,'peer reads persisted message under actual RLS');
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000003',true);
SELECT extensions.is((SELECT count(*) FROM public.messages WHERE conversation_id=current_setting('horus_test.direct_id')::uuid),0::bigint,'unrelated professor cannot read private history');
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000004',true);
SELECT extensions.lives_ok($sql$SELECT public.open_college_direct_conversation('b8000000-0000-4000-8000-000000000003')$sql$,'TA may message same-college professor');
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000005',true);
SELECT extensions.is((SELECT count(*) FROM public.conversations WHERE id='b8300000-0000-4000-8000-000000000001'),1::bigint,'existing authorized cross-college group remains readable');
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000006',true);
SELECT extensions.throws_ok($sql$SELECT * FROM public.search_college_message_people()$sql$,'42501',NULL,'guest cannot use discovery RPC');
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000002',true);
SELECT set_config('horus_test.seen_id',(SELECT id::text FROM public.messages WHERE conversation_id=current_setting('horus_test.direct_id')::uuid LIMIT 1),true);
SELECT set_config('horus_test.seen_time',(SELECT created_at::text FROM public.messages WHERE conversation_id=current_setting('horus_test.direct_id')::uuid LIMIT 1),true);
SELECT extensions.lives_ok($sql$SELECT public.mark_conversation_read(current_setting('horus_test.direct_id')::uuid,current_setting('horus_test.seen_id')::uuid,current_setting('horus_test.seen_time')::timestamptz)$sql$,
 'member acknowledges an actual displayed message');
SELECT extensions.is((SELECT last_read_at FROM public.conversation_members WHERE conversation_id=current_setting('horus_test.direct_id')::uuid AND user_id=auth.uid()),
 current_setting('horus_test.seen_time')::timestamptz,'receipt uses persisted message time rather than caller clock');
SELECT extensions.throws_ok($sql$SELECT public.mark_conversation_read(current_setting('horus_test.direct_id')::uuid,current_setting('horus_test.seen_id')::uuid,now()+interval '1 day')$sql$,
 '42501',NULL,'future timestamp cannot acknowledge an unseen message');
SELECT extensions.lives_ok($sql$UPDATE public.conversation_members SET last_read_at=now()+interval '1 day' WHERE conversation_id=current_setting('horus_test.direct_id')::uuid AND user_id=auth.uid()$sql$,
 'legacy acknowledgement request remains compatible');
SELECT extensions.is((SELECT last_read_at FROM public.conversation_members WHERE conversation_id=current_setting('horus_test.direct_id')::uuid AND user_id=auth.uid()),
 current_setting('horus_test.seen_time')::timestamptz,'legacy future clock cannot forge a cutoff beyond persisted messages');
SELECT extensions.lives_ok($sql$UPDATE public.conversation_members SET is_muted=true WHERE conversation_id=current_setting('horus_test.direct_id')::uuid AND user_id=auth.uid()$sql$,
 'own mute preference remains writable');
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000001',true);
SELECT extensions.throws_ok($sql$UPDATE public.conversations SET last_message='forged',last_message_at=now()+interval '1 day' WHERE id=current_setting('horus_test.direct_id')::uuid$sql$,
 '42501',NULL,'conversation creator cannot forge message preview or time');
RESET ROLE;
INSERT INTO public.messages(conversation_id,sender_id,content,created_at)
 VALUES(current_setting('horus_test.direct_id')::uuid,'b8000000-0000-4000-8000-000000000001','New unseen message',now()-interval '30 seconds');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000002',true);
SELECT public.mark_conversation_read(current_setting('horus_test.direct_id')::uuid,current_setting('horus_test.seen_id')::uuid,current_setting('horus_test.seen_time')::timestamptz);
SELECT extensions.ok((SELECT member.last_read_at<conversation.last_message_at FROM public.conversation_members member JOIN public.conversations conversation ON conversation.id=member.conversation_id WHERE conversation.id=current_setting('horus_test.direct_id')::uuid AND member.user_id=auth.uid()),
 'replaying an older receipt leaves newer messages unread');
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000003',true);
SELECT extensions.throws_ok($sql$SELECT public.mark_conversation_read(current_setting('horus_test.direct_id')::uuid,current_setting('horus_test.seen_id')::uuid,current_setting('horus_test.seen_time')::timestamptz)$sql$,
 '42501',NULL,'nonmember cannot acknowledge private history');
RESET ROLE;
UPDATE public.user_roles SET expires_at=now()-interval '1 second' WHERE user_id='b8000000-0000-4000-8000-000000000002';
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000002',true);
SELECT extensions.throws_ok($sql$SELECT public.mark_conversation_read(current_setting('horus_test.direct_id')::uuid,current_setting('horus_test.seen_id')::uuid,current_setting('horus_test.seen_time')::timestamptz)$sql$,
 '42501',NULL,'expired role cannot acknowledge conversation');
SELECT * FROM extensions.finish();
ROLLBACK;
