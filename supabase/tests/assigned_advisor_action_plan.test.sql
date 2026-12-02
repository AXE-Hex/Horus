BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(7);

SELECT extensions.ok(NOT has_function_privilege('anon',
  'public.get_assigned_advisor_action_plan(uuid)','EXECUTE'),
  'anonymous callers have no advisor plan execute grant');

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000007',true);
SELECT extensions.is(jsonb_array_length(public.get_assigned_advisor_action_plan(
  'd0000000-0000-4000-8000-000000000008')), 2,
  'assigned advisor receives both seeded plan records');
SELECT extensions.ok(NOT EXISTS(
  SELECT 1 FROM jsonb_array_elements(public.get_assigned_advisor_action_plan(
    'd0000000-0000-4000-8000-000000000008')) AS plan
  WHERE plan->>'student_id'<>'d0000000-0000-4000-8000-000000000008'),
  'the endpoint returns records for the selected advisee only');
SELECT extensions.throws_ok($sql$SELECT public.get_assigned_advisor_action_plan(
  'd0000000-0000-4000-8000-000000000009')$sql$,
  '42501','ADVISOR_PLAN_UNAVAILABLE','another student in the same college is denied');

SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000008',true);
SELECT extensions.throws_ok($sql$SELECT public.get_assigned_advisor_action_plan(
  'd0000000-0000-4000-8000-000000000008')$sql$,
  '42501','ADVISOR_PLAN_UNAVAILABLE','student uses the separate personal plan and cannot call the advisor endpoint');

RESET ROLE;
UPDATE public.profiles SET advisor_id=NULL
WHERE id='d0000000-0000-4000-8000-000000000008';
UPDATE public.profiles SET advisor_id='d0000000-0000-4000-8000-000000000007'
WHERE id='d0000000-0000-4000-8000-000000000011';

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000007',true);
SELECT extensions.throws_ok($sql$SELECT public.get_assigned_advisor_action_plan(
  'd0000000-0000-4000-8000-000000000008')$sql$,
  '42501','ADVISOR_PLAN_UNAVAILABLE','revocation denies reads immediately');
SELECT extensions.is(public.get_assigned_advisor_action_plan(
  'd0000000-0000-4000-8000-000000000011'), '[]'::jsonb,
  'the assigned learner with no items returns an empty plan');
RESET ROLE;

SELECT * FROM extensions.finish();
ROLLBACK;
