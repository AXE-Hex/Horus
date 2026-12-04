begin;
create extension if not exists pgtap with schema extensions;
select extensions.plan(4);
select extensions.ok(
  not has_any_column_privilege('authenticated',format('public.%I',t),'INSERT')
  and not has_any_column_privilege('authenticated',format('public.%I',t),'UPDATE')
  and not has_table_privilege('authenticated',format('public.%I',t),'DELETE'),
  format('Authenticated clients have no direct write grant on %I',t)
)
from unnest(array['invoices','payment_transactions','student_registrations','student_course_registrations']) t;
select * from extensions.finish();
rollback;
