BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(20);
SELECT extensions.ok(NOT has_function_privilege('anon',
  'public.discard_academic_draft_video_upload(uuid,uuid,uuid)','EXECUTE'), 'anonymous discard is denied');
SELECT extensions.ok(NOT has_function_privilege('authenticated',
  'public.can_cleanup_academic_draft_video(uuid,uuid,uuid)','EXECUTE'), 'app clients cannot authorize final-object cleanup');
INSERT INTO auth.sessions(id,user_id,created_at,updated_at,not_after) VALUES
 ('f1510000-0000-4000-8000-000000000001','d0000000-0000-4000-8000-000000000005',now(),now(),now()+interval '1 day'),
 ('f1510000-0000-4000-8000-000000000002','d0000000-0000-4000-8000-000000000004',now(),now(),now()+interval '1 day');
SELECT set_config('test.course','c1000000-0000-4000-8000-000000000001',true);
SELECT set_config('test.first','f1510000-0000-4000-8000-000000000011',true);
SELECT set_config('test.early','f1510000-0000-4000-8000-000000000012',true);
SELECT set_config('test.ready','f1510000-0000-4000-8000-000000000013',true);
SELECT set_config('test.expired','f1510000-0000-4000-8000-000000000014',true);
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000005',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"f1510000-0000-4000-8000-000000000001"}',true);
SELECT set_config('test.folder',public.create_academic_draft_folder(current_setting('test.course')::uuid,NULL,'Video discard case')::text,true);
SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
  current_setting('test.folder')::uuid,current_setting('test.first')::uuid,'Pending','video/mp4',200,repeat('a',64));
SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
  current_setting('test.folder')::uuid,current_setting('test.ready')::uuid,'Saved','video/mp4',200,repeat('b',64));
SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
  current_setting('test.folder')::uuid,current_setting('test.expired')::uuid,'Expired','video/mp4',200,repeat('c',64));
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"f1510000-0000-4000-8000-000000000002"}',true);
SELECT extensions.throws_ok($$SELECT public.discard_academic_draft_video_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.first')::uuid)$$,'42501','ACADEMIC_FOLDER_UNAVAILABLE','peer cannot discard in the owner folder');
SELECT set_config('test.peer_folder',public.create_academic_draft_folder(current_setting('test.course')::uuid,NULL,'Peer video discard case')::text,true);
SELECT extensions.is(public.discard_academic_draft_video_upload(current_setting('test.course')::uuid,
 current_setting('test.peer_folder')::uuid,current_setting('test.first')::uuid),false,'a foreign file id under an owned folder gives no Storage cleanup authority');
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000005',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"f1510000-0000-4000-8000-000000000001"}',true);
SELECT extensions.is(public.get_academic_draft_video_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.first')::uuid)->>'ready','false','peer action cannot affect the real pending reservation');
SELECT extensions.is(public.discard_academic_draft_video_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.first')::uuid),true,'owner terminates exact pending reservation');
SELECT extensions.is(public.discard_academic_draft_video_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.first')::uuid),true,'repeat permits cleanup without a new transition');
SELECT extensions.throws_ok($$INSERT INTO storage.objects(bucket_id,name) VALUES ('academic_video_staging',current_setting('test.first'))$$,
 '42501',NULL,'discarded reservation cannot accept another object');
SELECT extensions.throws_ok($$SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.first')::uuid,'Pending','video/mp4',200,repeat('a',64))$$,
 'PT409','ACADEMIC_DRAFT_DISCARDED','retry cannot reopen a discarded upload');
SELECT extensions.is(public.discard_academic_draft_video_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.early')::uuid),false,'early discard records intent without object authority');
SELECT extensions.throws_ok($$SELECT public.reserve_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.early')::uuid,'Late request','video/mp4',200,repeat('a',64))$$,
 'PT409','ACADEMIC_DRAFT_DISCARDED','a delayed reservation cannot recreate the upload');
RESET ROLE;
INSERT INTO storage.objects(bucket_id,name,metadata)
 VALUES ('academic_drafts',current_setting('test.first'),'{"size":200,"mimetype":"video/mp4"}'),
        ('academic_drafts',current_setting('test.ready'),'{"size":200,"mimetype":"video/mp4"}'),
        ('academic_drafts',current_setting('test.expired'),'{"size":200,"mimetype":"video/mp4"}');
UPDATE private.academic_draft_files SET reserved_at=clock_timestamp()-interval '25 hours'
 WHERE id=current_setting('test.expired')::uuid;
SELECT extensions.is((SELECT count(*) FROM public.audit_logs WHERE record_id=current_setting('test.first')::uuid
 AND performed_by='d0000000-0000-4000-8000-000000000005' AND new_data->>'operation'='discard_pending_video'),
 1::bigint,'one audit transition for repeated owner discard');
SET LOCAL ROLE authenticated;
SELECT extensions.throws_ok($$SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.first')::uuid)$$,
 'PT409','ACADEMIC_DRAFT_VIDEO_INACTIVE','a late verified copy cannot revive a discarded reservation');
SELECT extensions.throws_ok($$SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.expired')::uuid)$$,
 'PT409','ACADEMIC_DRAFT_VIDEO_INACTIVE','expired reservation cannot complete');
SELECT public.finish_academic_draft_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.ready')::uuid);
SELECT extensions.throws_ok($$SELECT public.discard_academic_draft_video_upload(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.ready')::uuid)$$,
 'PT409','ACADEMIC_DRAFT_NOT_DISCARDABLE','a verified video cannot be discarded as pending');
SELECT extensions.is((SELECT count(*) FROM public.list_academic_draft_files(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid)),1::bigint,'only the ready video is visible after discard');
RESET ROLE;
SET LOCAL ROLE service_role;
SELECT extensions.is(public.can_cleanup_academic_draft_video(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.first')::uuid),true,'discarded orphan is safe to remove');
SELECT extensions.is(public.can_cleanup_academic_draft_video(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.expired')::uuid),true,'expired unreferenced orphan is safe to remove');
SELECT extensions.is(public.can_cleanup_academic_draft_video(current_setting('test.course')::uuid,
 current_setting('test.folder')::uuid,current_setting('test.ready')::uuid),false,'completed video can never be swept by stale cleanup');
SELECT extensions.is(public.can_cleanup_academic_draft_video(current_setting('test.course')::uuid,
 current_setting('test.peer_folder')::uuid,current_setting('test.first')::uuid),false,'cleanup requires exact folder scope');
RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
