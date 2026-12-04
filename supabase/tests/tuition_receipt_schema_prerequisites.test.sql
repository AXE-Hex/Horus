begin;
create extension if not exists pgtap with schema extensions;
select extensions.plan(6);

select extensions.has_table('private', 'tuition_credit_rates', 'The receipt schema retains rate provenance');
select extensions.has_table('private', 'tuition_registration_orders', 'The hosted order relation is available on a clean replay');
select extensions.has_function('private', 's1_pending_seat_count', array['uuid','uuid','uuid','uuid'],
  'Seat allocation can account for pending tuition holds');
select extensions.is(private.s1_pending_seat_count(null,null,null,null), 0,
  'No group capacity is reserved by the schema prerequisite itself');
select extensions.ok((select relrowsecurity and relforcerowsecurity from pg_class
  where oid='private.tuition_registration_orders'::regclass), 'Tuition orders have forced RLS');
select extensions.ok(
  not has_any_column_privilege('authenticated','private.tuition_registration_orders','SELECT')
  and not has_any_column_privilege('authenticated','private.tuition_registration_orders','UPDATE')
  and not has_function_privilege('authenticated',
    'private.s1_pending_seat_count(uuid,uuid,uuid,uuid)','execute'),
  'Clients cannot read private orders or query held seats directly');

select * from extensions.finish();
rollback;
