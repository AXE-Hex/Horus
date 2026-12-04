-- Run after the synthetic rehearsal fixture. All acceptance writes roll back.
begin;
do $fixture$
begin
  if current_database() <> 'fix007_hosted_stage' then
    raise exception 'FIX-007 acceptance requires its dedicated rehearsal database';
  end if;
end
$fixture$;
create extension if not exists pgtap with schema extensions;
select extensions.plan(41);

create function pg_temp.fixture_id(p_key text) returns uuid
language sql immutable as $$ select md5('fix007:' || p_key)::uuid $$;
create function pg_temp.fixture_courses() returns uuid[]
language sql immutable as $$ select array_agg(pg_temp.fixture_id('course-'||n) order by n) from generate_series(1,3) n $$;
create function pg_temp.owner_status() returns text language sql as $$
  select public.get_my_tuition_registration(pg_temp.fixture_id('term'))->>'status'
$$;

set local role authenticated;
select set_config('request.jwt.claim.sub',pg_temp.fixture_id('student-1')::text,true);
select extensions.is(public.get_my_registration_status(pg_temp.fixture_id('term'))->>'course_first_registration',
  'false', 'Deployment starts with the new flow disabled');
select extensions.throws_ok($$select public.begin_course_first_registration(pg_temp.fixture_id('term'),pg_temp.fixture_courses())$$,
  '42501','course_first_registration_disabled','No new invoice can be created through the staged route before activation');
reset role;
savepoint legacy_compatibility;
set local role authenticated;
select extensions.is(public.confirm_student_registration(pg_temp.fixture_id('term'),pg_temp.fixture_id('group-A'),
  pg_temp.fixture_id('section-A'),pg_temp.fixture_courses())->>'status','pending_payment',
  'The legacy client can still create a group-first order outside the rollout');
reset role;
insert into public.payment_transactions(invoice_id,student_id,amount,payment_method,transaction_ref,status,processed_at)
select invoice_id,student_id,total_amount,'cash','fix007-legacy-compatibility','paid',now()
from private.tuition_registration_orders where student_id=pg_temp.fixture_id('student-1');
set local role authenticated;
select extensions.is(pg_temp.owner_status(),'registered','Existing group-first payment still finalizes under the unchanged legacy contract');
reset role;
rollback to savepoint legacy_compatibility;
insert into private.s1_course_first_rollout(college_id,semester_id)
values (pg_temp.fixture_id('college'),pg_temp.fixture_id('term'));
set local role authenticated;
select extensions.is(public.get_my_registration_status(pg_temp.fixture_id('term'))->>'course_first_registration',
  'true','A staged college and term advertise the new flow');
select extensions.is(public.get_my_registration_status(pg_temp.fixture_id('term'))->>'min_credits','9','First-year minimum is nine');
select extensions.is(public.get_my_registration_status(pg_temp.fixture_id('term'))->>'max_credits','18','First-year maximum is eighteen');
select extensions.throws_ok($$select public.begin_course_first_registration(pg_temp.fixture_id('term'),array[pg_temp.fixture_id('course-1')])$$,
  'P0001','below_minimum_credits','Below minimum is rejected before any invoice');
select extensions.throws_ok($$select public.begin_course_first_registration(pg_temp.fixture_id('term'),pg_temp.fixture_courses() || array[pg_temp.fixture_id('course-4')])$$,
  'P0001','above_maximum_credits','Above maximum is rejected before any invoice');
select extensions.throws_ok($$select public.begin_course_first_registration(pg_temp.fixture_id('term'),pg_temp.fixture_courses() || array[pg_temp.fixture_id('course-5')])$$,
  'P0001','prerequisite_missing','Unmet prerequisite is rejected server-side');
select extensions.throws_ok($$select public.begin_course_first_registration(pg_temp.fixture_id('term'),pg_temp.fixture_courses() || array[pg_temp.fixture_id('course-1')])$$,
  '22023','validation','Duplicate course inputs are rejected');
select extensions.throws_ok($$select public.confirm_student_registration(pg_temp.fixture_id('term'),pg_temp.fixture_id('group-A'),pg_temp.fixture_id('section-A'),pg_temp.fixture_courses())$$,
  '42501','course_first_registration_required','A legacy request cannot create a new group-first invoice');

reset role;
delete from public.schedules where id=pg_temp.fixture_id('session-A-3');
set local role authenticated;
select extensions.throws_ok($$select public.begin_course_first_registration(pg_temp.fixture_id('term'),pg_temp.fixture_courses())$$,
  'P0001','missing_required_sessions','Missing sessions in every choice prevent invoice creation');
select extensions.is(pg_temp.owner_status(),'not_submitted','Rejected choices leave no invoice or order');
reset role;
insert into public.schedules(id,course_id,day,start_time,end_time,schedule_type,semester,semester_id,registration_group_id,registration_section_id)
values (pg_temp.fixture_id('session-A-3'),pg_temp.fixture_id('course-3'),'monday','10:00','11:00',
  'lecture','fix007-rehearsal',pg_temp.fixture_id('term'),pg_temp.fixture_id('group-A'),pg_temp.fixture_id('section-A'));

set local role authenticated;
select extensions.is(public.begin_course_first_registration(pg_temp.fixture_id('term'),pg_temp.fixture_courses())->>'status','pending_payment',
  'One valid choice permits a course-only invoice without a group');
select extensions.is(pg_temp.owner_status(),'pending_payment','The receipt reflects the incomplete payment');
select extensions.throws_ok($$select public.get_paid_registration_groups(pg_temp.fixture_id('term'))$$,
  '42501','payment_required','An unpaid student cannot read selectable options');
select extensions.throws_ok($$select public.get_paid_registration_timetable(pg_temp.fixture_id('term'),pg_temp.fixture_id('group-A'),pg_temp.fixture_id('section-A'))$$,
  '42501','payment_required','An unpaid student cannot preview a selectable timetable');
select extensions.throws_ok($$select public.confirm_paid_registration_timetable(pg_temp.fixture_id('term'),pg_temp.fixture_id('group-A'),pg_temp.fixture_id('section-A'))$$,
  '42501','payment_required','An unpaid student cannot confirm a timetable');
select extensions.is(public.begin_course_first_registration(pg_temp.fixture_id('term'),pg_temp.fixture_courses())->>'invoice_id',
  public.get_my_tuition_registration(pg_temp.fixture_id('term'))->>'invoice_id','An exact retry returns the same invoice');
reset role;

insert into public.payment_transactions(invoice_id,student_id,amount,payment_method,transaction_ref,status,processed_at)
select invoice_id,student_id,10,'cash','fix007-partial','paid',now()
from private.tuition_registration_orders where student_id=pg_temp.fixture_id('student-1');
set local role authenticated;
select extensions.is(pg_temp.owner_status(),'pending_payment','Partial verified payment keeps group choice unavailable');
reset role;
insert into public.payment_transactions(invoice_id,student_id,amount,payment_method,transaction_ref,status,processed_at)
select invoice_id,student_id,80,'cash','fix007-remainder','paid',now()
from private.tuition_registration_orders where student_id=pg_temp.fixture_id('student-1');

-- These two additional students use the same published fixture and never get seats.
set local role authenticated;
select set_config('request.jwt.claim.sub',pg_temp.fixture_id('student-4')::text,true);
select extensions.is(public.begin_course_first_registration(pg_temp.fixture_id('term'),pg_temp.fixture_courses())->>'status',
  'pending_payment','A separate pending order is available for the expiration check');
reset role;
update private.tuition_registration_orders
set created_at=now()-interval '2 hours',hold_expires_at=now()-interval '1 hour'
where student_id=pg_temp.fixture_id('student-4') and semester_id=pg_temp.fixture_id('term');
set local role authenticated;
select extensions.is(pg_temp.owner_status(),'hold_expired','An expired course-only invoice cannot unlock choices');
reset role;
insert into public.payment_transactions(invoice_id,student_id,amount,payment_method,transaction_ref,status,processed_at)
select invoice_id,student_id,total_amount,'cash','fix007-expired-late','paid',now()
from private.tuition_registration_orders where student_id=pg_temp.fixture_id('student-4');
set local role authenticated;
select extensions.is(pg_temp.owner_status(),'payment_review','An expired order paid late requires review');
select extensions.throws_ok($$select public.get_paid_registration_groups(pg_temp.fixture_id('term'))$$,
  '42501','payment_required','A late payment in review cannot select a timetable');

select set_config('request.jwt.claim.sub',pg_temp.fixture_id('student-5')::text,true);
select extensions.is(public.begin_course_first_registration(pg_temp.fixture_id('term'),pg_temp.fixture_courses())->>'status',
  'pending_payment','A separate pending order is available for invoice mismatch verification');
reset role;
update public.invoices set status='refunded' where id in (
  select invoice_id from private.tuition_registration_orders where student_id=pg_temp.fixture_id('student-5')
);
insert into public.payment_transactions(invoice_id,student_id,amount,payment_method,transaction_ref,status,processed_at)
select invoice_id,student_id,total_amount,'cash','fix007-refunded','paid',now()
from private.tuition_registration_orders where student_id=pg_temp.fixture_id('student-5');
set local role authenticated;
select extensions.is(pg_temp.owner_status(),'payment_review','A refunded invoice cannot advance to timetable selection');
select set_config('request.jwt.claim.sub',pg_temp.fixture_id('student-1')::text,true);
set local role authenticated;
select extensions.is(pg_temp.owner_status(),'paid_pending_registration','Verified full payment advances to timetable selection');
select extensions.is(jsonb_array_length(public.get_paid_registration_groups(pg_temp.fixture_id('term'))),1,
  'Only the group with a complete valid timetable is returned');
select extensions.is(jsonb_array_length(public.get_paid_registration_timetable(pg_temp.fixture_id('term'),pg_temp.fixture_id('group-A'),pg_temp.fixture_id('section-A'))),3,
  'The authorized paid preview contains the exact selected course sessions');
reset role;
savepoint refund_check;
update public.payment_transactions set status='refunded' where transaction_ref='fix007-partial';
set local role authenticated;
select extensions.is(public.get_my_tuition_registration(pg_temp.fixture_id('term'))->>'schedule_selection_required',
  'false','The receipt withdraws timetable selection when a settled transaction is refunded');
select extensions.throws_ok($$select public.get_paid_registration_groups(pg_temp.fixture_id('term'))$$,
  '42501','payment_required','A nominally paid invoice cannot expose options after a transaction refund');
select extensions.throws_ok($$select public.confirm_paid_registration_timetable(pg_temp.fixture_id('term'),pg_temp.fixture_id('group-A'),pg_temp.fixture_id('section-A'))$$,
  '42501','payment_required','A nominally paid invoice cannot confirm after a transaction refund');
reset role;
rollback to savepoint refund_check;
set local role authenticated;
select extensions.throws_ok($$select public.confirm_paid_registration_timetable(pg_temp.fixture_id('term'),pg_temp.fixture_id('group-A'),pg_temp.fixture_id('section-B'))$$,
  'P0001','group_mismatch','A section from another group cannot be substituted');
select extensions.throws_ok($$select public.confirm_paid_registration_timetable(pg_temp.fixture_id('term'),pg_temp.fixture_id('group-B'),pg_temp.fixture_id('section-B'))$$,
  'P0001','missing_required_sessions','A paid request cannot select an incomplete alternative');
select extensions.is(public.confirm_paid_registration_timetable(pg_temp.fixture_id('term'),pg_temp.fixture_id('group-A'),pg_temp.fixture_id('section-A'))->>'status','registered',
  'The authorized student can confirm one paid timetable');
select extensions.is(public.confirm_paid_registration_timetable(pg_temp.fixture_id('term'),pg_temp.fixture_id('group-A'),pg_temp.fixture_id('section-A'))->>'status','registered',
  'The exact confirmation retry returns the registered result');

select set_config('request.jwt.claim.sub',pg_temp.fixture_id('student-2')::text,true);
select extensions.is(pg_temp.owner_status(),'not_submitted','A different student cannot see the first receipt');
select extensions.throws_ok($$select public.begin_course_first_registration(pg_temp.fixture_id('term'),pg_temp.fixture_courses())$$,
  'P0001','no_feasible_timetable','A full group and an incomplete group produce no new invoice');
select set_config('request.jwt.claim.sub',pg_temp.fixture_id('student-6')::text,true);
select extensions.throws_ok($$select public.begin_course_first_registration(pg_temp.fixture_id('term'),pg_temp.fixture_courses())$$,
  '42501','course_first_registration_disabled','Another college is outside the allowlist');
select extensions.is(public.get_my_registration_status(pg_temp.fixture_id('term'))->>'course_first_registration',
  'false','The same term stays disabled for a different college');
reset role;
select * from extensions.finish();
rollback;
