


SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;


CREATE SCHEMA IF NOT EXISTS "public";


ALTER SCHEMA "public" OWNER TO "pg_database_owner";


COMMENT ON SCHEMA "public" IS 'standard public schema';



CREATE SCHEMA IF NOT EXISTS "storage";


ALTER SCHEMA "storage" OWNER TO "supabase_admin";


CREATE TYPE "public"."ai_model_type" AS ENUM (
    'gpa_predictor',
    'cheat_detector',
    'course_recommender',
    'dropout_risk',
    'grade_forecast'
);


ALTER TYPE "public"."ai_model_type" OWNER TO "postgres";


CREATE TYPE "public"."announcement_priority" AS ENUM (
    'normal',
    'important',
    'urgent'
);


ALTER TYPE "public"."announcement_priority" OWNER TO "postgres";


CREATE TYPE "public"."attendance_status" AS ENUM (
    'present',
    'absent',
    'late',
    'excused'
);


ALTER TYPE "public"."attendance_status" OWNER TO "postgres";


CREATE TYPE "public"."audit_action" AS ENUM (
    'create',
    'update',
    'delete',
    'login',
    'logout',
    'toggle_status',
    'role_change',
    'password_reset',
    'view',
    'export',
    'import',
    'approve',
    'reject'
);


ALTER TYPE "public"."audit_action" OWNER TO "postgres";


CREATE TYPE "public"."borrow_status" AS ENUM (
    'reserved',
    'borrowed',
    'returned',
    'overdue',
    'lost'
);


ALTER TYPE "public"."borrow_status" OWNER TO "postgres";


CREATE TYPE "public"."day_of_week" AS ENUM (
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
    'sunday'
);


ALTER TYPE "public"."day_of_week" OWNER TO "postgres";


CREATE TYPE "public"."encryption_context" AS ENUM (
    'national_id',
    'bank_account',
    'medical',
    'grade',
    'financial'
);


ALTER TYPE "public"."encryption_context" OWNER TO "postgres";


CREATE TYPE "public"."enrollment_status" AS ENUM (
    'pending',
    'approved',
    'rejected',
    'withdrawn',
    'cancelled'
);


ALTER TYPE "public"."enrollment_status" OWNER TO "postgres";


CREATE TYPE "public"."exam_status" AS ENUM (
    'draft',
    'published',
    'in_progress',
    'completed',
    'cancelled'
);


ALTER TYPE "public"."exam_status" OWNER TO "postgres";


CREATE TYPE "public"."file_type" AS ENUM (
    'pdf',
    'docx',
    'pptx',
    'xlsx',
    'image',
    'video',
    'other'
);


ALTER TYPE "public"."file_type" OWNER TO "postgres";


CREATE TYPE "public"."forum_category" AS ENUM (
    'general',
    'academic',
    'social',
    'feedback'
);


ALTER TYPE "public"."forum_category" OWNER TO "postgres";


CREATE TYPE "public"."library_item_type" AS ENUM (
    'book',
    'journal',
    'thesis',
    'research_paper',
    'e_resource',
    'video'
);


ALTER TYPE "public"."library_item_type" OWNER TO "postgres";


CREATE TYPE "public"."message_status" AS ENUM (
    'sent',
    'delivered',
    'read',
    'deleted'
);


ALTER TYPE "public"."message_status" OWNER TO "postgres";


CREATE TYPE "public"."notif_channel" AS ENUM (
    'in_app',
    'email',
    'sms',
    'push'
);


ALTER TYPE "public"."notif_channel" OWNER TO "postgres";


CREATE TYPE "public"."notif_delivery_status" AS ENUM (
    'pending',
    'sent',
    'delivered',
    'failed',
    'bounced'
);


ALTER TYPE "public"."notif_delivery_status" OWNER TO "postgres";


CREATE TYPE "public"."notification_type" AS ENUM (
    'info',
    'warning',
    'success',
    'error'
);


ALTER TYPE "public"."notification_type" OWNER TO "postgres";


CREATE TYPE "public"."payment_gateway_type" AS ENUM (
    'paymob',
    'stripe',
    'cash',
    'bank_transfer',
    'wallet'
);


ALTER TYPE "public"."payment_gateway_type" OWNER TO "postgres";


CREATE TYPE "public"."payment_method" AS ENUM (
    'cash',
    'card',
    'bank_transfer',
    'paymob',
    'stripe',
    'wallet'
);


ALTER TYPE "public"."payment_method" OWNER TO "postgres";


CREATE TYPE "public"."payment_status" AS ENUM (
    'pending',
    'paid',
    'overdue',
    'refunded'
);


ALTER TYPE "public"."payment_status" OWNER TO "postgres";


CREATE TYPE "public"."post_type" AS ENUM (
    'text',
    'image',
    'video',
    'link',
    'announcement'
);


ALTER TYPE "public"."post_type" OWNER TO "postgres";


CREATE TYPE "public"."question_type" AS ENUM (
    'mcq',
    'true_false',
    'short_answer',
    'essay',
    'file_upload'
);


ALTER TYPE "public"."question_type" OWNER TO "postgres";


CREATE TYPE "public"."scholarship_status" AS ENUM (
    'open',
    'applied',
    'under_review',
    'awarded',
    'rejected',
    'expired'
);


ALTER TYPE "public"."scholarship_status" OWNER TO "postgres";


CREATE TYPE "public"."session_device" AS ENUM (
    'mobile',
    'desktop',
    'tablet',
    'unknown'
);


ALTER TYPE "public"."session_device" OWNER TO "postgres";


CREATE TYPE "public"."support_ticket_status" AS ENUM (
    'open',
    'in_progress',
    'resolved',
    'closed'
);


ALTER TYPE "public"."support_ticket_status" OWNER TO "postgres";


CREATE TYPE "public"."sync_status" AS ENUM (
    'pending',
    'synced',
    'failed',
    'skipped',
    'retry'
);


ALTER TYPE "public"."sync_status" OWNER TO "postgres";


CREATE TYPE "public"."user_role" AS ENUM (
    'rector',
    'dean',
    'department_head',
    'assistant_hod',
    'academic_coordinator',
    'professor',
    'lecturer',
    'teaching_assistant',
    'registrar_officer',
    'academic_advisor',
    'librarian',
    'freshman',
    'regular_student',
    'student',
    'class_representative',
    'alumni',
    'dorm_supervisor',
    'security_officer',
    'guest',
    'parent',
    'recruiter'
);


ALTER TYPE "public"."user_role" OWNER TO "postgres";


CREATE TYPE "public"."virtual_class_status" AS ENUM (
    'scheduled',
    'live',
    'ended',
    'cancelled'
);


ALTER TYPE "public"."virtual_class_status" OWNER TO "postgres";


CREATE TYPE "storage"."buckettype" AS ENUM (
    'STANDARD',
    'ANALYTICS',
    'VECTOR'
);


ALTER TYPE "storage"."buckettype" OWNER TO "supabase_storage_admin";


CREATE OR REPLACE FUNCTION "public"."assign_student_advisor"("p_student_id" "uuid", "p_advisor_id" "uuid") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'auth'
    AS $$
BEGIN
  IF (SELECT auth.uid()) IS NULL
     OR NOT public.has_permission('students.assign_advisor') THEN
    RAISE EXCEPTION 'insufficient privilege' USING ERRCODE = '42501';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.profiles p
    JOIN public.user_roles ur ON ur.user_id = p.id
    JOIN public.role_definitions rd ON rd.id = ur.role_id AND rd.is_active
    WHERE p.id = p_student_id AND p.is_active AND NOT p.is_banned AND p.deleted_at IS NULL
      AND rd.code IN ('student', 'regular_student', 'freshman')
      AND ur.granted_at <= now() AND (ur.expires_at IS NULL OR ur.expires_at > now())
  ) OR (p_advisor_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM public.profiles p
    JOIN public.user_roles ur ON ur.user_id = p.id
    JOIN public.role_definitions rd ON rd.id = ur.role_id AND rd.is_active
    WHERE p.id = p_advisor_id AND p.is_active AND NOT p.is_banned AND p.deleted_at IS NULL
      AND rd.code = 'academic_advisor'
      AND ur.granted_at <= now() AND (ur.expires_at IS NULL OR ur.expires_at > now())
  )) THEN
    RAISE EXCEPTION 'student or advisor is unavailable' USING ERRCODE = '22023';
  END IF;
  IF NOT public.has_permission('colleges.manage') AND EXISTS (
    SELECT 1
    FROM public.profiles student
    LEFT JOIN public.profiles caller ON caller.id = (SELECT auth.uid())
    WHERE student.id = p_student_id
      AND student.college_id IS DISTINCT FROM caller.college_id
  ) THEN
    RAISE EXCEPTION 'student is outside the caller college' USING ERRCODE = '42501';
  END IF;
  IF p_advisor_id IS NOT NULL AND EXISTS (
    SELECT 1
    FROM public.profiles student
    JOIN public.profiles advisor ON advisor.id = p_advisor_id
    WHERE student.id = p_student_id
      AND student.college_id IS DISTINCT FROM advisor.college_id
  ) THEN
    RAISE EXCEPTION 'advisor must belong to the student college' USING ERRCODE = '22023';
  END IF;
  UPDATE public.profiles SET advisor_id = p_advisor_id WHERE id = p_student_id;
END;
$$;


ALTER FUNCTION "public"."assign_student_advisor"("p_student_id" "uuid", "p_advisor_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."can_access_course"("p_course_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'auth'
    AS $$
  SELECT public.get_my_role() IS NOT NULL AND EXISTS (
    SELECT 1 FROM public.courses c
    WHERE c.id = p_course_id AND (
      public.can_teach_course(c.id)
      OR public.can_manage_course(c.id)
      OR public.can_manage_department(c.department_id)
      OR EXISTS (SELECT 1 FROM public.enrollments e
                 WHERE e.course_id = c.id AND e.student_id = (SELECT auth.uid())
                   AND e.status = 'approved' AND public.has_permission('courses.enroll'))
      OR EXISTS (SELECT 1 FROM public.enrollments e
                 WHERE e.course_id = c.id AND e.status = 'approved'
                   AND public.can_review_student(e.student_id))
    )
  );
$$;


ALTER FUNCTION "public"."can_access_course"("p_course_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."can_access_storage_conversation"("p_conversation_id" "text") RETURNS boolean
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'auth'
    AS $_$
DECLARE
  v_conversation_id uuid;
BEGIN
  IF NOT public.is_active_university_member() OR p_conversation_id IS NULL OR p_conversation_id !~*
     '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' THEN
    RETURN false;
  END IF;
  v_conversation_id := p_conversation_id::uuid;
  RETURN EXISTS (
    SELECT 1 FROM public.conversation_members cm
    WHERE cm.conversation_id = v_conversation_id
      AND cm.user_id = (SELECT auth.uid())
  );
END;
$_$;


ALTER FUNCTION "public"."can_access_storage_conversation"("p_conversation_id" "text") OWNER TO "postgres";


COMMENT ON FUNCTION "public"."can_access_storage_conversation"("p_conversation_id" "text") IS 'Storage authorization helper bound to auth.uid(); grants access only while the caller is a current conversation member.';



CREATE OR REPLACE FUNCTION "public"."can_browse_course_catalog"("p_course_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'auth'
    AS $$
  SELECT public.get_my_role() IS NOT NULL
    AND public.has_permission('courses.enroll')
    AND EXISTS (
      SELECT 1 FROM public.courses c
      JOIN public.departments d ON d.id = c.department_id
      JOIN public.profiles actor ON actor.id = (SELECT auth.uid())
      WHERE c.id = p_course_id AND c.is_active
        AND actor.is_active AND NOT actor.is_banned
        AND actor.deleted_at IS NULL AND actor.college_id = d.college_id
    );
$$;


ALTER FUNCTION "public"."can_browse_course_catalog"("p_course_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."can_manage_college_departments"("p_college_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'auth'
    AS $$
  SELECT EXISTS (SELECT 1 FROM public.profiles actor
    WHERE actor.id=(SELECT auth.uid()) AND (
      (public.has_permission('departments.manage') AND actor.college_id=p_college_id)
      OR (public.has_permission('colleges.manage') AND actor.college_id IS NULL)));
$$;


ALTER FUNCTION "public"."can_manage_college_departments"("p_college_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."can_manage_course"("p_course_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'auth'
    AS $$
  SELECT EXISTS (SELECT 1 FROM public.courses c
    WHERE c.id = p_course_id AND public.can_manage_course_department(c.department_id));
$$;


ALTER FUNCTION "public"."can_manage_course"("p_course_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."can_manage_course_department"("p_department_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'auth'
    AS $$
  SELECT public.has_permission('courses.manage')
    AND EXISTS (
      SELECT 1 FROM public.departments d
      JOIN public.profiles actor ON actor.id = (SELECT auth.uid())
      WHERE d.id = p_department_id
        AND (actor.department_id = d.id
          OR (public.has_permission('departments.manage')
              AND actor.college_id = d.college_id)
          OR (actor.college_id IS NULL AND public.has_permission('colleges.manage')))
    );
$$;


ALTER FUNCTION "public"."can_manage_course_department"("p_department_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."can_manage_department"("p_department_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'auth'
    AS $$
  SELECT COALESCE((SELECT p.is_active AND NOT p.is_banned FROM public.profiles p
                   WHERE p.id = (SELECT auth.uid())), false)
    AND public.has_permission('departments.manage')
    AND EXISTS (
      SELECT 1
      FROM public.departments d
      JOIN public.profiles actor ON actor.id = (SELECT auth.uid())
      WHERE d.id = p_department_id
        AND (actor.department_id = d.id
          OR (public.has_permission('departments.manage')
              AND actor.college_id = d.college_id)
          OR (actor.college_id IS NULL AND public.has_permission('colleges.manage')))
    );
$$;


ALTER FUNCTION "public"."can_manage_department"("p_department_id" "uuid") OWNER TO "postgres";


COMMENT ON FUNCTION "public"."can_manage_department"("p_department_id" "uuid") IS 'Permission and profile-scope check for department or college leadership; null college is university scope only with colleges.manage.';



CREATE OR REPLACE FUNCTION "public"."can_manage_registration_course"("p_student_id" "uuid", "p_course_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'auth'
    AS $$
  SELECT public.has_permission('registration.manage')
    AND public.can_review_student(p_student_id)
    AND EXISTS (
      SELECT 1 FROM public.profiles target
      JOIN public.courses c ON c.id = p_course_id
      JOIN public.departments d ON d.id = c.department_id
      WHERE target.id = p_student_id AND c.is_active
        AND target.college_id = d.college_id
    );
$$;


ALTER FUNCTION "public"."can_manage_registration_course"("p_student_id" "uuid", "p_course_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."can_request_course_enrollment"("p_course_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'auth'
    AS $$
  SELECT public.can_browse_course_catalog(p_course_id)
    AND public.has_satisfied_course_prerequisites(
      (SELECT auth.uid()), p_course_id);
$$;


ALTER FUNCTION "public"."can_request_course_enrollment"("p_course_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."can_review_student"("p_student_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'auth'
    AS $$
  SELECT (SELECT auth.uid()) IS NOT NULL AND EXISTS (
    SELECT 1
    FROM public.profiles target
    JOIN public.profiles actor ON actor.id = (SELECT auth.uid())
    WHERE target.id = p_student_id
      AND target.is_active AND NOT target.is_banned AND target.deleted_at IS NULL
      AND (
        (target.advisor_id = actor.id AND public.has_permission('students.advise'))
        OR (public.has_permission('students.progress.read')
            AND (actor.department_id = target.department_id
              OR actor.college_id = target.college_id
              OR (actor.college_id IS NULL AND public.has_permission('colleges.manage'))))
        OR (public.has_permission('departments.manage')
            AND (actor.department_id = target.department_id
              OR actor.college_id = target.college_id))
        OR (public.has_permission('courses.manage')
            AND (actor.department_id = target.department_id
              OR (public.has_permission('departments.manage')
                  AND actor.college_id = target.college_id)
              OR (actor.college_id IS NULL AND public.has_permission('colleges.manage'))))
        OR (public.has_permission('colleges.manage')
            AND (actor.college_id IS NULL OR actor.college_id = target.college_id))
        OR (public.has_permission('registration.manage')
            AND (actor.department_id = target.department_id
              OR actor.college_id = target.college_id
              OR (actor.college_id IS NULL AND public.has_permission('colleges.manage'))))
      )
  );
$$;


ALTER FUNCTION "public"."can_review_student"("p_student_id" "uuid") OWNER TO "postgres";


COMMENT ON FUNCTION "public"."can_review_student"("p_student_id" "uuid") IS 'Auth.uid-bound student access for assigned advisors and in-scope academic or registration permissions.';



CREATE OR REPLACE FUNCTION "public"."can_teach_course"("p_course_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'auth'
    AS $$
  SELECT public.get_my_role() IS NOT NULL AND EXISTS (
    SELECT 1 FROM public.courses c
    WHERE c.id = p_course_id AND (
      c.professor_id = (SELECT auth.uid())
      OR EXISTS (SELECT 1 FROM public.teaching_assistants ta
                 WHERE ta.course_id = c.id
                   AND ta.profile_id = (SELECT auth.uid()) AND ta.is_active)
    )
  );
$$;


ALTER FUNCTION "public"."can_teach_course"("p_course_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."can_upload_storage_course_file"("p_course_id" "text") RETURNS boolean
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'auth'
    AS $_$
DECLARE v_course_id uuid;
BEGIN
  IF (SELECT auth.uid()) IS NULL OR p_course_id !~*
     '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
     OR NOT public.has_permission('materials.upload') THEN
    RETURN false;
  END IF;
  v_course_id := p_course_id::uuid;
  RETURN public.can_teach_course(v_course_id)
    OR public.can_manage_course(v_course_id);
END;
$_$;


ALTER FUNCTION "public"."can_upload_storage_course_file"("p_course_id" "text") OWNER TO "postgres";


COMMENT ON FUNCTION "public"."can_upload_storage_course_file"("p_course_id" "text") IS 'Storage authorization helper bound to auth.uid(); validates a course path and the canonical upload permission plus course assignment.';



CREATE OR REPLACE FUNCTION "public"."course_file_path_matches"("p_file_path" "text", "p_course_id" "uuid", "p_uploader_id" "uuid", "p_file_id" "uuid") RETURNS boolean
    LANGUAGE "sql" IMMUTABLE
    SET "search_path" TO 'pg_catalog'
    AS $_$
  SELECT p_file_path IS NOT NULL AND p_course_id IS NOT NULL
    AND p_uploader_id IS NOT NULL AND p_file_id IS NOT NULL
    AND p_file_path ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/[^/]+$'
    AND split_part(p_file_path, '/', 1) = p_course_id::text
    AND split_part(p_file_path, '/', 2) = p_uploader_id::text
    AND split_part(p_file_path, '/', 3) = p_file_id::text;
$_$;


ALTER FUNCTION "public"."course_file_path_matches"("p_file_path" "text", "p_course_id" "uuid", "p_uploader_id" "uuid", "p_file_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."enforce_client_record_identity"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    SET "search_path" TO 'pg_catalog'
    AS $$
DECLARE column_name text;
BEGIN
  IF current_user IN ('authenticated','anon') THEN
    FOREACH column_name IN ARRAY TG_ARGV LOOP
      IF to_jsonb(NEW)->column_name IS DISTINCT FROM to_jsonb(OLD)->column_name THEN
        RAISE EXCEPTION 'record identity is immutable' USING ERRCODE='42501';
      END IF;
    END LOOP;
  END IF;
  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."enforce_client_record_identity"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."enforce_message_reply_scope"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public'
    AS $$
BEGIN
  IF NEW.reply_to_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM public.messages m WHERE m.id=NEW.reply_to_id
      AND m.conversation_id=NEW.conversation_id AND m.deleted_at IS NULL) THEN
    RAISE EXCEPTION 'reply must reference a live message in the same conversation' USING ERRCODE='23503';
  END IF;
  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."enforce_message_reply_scope"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."enforce_payment_integrity"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public'
    AS $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.invoices i WHERE i.id=NEW.invoice_id
    AND i.student_id=NEW.student_id AND i.currency=NEW.currency) THEN
    RAISE EXCEPTION 'payment invoice identity or currency mismatch' USING ERRCODE='23514';
  END IF;
  IF TG_OP='UPDATE' AND OLD.status='paid' AND (NEW.status NOT IN ('paid','refunded')
    OR NEW.invoice_id IS DISTINCT FROM OLD.invoice_id
    OR NEW.student_id IS DISTINCT FROM OLD.student_id
    OR NEW.amount IS DISTINCT FROM OLD.amount
    OR NEW.currency IS DISTINCT FROM OLD.currency
    OR NEW.transaction_ref IS DISTINCT FROM OLD.transaction_ref) THEN
    RAISE EXCEPTION 'settled payment cannot regress' USING ERRCODE='23514';
  END IF;
  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."enforce_payment_integrity"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."fn_encrypt_field"("p_target_id" "uuid", "p_context" "public"."encryption_context", "p_table_name" "text", "p_plain_text" "text") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'extensions'
    AS $$
DECLARE
  v_key_hash TEXT;
  v_cipher_text BYTEA;
BEGIN
  -- Get encryption key for context
  SELECT key_hash INTO v_key_hash FROM public.encryption_keys WHERE context = p_context;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Encryption key not found for context %', p_context;
  END IF;

  -- Encrypt
  v_cipher_text := pgp_sym_encrypt(p_plain_text, v_key_hash);

  -- Store
  INSERT INTO public.encrypted_data (target_id, target_table, context, cipher_text)
  VALUES (p_target_id, p_table_name, p_context, v_cipher_text)
  ON CONFLICT (target_id, target_table, context)
  DO UPDATE SET cipher_text = v_cipher_text, updated_at = now();
END;
$$;


ALTER FUNCTION "public"."fn_encrypt_field"("p_target_id" "uuid", "p_context" "public"."encryption_context", "p_table_name" "text", "p_plain_text" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_advisor_directory"("p_college_id" "uuid" DEFAULT NULL::"uuid", "p_assigned_to_me" boolean DEFAULT false, "p_unassigned_only" boolean DEFAULT false) RETURNS TABLE("id" "uuid", "full_name" "text", "email" "text", "student_id" "text", "avatar_url" "text", "advisor_id" "uuid", "department_id" "uuid", "college_id" "uuid")
    LANGUAGE "plpgsql" STABLE SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'auth'
    AS $$
BEGIN
  IF (SELECT auth.uid()) IS NULL
     OR NOT public.has_permission('students.advise') THEN
    RAISE EXCEPTION 'insufficient privilege' USING ERRCODE = '42501';
  END IF;
  IF NOT public.has_permission('students.assign_advisor')
     AND NOT p_assigned_to_me THEN
    RAISE EXCEPTION 'advisor access is limited to assigned students'
      USING ERRCODE = '42501';
  END IF;
  IF public.has_permission('students.assign_advisor')
     AND NOT public.has_permission('colleges.manage')
     AND (p_college_id IS NULL OR p_college_id IS DISTINCT FROM (
       SELECT p.college_id FROM public.profiles p WHERE p.id = (SELECT auth.uid())
     )) THEN
    RAISE EXCEPTION 'directory access is limited to the caller college'
      USING ERRCODE = '42501';
  END IF;
  RETURN QUERY
  SELECT p.id, p.full_name, p.email, p.student_id, p.avatar_url,
         p.advisor_id, p.department_id, p.college_id
  FROM public.profiles p
  WHERE p.is_active AND NOT p.is_banned AND p.deleted_at IS NULL
    AND (p_college_id IS NULL OR p.college_id = p_college_id)
    AND (p_assigned_to_me IS FALSE OR p.advisor_id = (SELECT auth.uid()))
    AND (p_unassigned_only IS FALSE OR p.advisor_id IS NULL)
    AND EXISTS (
      SELECT 1 FROM public.user_roles ur
      JOIN public.role_definitions rd ON rd.id = ur.role_id AND rd.is_active
      WHERE ur.user_id = p.id
        AND rd.code IN ('student', 'regular_student', 'freshman')
        AND (ur.expires_at IS NULL OR ur.expires_at > now())
    )
  ORDER BY p.full_name;
END;
$$;


ALTER FUNCTION "public"."get_advisor_directory"("p_college_id" "uuid", "p_assigned_to_me" boolean, "p_unassigned_only" boolean) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_my_profile_private"() RETURNS TABLE("email" "text", "phone" "text", "bio" "text", "bio_ar" "text", "national_id" "text", "nationality" "text", "student_id" "text", "advisor_id" "uuid", "warning_level" integer, "is_verified" boolean, "tags" "text"[], "is_banned" boolean, "is_active" boolean)
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'auth'
    AS $$
  SELECT p.email, p.phone, p.bio, p.bio_ar, p.national_id, p.nationality,
         p.student_id, p.advisor_id, p.warning_level, p.is_verified, p.tags,
         p.is_banned, p.is_active
  FROM public.profiles p
  WHERE p.id = (SELECT auth.uid()) AND public.get_my_role() IS NOT NULL;
$$;


ALTER FUNCTION "public"."get_my_profile_private"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."get_my_role"() RETURNS "public"."user_role"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'auth'
    AS $$
  SELECT rd.code::public.user_role
  FROM public.user_roles ur
  JOIN public.role_definitions rd ON rd.id = ur.role_id AND rd.is_active
  WHERE ur.user_id = (SELECT auth.uid())
    AND ur.granted_at <= now()
      AND (ur.expires_at IS NULL OR ur.expires_at > now())
    AND EXISTS (SELECT 1 FROM public.profiles p
      WHERE p.id = ur.user_id AND p.is_active AND NOT p.is_banned AND p.deleted_at IS NULL)
    AND rd.code = ANY (ARRAY(SELECT unnest(enum_range(NULL::public.user_role))::text))
  ORDER BY rd.priority ASC, rd.code ASC
  LIMIT 1;
$$;


ALTER FUNCTION "public"."get_my_role"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."handle_new_user"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'auth'
    AS $$
DECLARE
  guest_role_id uuid;
BEGIN
  SELECT id INTO guest_role_id
  FROM public.role_definitions
  WHERE code = 'guest' AND is_active;

  IF guest_role_id IS NULL THEN
    RAISE EXCEPTION 'active guest role is required for self signup';
  END IF;

  INSERT INTO public.profiles (
    id, email, full_name, full_name_ar, is_active, created_at, updated_at
  ) VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NULLIF(NEW.raw_user_meta_data->>'full_name', ''), split_part(NEW.email, '@', 1)),
    NEW.raw_user_meta_data->>'full_name_ar',
    TRUE,
    now(),
    now()
  );

  INSERT INTO public.user_roles (user_id, role_id)
  VALUES (NEW.id, guest_role_id);

  INSERT INTO public.user_preferences (user_id) VALUES (NEW.id);
  INSERT INTO public.notification_preferences (user_id) VALUES (NEW.id);

  RETURN NEW;
END;
$$;


ALTER FUNCTION "public"."handle_new_user"() OWNER TO "postgres";


COMMENT ON FUNCTION "public"."handle_new_user"() IS 'Creates a least-privilege guest profile for self-signups; role metadata is never used for authorization.';



CREATE OR REPLACE FUNCTION "public"."has_permission"("p_permission_code" "text") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'auth'
    AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.user_roles ur
    JOIN public.role_definitions rd ON rd.id = ur.role_id AND rd.is_active
    JOIN public.role_permissions rp ON rp.role_id = rd.id
    JOIN public.permissions p ON p.id = rp.permission_id
    JOIN public.profiles pr ON pr.id = ur.user_id
    WHERE ur.user_id = (SELECT auth.uid())
      AND ur.granted_at <= now()
      AND (ur.expires_at IS NULL OR ur.expires_at > now())
      AND rd.code = ANY (ARRAY(SELECT unnest(enum_range(NULL::public.user_role))::text))
      AND p.code = p_permission_code
      AND pr.is_active AND NOT pr.is_banned AND pr.deleted_at IS NULL
  );
$$;


ALTER FUNCTION "public"."has_permission"("p_permission_code" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."has_satisfied_course_prerequisites"("p_student_id" "uuid", "p_course_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'auth'
    AS $$
  SELECT (p_student_id = (SELECT auth.uid())
      OR (public.has_permission('registration.manage')
          AND public.can_review_student(p_student_id)))
    AND NOT EXISTS (
      SELECT 1 FROM public.course_prerequisites cp
      WHERE cp.course_id = p_course_id
        AND NOT EXISTS (
          SELECT 1 FROM public.grades g
          WHERE g.student_id = p_student_id
            AND g.course_id = cp.prerequisite_course_id
            AND g.is_published AND g.total >= cp.minimum_grade
        )
  );
$$;


ALTER FUNCTION "public"."has_satisfied_course_prerequisites"("p_student_id" "uuid", "p_course_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."is_active_university_member"() RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'auth'
    AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.user_roles ur
    JOIN public.role_definitions rd ON rd.id = ur.role_id AND rd.is_active
    JOIN public.profiles p ON p.id = ur.user_id
    WHERE ur.user_id = (SELECT auth.uid()) AND ur.granted_at <= now()
      AND (ur.expires_at IS NULL OR ur.expires_at > now())
      AND p.is_active AND NOT p.is_banned AND p.deleted_at IS NULL
      AND rd.code = ANY (ARRAY(SELECT unnest(enum_range(NULL::public.user_role))::text))
      AND rd.code NOT IN ('guest', 'parent', 'recruiter')
  );
$$;


ALTER FUNCTION "public"."is_active_university_member"() OWNER TO "postgres";


COMMENT ON FUNCTION "public"."is_active_university_member"() IS 'Account-wide restrictive boundary; existing permissive policies still decide each operation and scope.';



CREATE OR REPLACE FUNCTION "public"."is_conversation_creator"("p_conversation_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'auth'
    AS $$
  SELECT public.is_active_university_member() AND EXISTS (
    SELECT 1 FROM public.conversations c
    WHERE c.id=p_conversation_id AND c.created_by=(SELECT auth.uid()));
$$;


ALTER FUNCTION "public"."is_conversation_creator"("p_conversation_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."is_conversation_member"("p_conversation_id" "uuid") RETURNS boolean
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'auth'
    AS $$
  SELECT public.is_active_university_member() AND EXISTS (
    SELECT 1 FROM public.conversation_members cm
    WHERE cm.conversation_id=p_conversation_id AND cm.user_id=(SELECT auth.uid()));
$$;


ALTER FUNCTION "public"."is_conversation_member"("p_conversation_id" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."update_my_profile"("p_full_name" "text", "p_phone" "text", "p_bio" "text", "p_avatar_url" "text" DEFAULT NULL::"text") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public', 'auth'
    AS $$
BEGIN
  IF public.get_my_role() IS NULL THEN
    RAISE EXCEPTION 'authentication required' USING ERRCODE = '42501';
  END IF;
  UPDATE public.profiles
  SET full_name = p_full_name,
      phone = p_phone,
      bio = p_bio,
      avatar_url = COALESCE(p_avatar_url, avatar_url)
  WHERE id = (SELECT auth.uid());
END;
$$;


ALTER FUNCTION "public"."update_my_profile"("p_full_name" "text", "p_phone" "text", "p_bio" "text", "p_avatar_url" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."update_student_count"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'pg_catalog', 'public'
    AS $$
BEGIN
  -- Handle DELETES or Updates where college/dept changes
  IF (TG_OP = 'DELETE' OR TG_OP = 'UPDATE') THEN
    IF OLD.college_id IS NOT NULL THEN
      UPDATE public.colleges SET student_count = student_count - 1 WHERE id = OLD.college_id AND student_count > 0;
    END IF;
    IF OLD.department_id IS NOT NULL THEN
      UPDATE public.departments SET student_count = student_count - 1 WHERE id = OLD.department_id AND student_count > 0;
    END IF;
  END IF;

  -- Handle INSERTS or Updates where college/dept changes
  IF (TG_OP = 'INSERT' OR TG_OP = 'UPDATE') THEN
    IF NEW.college_id IS NOT NULL THEN
      UPDATE public.colleges SET student_count = student_count + 1 WHERE id = NEW.college_id;
    END IF;
    IF NEW.department_id IS NOT NULL THEN
      UPDATE public.departments SET student_count = student_count + 1 WHERE id = NEW.department_id;
    END IF;
  END IF;

  RETURN NULL;
END;
$$;


ALTER FUNCTION "public"."update_student_count"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "storage"."allow_any_operation"("expected_operations" "text"[]) RETURNS boolean
    LANGUAGE "sql" STABLE
    AS $$
  WITH current_operation AS (
    SELECT storage.operation() AS raw_operation
  ),
  normalized AS (
    SELECT CASE
      WHEN raw_operation LIKE 'storage.%' THEN substr(raw_operation, 9)
      ELSE raw_operation
    END AS current_operation
    FROM current_operation
  )
  SELECT EXISTS (
    SELECT 1
    FROM normalized n
    CROSS JOIN LATERAL unnest(expected_operations) AS expected_operation
    WHERE expected_operation IS NOT NULL
      AND expected_operation <> ''
      AND n.current_operation = CASE
        WHEN expected_operation LIKE 'storage.%' THEN substr(expected_operation, 9)
        ELSE expected_operation
      END
  );
$$;


ALTER FUNCTION "storage"."allow_any_operation"("expected_operations" "text"[]) OWNER TO "supabase_storage_admin";


CREATE OR REPLACE FUNCTION "storage"."allow_only_operation"("expected_operation" "text") RETURNS boolean
    LANGUAGE "sql" STABLE
    AS $$
  WITH current_operation AS (
    SELECT storage.operation() AS raw_operation
  ),
  normalized AS (
    SELECT
      CASE
        WHEN raw_operation LIKE 'storage.%' THEN substr(raw_operation, 9)
        ELSE raw_operation
      END AS current_operation,
      CASE
        WHEN expected_operation LIKE 'storage.%' THEN substr(expected_operation, 9)
        ELSE expected_operation
      END AS requested_operation
    FROM current_operation
  )
  SELECT CASE
    WHEN requested_operation IS NULL OR requested_operation = '' THEN FALSE
    ELSE COALESCE(current_operation = requested_operation, FALSE)
  END
  FROM normalized;
$$;


ALTER FUNCTION "storage"."allow_only_operation"("expected_operation" "text") OWNER TO "supabase_storage_admin";


CREATE OR REPLACE FUNCTION "storage"."can_insert_object"("bucketid" "text", "name" "text", "owner" "uuid", "metadata" "jsonb") RETURNS "void"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
  INSERT INTO "storage"."objects" ("bucket_id", "name", "owner", "metadata") VALUES (bucketid, name, owner, metadata);
  -- hack to rollback the successful insert
  RAISE sqlstate 'PT200' using
  message = 'ROLLBACK',
  detail = 'rollback successful insert';
END
$$;


ALTER FUNCTION "storage"."can_insert_object"("bucketid" "text", "name" "text", "owner" "uuid", "metadata" "jsonb") OWNER TO "supabase_storage_admin";


CREATE OR REPLACE FUNCTION "storage"."enforce_bucket_lifecycle_service_role"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    SET "search_path" TO 'pg_catalog'
    AS $$
BEGIN
  IF current_user::text IS DISTINCT FROM TG_ARGV[0]
     AND (
       OLD.lifecycle_configuration IS DISTINCT FROM NEW.lifecycle_configuration
       OR OLD.lifecycle_configuration_generation IS DISTINCT FROM NEW.lifecycle_configuration_generation
     ) THEN
    -- AFTER runs only after caller RLS has accepted the proposed row. The API
    -- recognizes this specific error after rolling back its permission probe;
    -- direct non-service writes still fail and cannot persist the change.
    RAISE EXCEPTION 'bucket control columns may only be changed by the configured storage service role'
      USING ERRCODE = 'PST01',
            SCHEMA = TG_TABLE_SCHEMA,
            TABLE = TG_TABLE_NAME,
            CONSTRAINT = TG_NAME;
  END IF;

  RETURN NULL;
END;
$$;


ALTER FUNCTION "storage"."enforce_bucket_lifecycle_service_role"() OWNER TO "supabase_storage_admin";


CREATE OR REPLACE FUNCTION "storage"."enforce_bucket_name_length"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
begin
    if length(new.name) > 100 then
        raise exception 'bucket name "%" is too long (% characters). Max is 100.', new.name, length(new.name);
    end if;
    return new;
end;
$$;


ALTER FUNCTION "storage"."enforce_bucket_name_length"() OWNER TO "supabase_storage_admin";


CREATE OR REPLACE FUNCTION "storage"."extension"("name" "text") RETURNS "text"
    LANGUAGE "plpgsql" IMMUTABLE
    AS $$
DECLARE
    _parts text[];
    _filename text;
BEGIN
    -- Split on "/" to get path segments
    SELECT string_to_array(name, '/') INTO _parts;
    -- Get the last path segment (the actual filename)
    SELECT _parts[array_length(_parts, 1)] INTO _filename;
    -- Extract extension: reverse, split on '.', then reverse again
    RETURN reverse(split_part(reverse(_filename), '.', 1));
END
$$;


ALTER FUNCTION "storage"."extension"("name" "text") OWNER TO "supabase_storage_admin";


CREATE OR REPLACE FUNCTION "storage"."filename"("name" "text") RETURNS "text"
    LANGUAGE "plpgsql" IMMUTABLE
    AS $$
DECLARE
    _parts text[];
BEGIN
    SELECT string_to_array(name, '/') INTO _parts;
    RETURN _parts[array_length(_parts, 1)];
END
$$;


ALTER FUNCTION "storage"."filename"("name" "text") OWNER TO "supabase_storage_admin";


CREATE OR REPLACE FUNCTION "storage"."foldername"("name" "text") RETURNS "text"[]
    LANGUAGE "plpgsql" IMMUTABLE
    AS $$
DECLARE
    _parts text[];
BEGIN
    -- Split on "/" to get path segments
    SELECT string_to_array(name, '/') INTO _parts;
    -- Return everything except the last segment
    RETURN _parts[1 : array_length(_parts,1) - 1];
END
$$;


ALTER FUNCTION "storage"."foldername"("name" "text") OWNER TO "supabase_storage_admin";


CREATE OR REPLACE FUNCTION "storage"."get_common_prefix"("p_key" "text", "p_prefix" "text", "p_delimiter" "text") RETURNS "text"
    LANGUAGE "sql" IMMUTABLE
    AS $$
SELECT CASE
    WHEN p_delimiter <> ''
         AND position(p_delimiter IN substring(p_key FROM length(p_prefix) + 1)) > 0
    THEN left(
        p_key,
        length(p_prefix)
            + position(p_delimiter IN substring(p_key FROM length(p_prefix) + 1))
            + length(p_delimiter) - 1
    )
    ELSE NULL
END;
$$;


ALTER FUNCTION "storage"."get_common_prefix"("p_key" "text", "p_prefix" "text", "p_delimiter" "text") OWNER TO "supabase_storage_admin";


CREATE OR REPLACE FUNCTION "storage"."get_size_by_bucket"("noncurrent_versions" "text" DEFAULT 'include'::"text", "delete_markers" "text" DEFAULT 'include'::"text") RETURNS TABLE("size" bigint, "bucket_id" "text")
    LANGUAGE "plpgsql" STABLE
    AS $$
BEGIN
    -- COALESCE first: NULL NOT IN (...) evaluates to NULL (not TRUE), so a
    -- bare NOT IN check silently leaves an explicit NULL argument unreset.
    noncurrent_versions := COALESCE(noncurrent_versions, 'include');
    delete_markers := COALESCE(delete_markers, 'include');
    IF noncurrent_versions NOT IN ('exclude', 'only', 'include') THEN
        noncurrent_versions := 'include';
    END IF;
    IF delete_markers NOT IN ('exclude', 'only', 'include') THEN
        delete_markers := 'include';
    END IF;

    return query
        select sum((metadata->>'size')::bigint)::bigint as size, obj.bucket_id
        from "storage".objects as obj
        where (noncurrent_versions != 'exclude' OR obj.archived_at IS NULL)
          and (noncurrent_versions != 'only' OR obj.archived_at IS NOT NULL)
          and (delete_markers != 'exclude' OR NOT obj.is_delete_marker)
          and (delete_markers != 'only' OR obj.is_delete_marker)
        group by obj.bucket_id;
END
$$;


ALTER FUNCTION "storage"."get_size_by_bucket"("noncurrent_versions" "text", "delete_markers" "text") OWNER TO "supabase_storage_admin";


CREATE OR REPLACE FUNCTION "storage"."list_multipart_uploads_with_delimiter"("bucket_id" "text", "prefix_param" "text", "delimiter_param" "text", "max_keys" integer DEFAULT 100, "next_key_token" "text" DEFAULT ''::"text", "next_upload_token" "text" DEFAULT ''::"text", "raw_prefix_param" "text" DEFAULT NULL::"text") RETURNS TABLE("key" "text", "id" "text", "created_at" timestamp with time zone)
    LANGUAGE "sql" STABLE
    AS $_$
WITH candidates AS (
    SELECT
        upload.key AS object_key,
        CASE
            WHEN position($3 IN substring(upload.key FROM length(coalesce($7, $2)) + 1)) > 0
            THEN left(
                upload.key,
                length(coalesce($7, $2))
                    + position($3 IN substring(upload.key FROM length(coalesce($7, $2)) + 1))
                    + length($3) - 1
            )
            ELSE upload.key
        END AS result_key,
        upload.id,
        upload.created_at,
        position($3 IN substring(upload.key FROM length(coalesce($7, $2)) + 1)) > 0 AS is_common_prefix
    FROM storage.s3_multipart_uploads AS upload
    WHERE upload.bucket_id = $1
      AND upload.key COLLATE "C" LIKE $2 || '%'
), filtered AS (
    SELECT candidate.*
    FROM candidates AS candidate
    WHERE $5 = ''
       OR candidate.result_key COLLATE "C" > $5
       OR (
           candidate.result_key COLLATE "C" = $5
           AND NOT candidate.is_common_prefix
           AND $6 <> ''
           -- A completed or aborted marker repeats the remaining same-key uploads.
           AND COALESCE(
               (candidate.created_at, candidate.id COLLATE "C") > (
                   SELECT marker.created_at, marker.id COLLATE "C"
                   FROM storage.s3_multipart_uploads AS marker
                   WHERE marker.bucket_id = $1
                     AND marker.key COLLATE "C" = $5
                     AND marker.id = $6
               ),
               TRUE
           )
       )
), ranked AS (
    SELECT
        filtered.*,
        row_number() OVER (
            PARTITION BY filtered.result_key COLLATE "C"
            ORDER BY filtered.created_at, filtered.id COLLATE "C"
        ) AS prefix_rank
    FROM filtered
)
SELECT ranked.result_key, ranked.id, ranked.created_at
FROM ranked
WHERE NOT ranked.is_common_prefix OR ranked.prefix_rank = 1
ORDER BY ranked.result_key COLLATE "C", ranked.created_at, ranked.id COLLATE "C"
LIMIT $4;
$_$;


ALTER FUNCTION "storage"."list_multipart_uploads_with_delimiter"("bucket_id" "text", "prefix_param" "text", "delimiter_param" "text", "max_keys" integer, "next_key_token" "text", "next_upload_token" "text", "raw_prefix_param" "text") OWNER TO "supabase_storage_admin";


CREATE OR REPLACE FUNCTION "storage"."list_objects_with_delimiter"("_bucket_id" "text", "prefix_param" "text", "delimiter_param" "text", "max_keys" integer DEFAULT 100, "start_after" "text" DEFAULT ''::"text", "next_token" "text" DEFAULT ''::"text", "sort_order" "text" DEFAULT 'asc'::"text", "noncurrent_versions" "text" DEFAULT 'exclude'::"text", "delete_markers" "text" DEFAULT 'exclude'::"text", "next_token_archived_at" timestamp with time zone DEFAULT NULL::timestamp with time zone, "next_token_version" "text" DEFAULT ''::"text") RETURNS TABLE("name" "text", "id" "uuid", "metadata" "jsonb", "updated_at" timestamp with time zone, "created_at" timestamp with time zone, "last_accessed_at" timestamp with time zone, "version" "text", "archived_at" timestamp with time zone, "is_delete_marker" boolean, "is_versioned" boolean)
    LANGUAGE "plpgsql" STABLE
    AS $_$
DECLARE
    v_peek_name TEXT;
    v_current RECORD;
    v_common_prefix TEXT;

    -- Configuration
    v_is_asc BOOLEAN;
    v_prefix TEXT;
    v_start TEXT;
    v_start_relative TEXT;
    v_upper_bound TEXT;
    v_file_batch_size INT;
    v_version_filter TEXT;

    -- true when noncurrent_versions can return >1 row per name; keeps them
    -- ordered most-recent-first and lets pagination resume mid-key
    v_multi_row BOOLEAN;
    v_name_order TEXT;
    v_exact_range_predicate TEXT;
    v_strict_range_predicate TEXT;
    v_inclusive_range_predicate TEXT;

    -- Seek state for the current name. archived_at is normalized to JavaScript's
    -- millisecond precision and version breaks ties within the same millisecond.
    -- Current rows use 'infinity'; NULL means no tiebreak has been established.
    v_next_seek TEXT;
    v_next_seek_at TIMESTAMPTZ;
    v_next_seek_version TEXT;
    v_next_seek_strict BOOLEAN := false;
    v_cursor_is_folder BOOLEAN;
    v_count INT := 0;
    v_previous_seek TEXT;
    v_previous_seek_at TIMESTAMPTZ;
    v_previous_seek_version TEXT;
    v_previous_count INT;

    -- Dynamic SQL for batch query only
    v_batch_query TEXT;
    v_batch_query_strict TEXT;
    v_delete_marker_peek_query TEXT;
    v_delete_marker_peek_query_strict TEXT;

BEGIN
    -- ========================================================================
    -- INITIALIZATION
    -- ========================================================================
    v_is_asc := lower(coalesce(sort_order, 'asc')) = 'asc';
    v_prefix := coalesce(prefix_param, '');
    v_start := CASE WHEN coalesce(next_token, '') <> '' THEN next_token ELSE coalesce(start_after, '') END;
    v_file_batch_size := LEAST(GREATEST(max_keys * 2, 100), 1000);
    v_next_seek_at := NULL;
    v_next_seek_version := '';

    -- COALESCE first: NULL NOT IN (...) evaluates to NULL (not TRUE), so a
    -- bare NOT IN check silently leaves an explicit NULL argument unreset.
    noncurrent_versions := COALESCE(noncurrent_versions, 'exclude');
    delete_markers := COALESCE(delete_markers, 'exclude');
    IF noncurrent_versions NOT IN ('exclude', 'only', 'include') THEN
        noncurrent_versions := 'exclude';
    END IF;
    IF delete_markers NOT IN ('exclude', 'only', 'include') THEN
        delete_markers := 'exclude';
    END IF;

    v_multi_row := noncurrent_versions IN ('only', 'include');
    v_name_order := CASE WHEN v_is_asc THEN 'ASC' ELSE 'DESC' END;

    v_version_filter := '';
    IF noncurrent_versions = 'exclude' THEN
        v_version_filter := v_version_filter || ' AND o.archived_at IS NULL';
    ELSIF noncurrent_versions = 'only' THEN
        v_version_filter := v_version_filter || ' AND o.archived_at IS NOT NULL';
    END IF;
    IF delete_markers = 'exclude' THEN
        v_version_filter := v_version_filter || ' AND NOT o.is_delete_marker';
    ELSIF delete_markers = 'only' THEN
        v_version_filter := v_version_filter || ' AND o.is_delete_marker';
    END IF;

    -- Calculate upper bound for prefix filtering (bytewise, using COLLATE "C")
    IF v_prefix = '' THEN
        v_upper_bound := NULL;
    ELSE
        v_upper_bound := left(v_prefix, -1) || chr(ascii(right(v_prefix, 1)) + 1);
    END IF;

    -- Keep caller-provided cursors inside the requested prefix range.
    IF v_start <> '' AND v_upper_bound IS NOT NULL THEN
        IF v_is_asc THEN
            IF v_start COLLATE "C" < v_prefix COLLATE "C" THEN
                v_start := '';
            ELSIF v_start COLLATE "C" >= v_upper_bound COLLATE "C" THEN
                RETURN;
            END IF;
        ELSE
            IF v_start COLLATE "C" < v_prefix COLLATE "C" THEN
                RETURN;
            ELSIF v_start COLLATE "C" >= v_upper_bound COLLATE "C" THEN
                v_start := '';
            END IF;
        END IF;
    END IF;

    v_start_relative := substring(v_start FROM length(v_prefix) + 1);

    -- Direction affects only the indexed name range and its ordering. Cursor
    -- state transitions and within-key version ordering stay shared.
    IF v_is_asc THEN
        v_exact_range_predicate := 'TRUE';
        v_strict_range_predicate := 'o.name COLLATE "C" > $2';
        v_inclusive_range_predicate := 'o.name COLLATE "C" >= $2';
        IF v_upper_bound IS NOT NULL THEN
            v_exact_range_predicate := 'o.name COLLATE "C" < $3';
            v_strict_range_predicate := v_strict_range_predicate || ' AND o.name COLLATE "C" < $3';
            v_inclusive_range_predicate := v_inclusive_range_predicate || ' AND o.name COLLATE "C" < $3';
        END IF;
    ELSE
        v_exact_range_predicate := 'TRUE';
        v_strict_range_predicate := 'o.name COLLATE "C" < $2';
        v_inclusive_range_predicate := 'o.name COLLATE "C" < $2';
        IF v_prefix <> '' THEN
            v_exact_range_predicate := 'o.name COLLATE "C" >= $3';
            v_strict_range_predicate := v_strict_range_predicate || ' AND o.name COLLATE "C" >= $3';
            v_inclusive_range_predicate := v_inclusive_range_predicate || ' AND o.name COLLATE "C" >= $3';
        END IF;
    END IF;

    -- Build batch query (dynamic SQL - called infrequently, amortized over many rows)
    -- The multi-row order matches the externally serialized cursor exactly:
    -- archived_at at millisecond precision, then version as the final tiebreak.
    --
    -- When v_multi_row, the seek is a keyset tuple comparison ("name > $2 OR
    -- (name = $2 AND tiebreak)") - Postgres won't split that OR into indexable
    -- form (confirmed even with fully literal values), so as one WHERE clause
    -- it forces a full bucket scan filtered row-by-row. Splitting it into two
    -- independently-indexable branches (exact name match with the tiebreak
    -- filter, vs. strictly-past names) combined with UNION ALL lets each
    -- branch keep name as a real index condition; the outer ORDER BY/LIMIT
    -- re-merges them into the same page the single query used to produce.
    IF v_multi_row THEN
        v_batch_query := format(
            $sql$
            SELECT *
            FROM (
                (
                    SELECT o.name, o.id, o.updated_at, o.created_at,
                           o.last_accessed_at, o.metadata, o.version,
                           o.archived_at, o.is_delete_marker, o.is_versioned
                    FROM storage.objects o
                    WHERE o.bucket_id = $1
                      AND o.name COLLATE "C" = $2
                      AND %s
                      AND NOT $7::boolean
                      AND (
                          $5::timestamptz IS NULL
                          OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < $5
                          OR (
                              COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = $5
                              AND COALESCE(o.version, '') > $6
                          )
                      )
                      %s
                    ORDER BY
                        COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC,
                        COALESCE(o.version, '') ASC
                    LIMIT $4
                )
                UNION ALL
                (
                    SELECT o.name, o.id, o.updated_at, o.created_at,
                           o.last_accessed_at, o.metadata, o.version,
                           o.archived_at, o.is_delete_marker, o.is_versioned
                    FROM storage.objects o
                    WHERE o.bucket_id = $1
                      AND %s
                      %s
                    ORDER BY
                        o.name COLLATE "C" %s,
                        COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC,
                        COALESCE(o.version, '') ASC
                    LIMIT $4
                )
            ) sub
            ORDER BY
                sub.name COLLATE "C" %s,
                COALESCE(date_trunc('milliseconds', sub.archived_at), 'infinity'::timestamptz) DESC,
                COALESCE(sub.version, '') ASC
            LIMIT $4
            $sql$,
            v_exact_range_predicate,
            v_version_filter,
            v_strict_range_predicate,
            v_version_filter,
            v_name_order,
            v_name_order
        );
    ELSE
        v_batch_query := format(
            $sql$
            SELECT o.name, o.id, o.updated_at, o.created_at,
                   o.last_accessed_at, o.metadata, o.version,
                   o.archived_at, o.is_delete_marker, o.is_versioned
            FROM storage.objects o
            WHERE o.bucket_id = $1
              AND %s
              %s
            ORDER BY o.name COLLATE "C" %s, o.archived_at DESC
            LIMIT $4
            $sql$,
            v_inclusive_range_predicate,
            v_version_filter,
            v_name_order
        );

        -- Strict counterpart of the query above: used once the single-row
        -- ASC batch advance (below) has left v_next_seek pointing at the
        -- last row already emitted, so an inclusive predicate would
        -- re-match it forever. Only single-row mode ever sets strict mode,
        -- so this variant is never needed when v_multi_row.
        v_batch_query_strict := format(
            $sql$
            SELECT o.name, o.id, o.updated_at, o.created_at,
                   o.last_accessed_at, o.metadata, o.version,
                   o.archived_at, o.is_delete_marker, o.is_versioned
            FROM storage.objects o
            WHERE o.bucket_id = $1
              AND %s
              %s
            ORDER BY o.name COLLATE "C" %s, o.archived_at DESC
            LIMIT $4
            $sql$,
            v_strict_range_predicate,
            v_version_filter,
            v_name_order
        );
    END IF;

    -- The static peek predicates cannot use the partial delete-marker index
    -- once PL/pgSQL switches to a generic plan because whether
    -- is_delete_marker is required remains parameter-dependent. Reuse the
    -- already-specialized batch query with a one-row limit for this sparse
    -- filter so the plan sees a literal `o.is_delete_marker` predicate.
    IF delete_markers = 'only' THEN
        v_delete_marker_peek_query :=
            'SELECT marker_page.name FROM (' || v_batch_query || ') marker_page LIMIT 1';
        IF NOT v_multi_row THEN
            v_delete_marker_peek_query_strict :=
                'SELECT marker_page.name FROM (' || v_batch_query_strict || ') marker_page LIMIT 1';
        END IF;
    END IF;

    -- ========================================================================
    -- SEEK INITIALIZATION: Determine starting position
    -- ========================================================================
    IF v_start = '' THEN
        IF v_is_asc THEN
            v_next_seek := v_prefix;
        ELSE
            -- DESC without cursor performs one specialized initial seek so
            -- partial current-version and delete-marker indexes remain available.
            EXECUTE format(
                'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1%s%s ORDER BY o.name COLLATE "C" DESC LIMIT 1',
                CASE WHEN v_upper_bound IS NOT NULL
                    THEN ' AND o.name COLLATE "C" >= $2 AND o.name COLLATE "C" < $3'
                    ELSE ''
                END,
                v_version_filter
            )
            INTO v_next_seek
            USING _bucket_id, v_prefix, v_upper_bound;

            IF v_next_seek IS NOT NULL THEN
                v_next_seek := v_next_seek || delimiter_param;
            ELSE
                RETURN;
            END IF;
        END IF;
    ELSE
        -- Folder continuation tokens retain their trailing delimiter. A
        -- delimiter-less startAfter is always a literal key boundary.
        v_cursor_is_folder := delimiter_param <> ''
            AND v_start_relative <> ''
            AND right(v_start_relative, length(delimiter_param)) = delimiter_param;

        IF v_cursor_is_folder THEN
            v_next_seek := CASE
                WHEN right(v_start, length(delimiter_param)) = delimiter_param
                    THEN v_start
                ELSE v_start || delimiter_param
            END;
            IF v_is_asc THEN
                v_next_seek := left(v_next_seek, -1)
                    || chr(ascii(right(v_next_seek, 1)) + 1);
            END IF;
            v_next_seek_strict := NOT v_is_asc;
        ELSE
            -- leaf object: when v_multi_row, stay on v_start with the
            -- caller-supplied tiebreak so a page boundary mid-key resumes
            -- that key's remaining rows instead of skipping them. Truncate
            -- to milliseconds like every other v_next_seek_at assignment -
            -- harmless today since object.ts's cursor always round-trips
            -- through JS Date first, but this shouldn't rely on that.
            IF v_multi_row THEN
                v_next_seek := v_start;
                v_next_seek_at := date_trunc('milliseconds', next_token_archived_at);
                v_next_seek_version := coalesce(next_token_version, '');
                v_next_seek_strict := coalesce(next_token, '') = '';
            ELSIF v_is_asc THEN
                v_next_seek := v_start;
                v_next_seek_strict := true;
            ELSE
                v_next_seek := v_start;
            END IF;
        END IF;
    END IF;

    -- ========================================================================
    -- MAIN LOOP: Hybrid peek-then-batch algorithm
    -- Uses STATIC SQL for peek (hot path) and DYNAMIC SQL for batch
    -- ========================================================================
    LOOP
        EXIT WHEN v_count >= max_keys;

        v_previous_seek := v_next_seek;
        v_previous_seek_at := v_next_seek_at;
        v_previous_seek_version := v_next_seek_version;
        v_previous_count := v_count;

        -- STEP 1: PEEK using STATIC SQL (plan cached, very fast)
        -- v_multi_row is branched here (rather than folded into the WHERE
        -- clause as a bound parameter) so each concrete query keeps an
        -- unconditional seek predicate - once PL/pgSQL switches to its
        -- cached generic plan (after 5 calls), a parameter-gated
        -- "(NOT v_multi_row AND name >= $x) OR (v_multi_row AND ...)"
        -- predicate stops the planner from using name as an index
        -- condition at all, degrading every subsequent peek to a full
        -- index scan filtered row-by-row instead of a bounded range scan.
        -- v_multi_row's seek predicate is a keyset tuple comparison
        -- ("name > x OR (name = x AND tiebreak)") - Postgres does not
        -- split this OR into indexable form even with fully literal
        -- values, so it falls back to a full scan filtered row-by-row.
        -- Splitting it into two independently-indexable branches (exact
        -- name match with the tiebreak filter, vs. strictly-past name)
        -- combined with UNION ALL lets each branch keep name as a real
        -- index condition; the outer ORDER BY/LIMIT picks whichever of
        -- the (at most 2) rows sorts first.
        IF delete_markers = 'only' THEN
            EXECUTE CASE WHEN v_next_seek_strict AND NOT v_multi_row
                THEN v_delete_marker_peek_query_strict
                ELSE v_delete_marker_peek_query
            END
                INTO v_peek_name
                USING _bucket_id, v_next_seek,
                    CASE WHEN v_is_asc THEN COALESCE(v_upper_bound, v_prefix) ELSE v_prefix END,
                    1, v_next_seek_at, v_next_seek_version, v_next_seek_strict;
        ELSIF v_multi_row THEN
            IF v_is_asc THEN
                IF v_upper_bound IS NOT NULL THEN
                    SELECT sub.name INTO v_peek_name FROM (
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" = v_next_seek
                           AND o.name COLLATE "C" < v_upper_bound
                           AND NOT v_next_seek_strict
                           AND (v_next_seek_at IS NULL
                                OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < v_next_seek_at
                                OR (COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = v_next_seek_at
                                    AND COALESCE(o.version, '') > v_next_seek_version))
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC, COALESCE(o.version, '') ASC LIMIT 1)
                        UNION ALL
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" > v_next_seek AND o.name COLLATE "C" < v_upper_bound
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY o.name COLLATE "C" ASC LIMIT 1)
                    ) sub ORDER BY sub.name COLLATE "C" ASC LIMIT 1;
                ELSE
                    SELECT sub.name INTO v_peek_name FROM (
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" = v_next_seek
                           AND NOT v_next_seek_strict
                           AND (v_next_seek_at IS NULL
                                OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < v_next_seek_at
                                OR (COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = v_next_seek_at
                                    AND COALESCE(o.version, '') > v_next_seek_version))
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC, COALESCE(o.version, '') ASC LIMIT 1)
                        UNION ALL
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" > v_next_seek
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY o.name COLLATE "C" ASC LIMIT 1)
                    ) sub ORDER BY sub.name COLLATE "C" ASC LIMIT 1;
                END IF;
            ELSE
                IF v_upper_bound IS NOT NULL THEN
                    SELECT sub.name INTO v_peek_name FROM (
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" = v_next_seek
                           AND o.name COLLATE "C" >= v_prefix
                           AND NOT v_next_seek_strict
                           AND (v_next_seek_at IS NULL
                                OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < v_next_seek_at
                                OR (COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = v_next_seek_at
                                    AND COALESCE(o.version, '') > v_next_seek_version))
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC, COALESCE(o.version, '') ASC LIMIT 1)
                        UNION ALL
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" < v_next_seek AND o.name COLLATE "C" >= v_prefix
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY o.name COLLATE "C" DESC LIMIT 1)
                    ) sub ORDER BY sub.name COLLATE "C" DESC LIMIT 1;
                ELSE
                    SELECT sub.name INTO v_peek_name FROM (
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" = v_next_seek
                           AND NOT v_next_seek_strict
                           AND (v_next_seek_at IS NULL
                                OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < v_next_seek_at
                                OR (COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = v_next_seek_at
                                    AND COALESCE(o.version, '') > v_next_seek_version))
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC, COALESCE(o.version, '') ASC LIMIT 1)
                        UNION ALL
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" < v_next_seek
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY o.name COLLATE "C" DESC LIMIT 1)
                    ) sub ORDER BY sub.name COLLATE "C" DESC LIMIT 1;
                END IF;
            END IF;
        ELSE
            -- Single-row mode is always noncurrent_versions='exclude'. Keep
            -- this predicate literal so generic plans use the current index.
            IF v_is_asc THEN
                IF v_next_seek_strict AND v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" > v_next_seek
                      AND o.name COLLATE "C" < v_upper_bound
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" ASC LIMIT 1;
                ELSIF v_next_seek_strict THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" > v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" ASC LIMIT 1;
                ELSIF v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" >= v_next_seek
                      AND o.name COLLATE "C" < v_upper_bound
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" ASC LIMIT 1;
                ELSE
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" >= v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" ASC LIMIT 1;
                END IF;
            ELSE
                IF v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" < v_next_seek
                      AND o.name COLLATE "C" >= v_prefix
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" DESC LIMIT 1;
                ELSE
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" < v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" DESC LIMIT 1;
                END IF;
            END IF;
        END IF;

        EXIT WHEN v_peek_name IS NULL;

        -- STEP 2: Check if this is a FOLDER or FILE
        v_common_prefix := storage.get_common_prefix(v_peek_name, v_prefix, delimiter_param);

        IF v_common_prefix IS NOT NULL THEN
            -- FOLDER: Emit and skip to next folder (no heap access needed)
            name := v_common_prefix;
            id := NULL;
            updated_at := NULL;
            created_at := NULL;
            last_accessed_at := NULL;
            metadata := NULL;
            version := NULL;
            archived_at := NULL;
            is_delete_marker := NULL;
            is_versioned := NULL;
            RETURN NEXT;
            v_count := v_count + 1;

            -- Advance seek past the folder range
            IF v_is_asc THEN
                v_next_seek := left(v_common_prefix, -1)
                    || chr(ascii(right(v_common_prefix, 1)) + 1);
            ELSE
                v_next_seek := v_common_prefix;
            END IF;
            v_next_seek_at := NULL;
            v_next_seek_version := '';
            v_next_seek_strict := NOT v_is_asc;
        ELSE
            -- FILE: Batch fetch using DYNAMIC SQL (overhead amortized over many rows)
            -- For ASC: upper_bound is the exclusive upper limit (< condition)
            -- For DESC: prefix is the inclusive lower limit (>= condition)
            FOR v_current IN EXECUTE CASE WHEN v_next_seek_strict AND NOT v_multi_row THEN v_batch_query_strict ELSE v_batch_query END
                USING _bucket_id, v_next_seek,
                CASE WHEN v_is_asc THEN COALESCE(v_upper_bound, v_prefix) ELSE v_prefix END, v_file_batch_size, v_next_seek_at, v_next_seek_version,
                v_next_seek_strict
            LOOP
                v_common_prefix := storage.get_common_prefix(v_current.name, v_prefix, delimiter_param);

                IF v_common_prefix IS NOT NULL THEN
                    -- Hit a folder: exit batch, let peek handle it. Reset
                    -- strict mode too it may have been set by an earlier
                    -- row in this same batch (see the single-row ASC advance
                    -- below), and v_next_seek here is the folder-triggering
                    -- row's own name, which the next peek must find inclusively.
                    v_next_seek := CASE
                        WHEN v_is_asc THEN v_current.name
                        ELSE v_current.name || delimiter_param
                    END;
                    v_next_seek_at := NULL;
                    v_next_seek_version := '';
                    v_next_seek_strict := false;
                    EXIT;
                END IF;

                -- Emit file
                name := v_current.name;
                id := v_current.id;
                updated_at := v_current.updated_at;
                created_at := v_current.created_at;
                last_accessed_at := v_current.last_accessed_at;
                metadata := v_current.metadata;
                version := v_current.version;
                archived_at := v_current.archived_at;
                is_delete_marker := v_current.is_delete_marker;
                is_versioned := v_current.is_versioned;
                RETURN NEXT;
                v_count := v_count + 1;

                -- when v_multi_row, stay on this name and record its
                -- archived_at as the new tiebreak so remaining rows for the
                -- same key are picked up before moving to the next name
                IF v_multi_row THEN
                    v_next_seek := v_current.name;
                    v_next_seek_at := COALESCE(date_trunc('milliseconds', v_current.archived_at), 'infinity'::timestamptz);
                    v_next_seek_version := COALESCE(v_current.version, '');
                    v_next_seek_strict := false;
                ELSIF v_is_asc THEN
                    -- Appending the delimiter as a fake lexical successor
                    -- would skip a real key like `name || '!'` (or any
                    -- character sorting below the delimiter), which sorts
                    -- between `name` and `name || delimiter`. Track the real
                    -- name and mark the next comparison strict instead.
                    v_next_seek := v_current.name;
                    v_next_seek_strict := true;
                ELSE
                    v_next_seek := v_current.name;
                END IF;

                EXIT WHEN v_count >= max_keys;
            END LOOP;
        END IF;

        IF v_count = v_previous_count
           AND v_next_seek IS NOT DISTINCT FROM v_previous_seek
           AND v_next_seek_at IS NOT DISTINCT FROM v_previous_seek_at
           AND v_next_seek_version IS NOT DISTINCT FROM v_previous_seek_version THEN
            RAISE EXCEPTION 'storage.list_objects_with_delimiter made no progress at seek (%, %, %)',
                v_next_seek, v_next_seek_at, v_next_seek_version;
        END IF;
    END LOOP;
END;
$_$;


ALTER FUNCTION "storage"."list_objects_with_delimiter"("_bucket_id" "text", "prefix_param" "text", "delimiter_param" "text", "max_keys" integer, "start_after" "text", "next_token" "text", "sort_order" "text", "noncurrent_versions" "text", "delete_markers" "text", "next_token_archived_at" timestamp with time zone, "next_token_version" "text") OWNER TO "supabase_storage_admin";


CREATE OR REPLACE FUNCTION "storage"."operation"() RETURNS "text"
    LANGUAGE "plpgsql" STABLE
    AS $$
BEGIN
    RETURN current_setting('storage.operation', true);
END;
$$;


ALTER FUNCTION "storage"."operation"() OWNER TO "supabase_storage_admin";


CREATE OR REPLACE FUNCTION "storage"."protect_bucket_control_columns"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    SET "search_path" TO 'pg_catalog'
    AS $$
DECLARE
  configuration_changed boolean;
BEGIN
  IF TG_OP = 'INSERT' THEN
    IF NEW.lifecycle_configuration IS NOT NULL
       OR NEW.lifecycle_configuration_generation IS NOT NULL THEN
      IF NOT pg_has_role(current_user, TG_ARGV[0], 'MEMBER') THEN
        RAISE EXCEPTION 'only members of the configured storage service role may insert lifecycle policy state'
          USING ERRCODE = '42501',
                HINT = format(
                  'Insert with both lifecycle columns NULL and configure lifecycle through the Storage API afterward, or insert as a member of %I.',
                  TG_ARGV[0]
                );
      END IF;
    END IF;

    RETURN NEW;
  END IF;

  configuration_changed =
    OLD.lifecycle_configuration IS DISTINCT FROM NEW.lifecycle_configuration
    OR OLD.lifecycle_configuration_generation IS DISTINCT FROM NEW.lifecycle_configuration_generation;

  IF NOT configuration_changed THEN
    RETURN NEW;
  END IF;

  IF NEW.type IS DISTINCT FROM 'STANDARD' THEN
    RAISE EXCEPTION 'bucket versioning and lifecycle controls require a Standard bucket'
      USING ERRCODE = '0A000';
  END IF;

  IF NEW.lifecycle_configuration IS NULL
     AND NEW.lifecycle_configuration_generation IS NULL THEN
    RETURN NEW;
  END IF;

  IF NEW.lifecycle_configuration IS NULL
     OR NEW.lifecycle_configuration_generation IS NULL
     OR OLD.lifecycle_configuration IS NOT DISTINCT FROM NEW.lifecycle_configuration
     OR OLD.lifecycle_configuration_generation IS NOT DISTINCT FROM NEW.lifecycle_configuration_generation THEN
    RAISE EXCEPTION 'a changed lifecycle policy requires a new non-null generation'
      USING ERRCODE = '22023';
  END IF;

  RETURN NEW;
END;
$$;


ALTER FUNCTION "storage"."protect_bucket_control_columns"() OWNER TO "supabase_storage_admin";


CREATE OR REPLACE FUNCTION "storage"."protect_delete"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
    -- Check if storage.allow_delete_query is set to 'true'
    IF COALESCE(current_setting('storage.allow_delete_query', true), 'false') != 'true' THEN
        RAISE EXCEPTION 'Direct deletion from storage tables is not allowed. Use the Storage API instead.'
            USING HINT = 'This prevents accidental data loss from orphaned objects.',
                  ERRCODE = '42501';
    END IF;
    RETURN NULL;
END;
$$;


ALTER FUNCTION "storage"."protect_delete"() OWNER TO "supabase_storage_admin";


CREATE OR REPLACE FUNCTION "storage"."search"("prefix" "text", "bucketname" "text", "limits" integer DEFAULT 100, "levels" integer DEFAULT 1, "offsets" integer DEFAULT 0, "search" "text" DEFAULT ''::"text", "sortcolumn" "text" DEFAULT 'name'::"text", "sortorder" "text" DEFAULT 'asc'::"text", "noncurrent_versions" "text" DEFAULT 'exclude'::"text", "delete_markers" "text" DEFAULT 'exclude'::"text") RETURNS TABLE("name" "text", "id" "uuid", "updated_at" timestamp with time zone, "created_at" timestamp with time zone, "last_accessed_at" timestamp with time zone, "metadata" "jsonb", "version" "text", "archived_at" timestamp with time zone, "is_delete_marker" boolean, "is_versioned" boolean)
    LANGUAGE "plpgsql" STABLE
    AS $_$
DECLARE
    v_peek_name TEXT;
    v_current RECORD;
    v_common_prefix TEXT;
    v_delimiter CONSTANT TEXT := '/';

    -- Configuration
    v_limit INT;
    v_prefix TEXT;
    v_prefix_lower TEXT;
    v_prefix_len INT;
    v_prefix_start INT;
    v_combined_levels INT;
    v_is_asc BOOLEAN;
    v_order_by TEXT;
    v_sort_order TEXT;
    v_upper_bound TEXT;
    v_file_batch_size INT;
    v_version_filter TEXT;
    v_multi_row BOOLEAN;

    -- Dynamic SQL for batch query only
    v_batch_query TEXT;
    v_delete_marker_peek_query TEXT;
    v_delete_marker_peek_query_strict TEXT;

    -- Seek state
    v_next_seek TEXT;
    v_next_seek_at TIMESTAMPTZ;
    v_next_seek_version TEXT;
    v_next_seek_strict BOOLEAN := false;
    v_count INT := 0;
    v_skipped INT := 0;
    v_previous_seek TEXT;
    v_previous_seek_at TIMESTAMPTZ;
    v_previous_seek_version TEXT;
    v_previous_count INT;
    v_previous_skipped INT;
BEGIN
    -- ========================================================================
    -- INITIALIZATION
    -- ========================================================================
    v_limit := LEAST(coalesce(limits, 100), 1500);
    v_prefix := coalesce(prefix, '') || coalesce(search, '');
    v_prefix_lower := lower(v_prefix);
    v_prefix_len := length(coalesce(prefix, ''));
    v_prefix_start := coalesce(array_length(string_to_array(coalesce(prefix, ''), v_delimiter), 1), 1);
    v_combined_levels := coalesce(array_length(string_to_array(v_prefix, v_delimiter), 1), 1);
    v_is_asc := lower(coalesce(sortorder, 'asc')) = 'asc';
    v_file_batch_size := LEAST(GREATEST(v_limit * 2, 100), 1000);
    v_next_seek_at := NULL;
    v_next_seek_version := '';

    -- COALESCE first: NULL NOT IN (...) evaluates to NULL (not TRUE), so a
    -- bare NOT IN check silently leaves an explicit NULL argument unreset.
    noncurrent_versions := COALESCE(noncurrent_versions, 'exclude');
    delete_markers := COALESCE(delete_markers, 'exclude');
    IF noncurrent_versions NOT IN ('exclude', 'only', 'include') THEN
        noncurrent_versions := 'exclude';
    END IF;
    IF delete_markers NOT IN ('exclude', 'only', 'include') THEN
        delete_markers := 'exclude';
    END IF;

    v_multi_row := noncurrent_versions IN ('only', 'include');

    v_version_filter := '';
    IF noncurrent_versions = 'exclude' THEN
        v_version_filter := v_version_filter || ' AND o.archived_at IS NULL';
    ELSIF noncurrent_versions = 'only' THEN
        v_version_filter := v_version_filter || ' AND o.archived_at IS NOT NULL';
    END IF;
    IF delete_markers = 'exclude' THEN
        v_version_filter := v_version_filter || ' AND NOT o.is_delete_marker';
    ELSIF delete_markers = 'only' THEN
        v_version_filter := v_version_filter || ' AND o.is_delete_marker';
    END IF;

    -- Validate sort column
    CASE lower(coalesce(sortcolumn, 'name'))
        WHEN 'name' THEN v_order_by := 'name';
        WHEN 'updated_at' THEN v_order_by := 'updated_at';
        WHEN 'created_at' THEN v_order_by := 'created_at';
        WHEN 'last_accessed_at' THEN v_order_by := 'last_accessed_at';
        ELSE v_order_by := 'name';
    END CASE;

    v_sort_order := CASE WHEN v_is_asc THEN 'asc' ELSE 'desc' END;

    -- ========================================================================
    -- NON-NAME SORTING: Use path_tokens approach
    -- ========================================================================
    IF v_order_by != 'name' THEN
        RETURN QUERY EXECUTE format(
            $sql$
            WITH folders AS (
                SELECT array_to_string(path_tokens[$1:$2], '/') AS folder
                FROM storage.objects
                WHERE objects.name ILIKE $3 || '%%'
                  AND bucket_id = $4
                  AND array_length(objects.path_tokens, 1) <> $2
                  AND ($7 != 'exclude' OR objects.archived_at IS NULL)
                  AND ($7 != 'only' OR objects.archived_at IS NOT NULL)
                  AND ($8 != 'exclude' OR NOT objects.is_delete_marker)
                  AND ($8 != 'only' OR objects.is_delete_marker)
                GROUP BY folder
                ORDER BY folder %s
            )
            (SELECT folder AS "name",
                   NULL::uuid AS id,
                   NULL::timestamptz AS updated_at,
                   NULL::timestamptz AS created_at,
                   NULL::timestamptz AS last_accessed_at,
                   NULL::jsonb AS metadata,
                   NULL::text AS version,
                   NULL::timestamptz AS archived_at,
                   NULL::boolean AS is_delete_marker,
                   NULL::boolean AS is_versioned FROM folders)
            UNION ALL
            (SELECT array_to_string(path_tokens[$1:$2], '/') AS "name",
                   id, updated_at, created_at, last_accessed_at, metadata,
                   version, archived_at, is_delete_marker, is_versioned
             FROM storage.objects
             WHERE objects.name ILIKE $3 || '%%'
               AND bucket_id = $4
               AND array_length(objects.path_tokens, 1) = $2
               AND ($7 != 'exclude' OR objects.archived_at IS NULL)
               AND ($7 != 'only' OR objects.archived_at IS NOT NULL)
               AND ($8 != 'exclude' OR NOT objects.is_delete_marker)
               AND ($8 != 'only' OR objects.is_delete_marker)
             -- name, then version, as tiebreaks so two versions of the same
             -- key tying on the sort column still sort deterministically
             ORDER BY %I %s, name COLLATE "C" %s, COALESCE(version, '') %s)
            LIMIT $5 OFFSET $6
            $sql$, v_sort_order, v_order_by, v_sort_order, v_sort_order, v_sort_order
        ) USING v_prefix_start, v_combined_levels, v_prefix, bucketname, v_limit, offsets, noncurrent_versions, delete_markers;
        RETURN;
    END IF;

    -- ========================================================================
    -- NAME SORTING: Hybrid skip-scan with batch optimization
    -- ========================================================================

    -- Calculate upper bound for prefix filtering
    IF v_prefix_lower = '' THEN
        v_upper_bound := NULL;
    ELSIF right(v_prefix_lower, 1) = v_delimiter THEN
        v_upper_bound := left(v_prefix_lower, -1) || chr(ascii(v_delimiter) + 1);
    ELSE
        v_upper_bound := left(v_prefix_lower, -1) || chr(ascii(right(v_prefix_lower, 1)) + 1);
    END IF;

    -- Build a resume-safe batch query. The exact-name branch returns remaining
    -- versions after the current (archived_at, version) boundary; the strict
    -- name branch returns subsequent keys. UNION ALL keeps both predicates
    -- independently indexable.
    IF v_is_asc THEN
        IF v_upper_bound IS NOT NULL THEN
            v_batch_query := 'SELECT * FROM (' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" = $2 AND ($5::timestamptz IS NULL OR COALESCE(o.archived_at, ''infinity''::timestamptz) < $5 OR (COALESCE(o.archived_at, ''infinity''::timestamptz) = $5 AND COALESCE(o.version, '''') > $6))' ||
                v_version_filter || ' ORDER BY COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4) UNION ALL ' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" > $2 AND lower(o.name) COLLATE "C" < $3' || v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" ASC, COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4)' ||
                ') sub ORDER BY lower(sub.name) COLLATE "C" ASC, COALESCE(sub.archived_at, ''infinity''::timestamptz) DESC, COALESCE(sub.version, '''') ASC LIMIT $4';
        ELSE
            v_batch_query := 'SELECT * FROM (' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" = $2 AND ($5::timestamptz IS NULL OR COALESCE(o.archived_at, ''infinity''::timestamptz) < $5 OR (COALESCE(o.archived_at, ''infinity''::timestamptz) = $5 AND COALESCE(o.version, '''') > $6))' ||
                v_version_filter || ' ORDER BY COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4) UNION ALL ' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" > $2' || v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" ASC, COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4)' ||
                ') sub ORDER BY lower(sub.name) COLLATE "C" ASC, COALESCE(sub.archived_at, ''infinity''::timestamptz) DESC, COALESCE(sub.version, '''') ASC LIMIT $4';
        END IF;
    ELSE
        IF v_upper_bound IS NOT NULL THEN
            v_batch_query := 'SELECT * FROM (' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" = $2 AND ($5::timestamptz IS NULL OR COALESCE(o.archived_at, ''infinity''::timestamptz) < $5 OR (COALESCE(o.archived_at, ''infinity''::timestamptz) = $5 AND COALESCE(o.version, '''') > $6))' ||
                v_version_filter || ' ORDER BY COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4) UNION ALL ' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" < $2 AND lower(o.name) COLLATE "C" >= $3' || v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" DESC, COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4)' ||
                ') sub ORDER BY lower(sub.name) COLLATE "C" DESC, COALESCE(sub.archived_at, ''infinity''::timestamptz) DESC, COALESCE(sub.version, '''') ASC LIMIT $4';
        ELSE
            v_batch_query := 'SELECT * FROM (' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" = $2 AND ($5::timestamptz IS NULL OR COALESCE(o.archived_at, ''infinity''::timestamptz) < $5 OR (COALESCE(o.archived_at, ''infinity''::timestamptz) = $5 AND COALESCE(o.version, '''') > $6))' ||
                v_version_filter || ' ORDER BY COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4) UNION ALL ' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" < $2' || v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" DESC, COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4)' ||
                ') sub ORDER BY lower(sub.name) COLLATE "C" DESC, COALESCE(sub.archived_at, ''infinity''::timestamptz) DESC, COALESCE(sub.version, '''') ASC LIMIT $4';
        END IF;
    END IF;

    -- Keep the delete-marker predicate literal so the cached generic
    -- plan can use idx_objects_delete_markers during the main-loop peek.
    IF delete_markers = 'only' THEN
        IF v_multi_row THEN
            v_delete_marker_peek_query :=
                'SELECT marker_page.name FROM (' || v_batch_query || ') marker_page LIMIT 1';
        ELSIF v_is_asc THEN
            -- Two separate literal query strings, not one gated by a bound
            -- boolean: folding "$n AND op1 OR NOT $n AND op2" into a single
            -- query defeats the generic plan's ability to push either
            -- comparison into the index. Branching in PL/pgSQL control flow
            -- instead keeps each query's index condition intact.
            v_delete_marker_peek_query :=
                'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1 ' ||
                'AND lower(o.name) COLLATE "C" >= $2' ||
                CASE WHEN v_upper_bound IS NOT NULL
                    THEN ' AND lower(o.name) COLLATE "C" < $3'
                    ELSE ''
                END ||
                v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1';
            -- Strict variant: used once the single-row ASC batch advance
            -- (below) has left v_next_seek pointing at the last row already
            -- emitted, so a plain >= would re-match it forever.
            v_delete_marker_peek_query_strict :=
                'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1 ' ||
                'AND lower(o.name) COLLATE "C" > $2' ||
                CASE WHEN v_upper_bound IS NOT NULL
                    THEN ' AND lower(o.name) COLLATE "C" < $3'
                    ELSE ''
                END ||
                v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1';
        ELSE
            v_delete_marker_peek_query :=
                'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1 ' ||
                'AND lower(o.name) COLLATE "C" < $2' ||
                CASE WHEN v_upper_bound IS NOT NULL
                    THEN ' AND lower(o.name) COLLATE "C" >= $3'
                    ELSE ''
                END ||
                v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1';
        END IF;
    END IF;

    -- Initialize seek position
    IF v_is_asc THEN
        v_next_seek := v_prefix_lower;
    ELSE
        -- DESC performs one specialized initial seek so partial current-version
        -- and delete-marker indexes remain available.
        EXECUTE format(
            'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1%s%s ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1',
            CASE WHEN v_upper_bound IS NOT NULL
                THEN ' AND lower(o.name) COLLATE "C" >= $2 AND lower(o.name) COLLATE "C" < $3'
                ELSE ''
            END,
            v_version_filter
        )
        INTO v_peek_name
        USING bucketname, v_prefix_lower, v_upper_bound;

        IF v_peek_name IS NOT NULL THEN
            v_next_seek := lower(v_peek_name) || v_delimiter;
        ELSE
            RETURN;
        END IF;
    END IF;

    -- ========================================================================
    -- MAIN LOOP: Hybrid peek-then-batch algorithm
    -- Uses STATIC SQL for peek (hot path) and DYNAMIC SQL for batch and
    -- the delete-marker-only path
    -- ========================================================================
    LOOP
        EXIT WHEN v_count >= v_limit;

        v_previous_seek := v_next_seek;
        v_previous_seek_at := v_next_seek_at;
        v_previous_seek_version := v_next_seek_version;
        v_previous_count := v_count;
        v_previous_skipped := v_skipped;

        -- STEP 1: PEEK
        v_peek_name := NULL;
        IF delete_markers = 'only' THEN
            EXECUTE CASE WHEN v_next_seek_strict
                THEN v_delete_marker_peek_query_strict
                ELSE v_delete_marker_peek_query
            END
                INTO v_peek_name
                USING bucketname, v_next_seek,
                    CASE WHEN v_is_asc THEN COALESCE(v_upper_bound, v_prefix_lower) ELSE v_prefix_lower END,
                    1, v_next_seek_at, v_next_seek_version;
        ELSIF v_multi_row AND v_next_seek_at IS NOT NULL THEN
            SELECT o.name INTO v_peek_name
            FROM storage.objects o
            WHERE o.bucket_id = bucketname
              AND lower(o.name) COLLATE "C" = v_next_seek
              AND (COALESCE(o.archived_at, 'infinity'::timestamptz) < v_next_seek_at
                   OR (COALESCE(o.archived_at, 'infinity'::timestamptz) = v_next_seek_at
                       AND COALESCE(o.version, '') > v_next_seek_version))
              AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
              AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
              AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
              AND (delete_markers != 'only' OR o.is_delete_marker)
            ORDER BY COALESCE(o.archived_at, 'infinity'::timestamptz) DESC,
                     COALESCE(o.version, '') ASC
            LIMIT 1;

            -- The current key is exhausted. Clear its version boundary and
            -- make the following ASC name peek strict. Appending '/' is not a
            -- valid lexical successor because keys ending in characters such
            -- as '!' sort between the exhausted name and name || '/'.
            IF v_peek_name IS NULL THEN
                IF v_is_asc THEN
                    v_next_seek_strict := true;
                END IF;
                v_next_seek_at := NULL;
                v_next_seek_version := '';
            END IF;
        END IF;

        -- Single-row mode is always noncurrent_versions='exclude'. Keep the
        -- current-row predicate literal so generic plans use the current index.
        IF delete_markers != 'only' AND v_peek_name IS NULL AND NOT v_multi_row THEN
            IF v_is_asc THEN
                IF v_next_seek_strict AND v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" > v_next_seek AND lower(o.name) COLLATE "C" < v_upper_bound
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                    ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
                ELSIF v_next_seek_strict THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" > v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                    ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
                ELSIF v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" >= v_next_seek AND lower(o.name) COLLATE "C" < v_upper_bound
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                    ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
                ELSE
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" >= v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                    ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
                END IF;
            ELSIF v_upper_bound IS NOT NULL THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" < v_next_seek AND lower(o.name) COLLATE "C" >= v_prefix_lower
                  AND o.archived_at IS NULL
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1;
            ELSE
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" < v_next_seek
                  AND o.archived_at IS NULL
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1;
            END IF;
        ELSIF delete_markers != 'only' AND v_peek_name IS NULL AND v_is_asc THEN
            IF v_next_seek_strict AND v_upper_bound IS NOT NULL THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" > v_next_seek AND lower(o.name) COLLATE "C" < v_upper_bound
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
            ELSIF v_next_seek_strict THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" > v_next_seek
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
            ELSIF v_upper_bound IS NOT NULL THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" >= v_next_seek AND lower(o.name) COLLATE "C" < v_upper_bound
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
            ELSE
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" >= v_next_seek
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
            END IF;
        ELSIF delete_markers != 'only' AND v_peek_name IS NULL THEN
            IF v_upper_bound IS NOT NULL THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" < v_next_seek AND lower(o.name) COLLATE "C" >= v_prefix_lower
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1;
            ELSE
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" < v_next_seek
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1;
            END IF;
        END IF;

        EXIT WHEN v_peek_name IS NULL;

        -- If the peek landed on a different key than we were tracking, any
        -- version boundary belongs to the OLD key and must not leak into the
        -- new one - e.g. the deleteMarkers='only' peek doesn't know or care
        -- whether it's continuing the same key or jumping to a new one, so
        -- it never clears these itself.
        IF lower(v_peek_name) IS DISTINCT FROM v_next_seek THEN
            v_next_seek_at := NULL;
            v_next_seek_version := '';
        END IF;

        -- The peek is authoritative for the next key to process. This is
        -- especially important after exhausting a multi-version key: the
        -- version boundary has been cleared, so executing the batch against
        -- a stale v_next_seek would replay every version of that old key.
        v_next_seek := lower(v_peek_name);
        v_next_seek_strict := false;

        -- STEP 2: Check if this is a FOLDER or FILE
        v_common_prefix := storage.get_common_prefix(lower(v_peek_name), v_prefix_lower, v_delimiter);

        IF v_common_prefix IS NOT NULL THEN
            -- FOLDER: Handle offset, emit if needed, skip to next folder
            IF v_skipped < offsets THEN
                v_skipped := v_skipped + 1;
            ELSE
                name := substring(rtrim(storage.get_common_prefix(v_peek_name, v_prefix, v_delimiter), v_delimiter) from v_prefix_len + 1);
                id := NULL;
                updated_at := NULL;
                created_at := NULL;
                last_accessed_at := NULL;
                metadata := NULL;
                version := NULL;
                archived_at := NULL;
                is_delete_marker := NULL;
                is_versioned := NULL;
                RETURN NEXT;
                v_count := v_count + 1;
            END IF;

            -- Advance seek past the folder range
            IF v_is_asc THEN
                v_next_seek := lower(left(v_common_prefix, -1)) || chr(ascii(v_delimiter) + 1);
            ELSE
                v_next_seek := lower(v_common_prefix);
            END IF;
            v_next_seek_at := NULL;
            v_next_seek_version := '';
        ELSE
            -- FILE: Batch fetch using DYNAMIC SQL (overhead amortized over many rows)
            -- For ASC: upper_bound is the exclusive upper limit (< condition)
            -- For DESC: prefix_lower is the inclusive lower limit (>= condition)
            FOR v_current IN EXECUTE v_batch_query
                USING bucketname, v_next_seek,
                    CASE WHEN v_is_asc THEN COALESCE(v_upper_bound, v_prefix_lower) ELSE v_prefix_lower END, v_file_batch_size,
                    v_next_seek_at, v_next_seek_version
            LOOP
                v_common_prefix := storage.get_common_prefix(lower(v_current.name), v_prefix_lower, v_delimiter);

                IF v_common_prefix IS NOT NULL THEN
                    -- Hit a folder: exit batch, let peek handle it. Reset
                    -- strict mode too - it may have been set by an earlier
                    -- row in this same batch (see the single-row ASC advance
                    -- below), and v_next_seek here is the folder-triggering
                    -- row's own name, which the next peek must find inclusively.
                    v_next_seek := CASE
                        WHEN v_is_asc THEN lower(v_current.name)
                        ELSE lower(v_current.name) || v_delimiter
                    END;
                    v_next_seek_at := NULL;
                    v_next_seek_version := '';
                    v_next_seek_strict := false;
                    EXIT;
                END IF;

                -- Handle offset skipping
                IF v_skipped < offsets THEN
                    v_skipped := v_skipped + 1;
                ELSE
                    -- Emit file
                    name := substring(v_current.name from v_prefix_len + 1);
                    id := v_current.id;
                    updated_at := v_current.updated_at;
                    created_at := v_current.created_at;
                    last_accessed_at := v_current.last_accessed_at;
                    metadata := v_current.metadata;
                    version := v_current.version;
                    archived_at := v_current.archived_at;
                    is_delete_marker := v_current.is_delete_marker;
                    is_versioned := v_current.is_versioned;
                    RETURN NEXT;
                    v_count := v_count + 1;
                END IF;

                -- Multi-row mode must remain on this key until all of its
                -- versions have crossed the internal batch boundary.
                IF v_multi_row THEN
                    v_next_seek := lower(v_current.name);
                    v_next_seek_at := COALESCE(v_current.archived_at, 'infinity'::timestamptz);
                    v_next_seek_version := COALESCE(v_current.version, '');
                ELSIF v_is_asc THEN
                    -- Appending the delimiter as a fake lexical successor would
                    -- skip a real key like `name || '!'` (or any character
                    -- sorting below the delimiter), which sorts between `name`
                    -- and `name || delimiter`. Track the real name and mark the
                    -- next comparison strict instead - same fix as the
                    -- exhausted-key case above.
                    v_next_seek := lower(v_current.name);
                    v_next_seek_strict := true;
                ELSE
                    v_next_seek := lower(v_current.name);
                END IF;

                EXIT WHEN v_count >= v_limit;
            END LOOP;
        END IF;

        IF v_count = v_previous_count
           AND v_skipped = v_previous_skipped
           AND v_next_seek IS NOT DISTINCT FROM v_previous_seek
           AND v_next_seek_at IS NOT DISTINCT FROM v_previous_seek_at
           AND v_next_seek_version IS NOT DISTINCT FROM v_previous_seek_version THEN
            RAISE EXCEPTION 'storage.search made no progress at seek (%, %, %)',
                v_next_seek, v_next_seek_at, v_next_seek_version;
        END IF;
    END LOOP;
END;
$_$;


ALTER FUNCTION "storage"."search"("prefix" "text", "bucketname" "text", "limits" integer, "levels" integer, "offsets" integer, "search" "text", "sortcolumn" "text", "sortorder" "text", "noncurrent_versions" "text", "delete_markers" "text") OWNER TO "supabase_storage_admin";


CREATE OR REPLACE FUNCTION "storage"."search_by_timestamp"("p_prefix" "text", "p_bucket_id" "text", "p_limit" integer, "p_level" integer, "p_start_after" "text", "p_sort_order" "text", "p_sort_column" "text", "p_sort_column_after" "text", "noncurrent_versions" "text" DEFAULT 'exclude'::"text", "delete_markers" "text" DEFAULT 'exclude'::"text", "p_start_after_version" "text" DEFAULT ''::"text") RETURNS TABLE("key" "text", "name" "text", "id" "uuid", "updated_at" timestamp with time zone, "created_at" timestamp with time zone, "last_accessed_at" timestamp with time zone, "metadata" "jsonb", "version" "text", "archived_at" timestamp with time zone, "is_delete_marker" boolean, "is_versioned" boolean)
    LANGUAGE "plpgsql" STABLE
    AS $_$
DECLARE
    v_cursor_op text;
    v_query text;
    v_prefix text;
    v_prefix_pattern text;
    v_sort_order text;
    v_sort_column text;
    v_version_tiebreak text;
BEGIN
    v_prefix := coalesce(p_prefix, '');
    -- Keep the raw prefix for common-prefix calculations and escape only LIKE metacharacters.
    v_prefix_pattern := replace(v_prefix, chr(92), chr(92) || chr(92));
    v_prefix_pattern := replace(v_prefix_pattern, '%', chr(92) || '%');
    v_prefix_pattern := replace(v_prefix_pattern, '_', chr(92) || '_');

    -- COALESCE first: NULL NOT IN (...) evaluates to NULL (not TRUE), so a
    -- bare NOT IN check silently leaves an explicit NULL argument unreset.
    noncurrent_versions := COALESCE(noncurrent_versions, 'exclude');
    delete_markers := COALESCE(delete_markers, 'exclude');
    IF noncurrent_versions NOT IN ('exclude', 'only', 'include') THEN
        noncurrent_versions := 'exclude';
    END IF;
    IF delete_markers NOT IN ('exclude', 'only', 'include') THEN
        delete_markers := 'exclude';
    END IF;

    -- $9 is only populated in multi-row mode; it's always '' otherwise, so
    -- only use each row's real version as a tiebreak in multi-row mode.
    v_version_tiebreak := CASE WHEN noncurrent_versions IN ('only', 'include') THEN 'COALESCE(version, '''')' ELSE '''''' END;

    -- Defense-in-depth: this function is independently reachable and must
    -- not trust p_sort_order/p_sort_column to already be validated by a
    -- caller. Normalize to the same strict allow-list storage.search_v2
    -- uses before interpolating anything into dynamic SQL below.
    v_sort_order := lower(coalesce(p_sort_order, 'asc'));
    IF v_sort_order NOT IN ('asc', 'desc') THEN
        v_sort_order := 'asc';
    END IF;

    v_sort_column := lower(coalesce(p_sort_column, 'updated_at'));
    IF v_sort_column NOT IN ('updated_at', 'created_at') THEN
        v_sort_column := 'updated_at';
    END IF;

    IF v_sort_order = 'asc' THEN
        v_cursor_op := '>';
    ELSE
        v_cursor_op := '<';
    END IF;

    v_query := format($sql$
        WITH raw_objects AS (
            SELECT
                o.name AS obj_name,
                o.id AS obj_id,
                o.updated_at AS obj_updated_at,
                o.created_at AS obj_created_at,
                o.last_accessed_at AS obj_last_accessed_at,
                o.metadata AS obj_metadata,
                o.version AS obj_version,
                o.archived_at AS obj_archived_at,
                o.is_delete_marker AS obj_is_delete_marker,
                o.is_versioned AS obj_is_versioned,
                storage.get_common_prefix(o.name, $1, '/') AS common_prefix
            FROM storage.objects o
            WHERE o.bucket_id = $2
              AND o.name COLLATE "C" LIKE $10 || '%%'
              AND ($7 != 'exclude' OR o.archived_at IS NULL)
              AND ($7 != 'only' OR o.archived_at IS NOT NULL)
              AND ($8 != 'exclude' OR NOT o.is_delete_marker)
              AND ($8 != 'only' OR o.is_delete_marker)
        ),
        -- Aggregate common prefixes (folders)
        -- Both created_at and updated_at use MIN(obj_created_at) to match the old prefixes table behavior
        aggregated_prefixes AS (
            SELECT
                common_prefix AS name,
                NULL::uuid AS id,
                MIN(obj_created_at) AS updated_at,
                MIN(obj_created_at) AS created_at,
                NULL::timestamptz AS last_accessed_at,
                NULL::jsonb AS metadata,
                NULL::text AS version,
                NULL::timestamptz AS archived_at,
                NULL::boolean AS is_delete_marker,
                NULL::boolean AS is_versioned,
                TRUE AS is_prefix
            FROM raw_objects
            WHERE common_prefix IS NOT NULL
            GROUP BY common_prefix
        ),
        leaf_objects AS (
            SELECT
                obj_name AS name,
                obj_id AS id,
                obj_updated_at AS updated_at,
                obj_created_at AS created_at,
                obj_last_accessed_at AS last_accessed_at,
                obj_metadata AS metadata,
                obj_version AS version,
                obj_archived_at AS archived_at,
                obj_is_delete_marker AS is_delete_marker,
                obj_is_versioned AS is_versioned,
                FALSE AS is_prefix
            FROM raw_objects
            WHERE common_prefix IS NULL
        ),
        combined AS (
            SELECT * FROM aggregated_prefixes
            UNION ALL
            SELECT * FROM leaf_objects
        ),
        filtered AS (
            SELECT *
            FROM combined
            WHERE (
                $5 = ''
                OR ROW(
                    COALESCE(date_trunc('milliseconds', %I), 'epoch'::timestamptz),
                    name COLLATE "C",
                    %s
                ) %s ROW(
                    -- truncated the same way as the stored value above
                    date_trunc('milliseconds', COALESCE(NULLIF($6, '')::timestamptz, 'epoch'::timestamptz)),
                    $5,
                    $9
                )
            )
        )
        SELECT
            split_part(name, '/', $3) AS key,
            name,
            id,
            updated_at,
            created_at,
            last_accessed_at,
            metadata,
            version,
            archived_at,
            is_delete_marker,
            is_versioned
        FROM filtered
        ORDER BY
            COALESCE(date_trunc('milliseconds', %I), 'epoch'::timestamptz) %s,
            name COLLATE "C" %s,
            COALESCE(version, '') %s
        LIMIT $4
    $sql$,
        v_sort_column,
        v_version_tiebreak,
        v_cursor_op,
        v_sort_column,
        v_sort_order,
        v_sort_order,
        v_sort_order
    );

    -- version is the third tiebreak component for two versions of the same
    -- key tying on both timestamp and name (see filtered CTE / ORDER BY above)
    RETURN QUERY EXECUTE v_query
    USING v_prefix, p_bucket_id, p_level, p_limit, p_start_after, p_sort_column_after, noncurrent_versions, delete_markers, coalesce(p_start_after_version, ''), v_prefix_pattern;
END;
$_$;


ALTER FUNCTION "storage"."search_by_timestamp"("p_prefix" "text", "p_bucket_id" "text", "p_limit" integer, "p_level" integer, "p_start_after" "text", "p_sort_order" "text", "p_sort_column" "text", "p_sort_column_after" "text", "noncurrent_versions" "text", "delete_markers" "text", "p_start_after_version" "text") OWNER TO "supabase_storage_admin";


CREATE OR REPLACE FUNCTION "storage"."search_v2"("prefix" "text", "bucket_name" "text", "limits" integer DEFAULT 100, "levels" integer DEFAULT 1, "start_after" "text" DEFAULT ''::"text", "sort_order" "text" DEFAULT 'asc'::"text", "sort_column" "text" DEFAULT 'name'::"text", "sort_column_after" "text" DEFAULT ''::"text", "noncurrent_versions" "text" DEFAULT 'exclude'::"text", "delete_markers" "text" DEFAULT 'exclude'::"text", "start_after_archived_at" timestamp with time zone DEFAULT NULL::timestamp with time zone, "start_after_version" "text" DEFAULT ''::"text", "start_after_is_continuation" boolean DEFAULT false) RETURNS TABLE("key" "text", "name" "text", "id" "uuid", "updated_at" timestamp with time zone, "created_at" timestamp with time zone, "last_accessed_at" timestamp with time zone, "metadata" "jsonb", "version" "text", "archived_at" timestamp with time zone, "is_delete_marker" boolean, "is_versioned" boolean)
    LANGUAGE "plpgsql" STABLE
    AS $$
DECLARE
    v_sort_col text;
    v_sort_ord text;
    v_limit int;
BEGIN
    -- Cap limit to maximum of 1500 records
    v_limit := LEAST(coalesce(limits, 100), 1500);

    -- Validate and normalize sort_order
    v_sort_ord := lower(coalesce(sort_order, 'asc'));
    IF v_sort_ord NOT IN ('asc', 'desc') THEN
        v_sort_ord := 'asc';
    END IF;

    -- Validate and normalize sort_column
    v_sort_col := lower(coalesce(sort_column, 'name'));
    IF v_sort_col NOT IN ('name', 'updated_at', 'created_at') THEN
        v_sort_col := 'name';
    END IF;

    -- Route to appropriate implementation
    IF v_sort_col = 'name' THEN
        -- Use list_objects_with_delimiter for name sorting (most efficient: O(k * log n))
        RETURN QUERY
        SELECT
            split_part(l.name, '/', levels) AS key,
            l.name AS name,
            l.id,
            l.updated_at,
            l.created_at,
            l.last_accessed_at,
            l.metadata,
            l.version,
            l.archived_at,
            l.is_delete_marker,
            l.is_versioned
        FROM storage.list_objects_with_delimiter(
            bucket_name,
            coalesce(prefix, ''),
            '/',
            v_limit,
            CASE WHEN start_after_is_continuation THEN '' ELSE start_after END,
            CASE WHEN start_after_is_continuation THEN start_after ELSE '' END,
            v_sort_ord,
            noncurrent_versions,
            delete_markers,
            start_after_archived_at,
            start_after_version
        ) l;
    ELSE
        -- Use aggregation approach for timestamp sorting
        -- Not efficient for large datasets but supports correct pagination
        RETURN QUERY SELECT * FROM storage.search_by_timestamp(
            prefix, bucket_name, v_limit, levels, start_after,
            v_sort_ord, v_sort_col, sort_column_after,
            noncurrent_versions, delete_markers, start_after_version
        );
    END IF;
END;
$$;


ALTER FUNCTION "storage"."search_v2"("prefix" "text", "bucket_name" "text", "limits" integer, "levels" integer, "start_after" "text", "sort_order" "text", "sort_column" "text", "sort_column_after" "text", "noncurrent_versions" "text", "delete_markers" "text", "start_after_archived_at" timestamp with time zone, "start_after_version" "text", "start_after_is_continuation" boolean) OWNER TO "supabase_storage_admin";


CREATE OR REPLACE FUNCTION "storage"."update_updated_at_column"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$;


ALTER FUNCTION "storage"."update_updated_at_column"() OWNER TO "supabase_storage_admin";

SET default_tablespace = '';

SET default_table_access_method = "heap";


CREATE TABLE IF NOT EXISTS "public"."action_plan_items" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "student_id" "uuid" NOT NULL,
    "course_id" "uuid",
    "semester" "text" NOT NULL,
    "semester_id" "uuid",
    "year" integer NOT NULL,
    "status" "text" DEFAULT 'planned'::"text" NOT NULL,
    "grade_letter" "text",
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "action_plan_items_status_check" CHECK (("status" = ANY (ARRAY['planned'::"text", 'enrolled'::"text", 'passed'::"text", 'failed'::"text", 'withdrawn'::"text"]))),
    CONSTRAINT "action_plan_items_year_check" CHECK (("year" > 2000))
);

ALTER TABLE ONLY "public"."action_plan_items" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."action_plan_items" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."analytics_events" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "user_id" "uuid",
    "session_id" "uuid",
    "event_name" "text" NOT NULL,
    "event_data" "jsonb" DEFAULT '{}'::"jsonb",
    "platform" "text",
    "version" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
)
PARTITION BY RANGE ("created_at");

ALTER TABLE ONLY "public"."analytics_events" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."analytics_events" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."analytics_events_future" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "user_id" "uuid",
    "session_id" "uuid",
    "event_name" "text" NOT NULL,
    "event_data" "jsonb" DEFAULT '{}'::"jsonb",
    "platform" "text",
    "version" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."analytics_events_future" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."analytics_events_future" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."analytics_events_y2025m05" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "user_id" "uuid",
    "session_id" "uuid",
    "event_name" "text" NOT NULL,
    "event_data" "jsonb" DEFAULT '{}'::"jsonb",
    "platform" "text",
    "version" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."analytics_events_y2025m05" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."analytics_events_y2025m05" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."analytics_events_y2025m06" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "user_id" "uuid",
    "session_id" "uuid",
    "event_name" "text" NOT NULL,
    "event_data" "jsonb" DEFAULT '{}'::"jsonb",
    "platform" "text",
    "version" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."analytics_events_y2025m06" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."analytics_events_y2025m06" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."announcements" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "author_id" "uuid" NOT NULL,
    "college_id" "uuid",
    "department_id" "uuid",
    "course_id" "uuid",
    "title" "text" NOT NULL,
    "title_ar" "text",
    "content" "text" NOT NULL,
    "content_ar" "text",
    "priority" "public"."announcement_priority" DEFAULT 'normal'::"public"."announcement_priority" NOT NULL,
    "is_pinned" boolean DEFAULT false NOT NULL,
    "published_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "expires_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone,
    CONSTRAINT "chk_announcement_dates" CHECK ((("expires_at" IS NULL) OR ("expires_at" > "published_at")))
);

ALTER TABLE ONLY "public"."announcements" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."announcements" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."attempt_answers" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "attempt_id" "uuid" NOT NULL,
    "question_id" "uuid" NOT NULL,
    "selected_option" "uuid",
    "text_answer" "text",
    "is_correct" boolean,
    "marks_awarded" numeric(5,2),
    "answered_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."attempt_answers" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."attempt_answers" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."attendance" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "student_id" "uuid" NOT NULL,
    "course_id" "uuid" NOT NULL,
    "date" "date" NOT NULL,
    "status" "public"."attendance_status" DEFAULT 'present'::"public"."attendance_status" NOT NULL,
    "notes" "text",
    "recorded_by" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."attendance" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."attendance" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."audit_logs" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "performed_by" "uuid",
    "target_user" "uuid",
    "action" "public"."audit_action" NOT NULL,
    "table_name" "text",
    "record_id" "uuid",
    "old_data" "jsonb",
    "new_data" "jsonb",
    "ip_address" "inet",
    "user_agent" "text",
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
)
PARTITION BY RANGE ("created_at");

ALTER TABLE ONLY "public"."audit_logs" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."audit_logs" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."audit_logs_future" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "performed_by" "uuid",
    "target_user" "uuid",
    "action" "public"."audit_action" NOT NULL,
    "table_name" "text",
    "record_id" "uuid",
    "old_data" "jsonb",
    "new_data" "jsonb",
    "ip_address" "inet",
    "user_agent" "text",
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."audit_logs_future" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."audit_logs_future" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."audit_logs_y2025" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "performed_by" "uuid",
    "target_user" "uuid",
    "action" "public"."audit_action" NOT NULL,
    "table_name" "text",
    "record_id" "uuid",
    "old_data" "jsonb",
    "new_data" "jsonb",
    "ip_address" "inet",
    "user_agent" "text",
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."audit_logs_y2025" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."audit_logs_y2025" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."audit_logs_y2026" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "performed_by" "uuid",
    "target_user" "uuid",
    "action" "public"."audit_action" NOT NULL,
    "table_name" "text",
    "record_id" "uuid",
    "old_data" "jsonb",
    "new_data" "jsonb",
    "ip_address" "inet",
    "user_agent" "text",
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."audit_logs_y2026" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."audit_logs_y2026" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."colleges" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "code" "text",
    "name_en" "text" NOT NULL,
    "name_ar" "text" NOT NULL,
    "description" "text",
    "description_ar" "text",
    "dean_id" "uuid",
    "image_url" "text",
    "established" integer,
    "student_count" integer DEFAULT 0 NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "colleges_established_check" CHECK (("established" > 1800)),
    CONSTRAINT "colleges_student_count_check" CHECK (("student_count" >= 0))
);

ALTER TABLE ONLY "public"."colleges" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."colleges" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."conversation_members" (
    "conversation_id" "uuid" NOT NULL,
    "user_id" "uuid" NOT NULL,
    "joined_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "last_read_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "is_admin" boolean DEFAULT false NOT NULL,
    "is_muted" boolean DEFAULT false NOT NULL
);

ALTER TABLE ONLY "public"."conversation_members" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."conversation_members" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."conversations" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "title" "text",
    "is_group" boolean DEFAULT false NOT NULL,
    "created_by" "uuid",
    "last_message" "text",
    "last_message_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."conversations" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."conversations" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."course_prerequisites" (
    "course_id" "uuid" NOT NULL,
    "prerequisite_course_id" "uuid" NOT NULL,
    "minimum_grade" numeric(5,2) DEFAULT 50 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "course_prerequisites_minimum_grade_check" CHECK ((("minimum_grade" >= (0)::numeric) AND ("minimum_grade" <= (100)::numeric))),
    CONSTRAINT "course_prerequisites_no_self_reference" CHECK (("course_id" <> "prerequisite_course_id"))
);

ALTER TABLE ONLY "public"."course_prerequisites" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."course_prerequisites" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."course_sections" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "course_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "semester" "text" NOT NULL,
    "semester_id" "uuid",
    "max_students" integer DEFAULT 50 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "course_sections_max_students_check" CHECK (("max_students" > 0))
);

ALTER TABLE ONLY "public"."course_sections" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."course_sections" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."course_sub_sections" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "section_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "max_students" integer DEFAULT 25 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "course_sub_sections_max_students_check" CHECK (("max_students" > 0))
);

ALTER TABLE ONLY "public"."course_sub_sections" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."course_sub_sections" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."courses" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "department_id" "uuid" NOT NULL,
    "code" "text" NOT NULL,
    "name_en" "text" NOT NULL,
    "name_ar" "text" NOT NULL,
    "description" "text",
    "credit_hours" integer DEFAULT 3 NOT NULL,
    "semester" "text",
    "semester_id" "uuid",
    "professor_id" "uuid",
    "max_students" integer DEFAULT 50 NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "courses_credit_hours_check" CHECK ((("credit_hours" >= 1) AND ("credit_hours" <= 12))),
    CONSTRAINT "courses_max_students_check" CHECK (("max_students" > 0))
);

ALTER TABLE ONLY "public"."courses" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."courses" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."department_projects" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "department_id" "uuid" NOT NULL,
    "title_en" "text" NOT NULL,
    "title_ar" "text" NOT NULL,
    "description_en" "text",
    "description_ar" "text",
    "status" "text" DEFAULT 'active'::"text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "department_projects_status_check" CHECK (("status" = ANY (ARRAY['active'::"text", 'completed'::"text", 'paused'::"text", 'cancelled'::"text"])))
);

ALTER TABLE ONLY "public"."department_projects" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."department_projects" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."departments" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "college_id" "uuid" NOT NULL,
    "code" "text",
    "name_en" "text" NOT NULL,
    "name_ar" "text" NOT NULL,
    "hod_id" "uuid",
    "assistant_hod_id" "uuid",
    "description" "text",
    "description_ar" "text",
    "office_symbol" "text",
    "floor" integer,
    "building" "text",
    "student_count" integer DEFAULT 0 NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "departments_student_count_check" CHECK (("student_count" >= 0))
);

ALTER TABLE ONLY "public"."departments" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."departments" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."encrypted_data" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "context" "public"."encryption_context" NOT NULL,
    "target_id" "uuid" NOT NULL,
    "target_table" "text" NOT NULL,
    "cipher_text" "bytea" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."encrypted_data" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."encrypted_data" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."encryption_keys" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "context" "public"."encryption_context" NOT NULL,
    "key_hash" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."encryption_keys" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."encryption_keys" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."enrollments" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "student_id" "uuid" NOT NULL,
    "course_id" "uuid" NOT NULL,
    "status" "public"."enrollment_status" DEFAULT 'pending'::"public"."enrollment_status" NOT NULL,
    "semester" "text" NOT NULL,
    "semester_id" "uuid",
    "enrolled_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "approved_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."enrollments" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."enrollments" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."exam_attempts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "exam_id" "uuid" NOT NULL,
    "student_id" "uuid" NOT NULL,
    "started_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "completed_at" timestamp with time zone,
    "score" numeric(5,2),
    "is_passed" boolean,
    "ip_address" "inet",
    "device_info" "text",
    "flagged_for_cheat" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."exam_attempts" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."exam_attempts" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."exam_cheat_events" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "attempt_id" "uuid" NOT NULL,
    "exam_id" "uuid" NOT NULL,
    "student_id" "uuid" NOT NULL,
    "event_type" "text" NOT NULL,
    "description" "text",
    "severity" "text" DEFAULT 'low'::"text" NOT NULL,
    "timestamp" timestamp with time zone DEFAULT "now"() NOT NULL
)
PARTITION BY RANGE ("timestamp");

ALTER TABLE ONLY "public"."exam_cheat_events" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."exam_cheat_events" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."exam_cheat_events_future" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "attempt_id" "uuid" NOT NULL,
    "exam_id" "uuid" NOT NULL,
    "student_id" "uuid" NOT NULL,
    "event_type" "text" NOT NULL,
    "description" "text",
    "severity" "text" DEFAULT 'low'::"text" NOT NULL,
    "timestamp" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."exam_cheat_events_future" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."exam_cheat_events_future" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."exam_cheat_events_y2025m05" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "attempt_id" "uuid" NOT NULL,
    "exam_id" "uuid" NOT NULL,
    "student_id" "uuid" NOT NULL,
    "event_type" "text" NOT NULL,
    "description" "text",
    "severity" "text" DEFAULT 'low'::"text" NOT NULL,
    "timestamp" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."exam_cheat_events_y2025m05" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."exam_cheat_events_y2025m05" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."exam_cheat_events_y2025m06" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "attempt_id" "uuid" NOT NULL,
    "exam_id" "uuid" NOT NULL,
    "student_id" "uuid" NOT NULL,
    "event_type" "text" NOT NULL,
    "description" "text",
    "severity" "text" DEFAULT 'low'::"text" NOT NULL,
    "timestamp" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."exam_cheat_events_y2025m06" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."exam_cheat_events_y2025m06" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."exam_questions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "exam_id" "uuid" NOT NULL,
    "question_text" "text" NOT NULL,
    "question_type" "public"."question_type" DEFAULT 'mcq'::"public"."question_type" NOT NULL,
    "marks" integer DEFAULT 1 NOT NULL,
    "media_url" "text",
    "order_index" integer DEFAULT 0 NOT NULL,
    "correct_answer" "text",
    "explanation" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."exam_questions" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."exam_questions" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."exam_schedules" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "course_id" "uuid" NOT NULL,
    "exam_type" "text" DEFAULT 'final'::"text" NOT NULL,
    "exam_date" "date" NOT NULL,
    "start_time" time without time zone NOT NULL,
    "end_time" time without time zone NOT NULL,
    "room" "text",
    "building" "text",
    "semester" "text" NOT NULL,
    "semester_id" "uuid",
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "chk_exam_times" CHECK (("start_time" < "end_time")),
    CONSTRAINT "exam_schedules_exam_type_check" CHECK (("exam_type" = ANY (ARRAY['midterm'::"text", 'final'::"text", 'quiz'::"text", 'makeup'::"text"])))
);

ALTER TABLE ONLY "public"."exam_schedules" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."exam_schedules" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."exam_similarity_reports" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "exam_id" "uuid" NOT NULL,
    "student_id" "uuid" NOT NULL,
    "target_student_id" "uuid" NOT NULL,
    "similarity_score" numeric(5,2) NOT NULL,
    "matched_questions" integer NOT NULL,
    "ai_confidence" numeric(5,2) NOT NULL,
    "status" "text" DEFAULT 'pending'::"text" NOT NULL,
    "investigated_by" "uuid",
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "exam_similarity_reports_similarity_score_check" CHECK ((("similarity_score" >= (0)::numeric) AND ("similarity_score" <= (100)::numeric))),
    CONSTRAINT "exam_similarity_reports_status_check" CHECK (("status" = ANY (ARRAY['pending'::"text", 'investigating'::"text", 'confirmed'::"text", 'cleared'::"text"])))
);

ALTER TABLE ONLY "public"."exam_similarity_reports" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."exam_similarity_reports" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."forum_posts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "forum_id" "uuid" NOT NULL,
    "author_id" "uuid" NOT NULL,
    "title" "text" NOT NULL,
    "content" "text" NOT NULL,
    "is_pinned" boolean DEFAULT false NOT NULL,
    "reply_count" integer DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone,
    CONSTRAINT "forum_posts_reply_count_check" CHECK (("reply_count" >= 0))
);

ALTER TABLE ONLY "public"."forum_posts" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."forum_posts" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."forums" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL,
    "name_ar" "text",
    "description" "text",
    "category" "public"."forum_category" DEFAULT 'general'::"public"."forum_category" NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."forums" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."forums" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."grade_scales" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "college_id" "uuid",
    "letter" "text" NOT NULL,
    "min_score" numeric(5,2) NOT NULL,
    "max_score" numeric(5,2) NOT NULL,
    "gpa_points" numeric(3,2) NOT NULL,
    "is_passing" boolean DEFAULT true NOT NULL,
    CONSTRAINT "chk_grade_range" CHECK (("min_score" < "max_score")),
    CONSTRAINT "grade_scales_gpa_points_check" CHECK ((("gpa_points" >= (0)::numeric) AND ("gpa_points" <= 4.0))),
    CONSTRAINT "grade_scales_max_score_check" CHECK ((("max_score" >= (0)::numeric) AND ("max_score" <= (100)::numeric))),
    CONSTRAINT "grade_scales_min_score_check" CHECK ((("min_score" >= (0)::numeric) AND ("min_score" <= (100)::numeric)))
);

ALTER TABLE ONLY "public"."grade_scales" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."grade_scales" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."grades" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "student_id" "uuid" NOT NULL,
    "course_id" "uuid" NOT NULL,
    "semester" "text" NOT NULL,
    "semester_id" "uuid",
    "coursework" numeric(5,2),
    "midterm" numeric(5,2),
    "practical" numeric(5,2),
    "final_exam" numeric(5,2),
    "total" numeric(5,2),
    "grade_letter" "text",
    "gpa_points" numeric(3,2),
    "is_published" boolean DEFAULT false NOT NULL,
    "published_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "grades_coursework_check" CHECK ((("coursework" >= (0)::numeric) AND ("coursework" <= (100)::numeric))),
    CONSTRAINT "grades_final_exam_check" CHECK ((("final_exam" >= (0)::numeric) AND ("final_exam" <= (100)::numeric))),
    CONSTRAINT "grades_midterm_check" CHECK ((("midterm" >= (0)::numeric) AND ("midterm" <= (100)::numeric))),
    CONSTRAINT "grades_practical_check" CHECK ((("practical" >= (0)::numeric) AND ("practical" <= (100)::numeric)))
);

ALTER TABLE ONLY "public"."grades" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."grades" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."group_members" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "group_id" "uuid" NOT NULL,
    "student_id" "uuid" NOT NULL,
    "joined_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."group_members" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."group_members" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."invoice_schedules" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "parent_invoice" "uuid" NOT NULL,
    "installment_num" integer NOT NULL,
    "amount" numeric(10,2) NOT NULL,
    "due_date" "date" NOT NULL,
    "status" "public"."payment_status" DEFAULT 'pending'::"public"."payment_status" NOT NULL,
    "paid_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "invoice_schedules_amount_check" CHECK (("amount" > (0)::numeric)),
    CONSTRAINT "invoice_schedules_installment_num_check" CHECK (("installment_num" > 0))
);

ALTER TABLE ONLY "public"."invoice_schedules" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."invoice_schedules" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."invoices" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "student_id" "uuid" NOT NULL,
    "semester" "text" NOT NULL,
    "semester_id" "uuid",
    "description" "text" NOT NULL,
    "description_ar" "text",
    "amount" numeric(10,2) NOT NULL,
    "currency" "text" DEFAULT 'EGP'::"text" NOT NULL,
    "status" "public"."payment_status" DEFAULT 'pending'::"public"."payment_status" NOT NULL,
    "due_date" "date",
    "paid_at" timestamp with time zone,
    "receipt_url" "text",
    "metadata" "jsonb" DEFAULT '{}'::"jsonb",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "invoices_amount_check" CHECK (("amount" > (0)::numeric))
);

ALTER TABLE ONLY "public"."invoices" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."invoices" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."library_borrows" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "item_id" "uuid" NOT NULL,
    "user_id" "uuid" NOT NULL,
    "borrowed_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "due_date" "date" NOT NULL,
    "returned_at" timestamp with time zone,
    "status" "public"."borrow_status" DEFAULT 'borrowed'::"public"."borrow_status" NOT NULL,
    "fine_amount" numeric(8,2) DEFAULT 0 NOT NULL,
    "issued_by" "uuid",
    "received_by" "uuid",
    "notes" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."library_borrows" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."library_borrows" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."library_items" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "title" "text" NOT NULL,
    "title_ar" "text",
    "author" "text" NOT NULL,
    "author_ar" "text",
    "isbn" "text",
    "publisher" "text",
    "publish_year" integer,
    "category" "text" NOT NULL,
    "item_type" "public"."library_item_type" DEFAULT 'book'::"public"."library_item_type" NOT NULL,
    "description" "text",
    "description_ar" "text",
    "cover_url" "text",
    "file_url" "text",
    "total_copies" integer DEFAULT 1 NOT NULL,
    "available_copies" integer DEFAULT 1 NOT NULL,
    "location_shelf" "text",
    "college_id" "uuid",
    "view_count" integer DEFAULT 0 NOT NULL,
    "borrow_count" integer DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "library_items_available_copies_check" CHECK (("available_copies" >= 0)),
    CONSTRAINT "library_items_publish_year_check" CHECK (("publish_year" > 1000)),
    CONSTRAINT "library_items_total_copies_check" CHECK (("total_copies" >= 0))
);

ALTER TABLE ONLY "public"."library_items" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."library_items" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."library_reading_history" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "item_id" "uuid" NOT NULL,
    "user_id" "uuid" NOT NULL,
    "last_page" integer DEFAULT 1 NOT NULL,
    "progress_pct" numeric(5,2) DEFAULT 0 NOT NULL,
    "last_read_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."library_reading_history" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."library_reading_history" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."library_reservations" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "item_id" "uuid" NOT NULL,
    "user_id" "uuid" NOT NULL,
    "reserved_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "expires_at" timestamp with time zone NOT NULL,
    "status" "text" DEFAULT 'active'::"text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "library_reservations_status_check" CHECK (("status" = ANY (ARRAY['active'::"text", 'fulfilled'::"text", 'cancelled'::"text", 'expired'::"text"])))
);

ALTER TABLE ONLY "public"."library_reservations" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."library_reservations" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."message_reactions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "message_id" "uuid" NOT NULL,
    "message_created_at" timestamp with time zone NOT NULL,
    "user_id" "uuid" NOT NULL,
    "emoji" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."message_reactions" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."message_reactions" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."messages" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "conversation_id" "uuid" NOT NULL,
    "sender_id" "uuid" NOT NULL,
    "content" "text" NOT NULL,
    "media_url" "text",
    "status" "public"."message_status" DEFAULT 'sent'::"public"."message_status" NOT NULL,
    "reply_to_id" "uuid",
    "is_edited" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone
)
PARTITION BY RANGE ("created_at");

ALTER TABLE ONLY "public"."messages" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."messages" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."messages_future" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "conversation_id" "uuid" NOT NULL,
    "sender_id" "uuid" NOT NULL,
    "content" "text" NOT NULL,
    "media_url" "text",
    "status" "public"."message_status" DEFAULT 'sent'::"public"."message_status" NOT NULL,
    "reply_to_id" "uuid",
    "is_edited" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone
);

ALTER TABLE ONLY "public"."messages_future" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."messages_future" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."messages_y2025m01" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "conversation_id" "uuid" NOT NULL,
    "sender_id" "uuid" NOT NULL,
    "content" "text" NOT NULL,
    "media_url" "text",
    "status" "public"."message_status" DEFAULT 'sent'::"public"."message_status" NOT NULL,
    "reply_to_id" "uuid",
    "is_edited" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone
);

ALTER TABLE ONLY "public"."messages_y2025m01" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."messages_y2025m01" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."messages_y2025m02" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "conversation_id" "uuid" NOT NULL,
    "sender_id" "uuid" NOT NULL,
    "content" "text" NOT NULL,
    "media_url" "text",
    "status" "public"."message_status" DEFAULT 'sent'::"public"."message_status" NOT NULL,
    "reply_to_id" "uuid",
    "is_edited" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone
);

ALTER TABLE ONLY "public"."messages_y2025m02" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."messages_y2025m02" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."messages_y2025m03" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "conversation_id" "uuid" NOT NULL,
    "sender_id" "uuid" NOT NULL,
    "content" "text" NOT NULL,
    "media_url" "text",
    "status" "public"."message_status" DEFAULT 'sent'::"public"."message_status" NOT NULL,
    "reply_to_id" "uuid",
    "is_edited" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone
);

ALTER TABLE ONLY "public"."messages_y2025m03" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."messages_y2025m03" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."messages_y2025m04" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "conversation_id" "uuid" NOT NULL,
    "sender_id" "uuid" NOT NULL,
    "content" "text" NOT NULL,
    "media_url" "text",
    "status" "public"."message_status" DEFAULT 'sent'::"public"."message_status" NOT NULL,
    "reply_to_id" "uuid",
    "is_edited" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone
);

ALTER TABLE ONLY "public"."messages_y2025m04" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."messages_y2025m04" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."messages_y2025m05" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "conversation_id" "uuid" NOT NULL,
    "sender_id" "uuid" NOT NULL,
    "content" "text" NOT NULL,
    "media_url" "text",
    "status" "public"."message_status" DEFAULT 'sent'::"public"."message_status" NOT NULL,
    "reply_to_id" "uuid",
    "is_edited" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone
);

ALTER TABLE ONLY "public"."messages_y2025m05" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."messages_y2025m05" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."messages_y2025m06" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "conversation_id" "uuid" NOT NULL,
    "sender_id" "uuid" NOT NULL,
    "content" "text" NOT NULL,
    "media_url" "text",
    "status" "public"."message_status" DEFAULT 'sent'::"public"."message_status" NOT NULL,
    "reply_to_id" "uuid",
    "is_edited" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone
);

ALTER TABLE ONLY "public"."messages_y2025m06" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."messages_y2025m06" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."messages_y2025m07" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "conversation_id" "uuid" NOT NULL,
    "sender_id" "uuid" NOT NULL,
    "content" "text" NOT NULL,
    "media_url" "text",
    "status" "public"."message_status" DEFAULT 'sent'::"public"."message_status" NOT NULL,
    "reply_to_id" "uuid",
    "is_edited" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone
);

ALTER TABLE ONLY "public"."messages_y2025m07" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."messages_y2025m07" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."messages_y2025m08" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "conversation_id" "uuid" NOT NULL,
    "sender_id" "uuid" NOT NULL,
    "content" "text" NOT NULL,
    "media_url" "text",
    "status" "public"."message_status" DEFAULT 'sent'::"public"."message_status" NOT NULL,
    "reply_to_id" "uuid",
    "is_edited" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone
);

ALTER TABLE ONLY "public"."messages_y2025m08" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."messages_y2025m08" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."messages_y2025m09" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "conversation_id" "uuid" NOT NULL,
    "sender_id" "uuid" NOT NULL,
    "content" "text" NOT NULL,
    "media_url" "text",
    "status" "public"."message_status" DEFAULT 'sent'::"public"."message_status" NOT NULL,
    "reply_to_id" "uuid",
    "is_edited" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone
);

ALTER TABLE ONLY "public"."messages_y2025m09" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."messages_y2025m09" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."messages_y2025m10" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "conversation_id" "uuid" NOT NULL,
    "sender_id" "uuid" NOT NULL,
    "content" "text" NOT NULL,
    "media_url" "text",
    "status" "public"."message_status" DEFAULT 'sent'::"public"."message_status" NOT NULL,
    "reply_to_id" "uuid",
    "is_edited" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone
);

ALTER TABLE ONLY "public"."messages_y2025m10" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."messages_y2025m10" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."messages_y2025m11" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "conversation_id" "uuid" NOT NULL,
    "sender_id" "uuid" NOT NULL,
    "content" "text" NOT NULL,
    "media_url" "text",
    "status" "public"."message_status" DEFAULT 'sent'::"public"."message_status" NOT NULL,
    "reply_to_id" "uuid",
    "is_edited" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone
);

ALTER TABLE ONLY "public"."messages_y2025m11" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."messages_y2025m11" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."messages_y2025m12" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "conversation_id" "uuid" NOT NULL,
    "sender_id" "uuid" NOT NULL,
    "content" "text" NOT NULL,
    "media_url" "text",
    "status" "public"."message_status" DEFAULT 'sent'::"public"."message_status" NOT NULL,
    "reply_to_id" "uuid",
    "is_edited" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone
);

ALTER TABLE ONLY "public"."messages_y2025m12" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."messages_y2025m12" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."messages_y2026m01" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "conversation_id" "uuid" NOT NULL,
    "sender_id" "uuid" NOT NULL,
    "content" "text" NOT NULL,
    "media_url" "text",
    "status" "public"."message_status" DEFAULT 'sent'::"public"."message_status" NOT NULL,
    "reply_to_id" "uuid",
    "is_edited" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone
);

ALTER TABLE ONLY "public"."messages_y2026m01" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."messages_y2026m01" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."messages_y2026m02" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "conversation_id" "uuid" NOT NULL,
    "sender_id" "uuid" NOT NULL,
    "content" "text" NOT NULL,
    "media_url" "text",
    "status" "public"."message_status" DEFAULT 'sent'::"public"."message_status" NOT NULL,
    "reply_to_id" "uuid",
    "is_edited" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone
);

ALTER TABLE ONLY "public"."messages_y2026m02" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."messages_y2026m02" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."messages_y2026m03" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "conversation_id" "uuid" NOT NULL,
    "sender_id" "uuid" NOT NULL,
    "content" "text" NOT NULL,
    "media_url" "text",
    "status" "public"."message_status" DEFAULT 'sent'::"public"."message_status" NOT NULL,
    "reply_to_id" "uuid",
    "is_edited" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone
);

ALTER TABLE ONLY "public"."messages_y2026m03" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."messages_y2026m03" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."messages_y2026m04" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "conversation_id" "uuid" NOT NULL,
    "sender_id" "uuid" NOT NULL,
    "content" "text" NOT NULL,
    "media_url" "text",
    "status" "public"."message_status" DEFAULT 'sent'::"public"."message_status" NOT NULL,
    "reply_to_id" "uuid",
    "is_edited" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone
);

ALTER TABLE ONLY "public"."messages_y2026m04" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."messages_y2026m04" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."messages_y2026m05" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "conversation_id" "uuid" NOT NULL,
    "sender_id" "uuid" NOT NULL,
    "content" "text" NOT NULL,
    "media_url" "text",
    "status" "public"."message_status" DEFAULT 'sent'::"public"."message_status" NOT NULL,
    "reply_to_id" "uuid",
    "is_edited" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone
);

ALTER TABLE ONLY "public"."messages_y2026m05" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."messages_y2026m05" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."messages_y2026m06" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "conversation_id" "uuid" NOT NULL,
    "sender_id" "uuid" NOT NULL,
    "content" "text" NOT NULL,
    "media_url" "text",
    "status" "public"."message_status" DEFAULT 'sent'::"public"."message_status" NOT NULL,
    "reply_to_id" "uuid",
    "is_edited" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone
);

ALTER TABLE ONLY "public"."messages_y2026m06" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."messages_y2026m06" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."notification_deliveries" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "notification_id" "uuid" NOT NULL,
    "channel" "public"."notif_channel" NOT NULL,
    "status" "public"."notif_delivery_status" DEFAULT 'pending'::"public"."notif_delivery_status" NOT NULL,
    "provider_ref" "text",
    "error_message" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
)
PARTITION BY RANGE ("created_at");

ALTER TABLE ONLY "public"."notification_deliveries" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."notification_deliveries" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."notif_deliv_future" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "notification_id" "uuid" NOT NULL,
    "channel" "public"."notif_channel" NOT NULL,
    "status" "public"."notif_delivery_status" DEFAULT 'pending'::"public"."notif_delivery_status" NOT NULL,
    "provider_ref" "text",
    "error_message" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."notif_deliv_future" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."notif_deliv_future" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."notif_deliv_y2025" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "notification_id" "uuid" NOT NULL,
    "channel" "public"."notif_channel" NOT NULL,
    "status" "public"."notif_delivery_status" DEFAULT 'pending'::"public"."notif_delivery_status" NOT NULL,
    "provider_ref" "text",
    "error_message" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."notif_deliv_y2025" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."notif_deliv_y2025" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."notification_preferences" (
    "user_id" "uuid" NOT NULL,
    "in_app_enabled" boolean DEFAULT true NOT NULL,
    "email_enabled" boolean DEFAULT true NOT NULL,
    "sms_enabled" boolean DEFAULT false NOT NULL,
    "push_enabled" boolean DEFAULT true NOT NULL,
    "channel_overrides" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "quiet_start" time without time zone,
    "quiet_end" time without time zone,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."notification_preferences" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."notification_preferences" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."notifications" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "user_id" "uuid" NOT NULL,
    "title" "text" NOT NULL,
    "title_ar" "text",
    "message" "text" NOT NULL,
    "message_ar" "text",
    "type" "public"."notification_type" DEFAULT 'info'::"public"."notification_type" NOT NULL,
    "is_read" boolean DEFAULT false NOT NULL,
    "action_url" "text",
    "metadata" "jsonb" DEFAULT '{}'::"jsonb",
    "read_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."notifications" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."notifications" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."office_hours" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "professor_id" "uuid" NOT NULL,
    "day" "public"."day_of_week" NOT NULL,
    "start_time" time without time zone NOT NULL,
    "end_time" time without time zone NOT NULL,
    "location" "text" NOT NULL,
    "is_walk_in" boolean DEFAULT false NOT NULL,
    "semester" "text",
    "semester_id" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "chk_office_times" CHECK (("start_time" < "end_time"))
);

ALTER TABLE ONLY "public"."office_hours" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."office_hours" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."online_exams" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "course_id" "uuid" NOT NULL,
    "title" "text" NOT NULL,
    "description" "text",
    "total_marks" integer DEFAULT 100 NOT NULL,
    "duration_minutes" integer DEFAULT 60 NOT NULL,
    "passing_score" integer DEFAULT 50 NOT NULL,
    "start_time" timestamp with time zone NOT NULL,
    "end_time" timestamp with time zone NOT NULL,
    "status" "public"."exam_status" DEFAULT 'draft'::"public"."exam_status" NOT NULL,
    "shuffle_questions" boolean DEFAULT true NOT NULL,
    "shuffle_options" boolean DEFAULT true NOT NULL,
    "allow_back" boolean DEFAULT true NOT NULL,
    "show_results" boolean DEFAULT false NOT NULL,
    "strict_mode" boolean DEFAULT true NOT NULL,
    "semester" "text" NOT NULL,
    "semester_id" "uuid",
    "created_by" "uuid" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "chk_exam_times" CHECK (("end_time" > "start_time"))
);

ALTER TABLE ONLY "public"."online_exams" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."online_exams" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."payment_transactions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "invoice_id" "uuid" NOT NULL,
    "student_id" "uuid" NOT NULL,
    "amount" numeric(10,2) NOT NULL,
    "currency" "text" DEFAULT 'EGP'::"text" NOT NULL,
    "payment_method" "public"."payment_method" NOT NULL,
    "gateway" "public"."payment_gateway_type",
    "transaction_ref" "text",
    "status" "public"."payment_status" DEFAULT 'pending'::"public"."payment_status" NOT NULL,
    "gateway_response" "jsonb" DEFAULT '{}'::"jsonb",
    "processed_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "payment_transactions_amount_check" CHECK (("amount" > (0)::numeric))
);

ALTER TABLE ONLY "public"."payment_transactions" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."payment_transactions" OWNER TO "postgres";


COMMENT ON TABLE "public"."payment_transactions" IS 'Trusted backend only. Unique transaction_ref provides reference idempotency; no provider event ingestion or verification workflow is configured.';



CREATE TABLE IF NOT EXISTS "public"."permissions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "code" "text" NOT NULL,
    "name_en" "text" NOT NULL,
    "name_ar" "text",
    "module" "text" NOT NULL,
    "description" "text"
);

ALTER TABLE ONLY "public"."permissions" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."permissions" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."post_comments" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "post_id" "uuid" NOT NULL,
    "author_id" "uuid" NOT NULL,
    "content" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone,
    "parent_id" "uuid"
);

ALTER TABLE ONLY "public"."post_comments" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."post_comments" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."post_likes" (
    "post_id" "uuid" NOT NULL,
    "user_id" "uuid" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."post_likes" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."post_likes" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."posts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "author_id" "uuid" NOT NULL,
    "college_id" "uuid",
    "content" "text" NOT NULL,
    "media_urls" "text"[] DEFAULT '{}'::"text"[] NOT NULL,
    "link_url" "text",
    "type" "public"."post_type" DEFAULT 'text'::"public"."post_type" NOT NULL,
    "likes_count" integer DEFAULT 0 NOT NULL,
    "comments_count" integer DEFAULT 0 NOT NULL,
    "is_pinned" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone,
    "department_id" "uuid",
    CONSTRAINT "posts_comments_count_check" CHECK (("comments_count" >= 0)),
    CONSTRAINT "posts_likes_count_check" CHECK (("likes_count" >= 0))
);

ALTER TABLE ONLY "public"."posts" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."posts" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."professor_details" (
    "id" "uuid" NOT NULL,
    "department_id" "uuid",
    "office_symbol" "text",
    "general_rating" numeric(3,2) DEFAULT 0 NOT NULL,
    "curriculum_rating" numeric(3,2) DEFAULT 0 NOT NULL,
    "total_ratings" integer DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "professor_details_curriculum_rating_check" CHECK ((("curriculum_rating" >= (0)::numeric) AND ("curriculum_rating" <= (5)::numeric))),
    CONSTRAINT "professor_details_general_rating_check" CHECK ((("general_rating" >= (0)::numeric) AND ("general_rating" <= (5)::numeric))),
    CONSTRAINT "professor_details_total_ratings_check" CHECK (("total_ratings" >= 0))
);

ALTER TABLE ONLY "public"."professor_details" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."professor_details" OWNER TO "postgres";


CREATE OR REPLACE VIEW "public"."profile_directory" AS
SELECT
    NULL::"uuid" AS "id",
    NULL::"text" AS "full_name",
    NULL::"text" AS "full_name_ar",
    NULL::"text" AS "avatar_url",
    NULL::"uuid" AS "college_id",
    NULL::"uuid" AS "department_id",
    NULL::timestamp with time zone AS "created_at",
    NULL::"text"[] AS "role_codes";


ALTER VIEW "public"."profile_directory" OWNER TO "postgres";


COMMENT ON VIEW "public"."profile_directory" IS 'Authenticated directory projection. Keep private profile data out of this owner-executed view.';



CREATE TABLE IF NOT EXISTS "public"."profiles" (
    "id" "uuid" NOT NULL,
    "email" "text" NOT NULL,
    "full_name" "text" NOT NULL,
    "full_name_ar" "text",
    "avatar_url" "text",
    "roles" "public"."user_role"[] DEFAULT '{}'::"public"."user_role"[] NOT NULL,
    "student_id" "text",
    "national_id" "text",
    "nationality" "text",
    "phone" "text",
    "bio" "text",
    "bio_ar" "text",
    "college_id" "uuid",
    "department_id" "uuid",
    "advisor_id" "uuid",
    "warning_level" integer DEFAULT 0 NOT NULL,
    "is_verified" boolean DEFAULT false NOT NULL,
    "tags" "text"[] DEFAULT '{}'::"text"[] NOT NULL,
    "is_banned" boolean DEFAULT false NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone,
    CONSTRAINT "profiles_warning_level_check" CHECK (("warning_level" >= 0))
);

ALTER TABLE ONLY "public"."profiles" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."profiles" OWNER TO "postgres";


COMMENT ON COLUMN "public"."profiles"."roles" IS 'Legacy compatibility cache only; canonical authorization is role_definitions/user_roles/permissions/role_permissions.';



CREATE TABLE IF NOT EXISTS "public"."question_options" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "question_id" "uuid" NOT NULL,
    "option_text" "text" NOT NULL,
    "is_correct" boolean DEFAULT false NOT NULL,
    "order_index" integer DEFAULT 0 NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."question_options" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."question_options" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."registration_request_courses" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "request_id" "uuid" NOT NULL,
    "course_id" "uuid" NOT NULL,
    "section_name" "text",
    "sub_section_name" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."registration_request_courses" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."registration_request_courses" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."registration_requests" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "student_id" "uuid" NOT NULL,
    "advisor_id" "uuid",
    "semester" "text" NOT NULL,
    "semester_id" "uuid",
    "status" "public"."enrollment_status" DEFAULT 'pending'::"public"."enrollment_status" NOT NULL,
    "advisor_notes" "text",
    "submitted_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "reviewed_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."registration_requests" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."registration_requests" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."role_definitions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "code" "text" NOT NULL,
    "name_en" "text" NOT NULL,
    "name_ar" "text",
    "description" "text",
    "priority" smallint DEFAULT 99 NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."role_definitions" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."role_definitions" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."role_permissions" (
    "role_id" "uuid" NOT NULL,
    "permission_id" "uuid" NOT NULL
);

ALTER TABLE ONLY "public"."role_permissions" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."role_permissions" OWNER TO "postgres";


COMMENT ON TABLE "public"."role_permissions" IS 'Canonical role-to-permission assignments. Parent academic access remains disabled until a trusted parent/student relationship exists.';



CREATE TABLE IF NOT EXISTS "public"."schedules" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "course_id" "uuid" NOT NULL,
    "day" "public"."day_of_week" NOT NULL,
    "start_time" time without time zone NOT NULL,
    "end_time" time without time zone NOT NULL,
    "room" "text",
    "building" "text",
    "schedule_type" "text" DEFAULT 'lecture'::"text" NOT NULL,
    "section_name" "text",
    "sub_section_name" "text",
    "semester" "text" NOT NULL,
    "semester_id" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "chk_schedule_times" CHECK (("start_time" < "end_time")),
    CONSTRAINT "schedules_schedule_type_check" CHECK (("schedule_type" = ANY (ARRAY['lecture'::"text", 'lab'::"text", 'tutorial'::"text", 'online'::"text"])))
);

ALTER TABLE ONLY "public"."schedules" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."schedules" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."scholarship_applications" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "scholarship_id" "uuid" NOT NULL,
    "student_id" "uuid" NOT NULL,
    "semester" "text" NOT NULL,
    "semester_id" "uuid",
    "status" "public"."scholarship_status" DEFAULT 'applied'::"public"."scholarship_status" NOT NULL,
    "documents" "text"[] DEFAULT '{}'::"text"[],
    "reviewed_by" "uuid",
    "review_notes" "text",
    "applied_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "reviewed_at" timestamp with time zone
);

ALTER TABLE ONLY "public"."scholarship_applications" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."scholarship_applications" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."scholarships" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "name_en" "text" NOT NULL,
    "name_ar" "text" NOT NULL,
    "description_en" "text",
    "description_ar" "text",
    "discount_pct" numeric(5,2),
    "discount_amount" numeric(10,2),
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "chk_scholarship_value" CHECK (((("discount_pct" IS NOT NULL) AND ("discount_amount" IS NULL)) OR (("discount_pct" IS NULL) AND ("discount_amount" IS NOT NULL)))),
    CONSTRAINT "scholarships_discount_amount_check" CHECK (("discount_amount" >= (0)::numeric)),
    CONSTRAINT "scholarships_discount_pct_check" CHECK ((("discount_pct" >= (0)::numeric) AND ("discount_pct" <= (100)::numeric)))
);

ALTER TABLE ONLY "public"."scholarships" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."scholarships" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."semester_gpa" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "student_id" "uuid" NOT NULL,
    "semester" "text" NOT NULL,
    "semester_id" "uuid",
    "total_credits" integer DEFAULT 0 NOT NULL,
    "earned_credits" integer DEFAULT 0 NOT NULL,
    "quality_points" numeric(8,2) DEFAULT 0 NOT NULL,
    "semester_gpa" numeric(4,2) DEFAULT 0 NOT NULL,
    "cumulative_gpa" numeric(4,2) DEFAULT 0 NOT NULL,
    "cumulative_credits" integer DEFAULT 0 NOT NULL,
    "is_official" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."semester_gpa" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."semester_gpa" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."semesters" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "code" "text" NOT NULL,
    "name_en" "text" NOT NULL,
    "name_ar" "text" NOT NULL,
    "academic_year" "text" NOT NULL,
    "start_date" "date",
    "end_date" "date",
    "is_current" boolean DEFAULT false NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "chk_semester_dates" CHECK ((("end_date" IS NULL) OR ("end_date" > "start_date")))
);

ALTER TABLE ONLY "public"."semesters" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."semesters" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."shared_files" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "uploader_id" "uuid" NOT NULL,
    "course_id" "uuid",
    "title" "text" NOT NULL,
    "title_ar" "text",
    "file_path" "text" NOT NULL,
    "file_type" "public"."file_type" DEFAULT 'other'::"public"."file_type" NOT NULL,
    "file_size" bigint,
    "download_count" integer DEFAULT 0 NOT NULL,
    "is_public" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "deleted_at" timestamp with time zone,
    CONSTRAINT "shared_files_download_count_check" CHECK (("download_count" >= 0)),
    CONSTRAINT "shared_files_file_size_check" CHECK (("file_size" >= 0))
);

ALTER TABLE ONLY "public"."shared_files" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."shared_files" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."student_course_registrations" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "student_id" "uuid" NOT NULL,
    "course_id" "uuid" NOT NULL,
    "semester" "text" NOT NULL,
    "semester_id" "uuid",
    "section_name" "text",
    "sub_section_name" "text",
    "registered_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."student_course_registrations" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."student_course_registrations" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."student_groups" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "professor_id" "uuid" NOT NULL,
    "course_id" "uuid",
    "name" "text" NOT NULL,
    "name_ar" "text",
    "description" "text",
    "max_students" integer DEFAULT 50 NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "student_groups_max_students_check" CHECK (("max_students" > 0))
);

ALTER TABLE ONLY "public"."student_groups" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."student_groups" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."student_registrations" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "student_id" "uuid" NOT NULL,
    "semester" "text" NOT NULL,
    "semester_id" "uuid",
    "section_name" "text" NOT NULL,
    "sub_section_name" "text" NOT NULL,
    "registered_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."student_registrations" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."student_registrations" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."system_settings" (
    "key" "text" NOT NULL,
    "value" "jsonb" NOT NULL,
    "description" "text",
    "updated_by" "uuid",
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."system_settings" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."system_settings" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."teaching_assistants" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "profile_id" "uuid" NOT NULL,
    "professor_id" "uuid" NOT NULL,
    "course_id" "uuid",
    "ta_role" "text" DEFAULT 'Lab Assistant'::"text" NOT NULL,
    "is_active" boolean DEFAULT true NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."teaching_assistants" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."teaching_assistants" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."user_preferences" (
    "user_id" "uuid" NOT NULL,
    "locale" "text" DEFAULT 'ar'::"text" NOT NULL,
    "theme" "text" DEFAULT 'system'::"text" NOT NULL,
    "timezone" "text" DEFAULT 'Africa/Cairo'::"text" NOT NULL,
    "notifications_on" boolean DEFAULT true NOT NULL,
    "email_digest" "text" DEFAULT 'daily'::"text" NOT NULL,
    "sms_opt_in" boolean DEFAULT false NOT NULL,
    "dashboard_widgets" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "user_preferences_email_digest_check" CHECK (("email_digest" = ANY (ARRAY['off'::"text", 'daily'::"text", 'weekly'::"text"]))),
    CONSTRAINT "user_preferences_theme_check" CHECK (("theme" = ANY (ARRAY['light'::"text", 'dark'::"text", 'system'::"text"])))
);

ALTER TABLE ONLY "public"."user_preferences" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."user_preferences" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."user_roles" (
    "user_id" "uuid" NOT NULL,
    "role_id" "uuid" NOT NULL,
    "granted_by" "uuid",
    "granted_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "expires_at" timestamp with time zone
);

ALTER TABLE ONLY "public"."user_roles" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."user_roles" OWNER TO "postgres";


COMMENT ON TABLE "public"."user_roles" IS 'Trusted canonical assignments; no direct client mutations. Expired, future, inactive, unknown assignments grant no authority.';



CREATE TABLE IF NOT EXISTS "public"."user_sessions" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "user_id" "uuid" NOT NULL,
    "device_name" "text",
    "device_type" "public"."session_device" DEFAULT 'unknown'::"public"."session_device" NOT NULL,
    "ip_address" "inet",
    "location" "text",
    "user_agent" "text",
    "is_active" boolean DEFAULT true NOT NULL,
    "last_active" timestamp with time zone DEFAULT "now"() NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);

ALTER TABLE ONLY "public"."user_sessions" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."user_sessions" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."virtual_class_attendance" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "virtual_class_id" "uuid" NOT NULL,
    "student_id" "uuid" NOT NULL,
    "joined_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "left_at" timestamp with time zone,
    "duration_mins" integer
);

ALTER TABLE ONLY "public"."virtual_class_attendance" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."virtual_class_attendance" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."virtual_classes" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "course_id" "uuid" NOT NULL,
    "title" "text" NOT NULL,
    "title_ar" "text",
    "provider" "text" DEFAULT 'zoom'::"text" NOT NULL,
    "meeting_id" "text",
    "join_url" "text",
    "host_url" "text",
    "passcode" "text",
    "status" "public"."virtual_class_status" DEFAULT 'scheduled'::"public"."virtual_class_status" NOT NULL,
    "scheduled_at" timestamp with time zone NOT NULL,
    "duration_minutes" integer DEFAULT 90 NOT NULL,
    "actual_start_at" timestamp with time zone,
    "actual_end_at" timestamp with time zone,
    "recording_url" "text",
    "attendance_taken" boolean DEFAULT false NOT NULL,
    "max_participants" integer,
    "actual_attendees" integer,
    "semester" "text" NOT NULL,
    "semester_id" "uuid",
    "created_by" "uuid" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "virtual_classes_duration_minutes_check" CHECK (("duration_minutes" > 0)),
    CONSTRAINT "virtual_classes_provider_check" CHECK (("provider" = ANY (ARRAY['zoom'::"text", 'google_meet'::"text", 'microsoft_teams'::"text", 'jitsi'::"text"])))
);

ALTER TABLE ONLY "public"."virtual_classes" FORCE ROW LEVEL SECURITY;


ALTER TABLE "public"."virtual_classes" OWNER TO "postgres";


COMMENT ON COLUMN "public"."virtual_classes"."host_url" IS 'Meeting host credential. Excluded from client SELECT grants; trusted backend use only.';



CREATE TABLE IF NOT EXISTS "storage"."buckets" (
    "id" "text" NOT NULL,
    "name" "text" NOT NULL,
    "owner" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    "public" boolean DEFAULT false,
    "avif_autodetection" boolean DEFAULT false,
    "file_size_limit" bigint,
    "allowed_mime_types" "text"[],
    "owner_id" "text",
    "type" "storage"."buckettype" DEFAULT 'STANDARD'::"storage"."buckettype" NOT NULL,
    "versioning_status" "text" DEFAULT 'DISABLED'::"text" NOT NULL,
    "lifecycle_configuration" "jsonb",
    "lifecycle_configuration_generation" "uuid",
    CONSTRAINT "buckets_lifecycle_configuration_pair_check" CHECK ((("lifecycle_configuration" IS NULL) = ("lifecycle_configuration_generation" IS NULL))),
    CONSTRAINT "buckets_lifecycle_configuration_shape_check" CHECK ((("lifecycle_configuration" IS NULL) OR (("jsonb_typeof"("lifecycle_configuration") = 'object'::"text") AND ("lifecycle_configuration" ? 'rules'::"text") AND
CASE
    WHEN ("jsonb_typeof"(("lifecycle_configuration" -> 'rules'::"text")) = 'array'::"text") THEN (("jsonb_array_length"(("lifecycle_configuration" -> 'rules'::"text")) >= 1) AND ("jsonb_array_length"(("lifecycle_configuration" -> 'rules'::"text")) <= 1000))
    ELSE false
END))),
    CONSTRAINT "buckets_lifecycle_configuration_standard_only_check" CHECK ((("type" = 'STANDARD'::"storage"."buckettype") OR (("lifecycle_configuration" IS NULL) AND ("lifecycle_configuration_generation" IS NULL)))),
    CONSTRAINT "buckets_versioning_dark_check" CHECK (("versioning_status" = 'DISABLED'::"text")),
    CONSTRAINT "buckets_versioning_standard_only_check" CHECK ((("type" = 'STANDARD'::"storage"."buckettype") OR ("versioning_status" = 'DISABLED'::"text"))),
    CONSTRAINT "buckets_versioning_status_check" CHECK (("versioning_status" = ANY (ARRAY['DISABLED'::"text", 'ENABLED'::"text", 'SUSPENDED'::"text"])))
);


ALTER TABLE "storage"."buckets" OWNER TO "supabase_storage_admin";


COMMENT ON COLUMN "storage"."buckets"."owner" IS 'Field is deprecated, use owner_id instead';



CREATE TABLE IF NOT EXISTS "storage"."buckets_analytics" (
    "name" "text" NOT NULL,
    "type" "storage"."buckettype" DEFAULT 'ANALYTICS'::"storage"."buckettype" NOT NULL,
    "format" "text" DEFAULT 'ICEBERG'::"text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "deleted_at" timestamp with time zone
);


ALTER TABLE "storage"."buckets_analytics" OWNER TO "supabase_storage_admin";


CREATE TABLE IF NOT EXISTS "storage"."buckets_vectors" (
    "id" "text" NOT NULL,
    "type" "storage"."buckettype" DEFAULT 'VECTOR'::"storage"."buckettype" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "storage"."buckets_vectors" OWNER TO "supabase_storage_admin";


CREATE TABLE IF NOT EXISTS "storage"."iceberg_namespaces" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "bucket_name" "text" NOT NULL,
    "name" "text" NOT NULL COLLATE "pg_catalog"."C",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "metadata" "jsonb" DEFAULT '{}'::"jsonb" NOT NULL,
    "catalog_id" "uuid" NOT NULL
);


ALTER TABLE "storage"."iceberg_namespaces" OWNER TO "supabase_storage_admin";


CREATE TABLE IF NOT EXISTS "storage"."iceberg_tables" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "namespace_id" "uuid" NOT NULL,
    "bucket_name" "text" NOT NULL,
    "name" "text" NOT NULL COLLATE "pg_catalog"."C",
    "location" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "remote_table_id" "text",
    "shard_key" "text",
    "shard_id" "text",
    "catalog_id" "uuid" NOT NULL
);


ALTER TABLE "storage"."iceberg_tables" OWNER TO "supabase_storage_admin";


CREATE TABLE IF NOT EXISTS "storage"."migrations" (
    "id" integer NOT NULL,
    "name" character varying(100) NOT NULL,
    "hash" character varying(40) NOT NULL,
    "executed_at" timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE "storage"."migrations" OWNER TO "supabase_storage_admin";


CREATE TABLE IF NOT EXISTS "storage"."objects" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "bucket_id" "text",
    "name" "text",
    "owner" "uuid",
    "created_at" timestamp with time zone DEFAULT "now"(),
    "updated_at" timestamp with time zone DEFAULT "now"(),
    "last_accessed_at" timestamp with time zone DEFAULT "now"(),
    "metadata" "jsonb",
    "path_tokens" "text"[] GENERATED ALWAYS AS ("string_to_array"("name", '/'::"text")) STORED,
    "version" "text",
    "owner_id" "text",
    "user_metadata" "jsonb",
    "archived_at" timestamp with time zone,
    "is_delete_marker" boolean DEFAULT false NOT NULL,
    "is_versioned" boolean DEFAULT false NOT NULL
);


ALTER TABLE "storage"."objects" OWNER TO "supabase_storage_admin";


COMMENT ON COLUMN "storage"."objects"."owner" IS 'Field is deprecated, use owner_id instead';



CREATE TABLE IF NOT EXISTS "storage"."s3_multipart_uploads" (
    "id" "text" NOT NULL,
    "in_progress_size" bigint DEFAULT 0 NOT NULL,
    "upload_signature" "text" NOT NULL,
    "bucket_id" "text" NOT NULL,
    "key" "text" NOT NULL COLLATE "pg_catalog"."C",
    "version" "text" NOT NULL,
    "owner_id" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "user_metadata" "jsonb",
    "metadata" "jsonb"
);


ALTER TABLE "storage"."s3_multipart_uploads" OWNER TO "supabase_storage_admin";


CREATE TABLE IF NOT EXISTS "storage"."s3_multipart_uploads_parts" (
    "id" "uuid" DEFAULT "gen_random_uuid"() NOT NULL,
    "upload_id" "text" NOT NULL,
    "size" bigint DEFAULT 0 NOT NULL,
    "part_number" integer NOT NULL,
    "bucket_id" "text" NOT NULL,
    "key" "text" NOT NULL COLLATE "pg_catalog"."C",
    "etag" "text" NOT NULL,
    "owner_id" "text",
    "version" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "storage"."s3_multipart_uploads_parts" OWNER TO "supabase_storage_admin";


CREATE TABLE IF NOT EXISTS "storage"."vector_indexes" (
    "id" "text" DEFAULT "gen_random_uuid"() NOT NULL,
    "name" "text" NOT NULL COLLATE "pg_catalog"."C",
    "bucket_id" "text" NOT NULL,
    "data_type" "text" NOT NULL,
    "dimension" integer NOT NULL,
    "distance_metric" "text" NOT NULL,
    "metadata_configuration" "jsonb",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "storage"."vector_indexes" OWNER TO "supabase_storage_admin";


ALTER TABLE ONLY "public"."analytics_events" ATTACH PARTITION "public"."analytics_events_future" DEFAULT;



ALTER TABLE ONLY "public"."analytics_events" ATTACH PARTITION "public"."analytics_events_y2025m05" FOR VALUES FROM ('2025-05-01 00:00:00+00') TO ('2025-06-01 00:00:00+00');



ALTER TABLE ONLY "public"."analytics_events" ATTACH PARTITION "public"."analytics_events_y2025m06" FOR VALUES FROM ('2025-06-01 00:00:00+00') TO ('2025-07-01 00:00:00+00');



ALTER TABLE ONLY "public"."audit_logs" ATTACH PARTITION "public"."audit_logs_future" DEFAULT;



ALTER TABLE ONLY "public"."audit_logs" ATTACH PARTITION "public"."audit_logs_y2025" FOR VALUES FROM ('2025-01-01 00:00:00+00') TO ('2026-01-01 00:00:00+00');



ALTER TABLE ONLY "public"."audit_logs" ATTACH PARTITION "public"."audit_logs_y2026" FOR VALUES FROM ('2026-01-01 00:00:00+00') TO ('2027-01-01 00:00:00+00');



ALTER TABLE ONLY "public"."exam_cheat_events" ATTACH PARTITION "public"."exam_cheat_events_future" DEFAULT;



ALTER TABLE ONLY "public"."exam_cheat_events" ATTACH PARTITION "public"."exam_cheat_events_y2025m05" FOR VALUES FROM ('2025-05-01 00:00:00+00') TO ('2025-06-01 00:00:00+00');



ALTER TABLE ONLY "public"."exam_cheat_events" ATTACH PARTITION "public"."exam_cheat_events_y2025m06" FOR VALUES FROM ('2025-06-01 00:00:00+00') TO ('2025-07-01 00:00:00+00');



ALTER TABLE ONLY "public"."messages" ATTACH PARTITION "public"."messages_future" DEFAULT;



ALTER TABLE ONLY "public"."messages" ATTACH PARTITION "public"."messages_y2025m01" FOR VALUES FROM ('2025-01-01 00:00:00+00') TO ('2025-02-01 00:00:00+00');



ALTER TABLE ONLY "public"."messages" ATTACH PARTITION "public"."messages_y2025m02" FOR VALUES FROM ('2025-02-01 00:00:00+00') TO ('2025-03-01 00:00:00+00');



ALTER TABLE ONLY "public"."messages" ATTACH PARTITION "public"."messages_y2025m03" FOR VALUES FROM ('2025-03-01 00:00:00+00') TO ('2025-04-01 00:00:00+00');



ALTER TABLE ONLY "public"."messages" ATTACH PARTITION "public"."messages_y2025m04" FOR VALUES FROM ('2025-04-01 00:00:00+00') TO ('2025-05-01 00:00:00+00');



ALTER TABLE ONLY "public"."messages" ATTACH PARTITION "public"."messages_y2025m05" FOR VALUES FROM ('2025-05-01 00:00:00+00') TO ('2025-06-01 00:00:00+00');



ALTER TABLE ONLY "public"."messages" ATTACH PARTITION "public"."messages_y2025m06" FOR VALUES FROM ('2025-06-01 00:00:00+00') TO ('2025-07-01 00:00:00+00');



ALTER TABLE ONLY "public"."messages" ATTACH PARTITION "public"."messages_y2025m07" FOR VALUES FROM ('2025-07-01 00:00:00+00') TO ('2025-08-01 00:00:00+00');



ALTER TABLE ONLY "public"."messages" ATTACH PARTITION "public"."messages_y2025m08" FOR VALUES FROM ('2025-08-01 00:00:00+00') TO ('2025-09-01 00:00:00+00');



ALTER TABLE ONLY "public"."messages" ATTACH PARTITION "public"."messages_y2025m09" FOR VALUES FROM ('2025-09-01 00:00:00+00') TO ('2025-10-01 00:00:00+00');



ALTER TABLE ONLY "public"."messages" ATTACH PARTITION "public"."messages_y2025m10" FOR VALUES FROM ('2025-10-01 00:00:00+00') TO ('2025-11-01 00:00:00+00');



ALTER TABLE ONLY "public"."messages" ATTACH PARTITION "public"."messages_y2025m11" FOR VALUES FROM ('2025-11-01 00:00:00+00') TO ('2025-12-01 00:00:00+00');



ALTER TABLE ONLY "public"."messages" ATTACH PARTITION "public"."messages_y2025m12" FOR VALUES FROM ('2025-12-01 00:00:00+00') TO ('2026-01-01 00:00:00+00');



ALTER TABLE ONLY "public"."messages" ATTACH PARTITION "public"."messages_y2026m01" FOR VALUES FROM ('2026-01-01 00:00:00+00') TO ('2026-02-01 00:00:00+00');



ALTER TABLE ONLY "public"."messages" ATTACH PARTITION "public"."messages_y2026m02" FOR VALUES FROM ('2026-02-01 00:00:00+00') TO ('2026-03-01 00:00:00+00');



ALTER TABLE ONLY "public"."messages" ATTACH PARTITION "public"."messages_y2026m03" FOR VALUES FROM ('2026-03-01 00:00:00+00') TO ('2026-04-01 00:00:00+00');



ALTER TABLE ONLY "public"."messages" ATTACH PARTITION "public"."messages_y2026m04" FOR VALUES FROM ('2026-04-01 00:00:00+00') TO ('2026-05-01 00:00:00+00');



ALTER TABLE ONLY "public"."messages" ATTACH PARTITION "public"."messages_y2026m05" FOR VALUES FROM ('2026-05-01 00:00:00+00') TO ('2026-06-01 00:00:00+00');



ALTER TABLE ONLY "public"."messages" ATTACH PARTITION "public"."messages_y2026m06" FOR VALUES FROM ('2026-06-01 00:00:00+00') TO ('2026-07-01 00:00:00+00');



ALTER TABLE ONLY "public"."notification_deliveries" ATTACH PARTITION "public"."notif_deliv_future" DEFAULT;



ALTER TABLE ONLY "public"."notification_deliveries" ATTACH PARTITION "public"."notif_deliv_y2025" FOR VALUES FROM ('2025-01-01 00:00:00+00') TO ('2026-01-01 00:00:00+00');



ALTER TABLE ONLY "public"."action_plan_items"
    ADD CONSTRAINT "action_plan_items_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."analytics_events"
    ADD CONSTRAINT "analytics_events_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."analytics_events_future"
    ADD CONSTRAINT "analytics_events_future_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."analytics_events_y2025m05"
    ADD CONSTRAINT "analytics_events_y2025m05_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."analytics_events_y2025m06"
    ADD CONSTRAINT "analytics_events_y2025m06_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."announcements"
    ADD CONSTRAINT "announcements_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."attempt_answers"
    ADD CONSTRAINT "attempt_answers_attempt_id_question_id_key" UNIQUE ("attempt_id", "question_id");



ALTER TABLE "public"."attempt_answers"
    ADD CONSTRAINT "attempt_answers_marks_nonnegative" CHECK (("marks_awarded" >= (0)::numeric)) NOT VALID;



ALTER TABLE ONLY "public"."attempt_answers"
    ADD CONSTRAINT "attempt_answers_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."attendance"
    ADD CONSTRAINT "attendance_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."attendance"
    ADD CONSTRAINT "attendance_student_id_course_id_date_key" UNIQUE ("student_id", "course_id", "date");



ALTER TABLE ONLY "public"."audit_logs"
    ADD CONSTRAINT "audit_logs_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."audit_logs_future"
    ADD CONSTRAINT "audit_logs_future_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."audit_logs_y2025"
    ADD CONSTRAINT "audit_logs_y2025_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."audit_logs_y2026"
    ADD CONSTRAINT "audit_logs_y2026_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."colleges"
    ADD CONSTRAINT "colleges_code_key" UNIQUE ("code");



ALTER TABLE ONLY "public"."colleges"
    ADD CONSTRAINT "colleges_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."conversation_members"
    ADD CONSTRAINT "conversation_members_pkey" PRIMARY KEY ("conversation_id", "user_id");



ALTER TABLE ONLY "public"."conversations"
    ADD CONSTRAINT "conversations_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."course_prerequisites"
    ADD CONSTRAINT "course_prerequisites_pkey" PRIMARY KEY ("course_id", "prerequisite_course_id");



ALTER TABLE ONLY "public"."course_sections"
    ADD CONSTRAINT "course_sections_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."course_sub_sections"
    ADD CONSTRAINT "course_sub_sections_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."courses"
    ADD CONSTRAINT "courses_code_key" UNIQUE ("code");



ALTER TABLE ONLY "public"."courses"
    ADD CONSTRAINT "courses_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."department_projects"
    ADD CONSTRAINT "department_projects_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."departments"
    ADD CONSTRAINT "departments_code_key" UNIQUE ("code");



ALTER TABLE ONLY "public"."departments"
    ADD CONSTRAINT "departments_id_college_key" UNIQUE ("id", "college_id");



ALTER TABLE ONLY "public"."departments"
    ADD CONSTRAINT "departments_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."encrypted_data"
    ADD CONSTRAINT "encrypted_data_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."encrypted_data"
    ADD CONSTRAINT "encrypted_data_target_id_target_table_context_key" UNIQUE ("target_id", "target_table", "context");



ALTER TABLE ONLY "public"."encryption_keys"
    ADD CONSTRAINT "encryption_keys_context_key" UNIQUE ("context");



ALTER TABLE ONLY "public"."encryption_keys"
    ADD CONSTRAINT "encryption_keys_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."enrollments"
    ADD CONSTRAINT "enrollments_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."enrollments"
    ADD CONSTRAINT "enrollments_student_id_course_id_semester_key" UNIQUE ("student_id", "course_id", "semester");



ALTER TABLE "public"."exam_attempts"
    ADD CONSTRAINT "exam_attempts_completion_order" CHECK ((("completed_at" IS NULL) OR ("completed_at" >= "started_at"))) NOT VALID;



ALTER TABLE ONLY "public"."exam_attempts"
    ADD CONSTRAINT "exam_attempts_exam_id_student_id_key" UNIQUE ("exam_id", "student_id");



ALTER TABLE ONLY "public"."exam_attempts"
    ADD CONSTRAINT "exam_attempts_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."exam_cheat_events"
    ADD CONSTRAINT "exam_cheat_events_pkey" PRIMARY KEY ("id", "timestamp");



ALTER TABLE ONLY "public"."exam_cheat_events_future"
    ADD CONSTRAINT "exam_cheat_events_future_pkey" PRIMARY KEY ("id", "timestamp");



ALTER TABLE ONLY "public"."exam_cheat_events_y2025m05"
    ADD CONSTRAINT "exam_cheat_events_y2025m05_pkey" PRIMARY KEY ("id", "timestamp");



ALTER TABLE ONLY "public"."exam_cheat_events_y2025m06"
    ADD CONSTRAINT "exam_cheat_events_y2025m06_pkey" PRIMARY KEY ("id", "timestamp");



ALTER TABLE "public"."exam_questions"
    ADD CONSTRAINT "exam_questions_marks_positive" CHECK (("marks" > 0)) NOT VALID;



ALTER TABLE ONLY "public"."exam_questions"
    ADD CONSTRAINT "exam_questions_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."exam_schedules"
    ADD CONSTRAINT "exam_schedules_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."exam_similarity_reports"
    ADD CONSTRAINT "exam_similarity_reports_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."forum_posts"
    ADD CONSTRAINT "forum_posts_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."forums"
    ADD CONSTRAINT "forums_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."grade_scales"
    ADD CONSTRAINT "grade_scales_college_id_letter_key" UNIQUE ("college_id", "letter");



ALTER TABLE ONLY "public"."grade_scales"
    ADD CONSTRAINT "grade_scales_pkey" PRIMARY KEY ("id");



ALTER TABLE "public"."grades"
    ADD CONSTRAINT "grades_gpa_points_range" CHECK ((("gpa_points" >= (0)::numeric) AND ("gpa_points" <= (4)::numeric))) NOT VALID;



ALTER TABLE ONLY "public"."grades"
    ADD CONSTRAINT "grades_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."grades"
    ADD CONSTRAINT "grades_student_id_course_id_semester_key" UNIQUE ("student_id", "course_id", "semester");



ALTER TABLE "public"."grades"
    ADD CONSTRAINT "grades_total_range" CHECK ((("total" >= (0)::numeric) AND ("total" <= (100)::numeric))) NOT VALID;



ALTER TABLE ONLY "public"."group_members"
    ADD CONSTRAINT "group_members_group_id_student_id_key" UNIQUE ("group_id", "student_id");



ALTER TABLE ONLY "public"."group_members"
    ADD CONSTRAINT "group_members_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."invoice_schedules"
    ADD CONSTRAINT "invoice_schedules_parent_invoice_installment_num_key" UNIQUE ("parent_invoice", "installment_num");



ALTER TABLE ONLY "public"."invoice_schedules"
    ADD CONSTRAINT "invoice_schedules_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."invoices"
    ADD CONSTRAINT "invoices_pkey" PRIMARY KEY ("id");



ALTER TABLE "public"."library_borrows"
    ADD CONSTRAINT "library_borrows_fine_nonnegative" CHECK (("fine_amount" >= (0)::numeric)) NOT VALID;



ALTER TABLE ONLY "public"."library_borrows"
    ADD CONSTRAINT "library_borrows_pkey" PRIMARY KEY ("id");



ALTER TABLE "public"."library_borrows"
    ADD CONSTRAINT "library_borrows_return_order" CHECK ((("returned_at" IS NULL) OR ("returned_at" >= "borrowed_at"))) NOT VALID;



ALTER TABLE "public"."library_items"
    ADD CONSTRAINT "library_items_copy_totals" CHECK (("available_copies" <= "total_copies")) NOT VALID;



ALTER TABLE "public"."library_items"
    ADD CONSTRAINT "library_items_counters_nonnegative" CHECK ((("view_count" >= 0) AND ("borrow_count" >= 0))) NOT VALID;



ALTER TABLE ONLY "public"."library_items"
    ADD CONSTRAINT "library_items_isbn_key" UNIQUE ("isbn");



ALTER TABLE ONLY "public"."library_items"
    ADD CONSTRAINT "library_items_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."library_reading_history"
    ADD CONSTRAINT "library_reading_history_item_id_user_id_key" UNIQUE ("item_id", "user_id");



ALTER TABLE ONLY "public"."library_reading_history"
    ADD CONSTRAINT "library_reading_history_pkey" PRIMARY KEY ("id");



ALTER TABLE "public"."library_reading_history"
    ADD CONSTRAINT "library_reading_history_progress_range" CHECK (((("progress_pct" >= (0)::numeric) AND ("progress_pct" <= (100)::numeric)) AND ("last_page" >= 1))) NOT VALID;



ALTER TABLE "public"."library_reservations"
    ADD CONSTRAINT "library_reservations_expiry_order" CHECK (("expires_at" > "reserved_at")) NOT VALID;



ALTER TABLE ONLY "public"."library_reservations"
    ADD CONSTRAINT "library_reservations_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."message_reactions"
    ADD CONSTRAINT "message_reactions_message_id_user_id_emoji_key" UNIQUE ("message_id", "user_id", "emoji");



ALTER TABLE ONLY "public"."message_reactions"
    ADD CONSTRAINT "message_reactions_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."messages"
    ADD CONSTRAINT "messages_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."messages_future"
    ADD CONSTRAINT "messages_future_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE "public"."messages"
    ADD CONSTRAINT "messages_not_self_reply" CHECK ((("reply_to_id" IS NULL) OR ("reply_to_id" <> "id"))) NOT VALID;



ALTER TABLE ONLY "public"."messages_y2025m01"
    ADD CONSTRAINT "messages_y2025m01_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."messages_y2025m02"
    ADD CONSTRAINT "messages_y2025m02_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."messages_y2025m03"
    ADD CONSTRAINT "messages_y2025m03_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."messages_y2025m04"
    ADD CONSTRAINT "messages_y2025m04_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."messages_y2025m05"
    ADD CONSTRAINT "messages_y2025m05_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."messages_y2025m06"
    ADD CONSTRAINT "messages_y2025m06_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."messages_y2025m07"
    ADD CONSTRAINT "messages_y2025m07_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."messages_y2025m08"
    ADD CONSTRAINT "messages_y2025m08_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."messages_y2025m09"
    ADD CONSTRAINT "messages_y2025m09_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."messages_y2025m10"
    ADD CONSTRAINT "messages_y2025m10_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."messages_y2025m11"
    ADD CONSTRAINT "messages_y2025m11_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."messages_y2025m12"
    ADD CONSTRAINT "messages_y2025m12_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."messages_y2026m01"
    ADD CONSTRAINT "messages_y2026m01_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."messages_y2026m02"
    ADD CONSTRAINT "messages_y2026m02_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."messages_y2026m03"
    ADD CONSTRAINT "messages_y2026m03_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."messages_y2026m04"
    ADD CONSTRAINT "messages_y2026m04_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."messages_y2026m05"
    ADD CONSTRAINT "messages_y2026m05_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."messages_y2026m06"
    ADD CONSTRAINT "messages_y2026m06_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."notification_deliveries"
    ADD CONSTRAINT "notification_deliveries_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."notif_deliv_future"
    ADD CONSTRAINT "notif_deliv_future_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."notif_deliv_y2025"
    ADD CONSTRAINT "notif_deliv_y2025_pkey" PRIMARY KEY ("id", "created_at");



ALTER TABLE ONLY "public"."notification_preferences"
    ADD CONSTRAINT "notification_preferences_pkey" PRIMARY KEY ("user_id");



ALTER TABLE ONLY "public"."notifications"
    ADD CONSTRAINT "notifications_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."office_hours"
    ADD CONSTRAINT "office_hours_pkey" PRIMARY KEY ("id");



ALTER TABLE "public"."online_exams"
    ADD CONSTRAINT "online_exams_marks_valid" CHECK ((("total_marks" > 0) AND ("duration_minutes" > 0) AND (("passing_score" >= 0) AND ("passing_score" <= "total_marks")))) NOT VALID;



ALTER TABLE ONLY "public"."online_exams"
    ADD CONSTRAINT "online_exams_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."payment_transactions"
    ADD CONSTRAINT "payment_transactions_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."payment_transactions"
    ADD CONSTRAINT "payment_transactions_transaction_ref_key" UNIQUE ("transaction_ref");



ALTER TABLE ONLY "public"."permissions"
    ADD CONSTRAINT "permissions_code_key" UNIQUE ("code");



ALTER TABLE ONLY "public"."permissions"
    ADD CONSTRAINT "permissions_pkey" PRIMARY KEY ("id");



ALTER TABLE "public"."post_comments"
    ADD CONSTRAINT "post_comments_not_self_reply" CHECK ((("parent_id" IS NULL) OR ("parent_id" <> "id"))) NOT VALID;



ALTER TABLE ONLY "public"."post_comments"
    ADD CONSTRAINT "post_comments_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."post_comments"
    ADD CONSTRAINT "post_comments_post_id_id_key" UNIQUE ("post_id", "id");



ALTER TABLE ONLY "public"."post_likes"
    ADD CONSTRAINT "post_likes_pkey" PRIMARY KEY ("post_id", "user_id");



ALTER TABLE ONLY "public"."posts"
    ADD CONSTRAINT "posts_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."professor_details"
    ADD CONSTRAINT "professor_details_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_email_key" UNIQUE ("email");



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_national_id_key" UNIQUE ("national_id");



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_student_id_key" UNIQUE ("student_id");



ALTER TABLE ONLY "public"."question_options"
    ADD CONSTRAINT "question_options_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."registration_request_courses"
    ADD CONSTRAINT "registration_request_courses_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."registration_request_courses"
    ADD CONSTRAINT "registration_request_courses_request_id_course_id_key" UNIQUE ("request_id", "course_id");



ALTER TABLE ONLY "public"."registration_requests"
    ADD CONSTRAINT "registration_requests_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."registration_requests"
    ADD CONSTRAINT "registration_requests_student_id_semester_key" UNIQUE ("student_id", "semester");



ALTER TABLE ONLY "public"."role_definitions"
    ADD CONSTRAINT "role_definitions_code_key" UNIQUE ("code");



ALTER TABLE ONLY "public"."role_definitions"
    ADD CONSTRAINT "role_definitions_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."role_permissions"
    ADD CONSTRAINT "role_permissions_pkey" PRIMARY KEY ("role_id", "permission_id");



ALTER TABLE ONLY "public"."schedules"
    ADD CONSTRAINT "schedules_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."scholarship_applications"
    ADD CONSTRAINT "scholarship_applications_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."scholarship_applications"
    ADD CONSTRAINT "scholarship_applications_scholarship_id_student_id_semester_key" UNIQUE ("scholarship_id", "student_id", "semester");



ALTER TABLE ONLY "public"."scholarships"
    ADD CONSTRAINT "scholarships_pkey" PRIMARY KEY ("id");



ALTER TABLE "public"."semester_gpa"
    ADD CONSTRAINT "semester_gpa_credits_nonnegative" CHECK ((("total_credits" >= 0) AND ("earned_credits" >= 0) AND ("cumulative_credits" >= 0) AND ("quality_points" >= (0)::numeric))) NOT VALID;



ALTER TABLE "public"."semester_gpa"
    ADD CONSTRAINT "semester_gpa_gpa_range" CHECK (((("semester_gpa" >= (0)::numeric) AND ("semester_gpa" <= (4)::numeric)) AND (("cumulative_gpa" >= (0)::numeric) AND ("cumulative_gpa" <= (4)::numeric)))) NOT VALID;



ALTER TABLE ONLY "public"."semester_gpa"
    ADD CONSTRAINT "semester_gpa_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."semester_gpa"
    ADD CONSTRAINT "semester_gpa_student_id_semester_key" UNIQUE ("student_id", "semester");



ALTER TABLE ONLY "public"."semesters"
    ADD CONSTRAINT "semesters_code_key" UNIQUE ("code");



ALTER TABLE ONLY "public"."semesters"
    ADD CONSTRAINT "semesters_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."shared_files"
    ADD CONSTRAINT "shared_files_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."student_course_registrations"
    ADD CONSTRAINT "student_course_registrations_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."student_course_registrations"
    ADD CONSTRAINT "student_course_registrations_student_id_course_id_semester_key" UNIQUE ("student_id", "course_id", "semester");



ALTER TABLE ONLY "public"."student_groups"
    ADD CONSTRAINT "student_groups_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."student_registrations"
    ADD CONSTRAINT "student_registrations_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."student_registrations"
    ADD CONSTRAINT "student_registrations_student_id_semester_key" UNIQUE ("student_id", "semester");



ALTER TABLE ONLY "public"."system_settings"
    ADD CONSTRAINT "system_settings_pkey" PRIMARY KEY ("key");



ALTER TABLE ONLY "public"."teaching_assistants"
    ADD CONSTRAINT "teaching_assistants_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."teaching_assistants"
    ADD CONSTRAINT "teaching_assistants_profile_id_professor_id_key" UNIQUE ("profile_id", "professor_id");



ALTER TABLE ONLY "public"."user_preferences"
    ADD CONSTRAINT "user_preferences_pkey" PRIMARY KEY ("user_id");



ALTER TABLE "public"."user_roles"
    ADD CONSTRAINT "user_roles_expiry_order" CHECK ((("expires_at" IS NULL) OR ("expires_at" > "granted_at"))) NOT VALID;



ALTER TABLE ONLY "public"."user_roles"
    ADD CONSTRAINT "user_roles_pkey" PRIMARY KEY ("user_id", "role_id");



ALTER TABLE ONLY "public"."user_sessions"
    ADD CONSTRAINT "user_sessions_pkey" PRIMARY KEY ("id");



ALTER TABLE "public"."virtual_class_attendance"
    ADD CONSTRAINT "virtual_class_attendance_duration_nonnegative" CHECK (("duration_mins" >= 0)) NOT VALID;



ALTER TABLE "public"."virtual_class_attendance"
    ADD CONSTRAINT "virtual_class_attendance_leave_order" CHECK ((("left_at" IS NULL) OR ("left_at" >= "joined_at"))) NOT VALID;



ALTER TABLE ONLY "public"."virtual_class_attendance"
    ADD CONSTRAINT "virtual_class_attendance_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."virtual_class_attendance"
    ADD CONSTRAINT "virtual_class_attendance_virtual_class_id_student_id_key" UNIQUE ("virtual_class_id", "student_id");



ALTER TABLE "public"."virtual_classes"
    ADD CONSTRAINT "virtual_classes_participants_nonnegative" CHECK ((("max_participants" > 0) AND ("actual_attendees" >= 0))) NOT VALID;



ALTER TABLE ONLY "public"."virtual_classes"
    ADD CONSTRAINT "virtual_classes_pkey" PRIMARY KEY ("id");



ALTER TABLE "public"."virtual_classes"
    ADD CONSTRAINT "virtual_classes_time_order" CHECK ((("actual_end_at" IS NULL) OR ("actual_end_at" >= "actual_start_at"))) NOT VALID;



ALTER TABLE ONLY "storage"."buckets_analytics"
    ADD CONSTRAINT "buckets_analytics_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "storage"."buckets"
    ADD CONSTRAINT "buckets_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "storage"."buckets_vectors"
    ADD CONSTRAINT "buckets_vectors_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "storage"."iceberg_namespaces"
    ADD CONSTRAINT "iceberg_namespaces_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "storage"."iceberg_tables"
    ADD CONSTRAINT "iceberg_tables_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "storage"."migrations"
    ADD CONSTRAINT "migrations_name_key" UNIQUE ("name");



ALTER TABLE ONLY "storage"."migrations"
    ADD CONSTRAINT "migrations_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "storage"."objects"
    ADD CONSTRAINT "objects_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "storage"."s3_multipart_uploads_parts"
    ADD CONSTRAINT "s3_multipart_uploads_parts_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "storage"."s3_multipart_uploads"
    ADD CONSTRAINT "s3_multipart_uploads_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "storage"."vector_indexes"
    ADD CONSTRAINT "vector_indexes_pkey" PRIMARY KEY ("id");



CREATE INDEX "idx_analytics_name" ON ONLY "public"."analytics_events" USING "btree" ("event_name");



CREATE INDEX "analytics_events_future_event_name_idx" ON "public"."analytics_events_future" USING "btree" ("event_name");



CREATE INDEX "idx_analytics_user" ON ONLY "public"."analytics_events" USING "btree" ("user_id");



CREATE INDEX "analytics_events_future_user_id_idx" ON "public"."analytics_events_future" USING "btree" ("user_id");



CREATE INDEX "analytics_events_y2025m05_event_name_idx" ON "public"."analytics_events_y2025m05" USING "btree" ("event_name");



CREATE INDEX "analytics_events_y2025m05_user_id_idx" ON "public"."analytics_events_y2025m05" USING "btree" ("user_id");



CREATE INDEX "analytics_events_y2025m06_event_name_idx" ON "public"."analytics_events_y2025m06" USING "btree" ("event_name");



CREATE INDEX "analytics_events_y2025m06_user_id_idx" ON "public"."analytics_events_y2025m06" USING "btree" ("user_id");



CREATE INDEX "idx_audit_action" ON ONLY "public"."audit_logs" USING "btree" ("action");



CREATE INDEX "audit_logs_future_action_idx" ON "public"."audit_logs_future" USING "btree" ("action");



CREATE INDEX "idx_audit_performed_by" ON ONLY "public"."audit_logs" USING "btree" ("performed_by");



CREATE INDEX "audit_logs_future_performed_by_idx" ON "public"."audit_logs_future" USING "btree" ("performed_by");



CREATE INDEX "idx_audit_target_user" ON ONLY "public"."audit_logs" USING "btree" ("target_user");



CREATE INDEX "audit_logs_future_target_user_idx" ON "public"."audit_logs_future" USING "btree" ("target_user");



CREATE INDEX "audit_logs_y2025_action_idx" ON "public"."audit_logs_y2025" USING "btree" ("action");



CREATE INDEX "audit_logs_y2025_performed_by_idx" ON "public"."audit_logs_y2025" USING "btree" ("performed_by");



CREATE INDEX "audit_logs_y2025_target_user_idx" ON "public"."audit_logs_y2025" USING "btree" ("target_user");



CREATE INDEX "audit_logs_y2026_action_idx" ON "public"."audit_logs_y2026" USING "btree" ("action");



CREATE INDEX "audit_logs_y2026_performed_by_idx" ON "public"."audit_logs_y2026" USING "btree" ("performed_by");



CREATE INDEX "audit_logs_y2026_target_user_idx" ON "public"."audit_logs_y2026" USING "btree" ("target_user");



CREATE INDEX "idx_cheat_events_attempt" ON ONLY "public"."exam_cheat_events" USING "btree" ("attempt_id");



CREATE INDEX "exam_cheat_events_future_attempt_id_idx" ON "public"."exam_cheat_events_future" USING "btree" ("attempt_id");



CREATE INDEX "exam_cheat_events_y2025m05_attempt_id_idx" ON "public"."exam_cheat_events_y2025m05" USING "btree" ("attempt_id");



CREATE INDEX "exam_cheat_events_y2025m06_attempt_id_idx" ON "public"."exam_cheat_events_y2025m06" USING "btree" ("attempt_id");



CREATE INDEX "idx_action_plan_student" ON "public"."action_plan_items" USING "btree" ("student_id");



CREATE INDEX "idx_announcements_active" ON "public"."announcements" USING "btree" ("published_at") WHERE ("deleted_at" IS NULL);



CREATE INDEX "idx_announcements_college" ON "public"."announcements" USING "btree" ("college_id");



CREATE INDEX "idx_announcements_course" ON "public"."announcements" USING "btree" ("course_id");



CREATE INDEX "idx_announcements_department_scope" ON "public"."announcements" USING "btree" ("department_id") WHERE ("deleted_at" IS NULL);



CREATE INDEX "idx_announcements_priority" ON "public"."announcements" USING "btree" ("priority");



CREATE INDEX "idx_attendance_course" ON "public"."attendance" USING "btree" ("course_id");



CREATE INDEX "idx_attendance_date" ON "public"."attendance" USING "btree" ("date");



CREATE INDEX "idx_attendance_student" ON "public"."attendance" USING "btree" ("student_id");



CREATE INDEX "idx_colleges_active" ON "public"."colleges" USING "btree" ("is_active") WHERE ("is_active" = true);



CREATE INDEX "idx_conversation_members_user" ON "public"."conversation_members" USING "btree" ("user_id");



CREATE INDEX "idx_conversation_members_user_conversation" ON "public"."conversation_members" USING "btree" ("user_id", "conversation_id");



CREATE INDEX "idx_course_prerequisites_prerequisite" ON "public"."course_prerequisites" USING "btree" ("prerequisite_course_id");



CREATE INDEX "idx_courses_active" ON "public"."courses" USING "btree" ("is_active") WHERE ("is_active" = true);



CREATE INDEX "idx_courses_department" ON "public"."courses" USING "btree" ("department_id");



CREATE INDEX "idx_courses_professor" ON "public"."courses" USING "btree" ("professor_id");



CREATE INDEX "idx_courses_semester" ON "public"."courses" USING "btree" ("semester_id");



CREATE INDEX "idx_department_projects_department" ON "public"."department_projects" USING "btree" ("department_id");



CREATE INDEX "idx_departments_active" ON "public"."departments" USING "btree" ("is_active") WHERE ("is_active" = true);



CREATE INDEX "idx_departments_college" ON "public"."departments" USING "btree" ("college_id");



CREATE INDEX "idx_enrollments_course" ON "public"."enrollments" USING "btree" ("course_id");



CREATE INDEX "idx_enrollments_semester" ON "public"."enrollments" USING "btree" ("semester_id");



CREATE INDEX "idx_enrollments_status" ON "public"."enrollments" USING "btree" ("status");



CREATE INDEX "idx_enrollments_student" ON "public"."enrollments" USING "btree" ("student_id");



CREATE INDEX "idx_enrollments_student_sem" ON "public"."enrollments" USING "btree" ("student_id", "semester_id");



CREATE INDEX "idx_exam_attempts_exam" ON "public"."exam_attempts" USING "btree" ("exam_id");



CREATE INDEX "idx_exam_attempts_student" ON "public"."exam_attempts" USING "btree" ("student_id");



CREATE INDEX "idx_exam_questions_exam" ON "public"."exam_questions" USING "btree" ("exam_id");



CREATE INDEX "idx_exam_schedules_course_date" ON "public"."exam_schedules" USING "btree" ("course_id", "exam_date");



CREATE INDEX "idx_forum_posts_author" ON "public"."forum_posts" USING "btree" ("author_id");



CREATE INDEX "idx_forum_posts_forum" ON "public"."forum_posts" USING "btree" ("forum_id");



CREATE INDEX "idx_grades_course" ON "public"."grades" USING "btree" ("course_id");



CREATE INDEX "idx_grades_published" ON "public"."grades" USING "btree" ("is_published");



CREATE INDEX "idx_grades_semester" ON "public"."grades" USING "btree" ("semester_id");



CREATE INDEX "idx_grades_student" ON "public"."grades" USING "btree" ("student_id");



CREATE INDEX "idx_grades_student_sem_pub" ON "public"."grades" USING "btree" ("student_id", "semester_id", "is_published");



CREATE INDEX "idx_group_members_student_group" ON "public"."group_members" USING "btree" ("student_id", "group_id");



CREATE INDEX "idx_invoices_semester" ON "public"."invoices" USING "btree" ("semester_id");



CREATE INDEX "idx_invoices_status" ON "public"."invoices" USING "btree" ("status");



CREATE INDEX "idx_invoices_student" ON "public"."invoices" USING "btree" ("student_id");



CREATE INDEX "idx_lib_borrows_item" ON "public"."library_borrows" USING "btree" ("item_id");



CREATE INDEX "idx_lib_borrows_status" ON "public"."library_borrows" USING "btree" ("status");



CREATE INDEX "idx_lib_borrows_user" ON "public"."library_borrows" USING "btree" ("user_id");



CREATE INDEX "idx_lib_history_user" ON "public"."library_reading_history" USING "btree" ("user_id");



CREATE INDEX "idx_lib_items_category" ON "public"."library_items" USING "btree" ("category");



CREATE INDEX "idx_lib_items_type" ON "public"."library_items" USING "btree" ("item_type");



CREATE INDEX "idx_lib_resv_user" ON "public"."library_reservations" USING "btree" ("user_id");



CREATE INDEX "idx_library_reservations_item" ON "public"."library_reservations" USING "btree" ("item_id");



CREATE INDEX "idx_message_reactions_message" ON "public"."message_reactions" USING "btree" ("message_id");



CREATE INDEX "idx_messages_conversation_time" ON ONLY "public"."messages" USING "btree" ("conversation_id", "created_at" DESC);



CREATE INDEX "idx_messages_sender" ON ONLY "public"."messages" USING "btree" ("sender_id");



CREATE INDEX "idx_notifications_created_at" ON "public"."notifications" USING "btree" ("created_at" DESC);



CREATE INDEX "idx_notifications_user" ON "public"."notifications" USING "btree" ("user_id", "is_read");



CREATE INDEX "idx_notifications_user_page" ON "public"."notifications" USING "btree" ("user_id", "created_at" DESC, "id" DESC);



CREATE INDEX "idx_office_hours_professor" ON "public"."office_hours" USING "btree" ("professor_id");



CREATE INDEX "idx_online_exams_course" ON "public"."online_exams" USING "btree" ("course_id");



CREATE INDEX "idx_online_exams_semester" ON "public"."online_exams" USING "btree" ("semester_id");



CREATE INDEX "idx_online_exams_status" ON "public"."online_exams" USING "btree" ("status");



CREATE INDEX "idx_payment_tx_invoice" ON "public"."payment_transactions" USING "btree" ("invoice_id");



CREATE INDEX "idx_payment_tx_status" ON "public"."payment_transactions" USING "btree" ("status");



CREATE INDEX "idx_payment_tx_student" ON "public"."payment_transactions" USING "btree" ("student_id");



CREATE INDEX "idx_post_comments_parent" ON "public"."post_comments" USING "btree" ("post_id", "parent_id");



CREATE INDEX "idx_post_comments_parent_id" ON "public"."post_comments" USING "btree" ("parent_id");



CREATE INDEX "idx_post_comments_post" ON "public"."post_comments" USING "btree" ("post_id");



CREATE INDEX "idx_post_likes_user" ON "public"."post_likes" USING "btree" ("user_id", "post_id");



CREATE INDEX "idx_posts_author_id" ON "public"."posts" USING "btree" ("author_id");



CREATE INDEX "idx_posts_college_id" ON "public"."posts" USING "btree" ("college_id");



CREATE INDEX "idx_posts_created_at" ON "public"."posts" USING "btree" ("created_at" DESC);



CREATE INDEX "idx_posts_department_id" ON "public"."posts" USING "btree" ("department_id");



CREATE INDEX "idx_posts_scope_page" ON "public"."posts" USING "btree" ("college_id", "department_id", "created_at" DESC, "id" DESC) WHERE ("deleted_at" IS NULL);



CREATE INDEX "idx_posts_type" ON "public"."posts" USING "btree" ("type");



CREATE INDEX "idx_profiles_active" ON "public"."profiles" USING "btree" ("is_active") WHERE ("deleted_at" IS NULL);



CREATE INDEX "idx_profiles_advisor" ON "public"."profiles" USING "btree" ("advisor_id");



CREATE INDEX "idx_profiles_college" ON "public"."profiles" USING "btree" ("college_id");



CREATE INDEX "idx_profiles_department" ON "public"."profiles" USING "btree" ("department_id");



CREATE INDEX "idx_profiles_roles" ON "public"."profiles" USING "gin" ("roles");



CREATE INDEX "idx_question_options_q" ON "public"."question_options" USING "btree" ("question_id");



CREATE INDEX "idx_reg_requests_advisor" ON "public"."registration_requests" USING "btree" ("advisor_id");



CREATE INDEX "idx_reg_requests_semester" ON "public"."registration_requests" USING "btree" ("semester_id");



CREATE INDEX "idx_reg_requests_status" ON "public"."registration_requests" USING "btree" ("status");



CREATE INDEX "idx_reg_requests_student" ON "public"."registration_requests" USING "btree" ("student_id");



CREATE INDEX "idx_registration_request_courses_course_request" ON "public"."registration_request_courses" USING "btree" ("course_id", "request_id");



CREATE INDEX "idx_registration_requests_advisor_page" ON "public"."registration_requests" USING "btree" ("advisor_id", "status", "submitted_at" DESC, "id" DESC);



CREATE INDEX "idx_role_permissions_permission" ON "public"."role_permissions" USING "btree" ("permission_id");



CREATE INDEX "idx_role_perms_role" ON "public"."role_permissions" USING "btree" ("role_id");



CREATE INDEX "idx_schedules_course" ON "public"."schedules" USING "btree" ("course_id");



CREATE INDEX "idx_schedules_day" ON "public"."schedules" USING "btree" ("day");



CREATE INDEX "idx_schedules_semester" ON "public"."schedules" USING "btree" ("semester_id");



CREATE INDEX "idx_scholarship_app_status" ON "public"."scholarship_applications" USING "btree" ("status");



CREATE INDEX "idx_scholarship_app_student" ON "public"."scholarship_applications" USING "btree" ("student_id");



CREATE INDEX "idx_sections_course" ON "public"."course_sections" USING "btree" ("course_id");



CREATE INDEX "idx_sem_gpa_semester" ON "public"."semester_gpa" USING "btree" ("semester_id");



CREATE INDEX "idx_sem_gpa_student" ON "public"."semester_gpa" USING "btree" ("student_id");



CREATE INDEX "idx_semesters_current" ON "public"."semesters" USING "btree" ("is_current") WHERE ("is_current" = true);



CREATE INDEX "idx_semesters_year" ON "public"."semesters" USING "btree" ("academic_year");



CREATE INDEX "idx_sessions_user_active" ON "public"."user_sessions" USING "btree" ("user_id", "is_active");



CREATE INDEX "idx_shared_files_course" ON "public"."shared_files" USING "btree" ("course_id");



CREATE INDEX "idx_shared_files_uploader" ON "public"."shared_files" USING "btree" ("uploader_id");



CREATE INDEX "idx_similarity_exam" ON "public"."exam_similarity_reports" USING "btree" ("exam_id");



CREATE INDEX "idx_student_course_regs_course_student" ON "public"."student_course_registrations" USING "btree" ("course_id", "student_id");



CREATE INDEX "idx_sub_sections_section" ON "public"."course_sub_sections" USING "btree" ("section_id");



CREATE INDEX "idx_teaching_assistants_course_active" ON "public"."teaching_assistants" USING "btree" ("course_id", "profile_id") WHERE "is_active";



CREATE INDEX "idx_teaching_assistants_profile_active" ON "public"."teaching_assistants" USING "btree" ("profile_id", "course_id") WHERE "is_active";



CREATE INDEX "idx_user_roles_role" ON "public"."user_roles" USING "btree" ("role_id");



CREATE INDEX "idx_user_roles_user" ON "public"."user_roles" USING "btree" ("user_id");



CREATE INDEX "idx_vclass_att_student" ON "public"."virtual_class_attendance" USING "btree" ("student_id");



CREATE INDEX "idx_vclass_course_sched" ON "public"."virtual_classes" USING "btree" ("course_id", "scheduled_at");



CREATE INDEX "idx_vclass_semester" ON "public"."virtual_classes" USING "btree" ("semester_id");



CREATE INDEX "idx_vclass_status" ON "public"."virtual_classes" USING "btree" ("status");



CREATE INDEX "messages_future_conversation_id_created_at_idx" ON "public"."messages_future" USING "btree" ("conversation_id", "created_at" DESC);



CREATE INDEX "messages_future_sender_id_idx" ON "public"."messages_future" USING "btree" ("sender_id");



CREATE INDEX "messages_y2025m01_conversation_id_created_at_idx" ON "public"."messages_y2025m01" USING "btree" ("conversation_id", "created_at" DESC);



CREATE INDEX "messages_y2025m01_sender_id_idx" ON "public"."messages_y2025m01" USING "btree" ("sender_id");



CREATE INDEX "messages_y2025m02_conversation_id_created_at_idx" ON "public"."messages_y2025m02" USING "btree" ("conversation_id", "created_at" DESC);



CREATE INDEX "messages_y2025m02_sender_id_idx" ON "public"."messages_y2025m02" USING "btree" ("sender_id");



CREATE INDEX "messages_y2025m03_conversation_id_created_at_idx" ON "public"."messages_y2025m03" USING "btree" ("conversation_id", "created_at" DESC);



CREATE INDEX "messages_y2025m03_sender_id_idx" ON "public"."messages_y2025m03" USING "btree" ("sender_id");



CREATE INDEX "messages_y2025m04_conversation_id_created_at_idx" ON "public"."messages_y2025m04" USING "btree" ("conversation_id", "created_at" DESC);



CREATE INDEX "messages_y2025m04_sender_id_idx" ON "public"."messages_y2025m04" USING "btree" ("sender_id");



CREATE INDEX "messages_y2025m05_conversation_id_created_at_idx" ON "public"."messages_y2025m05" USING "btree" ("conversation_id", "created_at" DESC);



CREATE INDEX "messages_y2025m05_sender_id_idx" ON "public"."messages_y2025m05" USING "btree" ("sender_id");



CREATE INDEX "messages_y2025m06_conversation_id_created_at_idx" ON "public"."messages_y2025m06" USING "btree" ("conversation_id", "created_at" DESC);



CREATE INDEX "messages_y2025m06_sender_id_idx" ON "public"."messages_y2025m06" USING "btree" ("sender_id");



CREATE INDEX "messages_y2025m07_conversation_id_created_at_idx" ON "public"."messages_y2025m07" USING "btree" ("conversation_id", "created_at" DESC);



CREATE INDEX "messages_y2025m07_sender_id_idx" ON "public"."messages_y2025m07" USING "btree" ("sender_id");



CREATE INDEX "messages_y2025m08_conversation_id_created_at_idx" ON "public"."messages_y2025m08" USING "btree" ("conversation_id", "created_at" DESC);



CREATE INDEX "messages_y2025m08_sender_id_idx" ON "public"."messages_y2025m08" USING "btree" ("sender_id");



CREATE INDEX "messages_y2025m09_conversation_id_created_at_idx" ON "public"."messages_y2025m09" USING "btree" ("conversation_id", "created_at" DESC);



CREATE INDEX "messages_y2025m09_sender_id_idx" ON "public"."messages_y2025m09" USING "btree" ("sender_id");



CREATE INDEX "messages_y2025m10_conversation_id_created_at_idx" ON "public"."messages_y2025m10" USING "btree" ("conversation_id", "created_at" DESC);



CREATE INDEX "messages_y2025m10_sender_id_idx" ON "public"."messages_y2025m10" USING "btree" ("sender_id");



CREATE INDEX "messages_y2025m11_conversation_id_created_at_idx" ON "public"."messages_y2025m11" USING "btree" ("conversation_id", "created_at" DESC);



CREATE INDEX "messages_y2025m11_sender_id_idx" ON "public"."messages_y2025m11" USING "btree" ("sender_id");



CREATE INDEX "messages_y2025m12_conversation_id_created_at_idx" ON "public"."messages_y2025m12" USING "btree" ("conversation_id", "created_at" DESC);



CREATE INDEX "messages_y2025m12_sender_id_idx" ON "public"."messages_y2025m12" USING "btree" ("sender_id");



CREATE INDEX "messages_y2026m01_conversation_id_created_at_idx" ON "public"."messages_y2026m01" USING "btree" ("conversation_id", "created_at" DESC);



CREATE INDEX "messages_y2026m01_sender_id_idx" ON "public"."messages_y2026m01" USING "btree" ("sender_id");



CREATE INDEX "messages_y2026m02_conversation_id_created_at_idx" ON "public"."messages_y2026m02" USING "btree" ("conversation_id", "created_at" DESC);



CREATE INDEX "messages_y2026m02_sender_id_idx" ON "public"."messages_y2026m02" USING "btree" ("sender_id");



CREATE INDEX "messages_y2026m03_conversation_id_created_at_idx" ON "public"."messages_y2026m03" USING "btree" ("conversation_id", "created_at" DESC);



CREATE INDEX "messages_y2026m03_sender_id_idx" ON "public"."messages_y2026m03" USING "btree" ("sender_id");



CREATE INDEX "messages_y2026m04_conversation_id_created_at_idx" ON "public"."messages_y2026m04" USING "btree" ("conversation_id", "created_at" DESC);



CREATE INDEX "messages_y2026m04_sender_id_idx" ON "public"."messages_y2026m04" USING "btree" ("sender_id");



CREATE INDEX "messages_y2026m05_conversation_id_created_at_idx" ON "public"."messages_y2026m05" USING "btree" ("conversation_id", "created_at" DESC);



CREATE INDEX "messages_y2026m05_sender_id_idx" ON "public"."messages_y2026m05" USING "btree" ("sender_id");



CREATE INDEX "messages_y2026m06_conversation_id_created_at_idx" ON "public"."messages_y2026m06" USING "btree" ("conversation_id", "created_at" DESC);



CREATE INDEX "messages_y2026m06_sender_id_idx" ON "public"."messages_y2026m06" USING "btree" ("sender_id");



CREATE UNIQUE INDEX "bname" ON "storage"."buckets" USING "btree" ("name");



CREATE UNIQUE INDEX "buckets_analytics_unique_name_idx" ON "storage"."buckets_analytics" USING "btree" ("name") WHERE ("deleted_at" IS NULL);



CREATE UNIQUE INDEX "idx_iceberg_namespaces_bucket_id" ON "storage"."iceberg_namespaces" USING "btree" ("catalog_id", "name");



CREATE UNIQUE INDEX "idx_iceberg_tables_location" ON "storage"."iceberg_tables" USING "btree" ("location");



CREATE UNIQUE INDEX "idx_iceberg_tables_namespace_id" ON "storage"."iceberg_tables" USING "btree" ("catalog_id", "namespace_id", "name");



CREATE INDEX "idx_multipart_uploads_list" ON "storage"."s3_multipart_uploads" USING "btree" ("bucket_id", "key", "created_at");



CREATE INDEX "idx_objects_bucket_id_name" ON "storage"."objects" USING "btree" ("bucket_id", "name" COLLATE "C");



CREATE INDEX "idx_objects_bucket_id_name_lower" ON "storage"."objects" USING "btree" ("bucket_id", "lower"("name") COLLATE "C");



CREATE UNIQUE INDEX "idx_objects_current_version" ON "storage"."objects" USING "btree" ("bucket_id", "name" COLLATE "C") WHERE ("archived_at" IS NULL);



CREATE INDEX "idx_objects_delete_markers" ON "storage"."objects" USING "btree" ("bucket_id", "name" COLLATE "C") WHERE "is_delete_marker";



CREATE UNIQUE INDEX "idx_objects_null_version" ON "storage"."objects" USING "btree" ("bucket_id", "name" COLLATE "C") WHERE (NOT "is_versioned");



CREATE INDEX "name_prefix_search" ON "storage"."objects" USING "btree" ("name" "text_pattern_ops");



CREATE UNIQUE INDEX "objects_bucket_id_name_version_key" ON "storage"."objects" USING "btree" ("bucket_id", "name" COLLATE "C", "version") NULLS NOT DISTINCT;



CREATE UNIQUE INDEX "vector_indexes_name_bucket_id_idx" ON "storage"."vector_indexes" USING "btree" ("name", "bucket_id");



ALTER INDEX "public"."idx_analytics_name" ATTACH PARTITION "public"."analytics_events_future_event_name_idx";



ALTER INDEX "public"."analytics_events_pkey" ATTACH PARTITION "public"."analytics_events_future_pkey";



ALTER INDEX "public"."idx_analytics_user" ATTACH PARTITION "public"."analytics_events_future_user_id_idx";



ALTER INDEX "public"."idx_analytics_name" ATTACH PARTITION "public"."analytics_events_y2025m05_event_name_idx";



ALTER INDEX "public"."analytics_events_pkey" ATTACH PARTITION "public"."analytics_events_y2025m05_pkey";



ALTER INDEX "public"."idx_analytics_user" ATTACH PARTITION "public"."analytics_events_y2025m05_user_id_idx";



ALTER INDEX "public"."idx_analytics_name" ATTACH PARTITION "public"."analytics_events_y2025m06_event_name_idx";



ALTER INDEX "public"."analytics_events_pkey" ATTACH PARTITION "public"."analytics_events_y2025m06_pkey";



ALTER INDEX "public"."idx_analytics_user" ATTACH PARTITION "public"."analytics_events_y2025m06_user_id_idx";



ALTER INDEX "public"."idx_audit_action" ATTACH PARTITION "public"."audit_logs_future_action_idx";



ALTER INDEX "public"."idx_audit_performed_by" ATTACH PARTITION "public"."audit_logs_future_performed_by_idx";



ALTER INDEX "public"."audit_logs_pkey" ATTACH PARTITION "public"."audit_logs_future_pkey";



ALTER INDEX "public"."idx_audit_target_user" ATTACH PARTITION "public"."audit_logs_future_target_user_idx";



ALTER INDEX "public"."idx_audit_action" ATTACH PARTITION "public"."audit_logs_y2025_action_idx";



ALTER INDEX "public"."idx_audit_performed_by" ATTACH PARTITION "public"."audit_logs_y2025_performed_by_idx";



ALTER INDEX "public"."audit_logs_pkey" ATTACH PARTITION "public"."audit_logs_y2025_pkey";



ALTER INDEX "public"."idx_audit_target_user" ATTACH PARTITION "public"."audit_logs_y2025_target_user_idx";



ALTER INDEX "public"."idx_audit_action" ATTACH PARTITION "public"."audit_logs_y2026_action_idx";



ALTER INDEX "public"."idx_audit_performed_by" ATTACH PARTITION "public"."audit_logs_y2026_performed_by_idx";



ALTER INDEX "public"."audit_logs_pkey" ATTACH PARTITION "public"."audit_logs_y2026_pkey";



ALTER INDEX "public"."idx_audit_target_user" ATTACH PARTITION "public"."audit_logs_y2026_target_user_idx";



ALTER INDEX "public"."idx_cheat_events_attempt" ATTACH PARTITION "public"."exam_cheat_events_future_attempt_id_idx";



ALTER INDEX "public"."exam_cheat_events_pkey" ATTACH PARTITION "public"."exam_cheat_events_future_pkey";



ALTER INDEX "public"."idx_cheat_events_attempt" ATTACH PARTITION "public"."exam_cheat_events_y2025m05_attempt_id_idx";



ALTER INDEX "public"."exam_cheat_events_pkey" ATTACH PARTITION "public"."exam_cheat_events_y2025m05_pkey";



ALTER INDEX "public"."idx_cheat_events_attempt" ATTACH PARTITION "public"."exam_cheat_events_y2025m06_attempt_id_idx";



ALTER INDEX "public"."exam_cheat_events_pkey" ATTACH PARTITION "public"."exam_cheat_events_y2025m06_pkey";



ALTER INDEX "public"."idx_messages_conversation_time" ATTACH PARTITION "public"."messages_future_conversation_id_created_at_idx";



ALTER INDEX "public"."messages_pkey" ATTACH PARTITION "public"."messages_future_pkey";



ALTER INDEX "public"."idx_messages_sender" ATTACH PARTITION "public"."messages_future_sender_id_idx";



ALTER INDEX "public"."idx_messages_conversation_time" ATTACH PARTITION "public"."messages_y2025m01_conversation_id_created_at_idx";



ALTER INDEX "public"."messages_pkey" ATTACH PARTITION "public"."messages_y2025m01_pkey";



ALTER INDEX "public"."idx_messages_sender" ATTACH PARTITION "public"."messages_y2025m01_sender_id_idx";



ALTER INDEX "public"."idx_messages_conversation_time" ATTACH PARTITION "public"."messages_y2025m02_conversation_id_created_at_idx";



ALTER INDEX "public"."messages_pkey" ATTACH PARTITION "public"."messages_y2025m02_pkey";



ALTER INDEX "public"."idx_messages_sender" ATTACH PARTITION "public"."messages_y2025m02_sender_id_idx";



ALTER INDEX "public"."idx_messages_conversation_time" ATTACH PARTITION "public"."messages_y2025m03_conversation_id_created_at_idx";



ALTER INDEX "public"."messages_pkey" ATTACH PARTITION "public"."messages_y2025m03_pkey";



ALTER INDEX "public"."idx_messages_sender" ATTACH PARTITION "public"."messages_y2025m03_sender_id_idx";



ALTER INDEX "public"."idx_messages_conversation_time" ATTACH PARTITION "public"."messages_y2025m04_conversation_id_created_at_idx";



ALTER INDEX "public"."messages_pkey" ATTACH PARTITION "public"."messages_y2025m04_pkey";



ALTER INDEX "public"."idx_messages_sender" ATTACH PARTITION "public"."messages_y2025m04_sender_id_idx";



ALTER INDEX "public"."idx_messages_conversation_time" ATTACH PARTITION "public"."messages_y2025m05_conversation_id_created_at_idx";



ALTER INDEX "public"."messages_pkey" ATTACH PARTITION "public"."messages_y2025m05_pkey";



ALTER INDEX "public"."idx_messages_sender" ATTACH PARTITION "public"."messages_y2025m05_sender_id_idx";



ALTER INDEX "public"."idx_messages_conversation_time" ATTACH PARTITION "public"."messages_y2025m06_conversation_id_created_at_idx";



ALTER INDEX "public"."messages_pkey" ATTACH PARTITION "public"."messages_y2025m06_pkey";



ALTER INDEX "public"."idx_messages_sender" ATTACH PARTITION "public"."messages_y2025m06_sender_id_idx";



ALTER INDEX "public"."idx_messages_conversation_time" ATTACH PARTITION "public"."messages_y2025m07_conversation_id_created_at_idx";



ALTER INDEX "public"."messages_pkey" ATTACH PARTITION "public"."messages_y2025m07_pkey";



ALTER INDEX "public"."idx_messages_sender" ATTACH PARTITION "public"."messages_y2025m07_sender_id_idx";



ALTER INDEX "public"."idx_messages_conversation_time" ATTACH PARTITION "public"."messages_y2025m08_conversation_id_created_at_idx";



ALTER INDEX "public"."messages_pkey" ATTACH PARTITION "public"."messages_y2025m08_pkey";



ALTER INDEX "public"."idx_messages_sender" ATTACH PARTITION "public"."messages_y2025m08_sender_id_idx";



ALTER INDEX "public"."idx_messages_conversation_time" ATTACH PARTITION "public"."messages_y2025m09_conversation_id_created_at_idx";



ALTER INDEX "public"."messages_pkey" ATTACH PARTITION "public"."messages_y2025m09_pkey";



ALTER INDEX "public"."idx_messages_sender" ATTACH PARTITION "public"."messages_y2025m09_sender_id_idx";



ALTER INDEX "public"."idx_messages_conversation_time" ATTACH PARTITION "public"."messages_y2025m10_conversation_id_created_at_idx";



ALTER INDEX "public"."messages_pkey" ATTACH PARTITION "public"."messages_y2025m10_pkey";



ALTER INDEX "public"."idx_messages_sender" ATTACH PARTITION "public"."messages_y2025m10_sender_id_idx";



ALTER INDEX "public"."idx_messages_conversation_time" ATTACH PARTITION "public"."messages_y2025m11_conversation_id_created_at_idx";



ALTER INDEX "public"."messages_pkey" ATTACH PARTITION "public"."messages_y2025m11_pkey";



ALTER INDEX "public"."idx_messages_sender" ATTACH PARTITION "public"."messages_y2025m11_sender_id_idx";



ALTER INDEX "public"."idx_messages_conversation_time" ATTACH PARTITION "public"."messages_y2025m12_conversation_id_created_at_idx";



ALTER INDEX "public"."messages_pkey" ATTACH PARTITION "public"."messages_y2025m12_pkey";



ALTER INDEX "public"."idx_messages_sender" ATTACH PARTITION "public"."messages_y2025m12_sender_id_idx";



ALTER INDEX "public"."idx_messages_conversation_time" ATTACH PARTITION "public"."messages_y2026m01_conversation_id_created_at_idx";



ALTER INDEX "public"."messages_pkey" ATTACH PARTITION "public"."messages_y2026m01_pkey";



ALTER INDEX "public"."idx_messages_sender" ATTACH PARTITION "public"."messages_y2026m01_sender_id_idx";



ALTER INDEX "public"."idx_messages_conversation_time" ATTACH PARTITION "public"."messages_y2026m02_conversation_id_created_at_idx";



ALTER INDEX "public"."messages_pkey" ATTACH PARTITION "public"."messages_y2026m02_pkey";



ALTER INDEX "public"."idx_messages_sender" ATTACH PARTITION "public"."messages_y2026m02_sender_id_idx";



ALTER INDEX "public"."idx_messages_conversation_time" ATTACH PARTITION "public"."messages_y2026m03_conversation_id_created_at_idx";



ALTER INDEX "public"."messages_pkey" ATTACH PARTITION "public"."messages_y2026m03_pkey";



ALTER INDEX "public"."idx_messages_sender" ATTACH PARTITION "public"."messages_y2026m03_sender_id_idx";



ALTER INDEX "public"."idx_messages_conversation_time" ATTACH PARTITION "public"."messages_y2026m04_conversation_id_created_at_idx";



ALTER INDEX "public"."messages_pkey" ATTACH PARTITION "public"."messages_y2026m04_pkey";



ALTER INDEX "public"."idx_messages_sender" ATTACH PARTITION "public"."messages_y2026m04_sender_id_idx";



ALTER INDEX "public"."idx_messages_conversation_time" ATTACH PARTITION "public"."messages_y2026m05_conversation_id_created_at_idx";



ALTER INDEX "public"."messages_pkey" ATTACH PARTITION "public"."messages_y2026m05_pkey";



ALTER INDEX "public"."idx_messages_sender" ATTACH PARTITION "public"."messages_y2026m05_sender_id_idx";



ALTER INDEX "public"."idx_messages_conversation_time" ATTACH PARTITION "public"."messages_y2026m06_conversation_id_created_at_idx";



ALTER INDEX "public"."messages_pkey" ATTACH PARTITION "public"."messages_y2026m06_pkey";



ALTER INDEX "public"."idx_messages_sender" ATTACH PARTITION "public"."messages_y2026m06_sender_id_idx";



ALTER INDEX "public"."notification_deliveries_pkey" ATTACH PARTITION "public"."notif_deliv_future_pkey";



ALTER INDEX "public"."notification_deliveries_pkey" ATTACH PARTITION "public"."notif_deliv_y2025_pkey";



CREATE OR REPLACE VIEW "public"."profile_directory" WITH ("security_invoker"='false') AS
 SELECT "p"."id",
    "p"."full_name",
    "p"."full_name_ar",
    "p"."avatar_url",
    "p"."college_id",
    "p"."department_id",
    "p"."created_at",
    COALESCE("array_agg"(DISTINCT "rd"."code" ORDER BY "rd"."code") FILTER (WHERE ("rd"."code" IS NOT NULL)), ARRAY[]::"text"[]) AS "role_codes"
   FROM (("public"."profiles" "p"
     LEFT JOIN "public"."user_roles" "ur" ON ((("ur"."user_id" = "p"."id") AND (("ur"."expires_at" IS NULL) OR ("ur"."expires_at" > "now"())) AND ("ur"."granted_at" <= "now"()))))
     LEFT JOIN "public"."role_definitions" "rd" ON ((("rd"."id" = "ur"."role_id") AND "rd"."is_active" AND ("rd"."code" = ANY (ARRAY( SELECT ("unnest"("enum_range"(NULL::"public"."user_role")))::"text" AS "unnest"))))))
  WHERE ("p"."is_active" AND (NOT "p"."is_banned") AND ("p"."deleted_at" IS NULL) AND "public"."has_permission"('profiles.read'::"text"))
  GROUP BY "p"."id";



CREATE OR REPLACE TRIGGER "action_plan_items_updated_at" BEFORE UPDATE ON "public"."action_plan_items" FOR EACH ROW EXECUTE FUNCTION "public"."moddatetime"('updated_at');



CREATE OR REPLACE TRIGGER "attendance_immutable_identity" BEFORE UPDATE ON "public"."attendance" FOR EACH ROW EXECUTE FUNCTION "public"."enforce_client_record_identity"('student_id', 'course_id', 'date', 'recorded_by');



CREATE OR REPLACE TRIGGER "colleges_updated_at" BEFORE UPDATE ON "public"."colleges" FOR EACH ROW EXECUTE FUNCTION "public"."moddatetime"('updated_at');



CREATE OR REPLACE TRIGGER "conversations_updated_at" BEFORE UPDATE ON "public"."conversations" FOR EACH ROW EXECUTE FUNCTION "public"."moddatetime"('updated_at');



CREATE OR REPLACE TRIGGER "courses_updated_at" BEFORE UPDATE ON "public"."courses" FOR EACH ROW EXECUTE FUNCTION "public"."moddatetime"('updated_at');



CREATE OR REPLACE TRIGGER "departments_updated_at" BEFORE UPDATE ON "public"."departments" FOR EACH ROW EXECUTE FUNCTION "public"."moddatetime"('updated_at');



CREATE OR REPLACE TRIGGER "enrollments_immutable_identity" BEFORE UPDATE ON "public"."enrollments" FOR EACH ROW EXECUTE FUNCTION "public"."enforce_client_record_identity"('student_id', 'course_id', 'semester', 'semester_id');



CREATE OR REPLACE TRIGGER "enrollments_updated_at" BEFORE UPDATE ON "public"."enrollments" FOR EACH ROW EXECUTE FUNCTION "public"."moddatetime"('updated_at');



CREATE OR REPLACE TRIGGER "grades_immutable_identity" BEFORE UPDATE ON "public"."grades" FOR EACH ROW EXECUTE FUNCTION "public"."enforce_client_record_identity"('student_id', 'course_id', 'semester', 'semester_id');



CREATE OR REPLACE TRIGGER "grades_updated_at" BEFORE UPDATE ON "public"."grades" FOR EACH ROW EXECUTE FUNCTION "public"."moddatetime"('updated_at');



CREATE OR REPLACE TRIGGER "invoice_schedules_updated_at" BEFORE UPDATE ON "public"."invoice_schedules" FOR EACH ROW EXECUTE FUNCTION "public"."moddatetime"('updated_at');



CREATE OR REPLACE TRIGGER "invoices_updated_at" BEFORE UPDATE ON "public"."invoices" FOR EACH ROW EXECUTE FUNCTION "public"."moddatetime"('updated_at');



CREATE OR REPLACE TRIGGER "library_borrows_updated_at" BEFORE UPDATE ON "public"."library_borrows" FOR EACH ROW EXECUTE FUNCTION "public"."moddatetime"('updated_at');



CREATE OR REPLACE TRIGGER "library_items_updated_at" BEFORE UPDATE ON "public"."library_items" FOR EACH ROW EXECUTE FUNCTION "public"."moddatetime"('updated_at');



CREATE OR REPLACE TRIGGER "messages_reply_scope" BEFORE INSERT OR UPDATE OF "reply_to_id", "conversation_id" ON "public"."messages" FOR EACH ROW EXECUTE FUNCTION "public"."enforce_message_reply_scope"();



CREATE OR REPLACE TRIGGER "on_profile_college_dept_change" AFTER INSERT OR DELETE OR UPDATE OF "college_id", "department_id" ON "public"."profiles" FOR EACH ROW EXECUTE FUNCTION "public"."update_student_count"();



CREATE OR REPLACE TRIGGER "online_exams_updated_at" BEFORE UPDATE ON "public"."online_exams" FOR EACH ROW EXECUTE FUNCTION "public"."moddatetime"('updated_at');



CREATE OR REPLACE TRIGGER "payment_transactions_integrity" BEFORE INSERT OR UPDATE ON "public"."payment_transactions" FOR EACH ROW EXECUTE FUNCTION "public"."enforce_payment_integrity"();



CREATE OR REPLACE TRIGGER "post_comments_updated_at" BEFORE UPDATE ON "public"."post_comments" FOR EACH ROW EXECUTE FUNCTION "public"."moddatetime"('updated_at');



CREATE OR REPLACE TRIGGER "posts_updated_at" BEFORE UPDATE ON "public"."posts" FOR EACH ROW EXECUTE FUNCTION "public"."moddatetime"('updated_at');



CREATE OR REPLACE TRIGGER "profiles_updated_at" BEFORE UPDATE ON "public"."profiles" FOR EACH ROW EXECUTE FUNCTION "public"."moddatetime"('updated_at');



CREATE OR REPLACE TRIGGER "registration_requests_updated_at" BEFORE UPDATE ON "public"."registration_requests" FOR EACH ROW EXECUTE FUNCTION "public"."moddatetime"('updated_at');



CREATE OR REPLACE TRIGGER "semester_gpa_updated_at" BEFORE UPDATE ON "public"."semester_gpa" FOR EACH ROW EXECUTE FUNCTION "public"."moddatetime"('updated_at');



CREATE OR REPLACE TRIGGER "student_course_registrations_immutable_identity" BEFORE UPDATE ON "public"."student_course_registrations" FOR EACH ROW EXECUTE FUNCTION "public"."enforce_client_record_identity"('student_id', 'course_id', 'semester', 'semester_id');



CREATE OR REPLACE TRIGGER "student_registrations_immutable_identity" BEFORE UPDATE ON "public"."student_registrations" FOR EACH ROW EXECUTE FUNCTION "public"."enforce_client_record_identity"('student_id', 'semester', 'semester_id');



CREATE OR REPLACE TRIGGER "virtual_class_attendance_immutable_identity" BEFORE UPDATE ON "public"."virtual_class_attendance" FOR EACH ROW EXECUTE FUNCTION "public"."enforce_client_record_identity"('student_id', 'virtual_class_id');



CREATE OR REPLACE TRIGGER "enforce_bucket_name_length_trigger" BEFORE INSERT OR UPDATE OF "name" ON "storage"."buckets" FOR EACH ROW EXECUTE FUNCTION "storage"."enforce_bucket_name_length"();



CREATE OR REPLACE TRIGGER "protect_bucket_control_insert" BEFORE INSERT ON "storage"."buckets" FOR EACH ROW EXECUTE FUNCTION "storage"."protect_bucket_control_columns"('service_role');



CREATE OR REPLACE TRIGGER "protect_bucket_control_update" BEFORE UPDATE OF "lifecycle_configuration", "lifecycle_configuration_generation" ON "storage"."buckets" FOR EACH ROW EXECUTE FUNCTION "storage"."protect_bucket_control_columns"();



CREATE OR REPLACE TRIGGER "protect_bucket_control_update_role" AFTER UPDATE OF "lifecycle_configuration", "lifecycle_configuration_generation" ON "storage"."buckets" FOR EACH ROW EXECUTE FUNCTION "storage"."enforce_bucket_lifecycle_service_role"('service_role');



CREATE OR REPLACE TRIGGER "protect_buckets_delete" BEFORE DELETE ON "storage"."buckets" FOR EACH STATEMENT EXECUTE FUNCTION "storage"."protect_delete"();



CREATE OR REPLACE TRIGGER "protect_objects_delete" BEFORE DELETE ON "storage"."objects" FOR EACH STATEMENT EXECUTE FUNCTION "storage"."protect_delete"();



CREATE OR REPLACE TRIGGER "update_objects_updated_at" BEFORE UPDATE ON "storage"."objects" FOR EACH ROW EXECUTE FUNCTION "storage"."update_updated_at_column"();



ALTER TABLE ONLY "public"."action_plan_items"
    ADD CONSTRAINT "action_plan_items_course_id_fkey" FOREIGN KEY ("course_id") REFERENCES "public"."courses"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."action_plan_items"
    ADD CONSTRAINT "action_plan_items_semester_id_fkey" FOREIGN KEY ("semester_id") REFERENCES "public"."semesters"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."action_plan_items"
    ADD CONSTRAINT "action_plan_items_student_id_fkey" FOREIGN KEY ("student_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."announcements"
    ADD CONSTRAINT "announcements_author_id_fkey" FOREIGN KEY ("author_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."announcements"
    ADD CONSTRAINT "announcements_college_id_fkey" FOREIGN KEY ("college_id") REFERENCES "public"."colleges"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."announcements"
    ADD CONSTRAINT "announcements_course_id_fkey" FOREIGN KEY ("course_id") REFERENCES "public"."courses"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."announcements"
    ADD CONSTRAINT "announcements_department_id_fkey" FOREIGN KEY ("department_id") REFERENCES "public"."departments"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."attempt_answers"
    ADD CONSTRAINT "attempt_answers_attempt_id_fkey" FOREIGN KEY ("attempt_id") REFERENCES "public"."exam_attempts"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."attempt_answers"
    ADD CONSTRAINT "attempt_answers_question_id_fkey" FOREIGN KEY ("question_id") REFERENCES "public"."exam_questions"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."attempt_answers"
    ADD CONSTRAINT "attempt_answers_selected_option_fkey" FOREIGN KEY ("selected_option") REFERENCES "public"."question_options"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."attendance"
    ADD CONSTRAINT "attendance_course_id_fkey" FOREIGN KEY ("course_id") REFERENCES "public"."courses"("id") ON DELETE RESTRICT NOT VALID;



ALTER TABLE ONLY "public"."attendance"
    ADD CONSTRAINT "attendance_recorded_by_fkey" FOREIGN KEY ("recorded_by") REFERENCES "public"."profiles"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."attendance"
    ADD CONSTRAINT "attendance_student_id_fkey" FOREIGN KEY ("student_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."colleges"
    ADD CONSTRAINT "colleges_dean_id_fkey" FOREIGN KEY ("dean_id") REFERENCES "public"."profiles"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."conversation_members"
    ADD CONSTRAINT "conversation_members_conversation_id_fkey" FOREIGN KEY ("conversation_id") REFERENCES "public"."conversations"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."conversation_members"
    ADD CONSTRAINT "conversation_members_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."conversations"
    ADD CONSTRAINT "conversations_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "public"."profiles"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."course_prerequisites"
    ADD CONSTRAINT "course_prerequisites_course_id_fkey" FOREIGN KEY ("course_id") REFERENCES "public"."courses"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."course_prerequisites"
    ADD CONSTRAINT "course_prerequisites_prerequisite_course_id_fkey" FOREIGN KEY ("prerequisite_course_id") REFERENCES "public"."courses"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."course_sections"
    ADD CONSTRAINT "course_sections_course_id_fkey" FOREIGN KEY ("course_id") REFERENCES "public"."courses"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."course_sections"
    ADD CONSTRAINT "course_sections_semester_id_fkey" FOREIGN KEY ("semester_id") REFERENCES "public"."semesters"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."course_sub_sections"
    ADD CONSTRAINT "course_sub_sections_section_id_fkey" FOREIGN KEY ("section_id") REFERENCES "public"."course_sections"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."courses"
    ADD CONSTRAINT "courses_department_id_fkey" FOREIGN KEY ("department_id") REFERENCES "public"."departments"("id") ON DELETE RESTRICT NOT VALID;



ALTER TABLE ONLY "public"."courses"
    ADD CONSTRAINT "courses_professor_id_fkey" FOREIGN KEY ("professor_id") REFERENCES "public"."profiles"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."courses"
    ADD CONSTRAINT "courses_semester_id_fkey" FOREIGN KEY ("semester_id") REFERENCES "public"."semesters"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."department_projects"
    ADD CONSTRAINT "department_projects_department_id_fkey" FOREIGN KEY ("department_id") REFERENCES "public"."departments"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."departments"
    ADD CONSTRAINT "departments_assistant_hod_id_fkey" FOREIGN KEY ("assistant_hod_id") REFERENCES "public"."profiles"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."departments"
    ADD CONSTRAINT "departments_college_id_fkey" FOREIGN KEY ("college_id") REFERENCES "public"."colleges"("id") ON DELETE RESTRICT NOT VALID;



ALTER TABLE ONLY "public"."departments"
    ADD CONSTRAINT "departments_hod_id_fkey" FOREIGN KEY ("hod_id") REFERENCES "public"."profiles"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."encrypted_data"
    ADD CONSTRAINT "encrypted_data_context_fkey" FOREIGN KEY ("context") REFERENCES "public"."encryption_keys"("context") ON DELETE RESTRICT;



ALTER TABLE ONLY "public"."enrollments"
    ADD CONSTRAINT "enrollments_course_id_fkey" FOREIGN KEY ("course_id") REFERENCES "public"."courses"("id") ON DELETE RESTRICT NOT VALID;



ALTER TABLE ONLY "public"."enrollments"
    ADD CONSTRAINT "enrollments_semester_id_fkey" FOREIGN KEY ("semester_id") REFERENCES "public"."semesters"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."enrollments"
    ADD CONSTRAINT "enrollments_student_id_fkey" FOREIGN KEY ("student_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."exam_attempts"
    ADD CONSTRAINT "exam_attempts_exam_id_fkey" FOREIGN KEY ("exam_id") REFERENCES "public"."online_exams"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."exam_attempts"
    ADD CONSTRAINT "exam_attempts_student_id_fkey" FOREIGN KEY ("student_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."exam_questions"
    ADD CONSTRAINT "exam_questions_exam_id_fkey" FOREIGN KEY ("exam_id") REFERENCES "public"."online_exams"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."exam_schedules"
    ADD CONSTRAINT "exam_schedules_course_id_fkey" FOREIGN KEY ("course_id") REFERENCES "public"."courses"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."exam_schedules"
    ADD CONSTRAINT "exam_schedules_semester_id_fkey" FOREIGN KEY ("semester_id") REFERENCES "public"."semesters"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."exam_similarity_reports"
    ADD CONSTRAINT "exam_similarity_reports_exam_id_fkey" FOREIGN KEY ("exam_id") REFERENCES "public"."online_exams"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."exam_similarity_reports"
    ADD CONSTRAINT "exam_similarity_reports_investigated_by_fkey" FOREIGN KEY ("investigated_by") REFERENCES "public"."profiles"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."exam_similarity_reports"
    ADD CONSTRAINT "exam_similarity_reports_student_id_fkey" FOREIGN KEY ("student_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."exam_similarity_reports"
    ADD CONSTRAINT "exam_similarity_reports_target_student_id_fkey" FOREIGN KEY ("target_student_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."forum_posts"
    ADD CONSTRAINT "forum_posts_author_id_fkey" FOREIGN KEY ("author_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."forum_posts"
    ADD CONSTRAINT "forum_posts_forum_id_fkey" FOREIGN KEY ("forum_id") REFERENCES "public"."forums"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."grade_scales"
    ADD CONSTRAINT "grade_scales_college_id_fkey" FOREIGN KEY ("college_id") REFERENCES "public"."colleges"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."grades"
    ADD CONSTRAINT "grades_course_id_fkey" FOREIGN KEY ("course_id") REFERENCES "public"."courses"("id") ON DELETE RESTRICT NOT VALID;



ALTER TABLE ONLY "public"."grades"
    ADD CONSTRAINT "grades_semester_id_fkey" FOREIGN KEY ("semester_id") REFERENCES "public"."semesters"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."grades"
    ADD CONSTRAINT "grades_student_id_fkey" FOREIGN KEY ("student_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."group_members"
    ADD CONSTRAINT "group_members_group_id_fkey" FOREIGN KEY ("group_id") REFERENCES "public"."student_groups"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."group_members"
    ADD CONSTRAINT "group_members_student_id_fkey" FOREIGN KEY ("student_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."invoice_schedules"
    ADD CONSTRAINT "invoice_schedules_parent_invoice_fkey" FOREIGN KEY ("parent_invoice") REFERENCES "public"."invoices"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."invoices"
    ADD CONSTRAINT "invoices_semester_id_fkey" FOREIGN KEY ("semester_id") REFERENCES "public"."semesters"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."invoices"
    ADD CONSTRAINT "invoices_student_id_fkey" FOREIGN KEY ("student_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."library_borrows"
    ADD CONSTRAINT "library_borrows_issued_by_fkey" FOREIGN KEY ("issued_by") REFERENCES "public"."profiles"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."library_borrows"
    ADD CONSTRAINT "library_borrows_item_id_fkey" FOREIGN KEY ("item_id") REFERENCES "public"."library_items"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."library_borrows"
    ADD CONSTRAINT "library_borrows_received_by_fkey" FOREIGN KEY ("received_by") REFERENCES "public"."profiles"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."library_borrows"
    ADD CONSTRAINT "library_borrows_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."library_items"
    ADD CONSTRAINT "library_items_college_id_fkey" FOREIGN KEY ("college_id") REFERENCES "public"."colleges"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."library_reading_history"
    ADD CONSTRAINT "library_reading_history_item_id_fkey" FOREIGN KEY ("item_id") REFERENCES "public"."library_items"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."library_reading_history"
    ADD CONSTRAINT "library_reading_history_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."library_reservations"
    ADD CONSTRAINT "library_reservations_item_id_fkey" FOREIGN KEY ("item_id") REFERENCES "public"."library_items"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."library_reservations"
    ADD CONSTRAINT "library_reservations_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."message_reactions"
    ADD CONSTRAINT "message_reactions_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE "public"."messages"
    ADD CONSTRAINT "messages_conversation_id_fkey" FOREIGN KEY ("conversation_id") REFERENCES "public"."conversations"("id") ON DELETE CASCADE;



ALTER TABLE "public"."messages"
    ADD CONSTRAINT "messages_sender_id_fkey" FOREIGN KEY ("sender_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."notification_preferences"
    ADD CONSTRAINT "notification_preferences_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."notifications"
    ADD CONSTRAINT "notifications_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."office_hours"
    ADD CONSTRAINT "office_hours_professor_id_fkey" FOREIGN KEY ("professor_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."office_hours"
    ADD CONSTRAINT "office_hours_semester_id_fkey" FOREIGN KEY ("semester_id") REFERENCES "public"."semesters"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."online_exams"
    ADD CONSTRAINT "online_exams_course_id_fkey" FOREIGN KEY ("course_id") REFERENCES "public"."courses"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."online_exams"
    ADD CONSTRAINT "online_exams_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."online_exams"
    ADD CONSTRAINT "online_exams_semester_id_fkey" FOREIGN KEY ("semester_id") REFERENCES "public"."semesters"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."payment_transactions"
    ADD CONSTRAINT "payment_transactions_invoice_id_fkey" FOREIGN KEY ("invoice_id") REFERENCES "public"."invoices"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."payment_transactions"
    ADD CONSTRAINT "payment_transactions_student_id_fkey" FOREIGN KEY ("student_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."post_comments"
    ADD CONSTRAINT "post_comments_author_id_fkey" FOREIGN KEY ("author_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."post_comments"
    ADD CONSTRAINT "post_comments_parent_same_post_fkey" FOREIGN KEY ("post_id", "parent_id") REFERENCES "public"."post_comments"("post_id", "id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."post_comments"
    ADD CONSTRAINT "post_comments_post_id_fkey" FOREIGN KEY ("post_id") REFERENCES "public"."posts"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."post_likes"
    ADD CONSTRAINT "post_likes_post_id_fkey" FOREIGN KEY ("post_id") REFERENCES "public"."posts"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."post_likes"
    ADD CONSTRAINT "post_likes_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."posts"
    ADD CONSTRAINT "posts_author_id_fkey" FOREIGN KEY ("author_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."posts"
    ADD CONSTRAINT "posts_college_id_fkey" FOREIGN KEY ("college_id") REFERENCES "public"."colleges"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."posts"
    ADD CONSTRAINT "posts_department_id_fkey" FOREIGN KEY ("department_id") REFERENCES "public"."departments"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."professor_details"
    ADD CONSTRAINT "professor_details_department_id_fkey" FOREIGN KEY ("department_id") REFERENCES "public"."departments"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."professor_details"
    ADD CONSTRAINT "professor_details_id_fkey" FOREIGN KEY ("id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_advisor_id_fkey" FOREIGN KEY ("advisor_id") REFERENCES "public"."profiles"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_college_id_fkey" FOREIGN KEY ("college_id") REFERENCES "public"."colleges"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_department_college_fkey" FOREIGN KEY ("department_id", "college_id") REFERENCES "public"."departments"("id", "college_id") ON DELETE SET NULL ("department_id") NOT VALID;



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_department_id_fkey" FOREIGN KEY ("department_id") REFERENCES "public"."departments"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_id_fkey" FOREIGN KEY ("id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."question_options"
    ADD CONSTRAINT "question_options_question_id_fkey" FOREIGN KEY ("question_id") REFERENCES "public"."exam_questions"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."registration_request_courses"
    ADD CONSTRAINT "registration_request_courses_course_id_fkey" FOREIGN KEY ("course_id") REFERENCES "public"."courses"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."registration_request_courses"
    ADD CONSTRAINT "registration_request_courses_request_id_fkey" FOREIGN KEY ("request_id") REFERENCES "public"."registration_requests"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."registration_requests"
    ADD CONSTRAINT "registration_requests_advisor_id_fkey" FOREIGN KEY ("advisor_id") REFERENCES "public"."profiles"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."registration_requests"
    ADD CONSTRAINT "registration_requests_semester_id_fkey" FOREIGN KEY ("semester_id") REFERENCES "public"."semesters"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."registration_requests"
    ADD CONSTRAINT "registration_requests_student_id_fkey" FOREIGN KEY ("student_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."role_permissions"
    ADD CONSTRAINT "role_permissions_permission_id_fkey" FOREIGN KEY ("permission_id") REFERENCES "public"."permissions"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."role_permissions"
    ADD CONSTRAINT "role_permissions_role_id_fkey" FOREIGN KEY ("role_id") REFERENCES "public"."role_definitions"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."schedules"
    ADD CONSTRAINT "schedules_course_id_fkey" FOREIGN KEY ("course_id") REFERENCES "public"."courses"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."schedules"
    ADD CONSTRAINT "schedules_semester_id_fkey" FOREIGN KEY ("semester_id") REFERENCES "public"."semesters"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."scholarship_applications"
    ADD CONSTRAINT "scholarship_applications_reviewed_by_fkey" FOREIGN KEY ("reviewed_by") REFERENCES "public"."profiles"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."scholarship_applications"
    ADD CONSTRAINT "scholarship_applications_scholarship_id_fkey" FOREIGN KEY ("scholarship_id") REFERENCES "public"."scholarships"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."scholarship_applications"
    ADD CONSTRAINT "scholarship_applications_semester_id_fkey" FOREIGN KEY ("semester_id") REFERENCES "public"."semesters"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."scholarship_applications"
    ADD CONSTRAINT "scholarship_applications_student_id_fkey" FOREIGN KEY ("student_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."semester_gpa"
    ADD CONSTRAINT "semester_gpa_semester_id_fkey" FOREIGN KEY ("semester_id") REFERENCES "public"."semesters"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."semester_gpa"
    ADD CONSTRAINT "semester_gpa_student_id_fkey" FOREIGN KEY ("student_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."shared_files"
    ADD CONSTRAINT "shared_files_course_id_fkey" FOREIGN KEY ("course_id") REFERENCES "public"."courses"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."shared_files"
    ADD CONSTRAINT "shared_files_uploader_id_fkey" FOREIGN KEY ("uploader_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."student_course_registrations"
    ADD CONSTRAINT "student_course_registrations_course_id_fkey" FOREIGN KEY ("course_id") REFERENCES "public"."courses"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."student_course_registrations"
    ADD CONSTRAINT "student_course_registrations_semester_id_fkey" FOREIGN KEY ("semester_id") REFERENCES "public"."semesters"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."student_course_registrations"
    ADD CONSTRAINT "student_course_registrations_student_id_fkey" FOREIGN KEY ("student_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."student_groups"
    ADD CONSTRAINT "student_groups_course_id_fkey" FOREIGN KEY ("course_id") REFERENCES "public"."courses"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."student_groups"
    ADD CONSTRAINT "student_groups_professor_id_fkey" FOREIGN KEY ("professor_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."student_registrations"
    ADD CONSTRAINT "student_registrations_semester_id_fkey" FOREIGN KEY ("semester_id") REFERENCES "public"."semesters"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."student_registrations"
    ADD CONSTRAINT "student_registrations_student_id_fkey" FOREIGN KEY ("student_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."system_settings"
    ADD CONSTRAINT "system_settings_updated_by_fkey" FOREIGN KEY ("updated_by") REFERENCES "public"."profiles"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."teaching_assistants"
    ADD CONSTRAINT "teaching_assistants_course_id_fkey" FOREIGN KEY ("course_id") REFERENCES "public"."courses"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."teaching_assistants"
    ADD CONSTRAINT "teaching_assistants_professor_id_fkey" FOREIGN KEY ("professor_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."teaching_assistants"
    ADD CONSTRAINT "teaching_assistants_profile_id_fkey" FOREIGN KEY ("profile_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."user_preferences"
    ADD CONSTRAINT "user_preferences_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."user_roles"
    ADD CONSTRAINT "user_roles_granted_by_fkey" FOREIGN KEY ("granted_by") REFERENCES "public"."profiles"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "public"."user_roles"
    ADD CONSTRAINT "user_roles_role_id_fkey" FOREIGN KEY ("role_id") REFERENCES "public"."role_definitions"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."user_roles"
    ADD CONSTRAINT "user_roles_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."user_sessions"
    ADD CONSTRAINT "user_sessions_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."virtual_class_attendance"
    ADD CONSTRAINT "virtual_class_attendance_student_id_fkey" FOREIGN KEY ("student_id") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."virtual_class_attendance"
    ADD CONSTRAINT "virtual_class_attendance_virtual_class_id_fkey" FOREIGN KEY ("virtual_class_id") REFERENCES "public"."virtual_classes"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."virtual_classes"
    ADD CONSTRAINT "virtual_classes_course_id_fkey" FOREIGN KEY ("course_id") REFERENCES "public"."courses"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."virtual_classes"
    ADD CONSTRAINT "virtual_classes_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "public"."profiles"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."virtual_classes"
    ADD CONSTRAINT "virtual_classes_semester_id_fkey" FOREIGN KEY ("semester_id") REFERENCES "public"."semesters"("id") ON DELETE SET NULL;



ALTER TABLE ONLY "storage"."iceberg_namespaces"
    ADD CONSTRAINT "iceberg_namespaces_catalog_id_fkey" FOREIGN KEY ("catalog_id") REFERENCES "storage"."buckets_analytics"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "storage"."iceberg_tables"
    ADD CONSTRAINT "iceberg_tables_catalog_id_fkey" FOREIGN KEY ("catalog_id") REFERENCES "storage"."buckets_analytics"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "storage"."iceberg_tables"
    ADD CONSTRAINT "iceberg_tables_namespace_id_fkey" FOREIGN KEY ("namespace_id") REFERENCES "storage"."iceberg_namespaces"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "storage"."objects"
    ADD CONSTRAINT "objects_bucketId_fkey" FOREIGN KEY ("bucket_id") REFERENCES "storage"."buckets"("id");



ALTER TABLE ONLY "storage"."s3_multipart_uploads"
    ADD CONSTRAINT "s3_multipart_uploads_bucket_id_fkey" FOREIGN KEY ("bucket_id") REFERENCES "storage"."buckets"("id");



ALTER TABLE ONLY "storage"."s3_multipart_uploads_parts"
    ADD CONSTRAINT "s3_multipart_uploads_parts_bucket_id_fkey" FOREIGN KEY ("bucket_id") REFERENCES "storage"."buckets"("id");



ALTER TABLE ONLY "storage"."s3_multipart_uploads_parts"
    ADD CONSTRAINT "s3_multipart_uploads_parts_upload_id_fkey" FOREIGN KEY ("upload_id") REFERENCES "storage"."s3_multipart_uploads"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "storage"."vector_indexes"
    ADD CONSTRAINT "vector_indexes_bucket_id_fkey" FOREIGN KEY ("bucket_id") REFERENCES "storage"."buckets_vectors"("id");



ALTER TABLE "public"."action_plan_items" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "action_plan_items_account_boundary" ON "public"."action_plan_items" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "action_plans_manage_advisor" ON "public"."action_plan_items" TO "authenticated" USING (("public"."can_review_student"("student_id") AND "public"."has_permission"('students.advise'::"text"))) WITH CHECK (("public"."can_review_student"("student_id") AND "public"."has_permission"('students.advise'::"text")));



CREATE POLICY "action_plans_read_owner_or_advisor" ON "public"."action_plan_items" FOR SELECT TO "authenticated" USING (((("student_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('grades.read'::"text")) OR "public"."can_review_student"("student_id")));



ALTER TABLE "public"."analytics_events" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "analytics_events_account_boundary" ON "public"."analytics_events" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."analytics_events_future" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "analytics_events_future_account_boundary" ON "public"."analytics_events_future" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."analytics_events_y2025m05" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "analytics_events_y2025m05_account_boundary" ON "public"."analytics_events_y2025m05" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."analytics_events_y2025m06" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "analytics_events_y2025m06_account_boundary" ON "public"."analytics_events_y2025m06" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."announcements" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "announcements_account_boundary" ON "public"."announcements" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "announcements_delete_scoped_author" ON "public"."announcements" FOR DELETE TO "authenticated" USING (((("author_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('announcements.create'::"text")) OR (("department_id" IS NOT NULL) AND "public"."can_manage_department"("department_id"))));



CREATE POLICY "announcements_insert_scoped_author" ON "public"."announcements" FOR INSERT TO "authenticated" WITH CHECK ((("author_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('announcements.create'::"text") AND (("public"."has_permission"('colleges.manage'::"text") AND ("college_id" IS NULL) AND ("department_id" IS NULL) AND ("course_id" IS NULL)) OR (("department_id" IS NOT NULL) AND "public"."can_manage_department"("department_id") AND (("course_id" IS NULL) OR "public"."can_manage_course"("course_id"))) OR (("department_id" IS NOT NULL) AND ("department_id" = ( SELECT "profiles"."department_id"
   FROM "public"."profiles"
  WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid")))) AND "public"."has_permission"('announcements.create'::"text") AND (("course_id" IS NULL) OR "public"."can_teach_course"("course_id"))) OR (("course_id" IS NOT NULL) AND "public"."can_teach_course"("course_id") AND (EXISTS ( SELECT 1
   FROM (("public"."courses" "c"
     JOIN "public"."profiles" "actor" ON (("actor"."id" = ( SELECT "auth"."uid"() AS "uid"))))
     JOIN "public"."departments" "d" ON (("d"."id" = "c"."department_id")))
  WHERE (("c"."id" = "announcements"."course_id") AND ("d"."id" = "actor"."department_id"))))))));



CREATE POLICY "announcements_read_in_scope" ON "public"."announcements" FOR SELECT TO "authenticated" USING ((("deleted_at" IS NULL) AND (("expires_at" IS NULL) OR ("expires_at" > "now"())) AND ("public"."get_my_role"() IS NOT NULL) AND (("college_id" IS NULL) OR ("college_id" = ( SELECT "profiles"."college_id"
   FROM "public"."profiles"
  WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid"))))) AND (("department_id" IS NULL) OR ("department_id" = ( SELECT "profiles"."department_id"
   FROM "public"."profiles"
  WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid"))))) AND (("course_id" IS NULL) OR "public"."can_access_course"("course_id"))));



CREATE POLICY "announcements_update_scoped_author" ON "public"."announcements" FOR UPDATE TO "authenticated" USING (((("author_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('announcements.create'::"text")) OR (("department_id" IS NOT NULL) AND "public"."can_manage_department"("department_id")))) WITH CHECK (((("author_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('announcements.create'::"text") AND (("public"."has_permission"('colleges.manage'::"text") AND ("college_id" IS NULL) AND ("department_id" IS NULL) AND ("course_id" IS NULL)) OR (("department_id" IS NOT NULL) AND "public"."can_manage_department"("department_id") AND (("course_id" IS NULL) OR "public"."can_manage_course"("course_id"))) OR (("department_id" IS NOT NULL) AND ("department_id" = ( SELECT "profiles"."department_id"
   FROM "public"."profiles"
  WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid")))) AND "public"."has_permission"('announcements.create'::"text") AND (("course_id" IS NULL) OR "public"."can_teach_course"("course_id"))) OR (("course_id" IS NOT NULL) AND "public"."can_teach_course"("course_id")))) OR (("department_id" IS NOT NULL) AND "public"."can_manage_department"("department_id"))));



ALTER TABLE "public"."attempt_answers" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "attempt_answers_account_boundary" ON "public"."attempt_answers" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."attendance" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "attendance_account_boundary" ON "public"."attendance" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "attendance_delete_teacher" ON "public"."attendance" FOR DELETE TO "authenticated" USING (("public"."has_permission"('attendance.manage'::"text") AND "public"."can_teach_course"("course_id")));



CREATE POLICY "attendance_insert_teacher" ON "public"."attendance" FOR INSERT TO "authenticated" WITH CHECK ((("recorded_by" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('attendance.manage'::"text") AND "public"."can_teach_course"("course_id") AND (EXISTS ( SELECT 1
   FROM "public"."enrollments" "e"
  WHERE (("e"."student_id" = "attendance"."student_id") AND ("e"."course_id" = "attendance"."course_id") AND ("e"."status" = 'approved'::"public"."enrollment_status"))))));



CREATE POLICY "attendance_read_owner_staff_or_advisor" ON "public"."attendance" FOR SELECT TO "authenticated" USING (((("student_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('attendance.read'::"text")) OR ("public"."can_teach_course"("course_id") AND "public"."has_permission"('attendance.manage'::"text")) OR "public"."can_manage_course"("course_id") OR ("public"."can_review_student"("student_id") AND "public"."has_permission"('attendance.read'::"text"))));



CREATE POLICY "attendance_update_teacher" ON "public"."attendance" FOR UPDATE TO "authenticated" USING (("public"."has_permission"('attendance.manage'::"text") AND "public"."can_teach_course"("course_id"))) WITH CHECK (("public"."has_permission"('attendance.manage'::"text") AND "public"."can_teach_course"("course_id") AND (EXISTS ( SELECT 1
   FROM "public"."enrollments" "e"
  WHERE (("e"."student_id" = "attendance"."student_id") AND ("e"."course_id" = "attendance"."course_id") AND ("e"."status" = 'approved'::"public"."enrollment_status"))))));



ALTER TABLE "public"."audit_logs" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "audit_logs_account_boundary" ON "public"."audit_logs" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."audit_logs_future" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "audit_logs_future_account_boundary" ON "public"."audit_logs_future" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."audit_logs_y2025" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "audit_logs_y2025_account_boundary" ON "public"."audit_logs_y2025" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."audit_logs_y2026" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "audit_logs_y2026_account_boundary" ON "public"."audit_logs_y2026" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."colleges" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "colleges_account_boundary" ON "public"."colleges" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "colleges_manage_scope" ON "public"."colleges" TO "authenticated" USING (("public"."has_permission"('colleges.manage'::"text") AND ((( SELECT "profiles"."college_id"
   FROM "public"."profiles"
  WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid"))) IS NULL) OR ("id" = ( SELECT "profiles"."college_id"
   FROM "public"."profiles"
  WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid"))))))) WITH CHECK (("public"."has_permission"('colleges.manage'::"text") AND ((( SELECT "profiles"."college_id"
   FROM "public"."profiles"
  WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid"))) IS NULL) OR ("id" = ( SELECT "profiles"."college_id"
   FROM "public"."profiles"
  WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid")))))));



CREATE POLICY "colleges_read_active" ON "public"."colleges" FOR SELECT TO "authenticated" USING (("is_active" AND ("public"."get_my_role"() IS NOT NULL)));



ALTER TABLE "public"."conversation_members" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "conversation_members_account_boundary" ON "public"."conversation_members" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "conversation_members_delete_self_or_creator" ON "public"."conversation_members" FOR DELETE TO "authenticated" USING ((("user_id" = ( SELECT "auth"."uid"() AS "uid")) OR "public"."is_conversation_creator"("conversation_id")));



CREATE POLICY "conversation_members_insert_creator" ON "public"."conversation_members" FOR INSERT TO "authenticated" WITH CHECK (("public"."is_conversation_creator"("conversation_id") AND (EXISTS ( SELECT 1
   FROM "public"."profiles" "p"
  WHERE ("p"."id" = "conversation_members"."user_id"))) AND (EXISTS ( SELECT 1
   FROM "public"."profile_directory" "p"
  WHERE (("p"."id" = "conversation_members"."user_id") AND ("p"."role_codes" && ARRAY['rector'::"text", 'dean'::"text", 'department_head'::"text", 'assistant_hod'::"text", 'academic_coordinator'::"text", 'professor'::"text", 'lecturer'::"text", 'teaching_assistant'::"text", 'registrar_officer'::"text", 'academic_advisor'::"text", 'librarian'::"text", 'freshman'::"text", 'regular_student'::"text", 'student'::"text", 'class_representative'::"text", 'alumni'::"text", 'dorm_supervisor'::"text", 'security_officer'::"text"]))))));



CREATE POLICY "conversation_members_select_member" ON "public"."conversation_members" FOR SELECT TO "authenticated" USING ("public"."is_conversation_member"("conversation_id"));



CREATE POLICY "conversation_members_update_self" ON "public"."conversation_members" FOR UPDATE TO "authenticated" USING (("user_id" = ( SELECT "auth"."uid"() AS "uid"))) WITH CHECK (("user_id" = ( SELECT "auth"."uid"() AS "uid")));



ALTER TABLE "public"."conversations" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "conversations_account_boundary" ON "public"."conversations" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "conversations_create_self" ON "public"."conversations" FOR INSERT TO "authenticated" WITH CHECK (("created_by" = ( SELECT "auth"."uid"() AS "uid")));



CREATE POLICY "conversations_delete_creator" ON "public"."conversations" FOR DELETE TO "authenticated" USING (("created_by" = ( SELECT "auth"."uid"() AS "uid")));



CREATE POLICY "conversations_member_select" ON "public"."conversations" FOR SELECT TO "authenticated" USING (("public"."is_conversation_member"("id") OR "public"."is_conversation_creator"("id")));



CREATE POLICY "conversations_update_creator" ON "public"."conversations" FOR UPDATE TO "authenticated" USING (("created_by" = ( SELECT "auth"."uid"() AS "uid"))) WITH CHECK (("created_by" = ( SELECT "auth"."uid"() AS "uid")));



ALTER TABLE "public"."course_prerequisites" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "course_prerequisites_account_boundary" ON "public"."course_prerequisites" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."course_sections" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "course_sections_account_boundary" ON "public"."course_sections" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."course_sub_sections" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "course_sub_sections_account_boundary" ON "public"."course_sub_sections" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."courses" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "courses_account_boundary" ON "public"."courses" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "courses_manage_scope" ON "public"."courses" TO "authenticated" USING ("public"."can_manage_course"("id")) WITH CHECK ("public"."can_manage_course_department"("department_id"));



CREATE POLICY "courses_read_active" ON "public"."courses" FOR SELECT TO "authenticated" USING ((("is_active" AND ("public"."get_my_role"() IS NOT NULL)) OR "public"."can_manage_course"("id")));



ALTER TABLE "public"."department_projects" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "department_projects_account_boundary" ON "public"."department_projects" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "department_projects_manage_scope" ON "public"."department_projects" TO "authenticated" USING ("public"."can_manage_department"("department_id")) WITH CHECK ("public"."can_manage_department"("department_id"));



CREATE POLICY "department_projects_read_scope" ON "public"."department_projects" FOR SELECT TO "authenticated" USING ((("public"."get_my_role"() IS NOT NULL) AND ((EXISTS ( SELECT 1
   FROM ("public"."profiles" "actor"
     JOIN "public"."departments" "d" ON (("d"."id" = "department_projects"."department_id")))
  WHERE (("actor"."id" = ( SELECT "auth"."uid"() AS "uid")) AND ("actor"."department_id" = "d"."id")))) OR "public"."can_manage_department"("department_id"))));



ALTER TABLE "public"."departments" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "departments_account_boundary" ON "public"."departments" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "departments_manage_scope" ON "public"."departments" TO "authenticated" USING ("public"."can_manage_department"("id")) WITH CHECK ("public"."can_manage_college_departments"("college_id"));



CREATE POLICY "departments_read_active" ON "public"."departments" FOR SELECT TO "authenticated" USING (("is_active" AND ("public"."get_my_role"() IS NOT NULL)));



ALTER TABLE "public"."encrypted_data" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "encrypted_data_account_boundary" ON "public"."encrypted_data" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."encryption_keys" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "encryption_keys_account_boundary" ON "public"."encryption_keys" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."enrollments" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "enrollments_account_boundary" ON "public"."enrollments" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "enrollments_manage_registration" ON "public"."enrollments" TO "authenticated" USING (("public"."has_permission"('registration.manage'::"text") AND "public"."can_review_student"("student_id"))) WITH CHECK (("public"."has_permission"('registration.manage'::"text") AND "public"."can_review_student"("student_id") AND "public"."can_manage_registration_course"("student_id", "course_id") AND "public"."has_satisfied_course_prerequisites"("student_id", "course_id")));



CREATE POLICY "enrollments_read_owner_or_reviewer" ON "public"."enrollments" FOR SELECT TO "authenticated" USING (((("student_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('courses.enroll'::"text")) OR "public"."can_review_student"("student_id") OR "public"."can_teach_course"("course_id") OR "public"."can_manage_course"("course_id")));



ALTER TABLE "public"."exam_attempts" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "exam_attempts_account_boundary" ON "public"."exam_attempts" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."exam_cheat_events" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "exam_cheat_events_account_boundary" ON "public"."exam_cheat_events" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."exam_cheat_events_future" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "exam_cheat_events_future_account_boundary" ON "public"."exam_cheat_events_future" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."exam_cheat_events_y2025m05" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "exam_cheat_events_y2025m05_account_boundary" ON "public"."exam_cheat_events_y2025m05" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."exam_cheat_events_y2025m06" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "exam_cheat_events_y2025m06_account_boundary" ON "public"."exam_cheat_events_y2025m06" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."exam_questions" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "exam_questions_account_boundary" ON "public"."exam_questions" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."exam_schedules" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "exam_schedules_account_boundary" ON "public"."exam_schedules" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "exam_schedules_manage_scope" ON "public"."exam_schedules" TO "authenticated" USING (("public"."can_manage_course"("course_id") OR ("public"."has_permission"('schedules.manage'::"text") AND "public"."can_teach_course"("course_id")))) WITH CHECK (("public"."can_manage_course"("course_id") OR ("public"."has_permission"('schedules.manage'::"text") AND "public"."can_teach_course"("course_id"))));



CREATE POLICY "exam_schedules_read_course" ON "public"."exam_schedules" FOR SELECT TO "authenticated" USING (("public"."can_access_course"("course_id") OR "public"."can_browse_course_catalog"("course_id")));



ALTER TABLE "public"."exam_similarity_reports" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "exam_similarity_reports_account_boundary" ON "public"."exam_similarity_reports" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."forum_posts" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "forum_posts_account_boundary" ON "public"."forum_posts" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "forum_posts_delete_self" ON "public"."forum_posts" FOR DELETE TO "authenticated" USING (("author_id" = ( SELECT "auth"."uid"() AS "uid")));



CREATE POLICY "forum_posts_insert_self" ON "public"."forum_posts" FOR INSERT TO "authenticated" WITH CHECK ((("author_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('forums.access'::"text") AND (EXISTS ( SELECT 1
   FROM "public"."forums" "f"
  WHERE (("f"."id" = "forum_posts"."forum_id") AND "f"."is_active")))));



CREATE POLICY "forum_posts_read_active" ON "public"."forum_posts" FOR SELECT TO "authenticated" USING ((("deleted_at" IS NULL) AND "public"."has_permission"('forums.access'::"text") AND (EXISTS ( SELECT 1
   FROM "public"."forums" "f"
  WHERE (("f"."id" = "forum_posts"."forum_id") AND "f"."is_active")))));



CREATE POLICY "forum_posts_update_self" ON "public"."forum_posts" FOR UPDATE TO "authenticated" USING ((("author_id" = ( SELECT "auth"."uid"() AS "uid")) AND ("deleted_at" IS NULL))) WITH CHECK (("author_id" = ( SELECT "auth"."uid"() AS "uid")));



ALTER TABLE "public"."forums" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "forums_account_boundary" ON "public"."forums" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "forums_read_active" ON "public"."forums" FOR SELECT TO "authenticated" USING (("is_active" AND "public"."has_permission"('forums.access'::"text")));



ALTER TABLE "public"."grade_scales" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "grade_scales_account_boundary" ON "public"."grade_scales" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "grade_scales_manage_scope" ON "public"."grade_scales" TO "authenticated" USING (((("college_id" IS NULL) AND "public"."has_permission"('colleges.manage'::"text")) OR (EXISTS ( SELECT 1
   FROM "public"."profiles" "p"
  WHERE (("p"."id" = ( SELECT "auth"."uid"() AS "uid")) AND ("p"."college_id" = "grade_scales"."college_id") AND "public"."has_permission"('departments.manage'::"text")))))) WITH CHECK (((("college_id" IS NULL) AND "public"."has_permission"('colleges.manage'::"text")) OR (EXISTS ( SELECT 1
   FROM "public"."profiles" "p"
  WHERE (("p"."id" = ( SELECT "auth"."uid"() AS "uid")) AND ("p"."college_id" = "grade_scales"."college_id") AND "public"."has_permission"('departments.manage'::"text"))))));



CREATE POLICY "grade_scales_read_authenticated" ON "public"."grade_scales" FOR SELECT TO "authenticated" USING ((("college_id" IS NULL) OR (EXISTS ( SELECT 1
   FROM "public"."profiles" "p"
  WHERE (("p"."id" = ( SELECT "auth"."uid"() AS "uid")) AND (("p"."college_id" = "grade_scales"."college_id") OR (("p"."college_id" IS NULL) AND "public"."has_permission"('colleges.manage'::"text"))))))));



ALTER TABLE "public"."grades" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "grades_account_boundary" ON "public"."grades" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "grades_delete_teacher" ON "public"."grades" FOR DELETE TO "authenticated" USING (("public"."has_permission"('grades.manage'::"text") AND "public"."can_teach_course"("course_id")));



CREATE POLICY "grades_insert_teacher" ON "public"."grades" FOR INSERT TO "authenticated" WITH CHECK (("public"."has_permission"('grades.manage'::"text") AND "public"."can_teach_course"("course_id") AND (EXISTS ( SELECT 1
   FROM "public"."enrollments" "e"
  WHERE (("e"."student_id" = "grades"."student_id") AND ("e"."course_id" = "grades"."course_id") AND ("e"."status" = 'approved'::"public"."enrollment_status") AND ("e"."semester" = "grades"."semester"))))));



CREATE POLICY "grades_read_owner_staff_or_reviewer" ON "public"."grades" FOR SELECT TO "authenticated" USING (((("student_id" = ( SELECT "auth"."uid"() AS "uid")) AND "is_published" AND "public"."has_permission"('grades.read'::"text")) OR ("public"."can_teach_course"("course_id") AND "public"."has_permission"('grades.manage'::"text")) OR "public"."can_manage_course"("course_id") OR ("public"."can_review_student"("student_id") AND "public"."has_permission"('grades.read'::"text"))));



CREATE POLICY "grades_update_teacher" ON "public"."grades" FOR UPDATE TO "authenticated" USING (("public"."has_permission"('grades.manage'::"text") AND "public"."can_teach_course"("course_id"))) WITH CHECK (("public"."has_permission"('grades.manage'::"text") AND "public"."can_teach_course"("course_id") AND (EXISTS ( SELECT 1
   FROM "public"."enrollments" "e"
  WHERE (("e"."student_id" = "grades"."student_id") AND ("e"."course_id" = "grades"."course_id") AND ("e"."status" = 'approved'::"public"."enrollment_status") AND ("e"."semester" = "grades"."semester"))))));



ALTER TABLE "public"."group_members" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "group_members_account_boundary" ON "public"."group_members" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "group_members_delete_owner_or_teacher" ON "public"."group_members" FOR DELETE TO "authenticated" USING ((("student_id" = ( SELECT "auth"."uid"() AS "uid")) OR (EXISTS ( SELECT 1
   FROM "public"."student_groups" "g"
  WHERE (("g"."id" = "group_members"."group_id") AND ("g"."professor_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('groups.manage'::"text"))))));



CREATE POLICY "group_members_insert_teacher" ON "public"."group_members" FOR INSERT TO "authenticated" WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."student_groups" "g"
  WHERE (("g"."id" = "group_members"."group_id") AND ("g"."professor_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('groups.manage'::"text") AND (EXISTS ( SELECT 1
           FROM ("public"."profiles" "s"
             JOIN "public"."profiles" "actor" ON (("actor"."id" = ( SELECT "auth"."uid"() AS "uid"))))
          WHERE (("s"."id" = "group_members"."student_id") AND "s"."is_active" AND ("s"."college_id" = "actor"."college_id")))) AND (("g"."course_id" IS NULL) OR (EXISTS ( SELECT 1
           FROM "public"."enrollments" "e"
          WHERE (("e"."student_id" = "group_members"."student_id") AND ("e"."course_id" = "g"."course_id")))))))));



CREATE POLICY "group_members_read_group" ON "public"."group_members" FOR SELECT TO "authenticated" USING ((("student_id" = ( SELECT "auth"."uid"() AS "uid")) OR (EXISTS ( SELECT 1
   FROM "public"."student_groups" "g"
  WHERE (("g"."id" = "group_members"."group_id") AND (("g"."professor_id" = ( SELECT "auth"."uid"() AS "uid")) OR "public"."can_access_course"("g"."course_id")))))));



ALTER TABLE "public"."invoice_schedules" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "invoice_schedules_account_boundary" ON "public"."invoice_schedules" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."invoices" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "invoices_account_boundary" ON "public"."invoices" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "invoices_read_owner_or_finance" ON "public"."invoices" FOR SELECT TO "authenticated" USING (((("student_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('finance.read'::"text")) OR ("public"."has_permission"('finance.read'::"text") AND "public"."can_review_student"("student_id"))));



ALTER TABLE "public"."library_borrows" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "library_borrows_account_boundary" ON "public"."library_borrows" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "library_borrows_manage_librarian" ON "public"."library_borrows" TO "authenticated" USING (("public"."has_permission"('library.manage'::"text") AND (EXISTS ( SELECT 1
   FROM "public"."library_items" "i"
  WHERE (("i"."id" = "library_borrows"."item_id") AND (NOT ("i"."college_id" IS DISTINCT FROM ( SELECT "profiles"."college_id"
           FROM "public"."profiles"
          WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid")))))))))) WITH CHECK (("public"."has_permission"('library.manage'::"text") AND (EXISTS ( SELECT 1
   FROM "public"."library_items" "i"
  WHERE (("i"."id" = "library_borrows"."item_id") AND (NOT ("i"."college_id" IS DISTINCT FROM ( SELECT "profiles"."college_id"
           FROM "public"."profiles"
          WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid"))))))))));



CREATE POLICY "library_borrows_read_owner_or_librarian" ON "public"."library_borrows" FOR SELECT TO "authenticated" USING ((("user_id" = ( SELECT "auth"."uid"() AS "uid")) OR ("public"."has_permission"('library.manage'::"text") AND (EXISTS ( SELECT 1
   FROM "public"."library_items" "i"
  WHERE (("i"."id" = "library_borrows"."item_id") AND (NOT ("i"."college_id" IS DISTINCT FROM ( SELECT "profiles"."college_id"
           FROM "public"."profiles"
          WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid")))))))))));



CREATE POLICY "library_history_read_owner_or_librarian" ON "public"."library_reading_history" FOR SELECT TO "authenticated" USING ((("user_id" = ( SELECT "auth"."uid"() AS "uid")) OR ("public"."has_permission"('library.manage'::"text") AND (EXISTS ( SELECT 1
   FROM "public"."library_items" "i"
  WHERE (("i"."id" = "library_reading_history"."item_id") AND (NOT ("i"."college_id" IS DISTINCT FROM ( SELECT "profiles"."college_id"
           FROM "public"."profiles"
          WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid")))))))))));



ALTER TABLE "public"."library_items" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "library_items_account_boundary" ON "public"."library_items" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "library_items_manage" ON "public"."library_items" TO "authenticated" USING (("public"."has_permission"('library.manage'::"text") AND (NOT ("college_id" IS DISTINCT FROM ( SELECT "profiles"."college_id"
   FROM "public"."profiles"
  WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid"))))))) WITH CHECK (("public"."has_permission"('library.manage'::"text") AND (NOT ("college_id" IS DISTINCT FROM ( SELECT "profiles"."college_id"
   FROM "public"."profiles"
  WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid")))))));



CREATE POLICY "library_items_read_active" ON "public"."library_items" FOR SELECT TO "authenticated" USING ((("public"."get_my_role"() IS NOT NULL) AND (("college_id" IS NULL) OR ("college_id" = ( SELECT "profiles"."college_id"
   FROM "public"."profiles"
  WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid")))))));



ALTER TABLE "public"."library_reading_history" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "library_reading_history_account_boundary" ON "public"."library_reading_history" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."library_reservations" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "library_reservations_account_boundary" ON "public"."library_reservations" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "library_reservations_delete_owner_or_librarian" ON "public"."library_reservations" FOR DELETE TO "authenticated" USING ((("user_id" = ( SELECT "auth"."uid"() AS "uid")) OR ("public"."has_permission"('library.manage'::"text") AND (EXISTS ( SELECT 1
   FROM "public"."library_items" "i"
  WHERE (("i"."id" = "library_reservations"."item_id") AND (NOT ("i"."college_id" IS DISTINCT FROM ( SELECT "profiles"."college_id"
           FROM "public"."profiles"
          WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid")))))))))));



CREATE POLICY "library_reservations_insert_owner" ON "public"."library_reservations" FOR INSERT TO "authenticated" WITH CHECK ((("user_id" = ( SELECT "auth"."uid"() AS "uid")) AND ("public"."get_my_role"() IS NOT NULL) AND (EXISTS ( SELECT 1
   FROM "public"."library_items" "i"
  WHERE ("i"."id" = "library_reservations"."item_id")))));



CREATE POLICY "library_reservations_read_owner_or_librarian" ON "public"."library_reservations" FOR SELECT TO "authenticated" USING ((("user_id" = ( SELECT "auth"."uid"() AS "uid")) OR ("public"."has_permission"('library.manage'::"text") AND (EXISTS ( SELECT 1
   FROM "public"."library_items" "i"
  WHERE (("i"."id" = "library_reservations"."item_id") AND (NOT ("i"."college_id" IS DISTINCT FROM ( SELECT "profiles"."college_id"
           FROM "public"."profiles"
          WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid")))))))))));



ALTER TABLE "public"."message_reactions" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "message_reactions_account_boundary" ON "public"."message_reactions" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "message_reactions_delete_self" ON "public"."message_reactions" FOR DELETE TO "authenticated" USING (("user_id" = ( SELECT "auth"."uid"() AS "uid")));



CREATE POLICY "message_reactions_insert_self" ON "public"."message_reactions" FOR INSERT TO "authenticated" WITH CHECK ((("user_id" = ( SELECT "auth"."uid"() AS "uid")) AND (EXISTS ( SELECT 1
   FROM ("public"."messages" "m"
     JOIN "public"."conversation_members" "cm" ON ((("cm"."conversation_id" = "m"."conversation_id") AND ("cm"."user_id" = ( SELECT "auth"."uid"() AS "uid")))))
  WHERE (("m"."id" = "message_reactions"."message_id") AND ("m"."created_at" = "message_reactions"."message_created_at"))))));



CREATE POLICY "message_reactions_read_conversation" ON "public"."message_reactions" FOR SELECT TO "authenticated" USING ((EXISTS ( SELECT 1
   FROM ("public"."messages" "m"
     JOIN "public"."conversation_members" "cm" ON ((("cm"."conversation_id" = "m"."conversation_id") AND ("cm"."user_id" = ( SELECT "auth"."uid"() AS "uid")))))
  WHERE (("m"."id" = "message_reactions"."message_id") AND ("m"."created_at" = "message_reactions"."message_created_at")))));



ALTER TABLE "public"."messages" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "messages_account_boundary" ON "public"."messages" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."messages_future" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "messages_future_account_boundary" ON "public"."messages_future" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "messages_member_insert" ON "public"."messages" FOR INSERT TO "authenticated" WITH CHECK ((("sender_id" = ( SELECT "auth"."uid"() AS "uid")) AND (EXISTS ( SELECT 1
   FROM "public"."conversation_members" "cm"
  WHERE (("cm"."conversation_id" = "messages"."conversation_id") AND ("cm"."user_id" = ( SELECT "auth"."uid"() AS "uid")))))));



CREATE POLICY "messages_member_select" ON "public"."messages" FOR SELECT TO "authenticated" USING ((("deleted_at" IS NULL) AND (EXISTS ( SELECT 1
   FROM "public"."conversation_members" "cm"
  WHERE (("cm"."conversation_id" = "messages"."conversation_id") AND ("cm"."user_id" = ( SELECT "auth"."uid"() AS "uid")))))));



CREATE POLICY "messages_sender_delete" ON "public"."messages" FOR DELETE TO "authenticated" USING (("sender_id" = ( SELECT "auth"."uid"() AS "uid")));



CREATE POLICY "messages_sender_update" ON "public"."messages" FOR UPDATE TO "authenticated" USING ((("sender_id" = ( SELECT "auth"."uid"() AS "uid")) AND ("deleted_at" IS NULL))) WITH CHECK (("sender_id" = ( SELECT "auth"."uid"() AS "uid")));



ALTER TABLE "public"."messages_y2025m01" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "messages_y2025m01_account_boundary" ON "public"."messages_y2025m01" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."messages_y2025m02" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "messages_y2025m02_account_boundary" ON "public"."messages_y2025m02" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."messages_y2025m03" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "messages_y2025m03_account_boundary" ON "public"."messages_y2025m03" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."messages_y2025m04" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "messages_y2025m04_account_boundary" ON "public"."messages_y2025m04" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."messages_y2025m05" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "messages_y2025m05_account_boundary" ON "public"."messages_y2025m05" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."messages_y2025m06" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "messages_y2025m06_account_boundary" ON "public"."messages_y2025m06" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."messages_y2025m07" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "messages_y2025m07_account_boundary" ON "public"."messages_y2025m07" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."messages_y2025m08" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "messages_y2025m08_account_boundary" ON "public"."messages_y2025m08" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."messages_y2025m09" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "messages_y2025m09_account_boundary" ON "public"."messages_y2025m09" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."messages_y2025m10" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "messages_y2025m10_account_boundary" ON "public"."messages_y2025m10" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."messages_y2025m11" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "messages_y2025m11_account_boundary" ON "public"."messages_y2025m11" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."messages_y2025m12" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "messages_y2025m12_account_boundary" ON "public"."messages_y2025m12" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."messages_y2026m01" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "messages_y2026m01_account_boundary" ON "public"."messages_y2026m01" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."messages_y2026m02" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "messages_y2026m02_account_boundary" ON "public"."messages_y2026m02" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."messages_y2026m03" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "messages_y2026m03_account_boundary" ON "public"."messages_y2026m03" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."messages_y2026m04" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "messages_y2026m04_account_boundary" ON "public"."messages_y2026m04" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."messages_y2026m05" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "messages_y2026m05_account_boundary" ON "public"."messages_y2026m05" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."messages_y2026m06" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "messages_y2026m06_account_boundary" ON "public"."messages_y2026m06" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."notif_deliv_future" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "notif_deliv_future_account_boundary" ON "public"."notif_deliv_future" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."notif_deliv_y2025" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "notif_deliv_y2025_account_boundary" ON "public"."notif_deliv_y2025" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."notification_deliveries" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "notification_deliveries_account_boundary" ON "public"."notification_deliveries" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."notification_preferences" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "notification_preferences_account_boundary" ON "public"."notification_preferences" AS RESTRICTIVE TO "authenticated" USING ((( SELECT "public"."get_my_role"() AS "get_my_role") IS NOT NULL)) WITH CHECK ((( SELECT "public"."get_my_role"() AS "get_my_role") IS NOT NULL));



CREATE POLICY "notification_preferences_owner" ON "public"."notification_preferences" TO "authenticated" USING (("user_id" = ( SELECT "auth"."uid"() AS "uid"))) WITH CHECK (("user_id" = ( SELECT "auth"."uid"() AS "uid")));



ALTER TABLE "public"."notifications" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "notifications_account_boundary" ON "public"."notifications" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "notifications_read_owner" ON "public"."notifications" FOR SELECT TO "authenticated" USING ((("user_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('notifications.read'::"text")));



CREATE POLICY "notifications_update_owner" ON "public"."notifications" FOR UPDATE TO "authenticated" USING ((("user_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('notifications.read'::"text"))) WITH CHECK ((("user_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('notifications.read'::"text")));



ALTER TABLE "public"."office_hours" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "office_hours_account_boundary" ON "public"."office_hours" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "office_hours_read_staff_or_course" ON "public"."office_hours" FOR SELECT TO "authenticated" USING ((("professor_id" = ( SELECT "auth"."uid"() AS "uid")) OR (EXISTS ( SELECT 1
   FROM "public"."courses" "c"
  WHERE (("c"."professor_id" = "office_hours"."professor_id") AND "public"."can_access_course"("c"."id"))))));



ALTER TABLE "public"."online_exams" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "online_exams_account_boundary" ON "public"."online_exams" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."payment_transactions" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "payment_transactions_account_boundary" ON "public"."payment_transactions" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."permissions" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "permissions_account_boundary" ON "public"."permissions" AS RESTRICTIVE TO "authenticated" USING ((( SELECT "public"."get_my_role"() AS "get_my_role") IS NOT NULL)) WITH CHECK ((( SELECT "public"."get_my_role"() AS "get_my_role") IS NOT NULL));



CREATE POLICY "permissions_read_catalog" ON "public"."permissions" FOR SELECT TO "authenticated" USING (true);



ALTER TABLE "public"."post_comments" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "post_comments_account_boundary" ON "public"."post_comments" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "post_comments_delete_self_or_post_author" ON "public"."post_comments" FOR DELETE TO "authenticated" USING ((("author_id" = ( SELECT "auth"."uid"() AS "uid")) OR (EXISTS ( SELECT 1
   FROM "public"."posts" "p"
  WHERE (("p"."id" = "post_comments"."post_id") AND ("p"."author_id" = ( SELECT "auth"."uid"() AS "uid")))))));



CREATE POLICY "post_comments_insert_self" ON "public"."post_comments" FOR INSERT TO "authenticated" WITH CHECK ((("author_id" = ( SELECT "auth"."uid"() AS "uid")) AND (EXISTS ( SELECT 1
   FROM "public"."posts" "p"
  WHERE (("p"."id" = "post_comments"."post_id") AND ("p"."deleted_at" IS NULL))))));



CREATE POLICY "post_comments_read_visible_post" ON "public"."post_comments" FOR SELECT TO "authenticated" USING ((("deleted_at" IS NULL) AND (EXISTS ( SELECT 1
   FROM "public"."posts" "p"
  WHERE (("p"."id" = "post_comments"."post_id") AND ("p"."deleted_at" IS NULL))))));



CREATE POLICY "post_comments_update_self" ON "public"."post_comments" FOR UPDATE TO "authenticated" USING ((("author_id" = ( SELECT "auth"."uid"() AS "uid")) AND ("deleted_at" IS NULL))) WITH CHECK ((("author_id" = ( SELECT "auth"."uid"() AS "uid")) AND (EXISTS ( SELECT 1
   FROM "public"."posts" "p"
  WHERE (("p"."id" = "post_comments"."post_id") AND ("p"."deleted_at" IS NULL) AND (("p"."college_id" IS NULL) OR ("p"."college_id" = ( SELECT "profiles"."college_id"
           FROM "public"."profiles"
          WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid"))))) AND (("p"."department_id" IS NULL) OR ("p"."department_id" = ( SELECT "profiles"."department_id"
           FROM "public"."profiles"
          WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid"))))))))));



ALTER TABLE "public"."post_likes" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "post_likes_account_boundary" ON "public"."post_likes" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "post_likes_delete_self" ON "public"."post_likes" FOR DELETE TO "authenticated" USING (("user_id" = ( SELECT "auth"."uid"() AS "uid")));



CREATE POLICY "post_likes_insert_self" ON "public"."post_likes" FOR INSERT TO "authenticated" WITH CHECK ((("user_id" = ( SELECT "auth"."uid"() AS "uid")) AND (EXISTS ( SELECT 1
   FROM "public"."posts" "p"
  WHERE (("p"."id" = "post_likes"."post_id") AND ("p"."deleted_at" IS NULL))))));



CREATE POLICY "post_likes_read_visible_post" ON "public"."post_likes" FOR SELECT TO "authenticated" USING ((EXISTS ( SELECT 1
   FROM "public"."posts" "p"
  WHERE (("p"."id" = "post_likes"."post_id") AND ("p"."deleted_at" IS NULL)))));



ALTER TABLE "public"."posts" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "posts_account_boundary" ON "public"."posts" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "posts_delete_author" ON "public"."posts" FOR DELETE TO "authenticated" USING (("author_id" = ( SELECT "auth"."uid"() AS "uid")));



CREATE POLICY "posts_insert_author_permission" ON "public"."posts" FOR INSERT TO "authenticated" WITH CHECK ((("author_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('posts.create'::"text") AND (("college_id" IS NOT NULL) OR ("department_id" IS NOT NULL) OR "public"."has_permission"('colleges.manage'::"text")) AND (("college_id" IS NULL) OR ("college_id" = ( SELECT "profiles"."college_id"
   FROM "public"."profiles"
  WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid"))))) AND (("department_id" IS NULL) OR ("department_id" = ( SELECT "profiles"."department_id"
   FROM "public"."profiles"
  WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid")))))));



CREATE POLICY "posts_read_active" ON "public"."posts" FOR SELECT TO "authenticated" USING ((("deleted_at" IS NULL) AND (("college_id" IS NULL) OR (EXISTS ( SELECT 1
   FROM "public"."profiles" "p"
  WHERE (("p"."id" = ( SELECT "auth"."uid"() AS "uid")) AND ("p"."college_id" = "posts"."college_id"))))) AND (("department_id" IS NULL) OR ("department_id" = ( SELECT "profiles"."department_id"
   FROM "public"."profiles"
  WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid")))))));



CREATE POLICY "posts_update_author" ON "public"."posts" FOR UPDATE TO "authenticated" USING ((("author_id" = ( SELECT "auth"."uid"() AS "uid")) AND ("deleted_at" IS NULL))) WITH CHECK ((("author_id" = ( SELECT "auth"."uid"() AS "uid")) AND (("college_id" IS NOT NULL) OR ("department_id" IS NOT NULL) OR "public"."has_permission"('colleges.manage'::"text")) AND (("college_id" IS NULL) OR ("college_id" = ( SELECT "profiles"."college_id"
   FROM "public"."profiles"
  WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid"))))) AND (("department_id" IS NULL) OR ("department_id" = ( SELECT "profiles"."department_id"
   FROM "public"."profiles"
  WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid")))))));



CREATE POLICY "prerequisites_manage_scope" ON "public"."course_prerequisites" TO "authenticated" USING ("public"."can_manage_course"("course_id")) WITH CHECK (("public"."can_manage_course"("course_id") AND "public"."can_manage_course"("prerequisite_course_id")));



CREATE POLICY "prerequisites_read_course" ON "public"."course_prerequisites" FOR SELECT TO "authenticated" USING (("public"."can_access_course"("course_id") OR "public"."can_browse_course_catalog"("course_id")));



ALTER TABLE "public"."professor_details" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "professor_details_account_boundary" ON "public"."professor_details" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "professor_details_read_active" ON "public"."professor_details" FOR SELECT TO "authenticated" USING ((("public"."get_my_role"() IS NOT NULL) AND (EXISTS ( SELECT 1
   FROM "public"."profiles" "p"
  WHERE (("p"."id" = "professor_details"."id") AND "p"."is_active" AND (NOT "p"."is_banned") AND ("p"."deleted_at" IS NULL))))));



ALTER TABLE "public"."profiles" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "profiles_account_boundary" ON "public"."profiles" AS RESTRICTIVE TO "authenticated" USING ((( SELECT "public"."get_my_role"() AS "get_my_role") IS NOT NULL)) WITH CHECK ((( SELECT "public"."get_my_role"() AS "get_my_role") IS NOT NULL));



CREATE POLICY "profiles_select_active" ON "public"."profiles" FOR SELECT TO "authenticated" USING ((("id" = ( SELECT "auth"."uid"() AS "uid")) OR ("public"."has_permission"('profiles.read'::"text") AND "is_active" AND (NOT "is_banned") AND ("deleted_at" IS NULL))));



CREATE POLICY "profiles_update_self" ON "public"."profiles" FOR UPDATE TO "authenticated" USING ((("id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('profiles.self_edit'::"text"))) WITH CHECK ((("id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('profiles.self_edit'::"text")));



ALTER TABLE "public"."question_options" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "question_options_account_boundary" ON "public"."question_options" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."registration_request_courses" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "registration_request_courses_account_boundary" ON "public"."registration_request_courses" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "registration_request_courses_delete_pending_owner" ON "public"."registration_request_courses" FOR DELETE TO "authenticated" USING ((EXISTS ( SELECT 1
   FROM "public"."registration_requests" "rr"
  WHERE (("rr"."id" = "registration_request_courses"."request_id") AND ("rr"."student_id" = ( SELECT "auth"."uid"() AS "uid")) AND ("rr"."status" = 'pending'::"public"."enrollment_status") AND "public"."has_permission"('courses.enroll'::"text")))));



CREATE POLICY "registration_request_courses_insert_pending_owner" ON "public"."registration_request_courses" FOR INSERT TO "authenticated" WITH CHECK (((EXISTS ( SELECT 1
   FROM "public"."registration_requests" "rr"
  WHERE (("rr"."id" = "registration_request_courses"."request_id") AND ("rr"."student_id" = ( SELECT "auth"."uid"() AS "uid")) AND ("rr"."status" = 'pending'::"public"."enrollment_status") AND "public"."has_permission"('courses.enroll'::"text")))) AND "public"."can_request_course_enrollment"("course_id") AND "public"."has_satisfied_course_prerequisites"(( SELECT "auth"."uid"() AS "uid"), "course_id")));



CREATE POLICY "registration_request_courses_read_related" ON "public"."registration_request_courses" FOR SELECT TO "authenticated" USING ((EXISTS ( SELECT 1
   FROM "public"."registration_requests" "rr"
  WHERE (("rr"."id" = "registration_request_courses"."request_id") AND (("rr"."student_id" = ( SELECT "auth"."uid"() AS "uid")) OR ("rr"."advisor_id" = ( SELECT "auth"."uid"() AS "uid")) OR "public"."can_review_student"("rr"."student_id"))))));



ALTER TABLE "public"."registration_requests" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "registration_requests_account_boundary" ON "public"."registration_requests" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "registration_requests_delete_pending_owner" ON "public"."registration_requests" FOR DELETE TO "authenticated" USING ((("student_id" = ( SELECT "auth"."uid"() AS "uid")) AND ("status" = 'pending'::"public"."enrollment_status") AND "public"."has_permission"('courses.enroll'::"text")));



CREATE POLICY "registration_requests_insert_owner" ON "public"."registration_requests" FOR INSERT TO "authenticated" WITH CHECK ((("student_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('courses.enroll'::"text") AND ("status" = 'pending'::"public"."enrollment_status") AND ("reviewed_at" IS NULL) AND (NOT ("advisor_id" IS DISTINCT FROM ( SELECT "profiles"."advisor_id"
   FROM "public"."profiles"
  WHERE ("profiles"."id" = ( SELECT "auth"."uid"() AS "uid")))))));



CREATE POLICY "registration_requests_read_owner_or_reviewer" ON "public"."registration_requests" FOR SELECT TO "authenticated" USING (((("student_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('courses.enroll'::"text")) OR (("advisor_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('students.advise'::"text")) OR "public"."can_review_student"("student_id")));



CREATE POLICY "registration_requests_update_review" ON "public"."registration_requests" FOR UPDATE TO "authenticated" USING (((("advisor_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('students.advise'::"text")) OR ("public"."has_permission"('registration.review'::"text") AND "public"."can_review_student"("student_id")))) WITH CHECK (((("advisor_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('students.advise'::"text")) OR ("public"."has_permission"('registration.review'::"text") AND "public"."can_review_student"("student_id"))));



ALTER TABLE "public"."role_definitions" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "role_definitions_account_boundary" ON "public"."role_definitions" AS RESTRICTIVE TO "authenticated" USING ((( SELECT "public"."get_my_role"() AS "get_my_role") IS NOT NULL)) WITH CHECK ((( SELECT "public"."get_my_role"() AS "get_my_role") IS NOT NULL));



CREATE POLICY "role_definitions_read_active" ON "public"."role_definitions" FOR SELECT TO "authenticated" USING ("is_active");



ALTER TABLE "public"."role_permissions" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "role_permissions_account_boundary" ON "public"."role_permissions" AS RESTRICTIVE TO "authenticated" USING ((( SELECT "public"."get_my_role"() AS "get_my_role") IS NOT NULL)) WITH CHECK ((( SELECT "public"."get_my_role"() AS "get_my_role") IS NOT NULL));



CREATE POLICY "role_permissions_read_catalog" ON "public"."role_permissions" FOR SELECT TO "authenticated" USING (true);



ALTER TABLE "public"."schedules" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "schedules_account_boundary" ON "public"."schedules" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "schedules_manage_scope" ON "public"."schedules" TO "authenticated" USING (("public"."can_manage_course"("course_id") OR ("public"."has_permission"('schedules.manage'::"text") AND "public"."can_teach_course"("course_id")))) WITH CHECK (("public"."can_manage_course"("course_id") OR ("public"."has_permission"('schedules.manage'::"text") AND "public"."can_teach_course"("course_id"))));



CREATE POLICY "schedules_read_course" ON "public"."schedules" FOR SELECT TO "authenticated" USING (("public"."can_access_course"("course_id") OR "public"."can_browse_course_catalog"("course_id")));



ALTER TABLE "public"."scholarship_applications" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "scholarship_applications_account_boundary" ON "public"."scholarship_applications" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "scholarship_apps_insert_owner" ON "public"."scholarship_applications" FOR INSERT TO "authenticated" WITH CHECK ((("student_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('finance.read'::"text")));



CREATE POLICY "scholarship_apps_read_owner_or_manager" ON "public"."scholarship_applications" FOR SELECT TO "authenticated" USING ((("student_id" = ( SELECT "auth"."uid"() AS "uid")) OR ("public"."has_permission"('finance.read'::"text") AND "public"."can_review_student"("student_id"))));



CREATE POLICY "scholarship_apps_update_manager" ON "public"."scholarship_applications" FOR UPDATE TO "authenticated" USING (("public"."has_permission"('finance.read'::"text") AND "public"."can_review_student"("student_id"))) WITH CHECK (("public"."has_permission"('finance.read'::"text") AND "public"."can_review_student"("student_id")));



ALTER TABLE "public"."scholarships" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "scholarships_account_boundary" ON "public"."scholarships" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "scholarships_manage_permission" ON "public"."scholarships" TO "authenticated" USING (("public"."has_permission"('finance.read'::"text") AND "public"."has_permission"('colleges.manage'::"text"))) WITH CHECK (("public"."has_permission"('finance.read'::"text") AND "public"."has_permission"('colleges.manage'::"text")));



CREATE POLICY "scholarships_read_active" ON "public"."scholarships" FOR SELECT TO "authenticated" USING (("is_active" AND "public"."has_permission"('finance.read'::"text")));



CREATE POLICY "sections_manage_scope" ON "public"."course_sections" TO "authenticated" USING ("public"."can_manage_course"("course_id")) WITH CHECK ("public"."can_manage_course"("course_id"));



CREATE POLICY "sections_read_course" ON "public"."course_sections" FOR SELECT TO "authenticated" USING (("public"."can_access_course"("course_id") OR "public"."can_browse_course_catalog"("course_id")));



ALTER TABLE "public"."semester_gpa" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "semester_gpa_account_boundary" ON "public"."semester_gpa" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "semester_gpa_read_owner_or_reviewer" ON "public"."semester_gpa" FOR SELECT TO "authenticated" USING (((("student_id" = ( SELECT "auth"."uid"() AS "uid")) AND "is_official" AND "public"."has_permission"('grades.read'::"text")) OR "public"."can_review_student"("student_id")));



ALTER TABLE "public"."semesters" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "semesters_account_boundary" ON "public"."semesters" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "semesters_manage_university" ON "public"."semesters" TO "authenticated" USING ("public"."has_permission"('colleges.manage'::"text")) WITH CHECK ("public"."has_permission"('colleges.manage'::"text"));



CREATE POLICY "semesters_read_active" ON "public"."semesters" FOR SELECT TO "authenticated" USING (("is_active" AND ("public"."get_my_role"() IS NOT NULL)));



ALTER TABLE "public"."shared_files" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "shared_files_account_boundary" ON "public"."shared_files" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "shared_files_delete_owner" ON "public"."shared_files" FOR DELETE TO "authenticated" USING (("uploader_id" = ( SELECT "auth"."uid"() AS "uid")));



CREATE POLICY "shared_files_insert_owner" ON "public"."shared_files" FOR INSERT TO "authenticated" WITH CHECK ((("uploader_id" = ( SELECT "auth"."uid"() AS "uid")) AND ("course_id" IS NOT NULL) AND "public"."has_permission"('materials.upload'::"text") AND ("public"."can_teach_course"("course_id") OR "public"."can_manage_course"("course_id")) AND "public"."course_file_path_matches"("file_path", "course_id", "uploader_id", "id")));



CREATE POLICY "shared_files_read_course" ON "public"."shared_files" FOR SELECT TO "authenticated" USING ((("deleted_at" IS NULL) AND ("course_id" IS NOT NULL) AND "public"."course_file_path_matches"("file_path", "course_id", "uploader_id", "id") AND ((("uploader_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('materials.upload'::"text")) OR ("is_public" AND "public"."has_permission"('materials.read'::"text") AND "public"."can_access_course"("course_id")))));



CREATE POLICY "shared_files_update_owner" ON "public"."shared_files" FOR UPDATE TO "authenticated" USING ((("uploader_id" = ( SELECT "auth"."uid"() AS "uid")) AND ("course_id" IS NOT NULL) AND "public"."has_permission"('materials.upload'::"text") AND ("public"."can_teach_course"("course_id") OR "public"."can_manage_course"("course_id")) AND "public"."course_file_path_matches"("file_path", "course_id", "uploader_id", "id"))) WITH CHECK ((("uploader_id" = ( SELECT "auth"."uid"() AS "uid")) AND ("course_id" IS NOT NULL) AND "public"."has_permission"('materials.upload'::"text") AND ("public"."can_teach_course"("course_id") OR "public"."can_manage_course"("course_id")) AND "public"."course_file_path_matches"("file_path", "course_id", "uploader_id", "id")));



ALTER TABLE "public"."student_course_registrations" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "student_course_registrations_account_boundary" ON "public"."student_course_registrations" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "student_course_regs_delete_owner" ON "public"."student_course_registrations" FOR DELETE TO "authenticated" USING ((("student_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('courses.enroll'::"text")));



CREATE POLICY "student_course_regs_insert_owner" ON "public"."student_course_registrations" FOR INSERT TO "authenticated" WITH CHECK ((("student_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."can_request_course_enrollment"("course_id") AND "public"."has_satisfied_course_prerequisites"("student_id", "course_id")));



CREATE POLICY "student_course_regs_read_owner_or_reviewer" ON "public"."student_course_registrations" FOR SELECT TO "authenticated" USING (((("student_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('courses.enroll'::"text")) OR "public"."can_review_student"("student_id") OR "public"."can_manage_course"("course_id")));



CREATE POLICY "student_course_regs_update_owner" ON "public"."student_course_registrations" FOR UPDATE TO "authenticated" USING ((("student_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('courses.enroll'::"text"))) WITH CHECK ((("student_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."can_request_course_enrollment"("course_id") AND "public"."has_satisfied_course_prerequisites"("student_id", "course_id")));



ALTER TABLE "public"."student_groups" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "student_groups_account_boundary" ON "public"."student_groups" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "student_groups_manage_teacher" ON "public"."student_groups" TO "authenticated" USING ((("professor_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('groups.manage'::"text"))) WITH CHECK ((("professor_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('groups.manage'::"text") AND (("course_id" IS NULL) OR "public"."can_teach_course"("course_id"))));



CREATE POLICY "student_groups_read_member_or_teacher" ON "public"."student_groups" FOR SELECT TO "authenticated" USING ((("public"."get_my_role"() IS NOT NULL) AND (("professor_id" = ( SELECT "auth"."uid"() AS "uid")) OR "public"."can_access_course"("course_id") OR (("course_id" IS NULL) AND "is_active" AND (EXISTS ( SELECT 1
   FROM ("public"."profiles" "owner"
     JOIN "public"."profiles" "actor" ON (("actor"."id" = ( SELECT "auth"."uid"() AS "uid"))))
  WHERE (("owner"."id" = "student_groups"."professor_id") AND (("owner"."college_id" IS NULL) OR ("owner"."college_id" = "actor"."college_id")))))))));



ALTER TABLE "public"."student_registrations" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "student_registrations_account_boundary" ON "public"."student_registrations" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "student_registrations_delete_owner" ON "public"."student_registrations" FOR DELETE TO "authenticated" USING ((("student_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('courses.enroll'::"text")));



CREATE POLICY "student_registrations_read_owner_or_reviewer" ON "public"."student_registrations" FOR SELECT TO "authenticated" USING (((("student_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('courses.enroll'::"text")) OR "public"."can_review_student"("student_id")));



CREATE POLICY "student_registrations_update_owner" ON "public"."student_registrations" FOR UPDATE TO "authenticated" USING ((("student_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('courses.enroll'::"text"))) WITH CHECK ((("student_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('courses.enroll'::"text")));



CREATE POLICY "student_registrations_write_owner" ON "public"."student_registrations" FOR INSERT TO "authenticated" WITH CHECK ((("student_id" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."has_permission"('courses.enroll'::"text")));



CREATE POLICY "subsections_manage_scope" ON "public"."course_sub_sections" TO "authenticated" USING ((EXISTS ( SELECT 1
   FROM "public"."course_sections" "s"
  WHERE (("s"."id" = "course_sub_sections"."section_id") AND "public"."can_manage_course"("s"."course_id"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM "public"."course_sections" "s"
  WHERE (("s"."id" = "course_sub_sections"."section_id") AND "public"."can_manage_course"("s"."course_id")))));



CREATE POLICY "subsections_read_course" ON "public"."course_sub_sections" FOR SELECT TO "authenticated" USING ((EXISTS ( SELECT 1
   FROM "public"."course_sections" "s"
  WHERE (("s"."id" = "course_sub_sections"."section_id") AND ("public"."can_access_course"("s"."course_id") OR "public"."can_browse_course_catalog"("s"."course_id"))))));



ALTER TABLE "public"."system_settings" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "system_settings_account_boundary" ON "public"."system_settings" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."teaching_assistants" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "teaching_assistants_account_boundary" ON "public"."teaching_assistants" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "teaching_assistants_manage_scope" ON "public"."teaching_assistants" TO "authenticated" USING (("public"."has_permission"('teaching_assistants.manage'::"text") AND ("public"."can_teach_course"("course_id") OR "public"."can_manage_course"("course_id")))) WITH CHECK (("public"."has_permission"('teaching_assistants.manage'::"text") AND ("public"."can_teach_course"("course_id") OR "public"."can_manage_course"("course_id"))));



CREATE POLICY "teaching_assistants_read_scope" ON "public"."teaching_assistants" FOR SELECT TO "authenticated" USING ((("public"."get_my_role"() IS NOT NULL) AND (("profile_id" = ( SELECT "auth"."uid"() AS "uid")) OR ("professor_id" = ( SELECT "auth"."uid"() AS "uid")) OR "public"."can_access_course"("course_id") OR (("course_id" IS NULL) AND "public"."has_permission"('teaching_assistants.manage'::"text") AND (EXISTS ( SELECT 1
   FROM ("public"."profiles" "actor"
     JOIN "public"."profiles" "target" ON (("target"."id" = "teaching_assistants"."profile_id")))
  WHERE (("actor"."id" = ( SELECT "auth"."uid"() AS "uid")) AND ("actor"."department_id" = "target"."department_id"))))) OR (("course_id" IS NULL) AND "public"."can_manage_department"(( SELECT "profiles"."department_id"
   FROM "public"."profiles"
  WHERE ("profiles"."id" = "teaching_assistants"."profile_id")))))));



ALTER TABLE "public"."user_preferences" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "user_preferences_account_boundary" ON "public"."user_preferences" AS RESTRICTIVE TO "authenticated" USING ((( SELECT "public"."get_my_role"() AS "get_my_role") IS NOT NULL)) WITH CHECK ((( SELECT "public"."get_my_role"() AS "get_my_role") IS NOT NULL));



CREATE POLICY "user_preferences_owner" ON "public"."user_preferences" TO "authenticated" USING (("user_id" = ( SELECT "auth"."uid"() AS "uid"))) WITH CHECK (("user_id" = ( SELECT "auth"."uid"() AS "uid")));



ALTER TABLE "public"."user_roles" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "user_roles_account_boundary" ON "public"."user_roles" AS RESTRICTIVE TO "authenticated" USING ((( SELECT "public"."get_my_role"() AS "get_my_role") IS NOT NULL)) WITH CHECK ((( SELECT "public"."get_my_role"() AS "get_my_role") IS NOT NULL));



CREATE POLICY "user_roles_read_self" ON "public"."user_roles" FOR SELECT TO "authenticated" USING (("user_id" = ( SELECT "auth"."uid"() AS "uid")));



ALTER TABLE "public"."user_sessions" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "user_sessions_account_boundary" ON "public"."user_sessions" AS RESTRICTIVE TO "authenticated" USING ((( SELECT "public"."get_my_role"() AS "get_my_role") IS NOT NULL)) WITH CHECK ((( SELECT "public"."get_my_role"() AS "get_my_role") IS NOT NULL));



CREATE POLICY "user_sessions_owner" ON "public"."user_sessions" TO "authenticated" USING (("user_id" = ( SELECT "auth"."uid"() AS "uid"))) WITH CHECK (("user_id" = ( SELECT "auth"."uid"() AS "uid")));



CREATE POLICY "virtual_class_att_manage_teacher" ON "public"."virtual_class_attendance" TO "authenticated" USING ((EXISTS ( SELECT 1
   FROM "public"."virtual_classes" "vc"
  WHERE (("vc"."id" = "virtual_class_attendance"."virtual_class_id") AND "public"."can_teach_course"("vc"."course_id") AND "public"."has_permission"('attendance.manage'::"text"))))) WITH CHECK ((EXISTS ( SELECT 1
   FROM ("public"."virtual_classes" "vc"
     JOIN "public"."enrollments" "e" ON ((("e"."course_id" = "vc"."course_id") AND ("e"."student_id" = "virtual_class_attendance"."student_id") AND ("e"."status" = 'approved'::"public"."enrollment_status") AND ("e"."semester" = "vc"."semester"))))
  WHERE (("vc"."id" = "virtual_class_attendance"."virtual_class_id") AND "public"."can_teach_course"("vc"."course_id") AND "public"."has_permission"('attendance.manage'::"text")))));



CREATE POLICY "virtual_class_att_read_self_or_staff" ON "public"."virtual_class_attendance" FOR SELECT TO "authenticated" USING ((("student_id" = ( SELECT "auth"."uid"() AS "uid")) OR (EXISTS ( SELECT 1
   FROM "public"."virtual_classes" "vc"
  WHERE (("vc"."id" = "virtual_class_attendance"."virtual_class_id") AND "public"."can_teach_course"("vc"."course_id"))))));



ALTER TABLE "public"."virtual_class_attendance" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "virtual_class_attendance_account_boundary" ON "public"."virtual_class_attendance" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



ALTER TABLE "public"."virtual_classes" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "virtual_classes_account_boundary" ON "public"."virtual_classes" AS RESTRICTIVE TO "authenticated" USING (( SELECT "public"."is_active_university_member"() AS "is_active_university_member")) WITH CHECK (( SELECT "public"."is_active_university_member"() AS "is_active_university_member"));



CREATE POLICY "virtual_classes_manage_teacher" ON "public"."virtual_classes" TO "authenticated" USING ((("created_by" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."can_teach_course"("course_id"))) WITH CHECK ((("created_by" = ( SELECT "auth"."uid"() AS "uid")) AND "public"."can_teach_course"("course_id")));



CREATE POLICY "virtual_classes_read_course" ON "public"."virtual_classes" FOR SELECT TO "authenticated" USING ("public"."can_access_course"("course_id"));



CREATE POLICY "avatars_owner_delete" ON "storage"."objects" FOR DELETE TO "authenticated" USING ((("bucket_id" = 'avatars'::"text") AND (("storage"."foldername"("name"))[1] = (( SELECT "auth"."uid"() AS "uid"))::"text")));



CREATE POLICY "avatars_owner_insert" ON "storage"."objects" FOR INSERT TO "authenticated" WITH CHECK ((("bucket_id" = 'avatars'::"text") AND (("storage"."foldername"("name"))[1] = (( SELECT "auth"."uid"() AS "uid"))::"text")));



CREATE POLICY "avatars_owner_update" ON "storage"."objects" FOR UPDATE TO "authenticated" USING ((("bucket_id" = 'avatars'::"text") AND (("storage"."foldername"("name"))[1] = (( SELECT "auth"."uid"() AS "uid"))::"text"))) WITH CHECK ((("bucket_id" = 'avatars'::"text") AND (("storage"."foldername"("name"))[1] = (( SELECT "auth"."uid"() AS "uid"))::"text")));



CREATE POLICY "avatars_public_read" ON "storage"."objects" FOR SELECT USING (("bucket_id" = 'avatars'::"text"));



ALTER TABLE "storage"."buckets" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "storage"."buckets_analytics" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "storage"."buckets_vectors" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "chat_media_member_insert" ON "storage"."objects" FOR INSERT TO "authenticated" WITH CHECK ((("bucket_id" = 'chat_media'::"text") AND (("storage"."foldername"("name"))[2] = (( SELECT "auth"."uid"() AS "uid"))::"text") AND "public"."can_access_storage_conversation"(("storage"."foldername"("name"))[1])));



CREATE POLICY "chat_media_member_read" ON "storage"."objects" FOR SELECT TO "authenticated" USING ((("bucket_id" = 'chat_media'::"text") AND "public"."can_access_storage_conversation"(("storage"."foldername"("name"))[1])));



CREATE POLICY "chat_media_owner_delete" ON "storage"."objects" FOR DELETE TO "authenticated" USING ((("bucket_id" = 'chat_media'::"text") AND (("storage"."foldername"("name"))[2] = (( SELECT "auth"."uid"() AS "uid"))::"text") AND "public"."can_access_storage_conversation"(("storage"."foldername"("name"))[1])));



CREATE POLICY "chat_media_owner_update" ON "storage"."objects" FOR UPDATE TO "authenticated" USING ((("bucket_id" = 'chat_media'::"text") AND (("storage"."foldername"("name"))[2] = (( SELECT "auth"."uid"() AS "uid"))::"text") AND "public"."can_access_storage_conversation"(("storage"."foldername"("name"))[1]))) WITH CHECK ((("bucket_id" = 'chat_media'::"text") AND (("storage"."foldername"("name"))[2] = (( SELECT "auth"."uid"() AS "uid"))::"text") AND "public"."can_access_storage_conversation"(("storage"."foldername"("name"))[1])));



CREATE POLICY "course_files_owner_delete" ON "storage"."objects" FOR DELETE TO "authenticated" USING ((("bucket_id" = 'course_files'::"text") AND ("array_length"("string_to_array"("name", '/'::"text"), 1) = 4) AND (("storage"."foldername"("name"))[2] = (( SELECT "auth"."uid"() AS "uid"))::"text") AND (("storage"."foldername"("name"))[3] ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'::"text") AND "public"."can_upload_storage_course_file"(("storage"."foldername"("name"))[1])));



CREATE POLICY "course_files_owner_update" ON "storage"."objects" FOR UPDATE TO "authenticated" USING ((("bucket_id" = 'course_files'::"text") AND ("array_length"("string_to_array"("name", '/'::"text"), 1) = 4) AND (("storage"."foldername"("name"))[2] = (( SELECT "auth"."uid"() AS "uid"))::"text") AND (("storage"."foldername"("name"))[3] ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'::"text") AND ("storage"."filename"("name") <> ''::"text") AND "public"."can_upload_storage_course_file"(("storage"."foldername"("name"))[1]) AND (EXISTS ( SELECT 1
   FROM "public"."shared_files" "sf"
  WHERE (("sf"."file_path" = "objects"."name") AND ("sf"."uploader_id" = ( SELECT "auth"."uid"() AS "uid")) AND ("sf"."deleted_at" IS NULL) AND "public"."course_file_path_matches"("sf"."file_path", "sf"."course_id", "sf"."uploader_id", "sf"."id")))))) WITH CHECK ((("bucket_id" = 'course_files'::"text") AND ("array_length"("string_to_array"("name", '/'::"text"), 1) = 4) AND (("storage"."foldername"("name"))[2] = (( SELECT "auth"."uid"() AS "uid"))::"text") AND (("storage"."foldername"("name"))[3] ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'::"text") AND ("storage"."filename"("name") <> ''::"text") AND "public"."can_upload_storage_course_file"(("storage"."foldername"("name"))[1]) AND (EXISTS ( SELECT 1
   FROM "public"."shared_files" "sf"
  WHERE (("sf"."file_path" = "objects"."name") AND ("sf"."uploader_id" = ( SELECT "auth"."uid"() AS "uid")) AND ("sf"."deleted_at" IS NULL) AND "public"."course_file_path_matches"("sf"."file_path", "sf"."course_id", "sf"."uploader_id", "sf"."id"))))));



CREATE POLICY "course_files_scoped_read" ON "storage"."objects" FOR SELECT TO "authenticated" USING ((("bucket_id" = 'course_files'::"text") AND (EXISTS ( SELECT 1
   FROM "public"."shared_files" "sf"
  WHERE (("sf"."file_path" = "objects"."name") AND ("sf"."deleted_at" IS NULL) AND "public"."course_file_path_matches"("sf"."file_path", "sf"."course_id", "sf"."uploader_id", "sf"."id") AND (("sf"."uploader_id" = ( SELECT "auth"."uid"() AS "uid")) OR ("sf"."is_public" AND "public"."can_access_course"("sf"."course_id"))))))));



CREATE POLICY "course_files_teacher_insert" ON "storage"."objects" FOR INSERT TO "authenticated" WITH CHECK ((("bucket_id" = 'course_files'::"text") AND ("array_length"("string_to_array"("name", '/'::"text"), 1) = 4) AND (("storage"."foldername"("name"))[2] = (( SELECT "auth"."uid"() AS "uid"))::"text") AND (("storage"."foldername"("name"))[3] ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'::"text") AND ("storage"."filename"("name") <> ''::"text") AND "public"."can_upload_storage_course_file"(("storage"."foldername"("name"))[1])));



ALTER TABLE "storage"."iceberg_namespaces" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "storage"."iceberg_tables" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "storage"."migrations" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "storage"."objects" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "objects_account_delete_boundary" ON "storage"."objects" AS RESTRICTIVE FOR DELETE TO "authenticated" USING (((( SELECT "public"."get_my_role"() AS "get_my_role") IS NOT NULL) AND (("bucket_id" = 'avatars'::"text") OR ( SELECT "public"."is_active_university_member"() AS "is_active_university_member"))));



CREATE POLICY "objects_account_insert_boundary" ON "storage"."objects" AS RESTRICTIVE FOR INSERT TO "authenticated" WITH CHECK (((( SELECT "public"."get_my_role"() AS "get_my_role") IS NOT NULL) AND (("bucket_id" = 'avatars'::"text") OR ( SELECT "public"."is_active_university_member"() AS "is_active_university_member"))));



CREATE POLICY "objects_account_read_boundary" ON "storage"."objects" AS RESTRICTIVE FOR SELECT TO "authenticated" USING ((("bucket_id" = 'avatars'::"text") OR ( SELECT "public"."is_active_university_member"() AS "is_active_university_member")));



CREATE POLICY "objects_account_update_boundary" ON "storage"."objects" AS RESTRICTIVE FOR UPDATE TO "authenticated" USING (((( SELECT "public"."get_my_role"() AS "get_my_role") IS NOT NULL) AND (("bucket_id" = 'avatars'::"text") OR ( SELECT "public"."is_active_university_member"() AS "is_active_university_member")))) WITH CHECK (((( SELECT "public"."get_my_role"() AS "get_my_role") IS NOT NULL) AND (("bucket_id" = 'avatars'::"text") OR ( SELECT "public"."is_active_university_member"() AS "is_active_university_member"))));



CREATE POLICY "post_media_owner_delete" ON "storage"."objects" FOR DELETE TO "authenticated" USING ((("bucket_id" = 'post_media'::"text") AND (("storage"."foldername"("name"))[1] = (( SELECT "auth"."uid"() AS "uid"))::"text")));



CREATE POLICY "post_media_owner_insert" ON "storage"."objects" FOR INSERT TO "authenticated" WITH CHECK ((("bucket_id" = 'post_media'::"text") AND (("storage"."foldername"("name"))[1] = (( SELECT "auth"."uid"() AS "uid"))::"text") AND "public"."has_permission"('posts.create'::"text")));



CREATE POLICY "post_media_owner_update" ON "storage"."objects" FOR UPDATE TO "authenticated" USING ((("bucket_id" = 'post_media'::"text") AND (("storage"."foldername"("name"))[1] = (( SELECT "auth"."uid"() AS "uid"))::"text") AND "public"."has_permission"('posts.create'::"text"))) WITH CHECK ((("bucket_id" = 'post_media'::"text") AND (("storage"."foldername"("name"))[1] = (( SELECT "auth"."uid"() AS "uid"))::"text") AND "public"."has_permission"('posts.create'::"text")));



CREATE POLICY "post_media_visible_post_read" ON "storage"."objects" FOR SELECT TO "authenticated" USING ((("bucket_id" = 'post_media'::"text") AND ((("storage"."foldername"("name"))[1] = (( SELECT "auth"."uid"() AS "uid"))::"text") OR (EXISTS ( SELECT 1
   FROM "public"."posts" "p",
    LATERAL "unnest"("p"."media_urls") "stored_media"("stored_media")
  WHERE ("regexp_replace"("stored_media"."stored_media", '^.*/post_media/'::"text", ''::"text") = "objects"."name"))))));



ALTER TABLE "storage"."s3_multipart_uploads" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "storage"."s3_multipart_uploads_parts" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "storage"."vector_indexes" ENABLE ROW LEVEL SECURITY;


GRANT USAGE ON SCHEMA "public" TO "postgres";
GRANT USAGE ON SCHEMA "public" TO "anon";
GRANT USAGE ON SCHEMA "public" TO "authenticated";
GRANT USAGE ON SCHEMA "public" TO "service_role";



GRANT USAGE ON SCHEMA "storage" TO "postgres" WITH GRANT OPTION;
GRANT USAGE ON SCHEMA "storage" TO "anon";
GRANT USAGE ON SCHEMA "storage" TO "authenticated";
GRANT USAGE ON SCHEMA "storage" TO "service_role";
GRANT ALL ON SCHEMA "storage" TO "supabase_storage_admin" WITH GRANT OPTION;
GRANT ALL ON SCHEMA "storage" TO "dashboard_user";



REVOKE ALL ON FUNCTION "public"."assign_student_advisor"("p_student_id" "uuid", "p_advisor_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."assign_student_advisor"("p_student_id" "uuid", "p_advisor_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."assign_student_advisor"("p_student_id" "uuid", "p_advisor_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."can_access_course"("p_course_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."can_access_course"("p_course_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."can_access_course"("p_course_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."can_access_storage_conversation"("p_conversation_id" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."can_access_storage_conversation"("p_conversation_id" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."can_access_storage_conversation"("p_conversation_id" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."can_browse_course_catalog"("p_course_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."can_browse_course_catalog"("p_course_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."can_browse_course_catalog"("p_course_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."can_manage_college_departments"("p_college_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."can_manage_college_departments"("p_college_id" "uuid") TO "service_role";
GRANT ALL ON FUNCTION "public"."can_manage_college_departments"("p_college_id" "uuid") TO "authenticated";



REVOKE ALL ON FUNCTION "public"."can_manage_course"("p_course_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."can_manage_course"("p_course_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."can_manage_course"("p_course_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."can_manage_course_department"("p_department_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."can_manage_course_department"("p_department_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."can_manage_course_department"("p_department_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."can_manage_department"("p_department_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."can_manage_department"("p_department_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."can_manage_department"("p_department_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."can_manage_registration_course"("p_student_id" "uuid", "p_course_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."can_manage_registration_course"("p_student_id" "uuid", "p_course_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."can_manage_registration_course"("p_student_id" "uuid", "p_course_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."can_request_course_enrollment"("p_course_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."can_request_course_enrollment"("p_course_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."can_request_course_enrollment"("p_course_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."can_review_student"("p_student_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."can_review_student"("p_student_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."can_review_student"("p_student_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."can_teach_course"("p_course_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."can_teach_course"("p_course_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."can_teach_course"("p_course_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."can_upload_storage_course_file"("p_course_id" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."can_upload_storage_course_file"("p_course_id" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."can_upload_storage_course_file"("p_course_id" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."course_file_path_matches"("p_file_path" "text", "p_course_id" "uuid", "p_uploader_id" "uuid", "p_file_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."course_file_path_matches"("p_file_path" "text", "p_course_id" "uuid", "p_uploader_id" "uuid", "p_file_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."course_file_path_matches"("p_file_path" "text", "p_course_id" "uuid", "p_uploader_id" "uuid", "p_file_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."enforce_client_record_identity"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."enforce_client_record_identity"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."enforce_message_reply_scope"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."enforce_message_reply_scope"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."enforce_payment_integrity"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."enforce_payment_integrity"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."fn_encrypt_field"("p_target_id" "uuid", "p_context" "public"."encryption_context", "p_table_name" "text", "p_plain_text" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."fn_encrypt_field"("p_target_id" "uuid", "p_context" "public"."encryption_context", "p_table_name" "text", "p_plain_text" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_advisor_directory"("p_college_id" "uuid", "p_assigned_to_me" boolean, "p_unassigned_only" boolean) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_advisor_directory"("p_college_id" "uuid", "p_assigned_to_me" boolean, "p_unassigned_only" boolean) TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_advisor_directory"("p_college_id" "uuid", "p_assigned_to_me" boolean, "p_unassigned_only" boolean) TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_my_profile_private"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_my_profile_private"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_my_profile_private"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."get_my_role"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."get_my_role"() TO "authenticated";
GRANT ALL ON FUNCTION "public"."get_my_role"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."handle_new_user"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."handle_new_user"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."has_permission"("p_permission_code" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."has_permission"("p_permission_code" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."has_permission"("p_permission_code" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."has_satisfied_course_prerequisites"("p_student_id" "uuid", "p_course_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."has_satisfied_course_prerequisites"("p_student_id" "uuid", "p_course_id" "uuid") TO "authenticated";
GRANT ALL ON FUNCTION "public"."has_satisfied_course_prerequisites"("p_student_id" "uuid", "p_course_id" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."is_active_university_member"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."is_active_university_member"() TO "service_role";
GRANT ALL ON FUNCTION "public"."is_active_university_member"() TO "authenticated";



REVOKE ALL ON FUNCTION "public"."is_conversation_creator"("p_conversation_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."is_conversation_creator"("p_conversation_id" "uuid") TO "service_role";
GRANT ALL ON FUNCTION "public"."is_conversation_creator"("p_conversation_id" "uuid") TO "authenticated";



REVOKE ALL ON FUNCTION "public"."is_conversation_member"("p_conversation_id" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."is_conversation_member"("p_conversation_id" "uuid") TO "service_role";
GRANT ALL ON FUNCTION "public"."is_conversation_member"("p_conversation_id" "uuid") TO "authenticated";



REVOKE ALL ON FUNCTION "public"."update_my_profile"("p_full_name" "text", "p_phone" "text", "p_bio" "text", "p_avatar_url" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."update_my_profile"("p_full_name" "text", "p_phone" "text", "p_bio" "text", "p_avatar_url" "text") TO "authenticated";
GRANT ALL ON FUNCTION "public"."update_my_profile"("p_full_name" "text", "p_phone" "text", "p_bio" "text", "p_avatar_url" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."update_student_count"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."update_student_count"() TO "service_role";



GRANT ALL ON TABLE "public"."action_plan_items" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."action_plan_items" TO "authenticated";



GRANT ALL ON TABLE "public"."analytics_events" TO "service_role";



GRANT ALL ON TABLE "public"."analytics_events_future" TO "service_role";



GRANT ALL ON TABLE "public"."analytics_events_y2025m05" TO "service_role";



GRANT ALL ON TABLE "public"."analytics_events_y2025m06" TO "service_role";



GRANT ALL ON TABLE "public"."announcements" TO "service_role";
GRANT SELECT,DELETE ON TABLE "public"."announcements" TO "authenticated";



GRANT INSERT("author_id") ON TABLE "public"."announcements" TO "authenticated";



GRANT INSERT("college_id") ON TABLE "public"."announcements" TO "authenticated";



GRANT INSERT("department_id") ON TABLE "public"."announcements" TO "authenticated";



GRANT INSERT("course_id") ON TABLE "public"."announcements" TO "authenticated";



GRANT INSERT("title"),UPDATE("title") ON TABLE "public"."announcements" TO "authenticated";



GRANT INSERT("title_ar"),UPDATE("title_ar") ON TABLE "public"."announcements" TO "authenticated";



GRANT INSERT("content"),UPDATE("content") ON TABLE "public"."announcements" TO "authenticated";



GRANT INSERT("content_ar"),UPDATE("content_ar") ON TABLE "public"."announcements" TO "authenticated";



GRANT INSERT("priority"),UPDATE("priority") ON TABLE "public"."announcements" TO "authenticated";



GRANT INSERT("published_at"),UPDATE("published_at") ON TABLE "public"."announcements" TO "authenticated";



GRANT INSERT("expires_at"),UPDATE("expires_at") ON TABLE "public"."announcements" TO "authenticated";



GRANT UPDATE("updated_at") ON TABLE "public"."announcements" TO "authenticated";



GRANT UPDATE("deleted_at") ON TABLE "public"."announcements" TO "authenticated";



GRANT ALL ON TABLE "public"."attempt_answers" TO "service_role";



GRANT ALL ON TABLE "public"."attendance" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."attendance" TO "authenticated";



GRANT ALL ON TABLE "public"."audit_logs" TO "service_role";



GRANT ALL ON TABLE "public"."audit_logs_future" TO "service_role";



GRANT ALL ON TABLE "public"."audit_logs_y2025" TO "service_role";



GRANT ALL ON TABLE "public"."audit_logs_y2026" TO "service_role";



GRANT ALL ON TABLE "public"."colleges" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."colleges" TO "authenticated";



GRANT ALL ON TABLE "public"."conversation_members" TO "service_role";
GRANT SELECT,DELETE ON TABLE "public"."conversation_members" TO "authenticated";



GRANT INSERT("conversation_id") ON TABLE "public"."conversation_members" TO "authenticated";



GRANT INSERT("user_id") ON TABLE "public"."conversation_members" TO "authenticated";



GRANT UPDATE("last_read_at") ON TABLE "public"."conversation_members" TO "authenticated";



GRANT UPDATE("is_muted") ON TABLE "public"."conversation_members" TO "authenticated";



GRANT ALL ON TABLE "public"."conversations" TO "service_role";
GRANT SELECT,DELETE ON TABLE "public"."conversations" TO "authenticated";



GRANT INSERT("title"),UPDATE("title") ON TABLE "public"."conversations" TO "authenticated";



GRANT INSERT("is_group") ON TABLE "public"."conversations" TO "authenticated";



GRANT INSERT("created_by") ON TABLE "public"."conversations" TO "authenticated";



GRANT UPDATE("last_message") ON TABLE "public"."conversations" TO "authenticated";



GRANT UPDATE("last_message_at") ON TABLE "public"."conversations" TO "authenticated";



GRANT UPDATE("updated_at") ON TABLE "public"."conversations" TO "authenticated";



GRANT ALL ON TABLE "public"."course_prerequisites" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."course_prerequisites" TO "authenticated";



GRANT ALL ON TABLE "public"."course_sections" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."course_sections" TO "authenticated";



GRANT ALL ON TABLE "public"."course_sub_sections" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."course_sub_sections" TO "authenticated";



GRANT ALL ON TABLE "public"."courses" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."courses" TO "authenticated";



GRANT ALL ON TABLE "public"."department_projects" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."department_projects" TO "authenticated";



GRANT ALL ON TABLE "public"."departments" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."departments" TO "authenticated";



GRANT ALL ON TABLE "public"."encrypted_data" TO "service_role";



GRANT ALL ON TABLE "public"."encryption_keys" TO "service_role";



GRANT ALL ON TABLE "public"."enrollments" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."enrollments" TO "authenticated";



GRANT ALL ON TABLE "public"."exam_attempts" TO "service_role";



GRANT ALL ON TABLE "public"."exam_cheat_events" TO "service_role";



GRANT ALL ON TABLE "public"."exam_cheat_events_future" TO "service_role";



GRANT ALL ON TABLE "public"."exam_cheat_events_y2025m05" TO "service_role";



GRANT ALL ON TABLE "public"."exam_cheat_events_y2025m06" TO "service_role";



GRANT ALL ON TABLE "public"."exam_questions" TO "service_role";



GRANT ALL ON TABLE "public"."exam_schedules" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."exam_schedules" TO "authenticated";



GRANT ALL ON TABLE "public"."exam_similarity_reports" TO "service_role";



GRANT ALL ON TABLE "public"."forum_posts" TO "service_role";
GRANT SELECT,DELETE ON TABLE "public"."forum_posts" TO "authenticated";



GRANT INSERT("forum_id") ON TABLE "public"."forum_posts" TO "authenticated";



GRANT INSERT("author_id") ON TABLE "public"."forum_posts" TO "authenticated";



GRANT INSERT("title"),UPDATE("title") ON TABLE "public"."forum_posts" TO "authenticated";



GRANT INSERT("content"),UPDATE("content") ON TABLE "public"."forum_posts" TO "authenticated";



GRANT UPDATE("updated_at") ON TABLE "public"."forum_posts" TO "authenticated";



GRANT UPDATE("deleted_at") ON TABLE "public"."forum_posts" TO "authenticated";



GRANT ALL ON TABLE "public"."forums" TO "service_role";



GRANT ALL ON TABLE "public"."grade_scales" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."grade_scales" TO "authenticated";



GRANT ALL ON TABLE "public"."grades" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."grades" TO "authenticated";



GRANT ALL ON TABLE "public"."group_members" TO "service_role";
GRANT SELECT,INSERT,DELETE ON TABLE "public"."group_members" TO "authenticated";



GRANT ALL ON TABLE "public"."invoice_schedules" TO "service_role";



GRANT ALL ON TABLE "public"."invoices" TO "service_role";
GRANT SELECT ON TABLE "public"."invoices" TO "authenticated";



GRANT ALL ON TABLE "public"."library_borrows" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."library_borrows" TO "authenticated";



GRANT ALL ON TABLE "public"."library_items" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."library_items" TO "authenticated";



GRANT ALL ON TABLE "public"."library_reading_history" TO "service_role";
GRANT SELECT ON TABLE "public"."library_reading_history" TO "authenticated";



GRANT ALL ON TABLE "public"."library_reservations" TO "service_role";
GRANT SELECT,DELETE ON TABLE "public"."library_reservations" TO "authenticated";



GRANT INSERT("item_id") ON TABLE "public"."library_reservations" TO "authenticated";



GRANT INSERT("user_id") ON TABLE "public"."library_reservations" TO "authenticated";



GRANT INSERT("expires_at") ON TABLE "public"."library_reservations" TO "authenticated";



GRANT ALL ON TABLE "public"."message_reactions" TO "service_role";
GRANT SELECT,DELETE ON TABLE "public"."message_reactions" TO "authenticated";



GRANT INSERT("message_id") ON TABLE "public"."message_reactions" TO "authenticated";



GRANT INSERT("message_created_at") ON TABLE "public"."message_reactions" TO "authenticated";



GRANT INSERT("user_id") ON TABLE "public"."message_reactions" TO "authenticated";



GRANT INSERT("emoji") ON TABLE "public"."message_reactions" TO "authenticated";



GRANT ALL ON TABLE "public"."messages" TO "service_role";
GRANT SELECT,DELETE ON TABLE "public"."messages" TO "authenticated";



GRANT INSERT("conversation_id") ON TABLE "public"."messages" TO "authenticated";



GRANT INSERT("sender_id") ON TABLE "public"."messages" TO "authenticated";



GRANT INSERT("content"),UPDATE("content") ON TABLE "public"."messages" TO "authenticated";



GRANT INSERT("media_url"),UPDATE("media_url") ON TABLE "public"."messages" TO "authenticated";



GRANT INSERT("reply_to_id") ON TABLE "public"."messages" TO "authenticated";



GRANT UPDATE("is_edited") ON TABLE "public"."messages" TO "authenticated";



GRANT UPDATE("deleted_at") ON TABLE "public"."messages" TO "authenticated";



GRANT ALL ON TABLE "public"."messages_future" TO "service_role";



GRANT ALL ON TABLE "public"."messages_y2025m01" TO "service_role";



GRANT ALL ON TABLE "public"."messages_y2025m02" TO "service_role";



GRANT ALL ON TABLE "public"."messages_y2025m03" TO "service_role";



GRANT ALL ON TABLE "public"."messages_y2025m04" TO "service_role";



GRANT ALL ON TABLE "public"."messages_y2025m05" TO "service_role";



GRANT ALL ON TABLE "public"."messages_y2025m06" TO "service_role";



GRANT ALL ON TABLE "public"."messages_y2025m07" TO "service_role";



GRANT ALL ON TABLE "public"."messages_y2025m08" TO "service_role";



GRANT ALL ON TABLE "public"."messages_y2025m09" TO "service_role";



GRANT ALL ON TABLE "public"."messages_y2025m10" TO "service_role";



GRANT ALL ON TABLE "public"."messages_y2025m11" TO "service_role";



GRANT ALL ON TABLE "public"."messages_y2025m12" TO "service_role";



GRANT ALL ON TABLE "public"."messages_y2026m01" TO "service_role";



GRANT ALL ON TABLE "public"."messages_y2026m02" TO "service_role";



GRANT ALL ON TABLE "public"."messages_y2026m03" TO "service_role";



GRANT ALL ON TABLE "public"."messages_y2026m04" TO "service_role";



GRANT ALL ON TABLE "public"."messages_y2026m05" TO "service_role";



GRANT ALL ON TABLE "public"."messages_y2026m06" TO "service_role";



GRANT ALL ON TABLE "public"."notification_deliveries" TO "service_role";



GRANT ALL ON TABLE "public"."notif_deliv_future" TO "service_role";



GRANT ALL ON TABLE "public"."notif_deliv_y2025" TO "service_role";



GRANT ALL ON TABLE "public"."notification_preferences" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."notification_preferences" TO "authenticated";



GRANT ALL ON TABLE "public"."notifications" TO "service_role";
GRANT SELECT ON TABLE "public"."notifications" TO "authenticated";



GRANT UPDATE("is_read") ON TABLE "public"."notifications" TO "authenticated";



GRANT UPDATE("read_at") ON TABLE "public"."notifications" TO "authenticated";



GRANT ALL ON TABLE "public"."office_hours" TO "service_role";
GRANT SELECT ON TABLE "public"."office_hours" TO "authenticated";



GRANT ALL ON TABLE "public"."online_exams" TO "service_role";



GRANT ALL ON TABLE "public"."payment_transactions" TO "service_role";



GRANT ALL ON TABLE "public"."permissions" TO "service_role";
GRANT SELECT ON TABLE "public"."permissions" TO "authenticated";



GRANT ALL ON TABLE "public"."post_comments" TO "service_role";
GRANT SELECT,DELETE ON TABLE "public"."post_comments" TO "authenticated";



GRANT INSERT("post_id") ON TABLE "public"."post_comments" TO "authenticated";



GRANT INSERT("author_id") ON TABLE "public"."post_comments" TO "authenticated";



GRANT INSERT("content"),UPDATE("content") ON TABLE "public"."post_comments" TO "authenticated";



GRANT UPDATE("updated_at") ON TABLE "public"."post_comments" TO "authenticated";



GRANT UPDATE("deleted_at") ON TABLE "public"."post_comments" TO "authenticated";



GRANT INSERT("parent_id") ON TABLE "public"."post_comments" TO "authenticated";



GRANT ALL ON TABLE "public"."post_likes" TO "service_role";
GRANT SELECT,INSERT,DELETE ON TABLE "public"."post_likes" TO "authenticated";



GRANT ALL ON TABLE "public"."posts" TO "service_role";
GRANT SELECT,DELETE ON TABLE "public"."posts" TO "authenticated";



GRANT INSERT("author_id") ON TABLE "public"."posts" TO "authenticated";



GRANT INSERT("college_id") ON TABLE "public"."posts" TO "authenticated";



GRANT INSERT("content"),UPDATE("content") ON TABLE "public"."posts" TO "authenticated";



GRANT INSERT("media_urls"),UPDATE("media_urls") ON TABLE "public"."posts" TO "authenticated";



GRANT INSERT("link_url"),UPDATE("link_url") ON TABLE "public"."posts" TO "authenticated";



GRANT INSERT("type"),UPDATE("type") ON TABLE "public"."posts" TO "authenticated";



GRANT UPDATE("updated_at") ON TABLE "public"."posts" TO "authenticated";



GRANT UPDATE("deleted_at") ON TABLE "public"."posts" TO "authenticated";



GRANT INSERT("department_id") ON TABLE "public"."posts" TO "authenticated";



GRANT ALL ON TABLE "public"."professor_details" TO "service_role";
GRANT SELECT ON TABLE "public"."professor_details" TO "authenticated";



GRANT ALL ON TABLE "public"."profile_directory" TO "authenticated";
GRANT ALL ON TABLE "public"."profile_directory" TO "service_role";



GRANT ALL ON TABLE "public"."profiles" TO "service_role";



GRANT SELECT("id") ON TABLE "public"."profiles" TO "authenticated";



GRANT SELECT("full_name"),UPDATE("full_name") ON TABLE "public"."profiles" TO "authenticated";



GRANT SELECT("full_name_ar") ON TABLE "public"."profiles" TO "authenticated";



GRANT SELECT("avatar_url"),UPDATE("avatar_url") ON TABLE "public"."profiles" TO "authenticated";



GRANT UPDATE("phone") ON TABLE "public"."profiles" TO "authenticated";



GRANT UPDATE("bio") ON TABLE "public"."profiles" TO "authenticated";



GRANT SELECT("college_id") ON TABLE "public"."profiles" TO "authenticated";



GRANT SELECT("department_id") ON TABLE "public"."profiles" TO "authenticated";



GRANT SELECT("created_at") ON TABLE "public"."profiles" TO "authenticated";



GRANT SELECT("updated_at") ON TABLE "public"."profiles" TO "authenticated";



GRANT ALL ON TABLE "public"."question_options" TO "service_role";



GRANT ALL ON TABLE "public"."registration_request_courses" TO "service_role";
GRANT SELECT,DELETE ON TABLE "public"."registration_request_courses" TO "authenticated";



GRANT INSERT("request_id") ON TABLE "public"."registration_request_courses" TO "authenticated";



GRANT INSERT("course_id") ON TABLE "public"."registration_request_courses" TO "authenticated";



GRANT INSERT("section_name") ON TABLE "public"."registration_request_courses" TO "authenticated";



GRANT INSERT("sub_section_name") ON TABLE "public"."registration_request_courses" TO "authenticated";



GRANT ALL ON TABLE "public"."registration_requests" TO "service_role";
GRANT SELECT,DELETE ON TABLE "public"."registration_requests" TO "authenticated";



GRANT INSERT("student_id") ON TABLE "public"."registration_requests" TO "authenticated";



GRANT INSERT("advisor_id") ON TABLE "public"."registration_requests" TO "authenticated";



GRANT INSERT("semester") ON TABLE "public"."registration_requests" TO "authenticated";



GRANT INSERT("semester_id") ON TABLE "public"."registration_requests" TO "authenticated";



GRANT INSERT("status"),UPDATE("status") ON TABLE "public"."registration_requests" TO "authenticated";



GRANT UPDATE("advisor_notes") ON TABLE "public"."registration_requests" TO "authenticated";



GRANT INSERT("submitted_at") ON TABLE "public"."registration_requests" TO "authenticated";



GRANT UPDATE("reviewed_at") ON TABLE "public"."registration_requests" TO "authenticated";



GRANT UPDATE("updated_at") ON TABLE "public"."registration_requests" TO "authenticated";



GRANT ALL ON TABLE "public"."role_definitions" TO "service_role";
GRANT SELECT ON TABLE "public"."role_definitions" TO "authenticated";



GRANT ALL ON TABLE "public"."role_permissions" TO "service_role";
GRANT SELECT ON TABLE "public"."role_permissions" TO "authenticated";



GRANT ALL ON TABLE "public"."schedules" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."schedules" TO "authenticated";



GRANT ALL ON TABLE "public"."scholarship_applications" TO "service_role";
GRANT SELECT ON TABLE "public"."scholarship_applications" TO "authenticated";



GRANT INSERT("scholarship_id") ON TABLE "public"."scholarship_applications" TO "authenticated";



GRANT INSERT("student_id") ON TABLE "public"."scholarship_applications" TO "authenticated";



GRANT INSERT("semester") ON TABLE "public"."scholarship_applications" TO "authenticated";



GRANT INSERT("semester_id") ON TABLE "public"."scholarship_applications" TO "authenticated";



GRANT UPDATE("status") ON TABLE "public"."scholarship_applications" TO "authenticated";



GRANT INSERT("documents") ON TABLE "public"."scholarship_applications" TO "authenticated";



GRANT UPDATE("reviewed_by") ON TABLE "public"."scholarship_applications" TO "authenticated";



GRANT UPDATE("review_notes") ON TABLE "public"."scholarship_applications" TO "authenticated";



GRANT UPDATE("reviewed_at") ON TABLE "public"."scholarship_applications" TO "authenticated";



GRANT ALL ON TABLE "public"."scholarships" TO "service_role";
GRANT SELECT ON TABLE "public"."scholarships" TO "authenticated";



GRANT ALL ON TABLE "public"."semester_gpa" TO "service_role";
GRANT SELECT ON TABLE "public"."semester_gpa" TO "authenticated";



GRANT ALL ON TABLE "public"."semesters" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."semesters" TO "authenticated";



GRANT ALL ON TABLE "public"."shared_files" TO "service_role";
GRANT SELECT,DELETE ON TABLE "public"."shared_files" TO "authenticated";



GRANT INSERT("id") ON TABLE "public"."shared_files" TO "authenticated";



GRANT INSERT("uploader_id") ON TABLE "public"."shared_files" TO "authenticated";



GRANT INSERT("course_id") ON TABLE "public"."shared_files" TO "authenticated";



GRANT INSERT("title"),UPDATE("title") ON TABLE "public"."shared_files" TO "authenticated";



GRANT INSERT("title_ar"),UPDATE("title_ar") ON TABLE "public"."shared_files" TO "authenticated";



GRANT INSERT("file_path"),UPDATE("file_path") ON TABLE "public"."shared_files" TO "authenticated";



GRANT INSERT("file_type"),UPDATE("file_type") ON TABLE "public"."shared_files" TO "authenticated";



GRANT INSERT("file_size"),UPDATE("file_size") ON TABLE "public"."shared_files" TO "authenticated";



GRANT INSERT("is_public"),UPDATE("is_public") ON TABLE "public"."shared_files" TO "authenticated";



GRANT UPDATE("deleted_at") ON TABLE "public"."shared_files" TO "authenticated";



GRANT ALL ON TABLE "public"."student_course_registrations" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."student_course_registrations" TO "authenticated";



GRANT ALL ON TABLE "public"."student_groups" TO "service_role";
GRANT SELECT,DELETE ON TABLE "public"."student_groups" TO "authenticated";



GRANT INSERT("professor_id") ON TABLE "public"."student_groups" TO "authenticated";



GRANT INSERT("course_id") ON TABLE "public"."student_groups" TO "authenticated";



GRANT INSERT("name"),UPDATE("name") ON TABLE "public"."student_groups" TO "authenticated";



GRANT INSERT("name_ar"),UPDATE("name_ar") ON TABLE "public"."student_groups" TO "authenticated";



GRANT INSERT("description"),UPDATE("description") ON TABLE "public"."student_groups" TO "authenticated";



GRANT INSERT("max_students"),UPDATE("max_students") ON TABLE "public"."student_groups" TO "authenticated";



GRANT INSERT("is_active"),UPDATE("is_active") ON TABLE "public"."student_groups" TO "authenticated";



GRANT UPDATE("updated_at") ON TABLE "public"."student_groups" TO "authenticated";



GRANT ALL ON TABLE "public"."student_registrations" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."student_registrations" TO "authenticated";



GRANT ALL ON TABLE "public"."system_settings" TO "service_role";



GRANT ALL ON TABLE "public"."teaching_assistants" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."teaching_assistants" TO "authenticated";



GRANT ALL ON TABLE "public"."user_preferences" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."user_preferences" TO "authenticated";



GRANT ALL ON TABLE "public"."user_roles" TO "service_role";
GRANT SELECT ON TABLE "public"."user_roles" TO "authenticated";



GRANT ALL ON TABLE "public"."user_sessions" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."user_sessions" TO "authenticated";



GRANT ALL ON TABLE "public"."virtual_class_attendance" TO "service_role";
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE "public"."virtual_class_attendance" TO "authenticated";



GRANT ALL ON TABLE "public"."virtual_classes" TO "service_role";
GRANT INSERT,DELETE,UPDATE ON TABLE "public"."virtual_classes" TO "authenticated";



GRANT SELECT("id") ON TABLE "public"."virtual_classes" TO "authenticated";



GRANT SELECT("course_id") ON TABLE "public"."virtual_classes" TO "authenticated";



GRANT SELECT("title") ON TABLE "public"."virtual_classes" TO "authenticated";



GRANT SELECT("title_ar") ON TABLE "public"."virtual_classes" TO "authenticated";



GRANT SELECT("provider") ON TABLE "public"."virtual_classes" TO "authenticated";



GRANT SELECT("meeting_id") ON TABLE "public"."virtual_classes" TO "authenticated";



GRANT SELECT("join_url") ON TABLE "public"."virtual_classes" TO "authenticated";



GRANT SELECT("passcode") ON TABLE "public"."virtual_classes" TO "authenticated";



GRANT SELECT("status") ON TABLE "public"."virtual_classes" TO "authenticated";



GRANT SELECT("scheduled_at") ON TABLE "public"."virtual_classes" TO "authenticated";



GRANT SELECT("duration_minutes") ON TABLE "public"."virtual_classes" TO "authenticated";



GRANT SELECT("actual_start_at") ON TABLE "public"."virtual_classes" TO "authenticated";



GRANT SELECT("actual_end_at") ON TABLE "public"."virtual_classes" TO "authenticated";



GRANT SELECT("recording_url") ON TABLE "public"."virtual_classes" TO "authenticated";



GRANT SELECT("attendance_taken") ON TABLE "public"."virtual_classes" TO "authenticated";



GRANT SELECT("max_participants") ON TABLE "public"."virtual_classes" TO "authenticated";



GRANT SELECT("actual_attendees") ON TABLE "public"."virtual_classes" TO "authenticated";



GRANT SELECT("semester") ON TABLE "public"."virtual_classes" TO "authenticated";



GRANT SELECT("semester_id") ON TABLE "public"."virtual_classes" TO "authenticated";



GRANT SELECT("created_by") ON TABLE "public"."virtual_classes" TO "authenticated";



GRANT SELECT("created_at") ON TABLE "public"."virtual_classes" TO "authenticated";



GRANT SELECT("updated_at") ON TABLE "public"."virtual_classes" TO "authenticated";



GRANT ALL ON TABLE "storage"."buckets" TO "postgres" WITH GRANT OPTION;
GRANT ALL ON TABLE "storage"."buckets" TO "service_role";
GRANT ALL ON TABLE "storage"."buckets" TO "authenticated";
GRANT ALL ON TABLE "storage"."buckets" TO "anon";



GRANT ALL ON TABLE "storage"."buckets_analytics" TO "service_role";
GRANT ALL ON TABLE "storage"."buckets_analytics" TO "authenticated";
GRANT ALL ON TABLE "storage"."buckets_analytics" TO "anon";



GRANT SELECT ON TABLE "storage"."buckets_vectors" TO "service_role";
GRANT SELECT ON TABLE "storage"."buckets_vectors" TO "authenticated";
GRANT SELECT ON TABLE "storage"."buckets_vectors" TO "anon";



GRANT ALL ON TABLE "storage"."iceberg_namespaces" TO "service_role";
GRANT SELECT ON TABLE "storage"."iceberg_namespaces" TO "authenticated";
GRANT SELECT ON TABLE "storage"."iceberg_namespaces" TO "anon";



GRANT ALL ON TABLE "storage"."iceberg_tables" TO "service_role";
GRANT SELECT ON TABLE "storage"."iceberg_tables" TO "authenticated";
GRANT SELECT ON TABLE "storage"."iceberg_tables" TO "anon";



GRANT ALL ON TABLE "storage"."objects" TO "postgres" WITH GRANT OPTION;
GRANT ALL ON TABLE "storage"."objects" TO "service_role";
GRANT ALL ON TABLE "storage"."objects" TO "authenticated";
GRANT ALL ON TABLE "storage"."objects" TO "anon";



GRANT ALL ON TABLE "storage"."s3_multipart_uploads" TO "service_role";
GRANT SELECT ON TABLE "storage"."s3_multipart_uploads" TO "authenticated";
GRANT SELECT ON TABLE "storage"."s3_multipart_uploads" TO "anon";



GRANT ALL ON TABLE "storage"."s3_multipart_uploads_parts" TO "service_role";
GRANT SELECT ON TABLE "storage"."s3_multipart_uploads_parts" TO "authenticated";
GRANT SELECT ON TABLE "storage"."s3_multipart_uploads_parts" TO "anon";



GRANT SELECT ON TABLE "storage"."vector_indexes" TO "service_role";
GRANT SELECT ON TABLE "storage"."vector_indexes" TO "authenticated";
GRANT SELECT ON TABLE "storage"."vector_indexes" TO "anon";



ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "storage" GRANT ALL ON SEQUENCES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "storage" GRANT ALL ON SEQUENCES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "storage" GRANT ALL ON SEQUENCES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "storage" GRANT ALL ON SEQUENCES TO "service_role";



ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "storage" GRANT ALL ON FUNCTIONS TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "storage" GRANT ALL ON FUNCTIONS TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "storage" GRANT ALL ON FUNCTIONS TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "storage" GRANT ALL ON FUNCTIONS TO "service_role";



ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "storage" GRANT ALL ON TABLES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "storage" GRANT ALL ON TABLES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "storage" GRANT ALL ON TABLES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "storage" GRANT ALL ON TABLES TO "service_role";
