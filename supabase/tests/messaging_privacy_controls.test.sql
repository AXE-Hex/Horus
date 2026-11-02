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

INSERT INTO public.conversations(id,created_by,is_group) VALUES('b8300000-0000-4000-8000-000000000002','b8000000-0000-4000-8000-000000000001',false);
INSERT INTO public.conversation_members(conversation_id,user_id) VALUES
 ('b8300000-0000-4000-8000-000000000002','b8000000-0000-4000-8000-000000000001'),
 ('b8300000-0000-4000-8000-000000000002','b8000000-0000-4000-8000-000000000002');
INSERT INTO public.messages(id,conversation_id,sender_id,content,created_at) VALUES
 ('b8400000-0000-4000-8000-000000000001','b8300000-0000-4000-8000-000000000002','b8000000-0000-4000-8000-000000000002','Reported fixture',now());
SELECT extensions.ok(NOT has_table_privilege('authenticated','private.message_reports','SELECT'),'no academic role can select report evidence');
SELECT extensions.ok(NOT has_table_privilege('authenticated','private.message_report_audit','SELECT'),'report audit is restricted');
SELECT extensions.ok(NOT has_function_privilege('authenticated','private.purge_closed_chat_reports()','EXECUTE'),'clients cannot purge reports');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000001',true);
SELECT set_config('horus_test.report_id',public.submit_chat_message_report('b8400000-0000-4000-8000-000000000001',now(),'privacy','Fixture explanation','b8500000-0000-4000-8000-000000000001')::text,true);
SELECT extensions.is(public.submit_chat_message_report('b8400000-0000-4000-8000-000000000001',now(),'privacy','Fixture explanation','b8500000-0000-4000-8000-000000000001')::text,current_setting('horus_test.report_id'),'retried report returns same receipt');
SELECT extensions.throws_ok($q$SELECT public.submit_chat_message_report('b8400000-0000-4000-8000-000000000001',now(),'invented','',gen_random_uuid())$q$,'22023',NULL,'invalid reason rejected');
SELECT public.set_chat_contact_block('b8000000-0000-4000-8000-000000000002',true);
SELECT extensions.ok(public.chat_contact_is_blocked('b8000000-0000-4000-8000-000000000002'),'actor may read own blocked preference');
SELECT extensions.ok(NOT public.can_message_college_member('b8000000-0000-4000-8000-000000000002'),'blocked contact excluded from new discovery');
SELECT extensions.throws_ok($q$INSERT INTO public.messages(conversation_id,sender_id,content) VALUES('b8300000-0000-4000-8000-000000000002',auth.uid(),'Blocked outgoing')$q$,'42501',NULL,'blocker cannot send a new direct message');
SELECT extensions.is((SELECT count(*) FROM public.messages WHERE conversation_id='b8300000-0000-4000-8000-000000000002'),1::bigint,'blocking preserves existing history');
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000002',true);
SELECT extensions.ok(NOT public.chat_contact_is_blocked('b8000000-0000-4000-8000-000000000001'),'peer cannot read who blocked them');
SELECT extensions.throws_ok($q$INSERT INTO public.messages(conversation_id,sender_id,content) VALUES('b8300000-0000-4000-8000-000000000002',auth.uid(),'Blocked incoming')$q$,'42501',NULL,'blocked peer cannot send through raw table API');
SELECT extensions.throws_ok($q$SELECT public.forward_chat_message('b8400000-0000-4000-8000-000000000001',now(),'b8300000-0000-4000-8000-000000000002')$q$,'42501',NULL,'forwarding cannot bypass a contact block');
SELECT public.set_chat_contact_block('b8000000-0000-4000-8000-000000000001',false);
SELECT extensions.ok(NOT public.can_message_college_member('b8000000-0000-4000-8000-000000000001'),'peer cannot remove another users block');
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000001',true);
SELECT public.set_chat_contact_block('b8000000-0000-4000-8000-000000000002',false);
SELECT extensions.lives_ok($q$INSERT INTO public.messages(conversation_id,sender_id,content) VALUES('b8300000-0000-4000-8000-000000000002',auth.uid(),'Unblocked outgoing')$q$,'own unblock restores allowed direct sending');
SELECT set_config('request.jwt.claim.sub','b8000000-0000-4000-8000-000000000003',true);
SELECT extensions.throws_ok($q$SELECT public.submit_chat_message_report('b8400000-0000-4000-8000-000000000001',now(),'privacy','',gen_random_uuid())$q$,'42501',NULL,'outsider cannot report or capture private evidence');
RESET ROLE;
SELECT extensions.is((SELECT count(*) FROM private.message_reports),1::bigint,'one relevant message snapshot only');
SELECT extensions.is((SELECT count(*) FROM private.message_report_audit),1::bigint,'report retry does not duplicate audit events');
UPDATE private.message_reports SET closed_at=now()-interval '181 days',legal_hold=true;
SELECT extensions.is(private.purge_closed_chat_reports(),0::bigint,'legal hold prevents retention purge');
UPDATE private.message_reports SET legal_hold=false,closed_at=now()-interval '179 days';
SELECT extensions.is(private.purge_closed_chat_reports(),0::bigint,'closed reports retained for full 180 days');
UPDATE private.message_reports SET closed_at=now()-interval '181 days';
SELECT extensions.is(private.purge_closed_chat_reports(),1::bigint,'closed reports beyond 180 days are purged');
SELECT extensions.is((SELECT count(*) FROM private.message_report_audit),0::bigint,'expired evidence audit is removed with retained report');
SELECT * FROM extensions.finish();
ROLLBACK;
