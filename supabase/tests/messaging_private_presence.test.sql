BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.no_plan();
SELECT extensions.ok(EXISTS (
 SELECT 1 FROM pg_publication p JOIN pg_publication_rel r ON r.prpubid=p.oid
 WHERE p.pubname='supabase_realtime' AND r.prrelid='public.conversations'::regclass),
 'conversation changes remain in the existing Realtime publication');

INSERT INTO public.colleges(id,code,name_en,name_ar) VALUES
 ('ba100000-0000-4000-8000-000000000001','PRESENCE-A','Messaging College A','Messaging College A'),
 ('ba100000-0000-4000-8000-000000000002','PRESENCE-B','Messaging College B','Messaging College B');
INSERT INTO public.departments(id,college_id,code,name_en,name_ar) VALUES
 ('ba200000-0000-4000-8000-000000000001','ba100000-0000-4000-8000-000000000001','PRESENCE-D1','Department One','Department One'),
 ('ba200000-0000-4000-8000-000000000002','ba100000-0000-4000-8000-000000000001','PRESENCE-D2','Department Two','Department Two');
INSERT INTO auth.users(id,aud,role,email,raw_user_meta_data)
 SELECT ('ba000000-0000-4000-8000-'||lpad(i::text,12,'0'))::uuid,
 'authenticated','authenticated','college-message-'||i||'@example.invalid','{"full_name":"Message Fixture"}'::jsonb
 FROM generate_series(1,8) i;
UPDATE public.profiles SET college_id='ba100000-0000-4000-8000-000000000001',
 department_id='ba200000-0000-4000-8000-000000000001'
 WHERE id::text LIKE 'ba000000-%';
UPDATE public.profiles SET department_id='ba200000-0000-4000-8000-000000000002'
 WHERE id IN ('ba000000-0000-4000-8000-000000000002','ba000000-0000-4000-8000-000000000004');
UPDATE public.profiles SET full_name='Bilingual Peer',full_name_ar='طالب تجريبي'
 WHERE id='ba000000-0000-4000-8000-000000000002';
UPDATE public.profiles SET college_id='ba100000-0000-4000-8000-000000000002',department_id=NULL
 WHERE id='ba000000-0000-4000-8000-000000000005';
UPDATE public.profiles SET is_active=false WHERE id='ba000000-0000-4000-8000-000000000007';
DELETE FROM public.user_roles WHERE user_id::text LIKE 'ba000000-%';
INSERT INTO public.user_roles(user_id,role_id,granted_at,expires_at)
 SELECT v.id::uuid,r.id,now()-interval '2 days',CASE WHEN v.n=8 THEN now()-interval '1 day' END
 FROM (VALUES
 (1,'ba000000-0000-4000-8000-000000000001','regular_student'),
 (2,'ba000000-0000-4000-8000-000000000002','regular_student'),
 (3,'ba000000-0000-4000-8000-000000000003','professor'),
 (4,'ba000000-0000-4000-8000-000000000004','teaching_assistant'),
 (5,'ba000000-0000-4000-8000-000000000005','regular_student'),
 (6,'ba000000-0000-4000-8000-000000000006','guest'),
 (7,'ba000000-0000-4000-8000-000000000007','regular_student'),
 (8,'ba000000-0000-4000-8000-000000000008','professor')) v(n,id,role_code)
 JOIN public.role_definitions r ON r.code=v.role_code;
INSERT INTO public.conversations(id,created_by,title,is_group)
 VALUES ('ba300000-0000-4000-8000-000000000001','ba000000-0000-4000-8000-000000000001','Existing authorized group',true);
INSERT INTO public.conversation_members(conversation_id,user_id)
 VALUES ('ba300000-0000-4000-8000-000000000001','ba000000-0000-4000-8000-000000000001'),
 ('ba300000-0000-4000-8000-000000000001','ba000000-0000-4000-8000-000000000005');

INSERT INTO public.conversation_members(conversation_id,user_id) VALUES
 ('ba300000-0000-4000-8000-000000000001','ba000000-0000-4000-8000-000000000002');

INSERT INTO auth.sessions(id,user_id) SELECT ('ba990000-0000-4000-8000-'||lpad(i::text,12,'0'))::uuid, ('ba000000-0000-4000-8000-'||lpad(i::text,12,'0'))::uuid FROM generate_series(1,8)i;
INSERT INTO auth.sessions(id,user_id) VALUES ('ba990000-0000-4000-8000-000000000099','ba000000-0000-4000-8000-000000000001');
SELECT extensions.ok(NOT has_table_privilege('authenticated','private.chat_presence_leases','SELECT'),'raw presence leases denied');
SELECT extensions.ok(NOT has_table_privilege('authenticated','private.chat_presence_preferences','SELECT'),'private preferences denied');
SELECT extensions.ok(NOT has_function_privilege('anon','public.get_chat_presence(uuid[])','EXECUTE'),'anonymous presence RPC denied');
SELECT extensions.ok(NOT EXISTS(SELECT 1 FROM pg_publication_rel WHERE prrelid='private.chat_presence_leases'::regclass),'raw leases never published');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','ba000000-0000-4000-8000-000000000001',true);
SELECT set_config('request.jwt.claims','{"sub":"ba000000-0000-4000-8000-000000000001","session_id":"ba990000-0000-4000-8000-000000000001"}',true);
SELECT extensions.is(public.chat_presence_preferences()->>'show_last_seen','false','last seen defaults private');
SELECT extensions.lives_ok($$SELECT public.heartbeat_chat_presence('ba980000-0000-4000-8000-000000000001','online','ba000000-0000-4000-8000-000000000001')$$,'live session creates own lease');
SELECT extensions.is(public.get_chat_presence(ARRAY['ba000000-0000-4000-8000-000000000001']::uuid[])->0->>'status','online','online status server aggregated');
SELECT extensions.throws_ok($$SELECT public.heartbeat_chat_presence('ba980000-0000-4000-8000-000000000001','online','ba000000-0000-4000-8000-000000000002')$$,'42501',NULL,'cannot spoof actor');
SELECT extensions.throws_ok($$SELECT public.heartbeat_chat_presence('ba980000-0000-4000-8000-000000000001','invisible','ba000000-0000-4000-8000-000000000001')$$,'22023',NULL,'client cannot publish unvalidated presence mode');
SELECT public.heartbeat_chat_presence('ba980000-0000-4000-8000-000000000001','away','ba000000-0000-4000-8000-000000000001');
SELECT extensions.is(public.get_chat_presence(ARRAY['ba000000-0000-4000-8000-000000000001']::uuid[])->0->>'status','away','inactive session becomes away');
SELECT set_config('request.jwt.claims','{"sub":"ba000000-0000-4000-8000-000000000001","session_id":"ba990000-0000-4000-8000-000000000099"}',true);
SELECT public.heartbeat_chat_presence('ba980000-0000-4000-8000-000000000099','online','ba000000-0000-4000-8000-000000000001');
SELECT extensions.is(public.get_chat_presence(ARRAY['ba000000-0000-4000-8000-000000000001']::uuid[])->0->>'status','online','second active device overrides away device');
SELECT public.set_chat_presence_preferences('ba000000-0000-4000-8000-000000000001',true,true,true,true,now()+interval '1 hour');
SELECT extensions.is(public.get_chat_presence(ARRAY['ba000000-0000-4000-8000-000000000001']::uuid[])->0->>'status','offline','invisible masks DND and active sessions');
SELECT extensions.ok(public.get_chat_presence(ARRAY['ba000000-0000-4000-8000-000000000001']::uuid[])->0->>'last_seen_at' IS NULL,'invisible never exposes last seen');
SELECT extensions.ok(NOT public.chat_interruption_allowed('ba300000-0000-4000-8000-000000000001'),'DND suppresses interruptions without hiding messages');
SELECT public.set_chat_presence_preferences('ba000000-0000-4000-8000-000000000001',true,true,false,true,now()+interval '1 hour');
SELECT extensions.is(public.get_chat_presence(ARRAY['ba000000-0000-4000-8000-000000000001']::uuid[])->0->>'status','dnd','DND stays distinct from offline');
RESET ROLE;
UPDATE private.chat_presence_preferences SET dnd_until=now()-interval '1 second' WHERE user_id='ba000000-0000-4000-8000-000000000001';
SET LOCAL ROLE authenticated;
SELECT extensions.ok(public.chat_interruption_allowed('ba300000-0000-4000-8000-000000000001'),'DND expiry is server authoritative');
SELECT extensions.is(public.get_chat_presence(ARRAY['ba000000-0000-4000-8000-000000000001']::uuid[])->0->>'status','online','expired DND returns online');
SELECT public.set_chat_presence_preferences('ba000000-0000-4000-8000-000000000001',true,true,false,false,NULL,((now() AT TIME ZONE 'UTC')::time-interval '1 minute')::time,((now() AT TIME ZONE 'UTC')::time+interval '1 minute')::time,'UTC');
SELECT extensions.ok(NOT public.chat_interruption_allowed('ba300000-0000-4000-8000-000000000001'),'daily DND schedule applies');
SELECT extensions.throws_ok($$SELECT public.set_chat_presence_preferences('ba000000-0000-4000-8000-000000000001',true,true,false,false,NULL,'22:00','07:00','Invalid/Zone')$$,'22023',NULL,'unknown timezone rejected');
SELECT public.set_chat_presence_preferences('ba000000-0000-4000-8000-000000000001',true,true,false,false);
SELECT public.heartbeat_chat_presence('ba980000-0000-4000-8000-000000000099','offline','ba000000-0000-4000-8000-000000000001');
SELECT extensions.is(public.get_chat_presence(ARRAY['ba000000-0000-4000-8000-000000000001']::uuid[])->0->>'status','away','closing one device preserves another device');
RESET ROLE;
UPDATE private.chat_presence_leases SET touched_at=now()-interval '76 seconds' WHERE user_id='ba000000-0000-4000-8000-000000000001';
SET LOCAL ROLE authenticated;
SELECT extensions.is(public.get_chat_presence(ARRAY['ba000000-0000-4000-8000-000000000001']::uuid[])->0->>'status','offline','stale leases expire without cleanup job');
SELECT extensions.ok(public.get_chat_presence(ARRAY['ba000000-0000-4000-8000-000000000001']::uuid[])->0->>'last_seen_at' IS NOT NULL,'opted-in offline last seen available');
SELECT set_config('request.jwt.claim.sub','ba000000-0000-4000-8000-000000000002',true);
SELECT set_config('request.jwt.claims','{"sub":"ba000000-0000-4000-8000-000000000002","session_id":"ba990000-0000-4000-8000-000000000002"}',true);
SELECT extensions.is(jsonb_array_length(public.get_chat_presence(ARRAY['ba000000-0000-4000-8000-000000000001']::uuid[])),1,'actual conversation peer may read privacy-filtered status');
SELECT set_config('request.jwt.claim.sub','ba000000-0000-4000-8000-000000000003',true);
SELECT set_config('request.jwt.claims','{"sub":"ba000000-0000-4000-8000-000000000003","session_id":"ba990000-0000-4000-8000-000000000003"}',true);
SELECT extensions.is(public.get_chat_presence(ARRAY['ba000000-0000-4000-8000-000000000001']::uuid[]),'[]'::jsonb,'nonmember staff cannot enumerate status');
SELECT set_config('request.jwt.claim.sub','ba000000-0000-4000-8000-000000000006',true);
SELECT set_config('request.jwt.claims','{"sub":"ba000000-0000-4000-8000-000000000006","session_id":"ba990000-0000-4000-8000-000000000006"}',true);
SELECT extensions.throws_ok($$SELECT public.get_chat_presence(ARRAY['ba000000-0000-4000-8000-000000000001']::uuid[])$$,'42501',NULL,'external role with seeded membership still denied');
SELECT set_config('request.jwt.claim.sub','ba000000-0000-4000-8000-000000000001',true);
SELECT set_config('request.jwt.claims','{"sub":"ba000000-0000-4000-8000-000000000001","session_id":"ba990000-0000-4000-8000-000000000003"}',true);
SELECT extensions.throws_ok($$SELECT public.chat_presence_preferences()$$,'42501',NULL,'another account session ID denied');
SELECT set_config('request.jwt.claims','{"sub":"ba000000-0000-4000-8000-000000000001"}',true);
SELECT extensions.throws_ok($$SELECT public.chat_presence_preferences()$$,'42501',NULL,'missing server session denied');

RESET ROLE;
SELECT extensions.ok(NOT has_table_privilege('authenticated','private.chat_hidden_receipts','SELECT'),'hidden receipt history has no client table grant');
SELECT extensions.ok(NOT EXISTS(SELECT 1 FROM pg_publication_rel WHERE prrelid IN('private.chat_hidden_receipts'::regclass,'private.chat_hidden_read_cutoffs'::regclass)),'hidden activity tables never published');
UPDATE public.conversation_members SET last_read_at=now()-interval '2 days' WHERE conversation_id='ba300000-0000-4000-8000-000000000001' AND user_id='ba000000-0000-4000-8000-000000000002';
INSERT INTO public.messages(id,conversation_id,sender_id,content) VALUES('ba960000-0000-4000-8000-000000000001','ba300000-0000-4000-8000-000000000001','ba000000-0000-4000-8000-000000000001','Invisible activity fixture');
CREATE TEMP TABLE activity_snapshot ON COMMIT DROP AS SELECT last_read_at,
 (SELECT coalesce(max(revision),0) FROM public.message_receipt_signals WHERE conversation_id='ba300000-0000-4000-8000-000000000001' AND user_id='ba000000-0000-4000-8000-000000000001') AS sender_revision
 FROM public.conversation_members WHERE conversation_id='ba300000-0000-4000-8000-000000000001' AND user_id='ba000000-0000-4000-8000-000000000002';
GRANT SELECT ON activity_snapshot TO authenticated;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','ba000000-0000-4000-8000-000000000002',true);
SELECT set_config('request.jwt.claims','{"sub":"ba000000-0000-4000-8000-000000000002","session_id":"ba990000-0000-4000-8000-000000000002"}',true);
SELECT public.set_chat_presence_preferences('ba000000-0000-4000-8000-000000000002',true,true,true,false);
SELECT extensions.lives_ok($$SELECT public.acknowledge_chat_messages('ba300000-0000-4000-8000-000000000001',jsonb_build_array(jsonb_build_object('id','ba960000-0000-4000-8000-000000000001','created_at',now())),true,'ba000000-0000-4000-8000-000000000002')$$,'Invisible acknowledgement succeeds privately');
SELECT extensions.is(public.chat_message_details('ba960000-0000-4000-8000-000000000001',now())->>'my_read_acknowledged','true','recipient sees its own durable private read acknowledgement');
SELECT extensions.lives_ok($$SELECT public.mark_conversation_read('ba300000-0000-4000-8000-000000000001','ba960000-0000-4000-8000-000000000001',now())$$,'Invisible read cutoff succeeds without public update');
SELECT extensions.is(public.get_chat_private_read_cutoffs(ARRAY['ba300000-0000-4000-8000-000000000001']::uuid[])->0->>'last_read_at',to_jsonb(now())#>>'{}','owner-only cutoff supports unread tracking');
SELECT extensions.is((SELECT last_read_at FROM public.conversation_members WHERE conversation_id='ba300000-0000-4000-8000-000000000001' AND user_id='ba000000-0000-4000-8000-000000000002'),(SELECT last_read_at FROM activity_snapshot),'public member cutoff does not reveal Invisible reading');
SELECT extensions.is((SELECT coalesce(max(revision),0) FROM public.message_receipt_signals WHERE conversation_id='ba300000-0000-4000-8000-000000000001' AND user_id='ba000000-0000-4000-8000-000000000001'),(SELECT sender_revision FROM activity_snapshot),'Invisible acknowledgement emits no sender signal');
SELECT set_config('request.jwt.claim.sub','ba000000-0000-4000-8000-000000000001',true);
SELECT set_config('request.jwt.claims','{"sub":"ba000000-0000-4000-8000-000000000001","session_id":"ba990000-0000-4000-8000-000000000001"}',true);
SELECT extensions.ok((SELECT read_at IS NULL AND delivered_at IS NULL FROM public.message_receipts WHERE message_id='ba960000-0000-4000-8000-000000000001' AND recipient_id='ba000000-0000-4000-8000-000000000002'),'sender cannot recover hidden timestamps through direct authenticated table reads');
SELECT extensions.is(public.chat_message_details('ba960000-0000-4000-8000-000000000001',now())->>'delivery_status','sent','sender aggregate does not expose hidden read activity');
SELECT extensions.is(public.get_chat_private_read_cutoffs(ARRAY['ba300000-0000-4000-8000-000000000001']::uuid[]),'[]'::jsonb,'sender cannot enumerate another user private cutoff');

SELECT * FROM extensions.finish();
ROLLBACK;
