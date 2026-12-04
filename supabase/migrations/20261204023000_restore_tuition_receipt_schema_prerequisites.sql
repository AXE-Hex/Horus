-- Restore the schema used by the existing receipt and seat-allocation readers.
-- Mirrors the primary database's existing tuition tables without seeding a
-- price, issuing an invoice, or enabling a registration flow.


create table if not exists private.tuition_credit_rates (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  college_id uuid NOT NULL,
  department_id uuid,
  academic_year text NOT NULL,
  study_level smallint DEFAULT 0 NOT NULL,
  price_per_credit numeric(12,2) NOT NULL,
  previous_rate_id uuid,
  annual_increase_pct numeric(5,2),
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  CONSTRAINT tuition_credit_rates_academic_year_check CHECK ((academic_year ~ '^[0-9]{4}/[0-9]{4}$'::text)),
  CONSTRAINT tuition_credit_rates_annual_increase_pct_check CHECK (((annual_increase_pct >= (5)::numeric) AND (annual_increase_pct <= (15)::numeric))),
  CONSTRAINT tuition_credit_rates_check CHECK (((previous_rate_id IS NULL) = (annual_increase_pct IS NULL))),
  CONSTRAINT tuition_credit_rates_price_per_credit_check CHECK ((price_per_credit > (0)::numeric)),
  CONSTRAINT tuition_credit_rates_study_level_check CHECK (((study_level >= 0) AND (study_level <= 10))),
  CONSTRAINT tuition_credit_rates_pkey PRIMARY KEY (id),
  CONSTRAINT tuition_credit_rates_college_id_department_id_academic_year_key UNIQUE NULLS NOT DISTINCT (college_id, department_id, academic_year, study_level),
  CONSTRAINT tuition_credit_rates_college_id_fkey FOREIGN KEY (college_id) REFERENCES public.colleges(id),
  CONSTRAINT tuition_credit_rates_department_id_fkey FOREIGN KEY (department_id) REFERENCES public.departments(id),
  CONSTRAINT tuition_credit_rates_previous_rate_id_fkey FOREIGN KEY (previous_rate_id) REFERENCES private.tuition_credit_rates(id)
);

alter table private.tuition_credit_rates enable row level security;
alter table private.tuition_credit_rates force row level security;
revoke all on private.tuition_credit_rates from public, anon, authenticated;

create index if not exists idx_fk_tuition_credit_rates_0578ee49e3a7 on private.tuition_credit_rates USING btree (department_id);

create index if not exists idx_fk_tuition_credit_rates_5847d742f765 on private.tuition_credit_rates USING btree (previous_rate_id);

create table if not exists private.tuition_registration_orders (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  student_id uuid NOT NULL,
  semester_id uuid NOT NULL,
  group_id uuid NOT NULL,
  section_id uuid NOT NULL,
  course_ids uuid[] NOT NULL,
  credits integer NOT NULL,
  rate_id uuid NOT NULL,
  price_per_credit numeric(12,2) NOT NULL,
  total_amount numeric(14,2) NOT NULL,
  invoice_id uuid NOT NULL,
  status text DEFAULT 'pending_payment'::text NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  finalized_at timestamp with time zone,
  review_reason text,
  hold_expires_at timestamp with time zone NOT NULL,
  CONSTRAINT tuition_hold_after_creation CHECK ((hold_expires_at > created_at)),
  CONSTRAINT tuition_registration_orders_check CHECK ((total_amount = ((credits)::numeric * price_per_credit))),
  CONSTRAINT tuition_registration_orders_course_ids_check CHECK ((cardinality(course_ids) > 0)),
  CONSTRAINT tuition_registration_orders_credits_check CHECK ((credits > 0)),
  CONSTRAINT tuition_registration_orders_price_per_credit_check CHECK ((price_per_credit > (0)::numeric)),
  CONSTRAINT tuition_registration_orders_status_check CHECK ((status = ANY (ARRAY['pending_payment'::text, 'paid_pending_registration'::text, 'registered'::text, 'payment_review'::text]))),
  CONSTRAINT tuition_registration_orders_pkey PRIMARY KEY (id),
  CONSTRAINT tuition_registration_orders_invoice_id_key UNIQUE (invoice_id),
  CONSTRAINT tuition_registration_orders_student_id_semester_id_key UNIQUE (student_id, semester_id),
  CONSTRAINT tuition_registration_orders_group_id_fkey FOREIGN KEY (group_id) REFERENCES public.registration_groups(id),
  CONSTRAINT tuition_registration_orders_invoice_id_fkey FOREIGN KEY (invoice_id) REFERENCES public.invoices(id) ON DELETE RESTRICT,
  CONSTRAINT tuition_registration_orders_rate_id_fkey FOREIGN KEY (rate_id) REFERENCES private.tuition_credit_rates(id),
  CONSTRAINT tuition_registration_orders_section_id_fkey FOREIGN KEY (section_id) REFERENCES public.registration_sections(id),
  CONSTRAINT tuition_registration_orders_semester_id_fkey FOREIGN KEY (semester_id) REFERENCES public.semesters(id),
  CONSTRAINT tuition_registration_orders_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.profiles(id)
);

alter table private.tuition_registration_orders enable row level security;
alter table private.tuition_registration_orders force row level security;
revoke all on private.tuition_registration_orders from public, anon, authenticated;

create index if not exists idx_fk_tuition_registration_orders_5ea816244760 on private.tuition_registration_orders USING btree (semester_id);

create index if not exists idx_fk_tuition_registration_orders_d60a9aab22b6 on private.tuition_registration_orders USING btree (group_id);

create index if not exists idx_fk_tuition_registration_orders_ef68a579e790 on private.tuition_registration_orders USING btree (section_id);

create index if not exists idx_fk_tuition_registration_orders_60a9bb0800e2 on private.tuition_registration_orders USING btree (rate_id);

create index if not exists tuition_pending_holds_scope_idx on private.tuition_registration_orders USING btree (group_id, section_id, hold_expires_at) WHERE (status = ANY (ARRAY['pending_payment'::text, 'paid_pending_registration'::text]));

CREATE OR REPLACE FUNCTION private.s1_pending_seat_count(p_group_id uuid, p_section_id uuid, p_course_id uuid, p_exclude_student uuid)
 RETURNS integer
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
 SELECT count(*)::int FROM private.tuition_registration_orders o
 WHERE o.group_id=p_group_id AND (p_section_id IS NULL OR o.section_id=p_section_id)
 AND (p_course_id IS NULL OR p_course_id=ANY(o.course_ids))
 AND o.student_id IS DISTINCT FROM p_exclude_student
 AND ((o.status='pending_payment' AND o.hold_expires_at>now()) OR o.status='paid_pending_registration');
$function$;

revoke all on function private.s1_pending_seat_count(uuid,uuid,uuid,uuid) from public, anon, authenticated;
