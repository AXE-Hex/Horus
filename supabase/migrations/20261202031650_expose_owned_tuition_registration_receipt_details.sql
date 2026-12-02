create or replace function public.get_my_tuition_registration(p_semester_id uuid)
returns jsonb language plpgsql stable security definer set search_path=''
as $f$
declare v_result jsonb;
begin
 if auth.uid() is null or not public.is_active_university_member() or not public.has_permission('courses.enroll') then
   raise exception using errcode='42501',message='forbidden';
 end if;
 select jsonb_build_object(
  'status',case when o.status='pending_payment' and o.hold_expires_at<=now() then 'hold_expired' else o.status end,
  'hold_expires_at',o.hold_expires_at,'invoice_id',o.invoice_id,'invoice_status',i.status,
  'order_id',o.id,'semester_id',o.semester_id,'credits',o.credits,'price_per_credit',o.price_per_credit,
  'amount',o.total_amount,'currency',i.currency,'registration_confirmed',o.status='registered',
  'group_id',o.group_id,'group_name',g.name,'section_id',o.section_id,'section_name',s.name,
  'course_ids',to_jsonb(o.course_ids),'submitted_at',o.created_at,'finalized_at',o.finalized_at,
  'courses',coalesce((select jsonb_agg(jsonb_build_object('id',c.id,'code',c.code,'name_en',c.name_en,'name_ar',c.name_ar,'credit_hours',c.credit_hours) order by c.code,c.id) from public.courses c where c.id=any(o.course_ids)),'[]'::jsonb)
 ) into v_result
 from private.tuition_registration_orders o join public.invoices i on i.id=o.invoice_id and i.student_id=o.student_id
 join public.registration_groups g on g.id=o.group_id and g.semester_id=o.semester_id
 join public.registration_sections s on s.id=o.section_id and s.group_id=g.id
 where o.student_id=auth.uid() and o.semester_id=p_semester_id;
 return coalesce(v_result,jsonb_build_object('status','not_submitted','registration_confirmed',false));
end $f$;
revoke all on function public.get_my_tuition_registration(uuid) from public,anon,authenticated;
grant execute on function public.get_my_tuition_registration(uuid) to authenticated;
