BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(18);

INSERT INTO auth.sessions (id, user_id, created_at, updated_at, not_after) VALUES
 ('cd910000-0000-4000-8000-000000000011','d0000000-0000-4000-8000-000000000007',now(),now(),now()+interval '1 day'),
 ('cd910000-0000-4000-8000-000000000012','d0000000-0000-4000-8000-000000000008',now(),now(),now()+interval '1 day'),
 ('cd910000-0000-4000-8000-000000000013','d0000000-0000-4000-8000-000000000007',now(),now(),now()-interval '1 day');

CREATE TEMP TABLE advisor_plan_academic_before AS
SELECT to_jsonb(p)-'notes'-'updated_at'-'advisor_note_revision' AS data
FROM public.action_plan_items p WHERE id='ea000000-0000-4000-8000-000000000001';

SELECT extensions.ok(NOT has_table_privilege('authenticated','public.action_plan_items','INSERT')
  AND NOT has_table_privilege('authenticated','public.action_plan_items','DELETE')
  AND NOT has_any_column_privilege('authenticated','public.action_plan_items','UPDATE'),
  'client table writes are closed');
SELECT extensions.ok(NOT has_function_privilege('anon',
  'public.save_assigned_advisor_plan_note(uuid,uuid,integer,text)','EXECUTE'),
  'anonymous callers have no execute grant');

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000007',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000007","session_id":"cd910000-0000-4000-8000-000000000011"}',true);
SELECT extensions.is(public.save_assigned_advisor_plan_note('d0000000-0000-4000-8000-000000000008',
  'ea000000-0000-4000-8000-000000000001',0,'  Synthetic plan suggestion  '),1,
  'assigned advisor saves and advances the note revision');
SELECT extensions.is((SELECT elem->>'notes'
  FROM jsonb_array_elements(public.get_assigned_advisor_action_plan(
    'd0000000-0000-4000-8000-000000000008')) elem
  WHERE elem->>'id'='ea000000-0000-4000-8000-000000000001'),
  'Synthetic plan suggestion','assigned plan readback has the trimmed note');
SELECT extensions.is((SELECT (elem->>'advisor_note_revision')::integer
  FROM jsonb_array_elements(public.get_assigned_advisor_action_plan(
    'd0000000-0000-4000-8000-000000000008')) elem
  WHERE elem->>'id'='ea000000-0000-4000-8000-000000000001'),1,
  'assigned plan readback includes the compare-and-save revision');
SELECT extensions.is(public.save_assigned_advisor_plan_note('d0000000-0000-4000-8000-000000000008',
  'ea000000-0000-4000-8000-000000000001',1,'Synthetic plan suggestion'),1,
  'same note leaves the revision unchanged');
SELECT extensions.throws_ok($sql$SELECT public.save_assigned_advisor_plan_note(
  'd0000000-0000-4000-8000-000000000008','ea000000-0000-4000-8000-000000000001',0,'Stale draft')$sql$,
  'PT409','ADVISOR_PLAN_NOTE_CHANGED','stale note revision is rejected');
SELECT extensions.throws_ok($sql$SELECT public.save_assigned_advisor_plan_note(
  'd0000000-0000-4000-8000-000000000009','ea000000-0000-4000-8000-000000000003',0,'Out-of-scope suggestion')$sql$,
  '42501','ADVISOR_PLAN_UNAVAILABLE','unassigned student is denied');
SELECT extensions.throws_ok($sql$SELECT public.save_assigned_advisor_plan_note(
  'd0000000-0000-4000-8000-000000000008','ea000000-0000-4000-8000-000000000003',0,'Mismatched item')$sql$,
  '42501','ADVISOR_PLAN_UNAVAILABLE','item must belong to the named advisee');

SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000008',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"cd910000-0000-4000-8000-000000000012"}',true);
SELECT extensions.is((SELECT notes FROM public.action_plan_items
  WHERE id='ea000000-0000-4000-8000-000000000001'),'Synthetic plan suggestion',
  'student can read through the existing ownership policy');
SELECT extensions.throws_ok($sql$SELECT public.save_assigned_advisor_plan_note(
  'd0000000-0000-4000-8000-000000000008','ea000000-0000-4000-8000-000000000001',1,'Self edit')$sql$,
  '42501','ADVISOR_PLAN_UNAVAILABLE','students cannot save advisor notes');

SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000007',true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000007","session_id":"cd910000-0000-4000-8000-000000000013"}',true);
SELECT extensions.throws_ok($sql$SELECT public.save_assigned_advisor_plan_note(
  'd0000000-0000-4000-8000-000000000008','ea000000-0000-4000-8000-000000000001',1,'Expired session')$sql$,
  '42501','AUTH_REQUEST_UNAVAILABLE','expired session cannot save a note');

RESET ROLE;
SELECT extensions.is((SELECT to_jsonb(p)-'notes'-'updated_at'-'advisor_note_revision'
  FROM public.action_plan_items p WHERE id='ea000000-0000-4000-8000-000000000001'),
  (SELECT data FROM advisor_plan_academic_before),'academic fields stay unchanged');
SELECT extensions.is((SELECT count(*)::integer FROM public.audit_logs
  WHERE table_name='action_plan_items' AND record_id='ea000000-0000-4000-8000-000000000001'),1,
  'one revision has one audit event, with none for no-op or denied writes');
SELECT extensions.ok((SELECT performed_by='d0000000-0000-4000-8000-000000000007'
     AND target_user='d0000000-0000-4000-8000-000000000008'
     AND old_data=jsonb_build_object('advisor_note_revision',0,'advisor_note_present',true)
     AND new_data=jsonb_build_object('advisor_note_revision',1,'advisor_note_present',true)
   FROM public.audit_logs WHERE table_name='action_plan_items'
     AND record_id='ea000000-0000-4000-8000-000000000001'),
   'audit keeps attribution and revision metadata without note text');

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000007","session_id":"cd910000-0000-4000-8000-000000000011"}',true);
SELECT extensions.is(public.save_assigned_advisor_plan_note('d0000000-0000-4000-8000-000000000008',
  'ea000000-0000-4000-8000-000000000001',1,'  '),2,'clearing the note advances its revision');
RESET ROLE;
SELECT extensions.ok((SELECT notes IS NULL FROM public.action_plan_items
  WHERE id='ea000000-0000-4000-8000-000000000001'),'blank note clears persisted content');
UPDATE public.profiles SET advisor_id=NULL WHERE id='d0000000-0000-4000-8000-000000000008';

SET LOCAL ROLE authenticated;
SELECT extensions.throws_ok($sql$SELECT public.save_assigned_advisor_plan_note(
  'd0000000-0000-4000-8000-000000000008','ea000000-0000-4000-8000-000000000001',2,'Revoked assignment')$sql$,
  '42501','ADVISOR_PLAN_UNAVAILABLE','same session loses write access after assignment removal');
RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
