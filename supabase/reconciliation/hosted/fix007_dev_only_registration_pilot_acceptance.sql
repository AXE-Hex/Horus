-- Run against a disposable copy of the staged schema and synthetic fixture.
begin;
do $fixture$
begin
  if current_database() !~ '^fix007_stage_gate_[0-9]{6}$' then
    raise exception 'FIX-007 DEV pilot acceptance requires its disposable database';
  end if;
end
$fixture$;
create extension if not exists pgtap with schema extensions;
select extensions.plan(25);

create function pg_temp.fixture_id(p_key text) returns uuid
language sql immutable as $$ select md5('fix007:' || p_key)::uuid $$;

create function pg_temp.fixture_courses() returns uuid[]
language sql immutable as $$
  select array_agg(pg_temp.fixture_id('course-'||n) order by n)
  from generate_series(1,3) n
$$;

-- Reproduce the production prerequisite: the normal registration period ended.
update public.registration_windows set opens_at=now()-interval '2 days',
  closes_at=now()-interval '1 day' where semester_id=pg_temp.fixture_id('term');
select extensions.is((select count(*)::integer from private.s1_course_first_test_pilots),0,
  'The migration starts without any pilot accounts');
select extensions.is((select count(*)::integer from private.s1_course_first_rollout),0,
  'The college rollout remains empty');
select extensions.ok(not has_table_privilege('authenticated',
  'private.s1_course_first_test_pilots','INSERT'),'Authenticated clients cannot activate pilots');
select extensions.ok(not has_table_privilege('service_role',
  'private.s1_course_first_test_settlements','INSERT'),'Service clients cannot insert test audit rows');
select extensions.ok(not has_function_privilege('authenticated',
  'private.s1_settle_course_first_test_invoice(uuid)','EXECUTE'),'Authenticated clients cannot settle test invoices');
select extensions.ok(not has_function_privilege('service_role',
  'private.s1_settle_course_first_test_invoice(uuid)','EXECUTE'),'Service clients cannot run the administrative procedure');

insert into private.s1_course_first_test_pilots (student_id,semester_id,opens_at,closes_at)
values (pg_temp.fixture_id('student-1'),pg_temp.fixture_id('term'),
  now()-interval '1 minute',now()+interval '1 hour');
set local role authenticated;
select set_config('request.jwt.claim.sub',pg_temp.fixture_id('student-1')::text,true);
select extensions.is(public.get_my_registration_status(pg_temp.fixture_id('term'))->>'course_first_registration',
  'false','A pilot for a noncurrent term cannot activate registration');
reset role;
update public.semesters set is_current=true where id=pg_temp.fixture_id('term');
set local role authenticated;
select set_config('request.jwt.claim.sub',pg_temp.fixture_id('student-2')::text,true);
select extensions.is(public.get_my_registration_status(pg_temp.fixture_id('term'))->>'status',
  'closed','A classmate still sees the normal closed window');
select extensions.is(public.get_my_registration_status(pg_temp.fixture_id('term'))->>'course_first_registration',
  'false','The test account does not enable the workflow for its college');
select extensions.throws_ok($$select public.begin_course_first_registration(pg_temp.fixture_id('term'),pg_temp.fixture_courses())$$,
  '42501','course_first_registration_disabled','A classmate cannot create a pilot invoice');
select set_config('request.jwt.claim.sub',pg_temp.fixture_id('student-1')::text,true);
select extensions.is(public.get_my_registration_status(pg_temp.fixture_id('term'))->>'status',
  'open','Only the designated account sees its active test window');
select extensions.is(public.get_my_registration_status(pg_temp.fixture_id('term'))->>'min_credits',
  '9','The pilot retains the first-year minimum');
select extensions.is(public.get_my_registration_status(pg_temp.fixture_id('term'))->>'max_credits',
  '18','The pilot retains the first-year maximum');
select extensions.throws_ok($$select public.begin_course_first_registration(pg_temp.fixture_id('term'),array[pg_temp.fixture_id('course-1')])$$,
  'P0001','below_minimum_credits','The pilot cannot bypass registration eligibility');
select extensions.is(public.begin_course_first_registration(pg_temp.fixture_id('term'),pg_temp.fixture_courses())->>'status',
  'pending_payment','The scoped account creates a normal pending test invoice');
select extensions.throws_ok($$select public.confirm_paid_registration_timetable(pg_temp.fixture_id('term'),pg_temp.fixture_id('group-A'),pg_temp.fixture_id('section-A'))$$,
  '42501','payment_required','The pilot cannot bypass payment');
reset role;
select set_config('request.jwt.claim.sub','',true);

select extensions.throws_ok($$select private.s1_settle_course_first_test_invoice(pg_temp.fixture_id('unrelated-invoice'))$$,
  '42501','test_invoice_outside_pilot','The administrator cannot settle an unrelated invoice through this procedure');
select extensions.lives_ok($$select private.s1_settle_course_first_test_invoice(invoice_id)
  from private.tuition_registration_orders where student_id=pg_temp.fixture_id('student-1')$$,
  'The administrator can settle the exact test invoice');
select extensions.lives_ok($$select private.s1_settle_course_first_test_invoice(invoice_id)
  from private.tuition_registration_orders where student_id=pg_temp.fixture_id('student-1')$$,
  'An exact retry is harmless');
select extensions.is((select count(*)::integer from private.s1_course_first_test_settlements),1,
  'The pilot has one protected audit event');
select extensions.is((select payment_method::text from public.payment_transactions p
  join private.s1_course_first_test_settlements a on a.transaction_id=p.id),
  'test_settlement','The ledger entry is explicitly classified as a test');

set local role authenticated;
select set_config('request.jwt.claim.sub',pg_temp.fixture_id('student-1')::text,true);
select extensions.is(public.get_my_tuition_registration(pg_temp.fixture_id('term'))->>'status',
  'paid_pending_registration','The normal verified ledger enables timetable selection');
select extensions.is(public.confirm_paid_registration_timetable(pg_temp.fixture_id('term'),pg_temp.fixture_id('group-A'),pg_temp.fixture_id('section-A'))->>'status',
  'registered','The designated test account can confirm its paid timetable');
reset role;
update private.s1_course_first_test_pilots
set opens_at=now()-interval '2 hours',closes_at=now()-interval '1 hour'
where student_id=pg_temp.fixture_id('student-1') and semester_id=pg_temp.fixture_id('term');
set local role authenticated;
select extensions.is(public.get_my_registration_status(pg_temp.fixture_id('term'))->>'course_first_registration',
  'false','An expired pilot disables the feature flag');
select extensions.is(public.get_my_registration_status(pg_temp.fixture_id('term'))->>'status',
  'closed','An expired pilot returns to the normal closed window');
reset role;
select * from extensions.finish();
rollback;
