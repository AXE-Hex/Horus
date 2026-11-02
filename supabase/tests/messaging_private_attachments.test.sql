BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.no_plan();
SELECT extensions.ok(EXISTS (
 SELECT 1 FROM pg_publication p JOIN pg_publication_rel r ON r.prpubid=p.oid
 WHERE p.pubname='supabase_realtime' AND r.prrelid='public.conversations'::regclass),
 'conversation changes remain in the existing Realtime publication');

INSERT INTO public.colleges(id,code,name_en,name_ar) VALUES
 ('bb100000-0000-4000-8000-000000000001','MEDIA-A','Messaging College A','Messaging College A'),
 ('bb100000-0000-4000-8000-000000000002','MEDIA-B','Messaging College B','Messaging College B');
INSERT INTO public.departments(id,college_id,code,name_en,name_ar) VALUES
 ('bb200000-0000-4000-8000-000000000001','bb100000-0000-4000-8000-000000000001','MEDIA-D1','Department One','Department One'),
 ('bb200000-0000-4000-8000-000000000002','bb100000-0000-4000-8000-000000000001','MEDIA-D2','Department Two','Department Two');
INSERT INTO auth.users(id,aud,role,email,raw_user_meta_data)
 SELECT ('bb000000-0000-4000-8000-'||lpad(i::text,12,'0'))::uuid,
 'authenticated','authenticated','college-message-'||i||'@example.invalid','{"full_name":"Message Fixture"}'::jsonb
 FROM generate_series(1,8) i;
UPDATE public.profiles SET college_id='bb100000-0000-4000-8000-000000000001',
 department_id='bb200000-0000-4000-8000-000000000001'
 WHERE id::text LIKE 'bb000000-%';
UPDATE public.profiles SET department_id='bb200000-0000-4000-8000-000000000002'
 WHERE id IN ('bb000000-0000-4000-8000-000000000002','bb000000-0000-4000-8000-000000000004');
UPDATE public.profiles SET full_name='Bilingual Peer',full_name_ar='طالب تجريبي'
 WHERE id='bb000000-0000-4000-8000-000000000002';
UPDATE public.profiles SET college_id='bb100000-0000-4000-8000-000000000002',department_id=NULL
 WHERE id='bb000000-0000-4000-8000-000000000005';
UPDATE public.profiles SET is_active=false WHERE id='bb000000-0000-4000-8000-000000000007';
DELETE FROM public.user_roles WHERE user_id::text LIKE 'bb000000-%';
INSERT INTO public.user_roles(user_id,role_id,granted_at,expires_at)
 SELECT v.id::uuid,r.id,now()-interval '2 days',CASE WHEN v.n=8 THEN now()-interval '1 day' END
 FROM (VALUES
 (1,'bb000000-0000-4000-8000-000000000001','regular_student'),
 (2,'bb000000-0000-4000-8000-000000000002','regular_student'),
 (3,'bb000000-0000-4000-8000-000000000003','professor'),
 (4,'bb000000-0000-4000-8000-000000000004','teaching_assistant'),
 (5,'bb000000-0000-4000-8000-000000000005','regular_student'),
 (6,'bb000000-0000-4000-8000-000000000006','guest'),
 (7,'bb000000-0000-4000-8000-000000000007','regular_student'),
 (8,'bb000000-0000-4000-8000-000000000008','professor')) v(n,id,role_code)
 JOIN public.role_definitions r ON r.code=v.role_code;
INSERT INTO public.conversations(id,created_by,title,is_group)
 VALUES ('bb300000-0000-4000-8000-000000000001','bb000000-0000-4000-8000-000000000001','Existing authorized group',true);
INSERT INTO public.conversation_members(conversation_id,user_id)
 VALUES ('bb300000-0000-4000-8000-000000000001','bb000000-0000-4000-8000-000000000001'),
 ('bb300000-0000-4000-8000-000000000001','bb000000-0000-4000-8000-000000000005');

INSERT INTO public.conversation_members(conversation_id,user_id) VALUES
 ('bb300000-0000-4000-8000-000000000001','bb000000-0000-4000-8000-000000000002');

INSERT INTO auth.sessions(id,user_id) SELECT ('bb990000-0000-4000-8000-'||lpad(i::text,12,'0'))::uuid, ('bb000000-0000-4000-8000-'||lpad(i::text,12,'0'))::uuid FROM generate_series(1,8)i;
INSERT INTO auth.sessions(id,user_id) VALUES ('bb990000-0000-4000-8000-000000000099','bb000000-0000-4000-8000-000000000001');
SELECT extensions.ok(NOT has_table_privilege('authenticated','private.chat_attachments','SELECT'),'attachment metadata private by default');
SELECT extensions.ok(NOT has_function_privilege('authenticated','public.verify_chat_attachment(uuid,text,bigint,text,integer)','EXECUTE'),'only trusted processor can validate bytes');
SELECT extensions.ok(NOT has_function_privilege('anon','public.begin_chat_attachment(uuid,uuid,text,text,bigint,uuid)','EXECUTE'),'anonymous upload denied');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','bb000000-0000-4000-8000-000000000001',true);
SELECT set_config('request.jwt.claims','{"sub":"bb000000-0000-4000-8000-000000000001","session_id":"bb990000-0000-4000-8000-000000000001"}',true);
SELECT extensions.lives_ok($$SELECT public.begin_chat_attachment('bb970000-0000-4000-8000-000000000001','bb300000-0000-4000-8000-000000000001','report.pdf','application/pdf',100,'bb000000-0000-4000-8000-000000000001')$$,'member reserves own upload');
SELECT extensions.lives_ok($$SELECT public.begin_chat_attachment('bb970000-0000-4000-8000-000000000001','bb300000-0000-4000-8000-000000000001','report.pdf','application/pdf',100,'bb000000-0000-4000-8000-000000000001')$$,'reservation is idempotent');
SELECT extensions.throws_ok($$SELECT public.begin_chat_attachment('bb970000-0000-4000-8000-000000000001','bb300000-0000-4000-8000-000000000001','different.pdf','application/pdf',100,'bb000000-0000-4000-8000-000000000001')$$,'42501',NULL,'reservation cannot change payload');
SELECT extensions.throws_ok($$SELECT public.begin_chat_attachment('bb970000-0000-4000-8000-000000000002','bb300000-0000-4000-8000-000000000001','oversize.pdf','application/pdf',26214401,'bb000000-0000-4000-8000-000000000001')$$,'23514',NULL,'server rejects oversized attachment');
SELECT extensions.throws_ok($$SELECT public.begin_chat_attachment('bb970000-0000-4000-8000-000000000002','bb300000-0000-4000-8000-000000000001','../bad.pdf','application/pdf',100,'bb000000-0000-4000-8000-000000000001')$$,'23514',NULL,'server rejects unsafe filename');
SELECT extensions.throws_ok($$SELECT public.begin_chat_attachment('bb970000-0000-4000-8000-000000000002','bb300000-0000-4000-8000-000000000001','script.html','text/html',100,'bb000000-0000-4000-8000-000000000001')$$,'23514',NULL,'active HTML content forbidden');
SELECT extensions.throws_ok($$SELECT public.send_chat_media_message_once('bb960000-0000-4000-8000-000000000001','bb300000-0000-4000-8000-000000000001','Attachment','bb000000-0000-4000-8000-000000000001',ARRAY['bb970000-0000-4000-8000-000000000001']::uuid[])$$,'42501',NULL,'unverified attachment cannot be sent');
SELECT extensions.ok(public.can_upload_chat_attachment('bb300000-0000-4000-8000-000000000001/bb000000-0000-4000-8000-000000000001/bb970000-0000-4000-8000-000000000001'),'reserved scoped path upload allowed');
SELECT extensions.ok(NOT public.can_upload_chat_attachment('bb300000-0000-4000-8000-000000000001/bb000000-0000-4000-8000-000000000002/bb970000-0000-4000-8000-000000000001'),'spoofed upload owner path denied');
SELECT extensions.throws_ok($$SELECT public.chat_attachment_access('bb970000-0000-4000-8000-000000000001')$$,'42501',NULL,'quarantine is not downloadable before validation');
RESET ROLE;
SELECT public.verify_chat_attachment('bb970000-0000-4000-8000-000000000001',repeat('a',64),100,'application/pdf');
SET LOCAL ROLE authenticated;
SELECT extensions.lives_ok($$SELECT public.chat_attachment_access('bb970000-0000-4000-8000-000000000001')$$,'owner may preview verified attachment');
CREATE TEMP TABLE media_first ON COMMIT DROP AS SELECT public.send_chat_media_message_once('bb960000-0000-4000-8000-000000000001','bb300000-0000-4000-8000-000000000001','Attachment','bb000000-0000-4000-8000-000000000001',ARRAY['bb970000-0000-4000-8000-000000000001']::uuid[]) AS message;
SELECT extensions.is((public.send_chat_media_message_once('bb960000-0000-4000-8000-000000000001','bb300000-0000-4000-8000-000000000001','Attachment','bb000000-0000-4000-8000-000000000001',ARRAY['bb970000-0000-4000-8000-000000000001']::uuid[])->>'id'),(SELECT message->>'id' FROM media_first),'retry returns exactly the original media message');
SELECT extensions.throws_ok($$SELECT public.send_chat_media_message_once('bb960000-0000-4000-8000-000000000001','bb300000-0000-4000-8000-000000000001','Changed','bb000000-0000-4000-8000-000000000001',ARRAY['bb970000-0000-4000-8000-000000000001']::uuid[])$$,'22023',NULL,'media retry payload immutable');
SELECT extensions.throws_ok($$SELECT public.cancel_chat_attachment('bb970000-0000-4000-8000-000000000001')$$,'42501',NULL,'linked attachment cannot be cancelled outside message workflow');
SELECT extensions.throws_ok($$SELECT public.forward_chat_message((SELECT (message->>'id')::uuid FROM media_first),(SELECT (message->>'created_at')::timestamptz FROM media_first),'bb300000-0000-4000-8000-000000000001')$$,'0A000',NULL,'legacy forward cannot silently drop private attachments or reuse source media');
SELECT set_config('request.jwt.claim.sub','bb000000-0000-4000-8000-000000000002',true);
SELECT set_config('request.jwt.claims','{"sub":"bb000000-0000-4000-8000-000000000002","session_id":"bb990000-0000-4000-8000-000000000002"}',true);
SELECT extensions.lives_ok($$SELECT public.chat_attachment_access('bb970000-0000-4000-8000-000000000001')$$,'authorized recipient can request download access');
SELECT set_config('request.jwt.claims','{"sub":"bb000000-0000-4000-8000-000000000002"}',true);
SELECT extensions.throws_ok($$SELECT public.get_chat_message_attachments((SELECT (message->>'id')::uuid FROM media_first),(SELECT (message->>'created_at')::timestamptz FROM media_first))$$,'42501',NULL,'single-message attachment metadata rejects a JWT without a live session');
SELECT set_config('request.jwt.claims','{"sub":"bb000000-0000-4000-8000-000000000002","session_id":"bb990000-0000-4000-8000-000000000002"}',true);

SELECT extensions.is(jsonb_array_length(public.get_chat_attachment_batch(ARRAY[(SELECT (message->>'id')::uuid FROM media_first)])),1,'recipient batch returns linked media');
SELECT extensions.ok(NOT (public.get_chat_attachment_batch(ARRAY[(SELECT (message->>'id')::uuid FROM media_first)])->0 ?| ARRAY['object_path','owner_id','sha256']),'batch excludes storage paths and private verification metadata');
SELECT extensions.throws_ok($$SELECT public.get_chat_attachment_batch(array_fill(gen_random_uuid(),ARRAY[101]))$$,'22023',NULL,'batch page is bounded');

SELECT set_config('request.jwt.claim.sub','bb000000-0000-4000-8000-000000000003',true);
SELECT set_config('request.jwt.claims','{"sub":"bb000000-0000-4000-8000-000000000003","session_id":"bb990000-0000-4000-8000-000000000003"}',true);
SELECT extensions.throws_ok($$SELECT public.chat_attachment_access('bb970000-0000-4000-8000-000000000001')$$,'42501',NULL,'unrelated staff cannot access media');
SELECT extensions.is(public.get_chat_attachment_batch(ARRAY[(SELECT (message->>'id')::uuid FROM media_first)]),'[]'::jsonb,'unrelated staff batch cannot enumerate attachments');
RESET ROLE;
DELETE FROM public.conversation_members WHERE conversation_id='bb300000-0000-4000-8000-000000000001' AND user_id='bb000000-0000-4000-8000-000000000002';
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','bb000000-0000-4000-8000-000000000002',true);
SELECT set_config('request.jwt.claims','{"sub":"bb000000-0000-4000-8000-000000000002","session_id":"bb990000-0000-4000-8000-000000000002"}',true);
SELECT extensions.throws_ok($$SELECT public.chat_attachment_access('bb970000-0000-4000-8000-000000000001')$$,'42501',NULL,'membership revocation immediately denies fresh downloads');

RESET ROLE;
SELECT extensions.ok(NOT has_function_privilege('authenticated','public.chat_attachment_cleanup_candidates(integer)','EXECUTE'),'clients cannot claim cleanup candidates');
SELECT extensions.ok(NOT has_table_privilege('authenticated','private.chat_media_orphans','SELECT'),'orphan metadata is private');
SELECT extensions.is((SELECT retained_message_id FROM private.chat_attachments WHERE id='bb970000-0000-4000-8000-000000000001'),(SELECT (message->>'id')::uuid FROM media_first),'original message identity retained when linking');
INSERT INTO private.message_reports(operation_id,reporter_id,conversation_id,message_id,message_created_at,reported_sender_id,reason,content_snapshot,legal_hold)
 SELECT gen_random_uuid(),'bb000000-0000-4000-8000-000000000002','bb300000-0000-4000-8000-000000000001',(message->>'id')::uuid,(message->>'created_at')::timestamptz,'bb000000-0000-4000-8000-000000000001','privacy','Synthetic report',true FROM media_first;
DELETE FROM public.messages WHERE id=(SELECT (message->>'id')::uuid FROM media_first);
SELECT extensions.ok((SELECT message_id IS NULL AND retained_message_id IS NOT NULL FROM private.chat_attachments WHERE id='bb970000-0000-4000-8000-000000000001'),'message deletion preserves retention identity');
DELETE FROM private.chat_attachments WHERE id='bb970000-0000-4000-8000-000000000001';
UPDATE private.chat_media_orphans SET orphaned_at=now()-interval '2 days' WHERE id='bb970000-0000-4000-8000-000000000001';
SELECT extensions.ok(EXISTS(SELECT 1 FROM private.chat_media_orphans WHERE id='bb970000-0000-4000-8000-000000000001'),'metadata deletion queues storage cleanup');
SELECT extensions.ok(NOT public.chat_attachment_cleanup_candidates(100) @> '[{"id":"bb970000-0000-4000-8000-000000000001"}]'::jsonb,'legal hold prevents cleanup claim');
UPDATE private.message_reports SET legal_hold=false,closed_at=now()-interval '179 days' WHERE message_id=(SELECT (message->>'id')::uuid FROM media_first);
SELECT extensions.ok(NOT public.chat_attachment_cleanup_candidates(100) @> '[{"id":"bb970000-0000-4000-8000-000000000001"}]'::jsonb,'closed reports retain evidence for 180 days');
UPDATE private.message_reports SET closed_at=now()-interval '181 days' WHERE message_id=(SELECT (message->>'id')::uuid FROM media_first);
SELECT extensions.ok(public.chat_attachment_cleanup_candidates(100) @> '[{"id":"bb970000-0000-4000-8000-000000000001"}]'::jsonb,'expired report retention permits orphan claim');
SELECT public.expire_chat_attachment('bb970000-0000-4000-8000-000000000001');
SELECT extensions.ok(NOT EXISTS(SELECT 1 FROM private.chat_media_orphans WHERE id='bb970000-0000-4000-8000-000000000001'),'cleanup acknowledgement removes claimed orphan metadata');

SELECT * FROM extensions.finish();
ROLLBACK;
