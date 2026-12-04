-- Run on the disposable FIX-007 pilot schema with its synthetic fixture.
begin;
do $fixture$
begin
  if current_database() !~ '^fix007_supervision_[0-9]{6}$' then
    raise exception 'FIX-007 preview acceptance requires its disposable database';
  end if;
end
$fixture$;
create extension if not exists pgtap with schema extensions;
select extensions.plan(7);

create function pg_temp.fixture_id(p_key text) returns uuid
language sql immutable as $$ select md5('fix007:' || p_key)::uuid $$;

create function pg_temp.paid_preview() returns jsonb language sql stable as $$
  select public.get_paid_registration_timetable(
    pg_temp.fixture_id('term'),pg_temp.fixture_id('group-A'),pg_temp.fixture_id('section-A')
  )
$$;

update public.semesters set is_current=true where id=pg_temp.fixture_id('term');
insert into private.s1_course_first_test_pilots (student_id,semester_id,opens_at,closes_at)
values (pg_temp.fixture_id('student-1'),pg_temp.fixture_id('term'),
  now()-interval '1 minute',now()+interval '1 hour');
set local role authenticated;
select set_config('request.jwt.claim.sub',pg_temp.fixture_id('student-1')::text,true);
select public.begin_course_first_registration(pg_temp.fixture_id('term'),
  array(select pg_temp.fixture_id('course-'||n) from generate_series(1,3) n))->>'status';
select extensions.throws_ok($$select pg_temp.paid_preview()$$,'42501','payment_required',
  'The paid preview is inaccessible before settlement');
reset role;
select set_config('request.jwt.claim.sub','',true);
select private.s1_settle_course_first_test_invoice(invoice_id)
from private.tuition_registration_orders where student_id=pg_temp.fixture_id('student-1');

set local role authenticated;
select set_config('request.jwt.claim.sub',pg_temp.fixture_id('student-1')::text,true);
select extensions.is(jsonb_array_length(pg_temp.paid_preview()),3,
  'The paid preview retains the exact course schedule');
select extensions.ok((select bool_and(e->'is_supervision'='false'::jsonb)
  from jsonb_array_elements(pg_temp.paid_preview()) e),
  'A schema without a supervision column returns explicit false');
reset role;
alter table public.schedules add column if not exists is_supervision boolean not null default false;
update public.schedules set is_supervision=true where id=pg_temp.fixture_id('session-A-1');
set local role authenticated;
select extensions.is((select count(*)::integer from jsonb_array_elements(pg_temp.paid_preview()) e
  where e->'is_supervision'='true'::jsonb),1,'Only the designated session is marked');
select extensions.is((select e->>'schedule_type' from jsonb_array_elements(pg_temp.paid_preview()) e
  where e->'is_supervision'='true'::jsonb),'lecture','The existing schedule type is preserved');
select extensions.throws_ok($$select public.get_paid_registration_timetable(
  pg_temp.fixture_id('term'),pg_temp.fixture_id('group-B'),pg_temp.fixture_id('section-A'))$$,
  '42501','group_mismatch','Another group cannot use the selected section');
select set_config('request.jwt.claim.sub',pg_temp.fixture_id('student-2')::text,true);
select extensions.throws_ok($$select pg_temp.paid_preview()$$,'42501','payment_required',
  'A classmate cannot read the first student’s preview');
reset role;
select * from extensions.finish();
rollback;
