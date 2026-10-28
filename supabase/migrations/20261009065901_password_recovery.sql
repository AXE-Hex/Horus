-- A recovery request is never an authenticated session. Only the Edge Function
-- service role may call these RPCs; no client can read the private evidence.
CREATE TABLE private.password_recovery_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  request_hash text NOT NULL UNIQUE,
  actor_hash text NOT NULL,
  identifier_hash text NOT NULL,
  account_id uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  matched_phone text,
  status text NOT NULL DEFAULT 'started' CHECK (status IN
    ('started', 'image_uploaded', 'otp_pending', 'otp_sent', 'verified',
     'consumed', 'expired')),
  image_mime text,
  image_bytes bytea,
  otp_hash text,
  otp_expires_at timestamptz,
  otp_attempts integer NOT NULL DEFAULT 0 CHECK (otp_attempts BETWEEN 0 AND 5),
  send_count integer NOT NULL DEFAULT 0 CHECK (send_count BETWEEN 0 AND 3),
  last_sent_at timestamptz,
  reset_hash text,
  reset_expires_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz NOT NULL DEFAULT now() + interval '30 minutes',
  consumed_at timestamptz
);
CREATE INDEX password_recovery_actor_created_idx
  ON private.password_recovery_requests (actor_hash, created_at DESC);
CREATE INDEX password_recovery_identifier_created_idx
  ON private.password_recovery_requests (identifier_hash, created_at DESC);
CREATE INDEX password_recovery_expiry_idx
  ON private.password_recovery_requests (expires_at);
CREATE INDEX password_recovery_created_idx
  ON private.password_recovery_requests (created_at DESC);
ALTER TABLE private.password_recovery_requests ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON private.password_recovery_requests FROM PUBLIC, anon, authenticated;

CREATE TABLE private.password_recovery_audit (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  request_id uuid,
  event text NOT NULL CHECK (event IN
    ('started', 'image_uploaded', 'sms_sent', 'sms_failed', 'otp_rejected',
     'otp_verified', 'reset_consumed', 'expired')),
  occurred_at timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE private.password_recovery_audit ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON private.password_recovery_audit FROM PUBLIC, anon, authenticated;

CREATE OR REPLACE FUNCTION public.recovery_begin(
  p_email text, p_phone text, p_student_id text,
  p_request_hash text, p_actor_hash text, p_identifier_hash text
) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, private, public, auth
AS $$
DECLARE
  v_account uuid;
  v_phone text;
  v_request uuid;
BEGIN
  -- Serialize concurrent requests for the same actor or identifier.
  -- The global lock also makes the aggregate cap effective under concurrency.
  PERFORM pg_advisory_xact_lock(hashtextextended('password_recovery_global', 0));
  PERFORM pg_advisory_xact_lock(hashtextextended(p_actor_hash, 0));
  PERFORM pg_advisory_xact_lock(hashtextextended(p_identifier_hash, 0));
  IF length(p_email) > 254 OR length(p_phone) > 20 OR
     length(p_student_id) > 64 OR
     p_email !~* '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$' OR
     p_phone !~ '^\+[1-9][0-9]{7,14}$' OR
     length(trim(p_student_id)) = 0 OR
     length(p_request_hash) <> 64 OR length(p_actor_hash) <> 64 OR
     length(p_identifier_hash) <> 64 THEN
    RAISE EXCEPTION 'invalid_recovery_input';
  END IF;

  -- Hashes are calculated with a server-only HMAC key before this call.
  IF (SELECT count(*) FROM private.password_recovery_requests
      WHERE actor_hash = p_actor_hash AND created_at > now() - interval '1 hour') >= 10
     OR (SELECT count(*) FROM private.password_recovery_requests
      WHERE identifier_hash = p_identifier_hash
        AND created_at > now() - interval '1 hour') >= 5
     OR (SELECT count(*) FROM private.password_recovery_requests
      WHERE created_at > now() - interval '1 hour') >= 1000 THEN
    RAISE EXCEPTION 'recovery_rate_limited';
  END IF;

  SELECT p.id, u.phone INTO v_account, v_phone
  FROM public.profiles p
  JOIN auth.users u ON u.id = p.id
  WHERE lower(p.email) = lower(trim(p_email))
    AND lower(u.email) = lower(trim(p_email))
    AND p.student_id = trim(p_student_id)
    AND ltrim(u.phone, '+') = ltrim(p_phone, '+')
    AND u.phone_confirmed_at IS NOT NULL
    AND u.email_confirmed_at IS NOT NULL
    AND u.deleted_at IS NULL
    AND (u.banned_until IS NULL OR u.banned_until <= now())
    AND p.is_active AND NOT p.is_banned AND p.deleted_at IS NULL
  LIMIT 1;

  INSERT INTO private.password_recovery_requests
    (request_hash, actor_hash, identifier_hash, account_id, matched_phone)
  VALUES (p_request_hash, p_actor_hash, p_identifier_hash, v_account, v_phone)
  RETURNING id INTO v_request;
  INSERT INTO private.password_recovery_audit(request_id, event)
  VALUES (v_request, 'started');
  RETURN v_request;
END;
$$;

CREATE OR REPLACE FUNCTION public.recovery_put_image(
  p_id uuid, p_request_hash text, p_mime text, p_image_base64 text
) RETURNS boolean
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, private
AS $$
DECLARE
  v_bytes bytea;
BEGIN
  IF p_mime NOT IN ('image/jpeg', 'image/png', 'image/webp') OR
     length(p_image_base64) > 7000000 THEN
    RETURN false;
  END IF;
  BEGIN
    v_bytes := decode(p_image_base64, 'base64');
  EXCEPTION WHEN invalid_parameter_value THEN
    RETURN false;
  END;
  IF octet_length(v_bytes) < 32 OR octet_length(v_bytes) > 5242880 THEN
    RETURN false;
  END IF;
  UPDATE private.password_recovery_requests
  -- Keep the public response uniform, but never persist evidence for an
  -- identity that was not matched to an eligible account.
  SET image_mime = CASE WHEN account_id IS NOT NULL THEN p_mime ELSE NULL END,
      image_bytes = CASE WHEN account_id IS NOT NULL THEN v_bytes ELSE NULL END,
      status = 'image_uploaded'
  WHERE id = p_id AND request_hash = p_request_hash
    AND status IN ('started', 'image_uploaded') AND expires_at > now();
  IF FOUND THEN
    INSERT INTO private.password_recovery_audit(request_id, event)
    VALUES (p_id, 'image_uploaded');
    RETURN true;
  END IF;
  RETURN false;
END;
$$;

CREATE OR REPLACE FUNCTION public.recovery_issue_code(
  p_id uuid, p_request_hash text, p_otp_hash text
) RETURNS text
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, private, auth
AS $$
DECLARE
  v_phone text;
BEGIN
  UPDATE private.password_recovery_requests r
  SET otp_hash = p_otp_hash,
      otp_expires_at = now() + interval '5 minutes',
      otp_attempts = 0,
      send_count = send_count + 1,
      last_sent_at = now(),
      status = 'otp_pending'
  WHERE r.id = p_id AND r.request_hash = p_request_hash
    AND r.account_id IS NOT NULL AND r.image_bytes IS NOT NULL
    AND r.status IN ('image_uploaded', 'otp_sent')
    AND EXISTS (SELECT 1 FROM auth.users u
      JOIN public.profiles p ON p.id = u.id
      WHERE u.id = r.account_id AND u.phone = r.matched_phone
        AND u.phone_confirmed_at IS NOT NULL AND u.email_confirmed_at IS NOT NULL
        AND u.deleted_at IS NULL
        AND (u.banned_until IS NULL OR u.banned_until <= now())
        AND p.is_active AND NOT p.is_banned AND p.deleted_at IS NULL)
    AND r.expires_at > now() AND r.send_count < 3
    AND (r.last_sent_at IS NULL OR r.last_sent_at <= now() - interval '60 seconds')
  RETURNING (SELECT '+' || ltrim(u.phone, '+') FROM auth.users u WHERE u.id = r.account_id
      AND u.phone_confirmed_at IS NOT NULL) INTO v_phone;
  RETURN v_phone;
END;
$$;

CREATE OR REPLACE FUNCTION public.recovery_mark_sms(
  p_id uuid, p_request_hash text, p_delivered boolean
) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, private
AS $$
BEGIN
  UPDATE private.password_recovery_requests
  SET status = CASE WHEN p_delivered THEN 'otp_sent' ELSE 'image_uploaded' END,
      otp_hash = CASE WHEN p_delivered THEN otp_hash ELSE NULL END,
      otp_expires_at = CASE WHEN p_delivered THEN otp_expires_at ELSE NULL END
  WHERE id = p_id AND request_hash = p_request_hash AND status = 'otp_pending';
  IF FOUND THEN
    INSERT INTO private.password_recovery_audit(request_id, event)
    VALUES (p_id, CASE WHEN p_delivered THEN 'sms_sent' ELSE 'sms_failed' END);
  END IF;
END;
$$;

CREATE OR REPLACE FUNCTION public.recovery_verify_code(
  p_id uuid, p_request_hash text, p_otp_hash text, p_reset_hash text
) RETURNS boolean
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, private
AS $$
DECLARE
  v_request private.password_recovery_requests%ROWTYPE;
BEGIN
  SELECT * INTO v_request FROM private.password_recovery_requests
  WHERE id = p_id AND request_hash = p_request_hash FOR UPDATE;
  IF NOT FOUND OR v_request.status <> 'otp_sent' OR
     v_request.expires_at <= now() OR v_request.otp_expires_at <= now() OR
     v_request.otp_attempts >= 5 THEN
    RETURN false;
  END IF;
  IF v_request.otp_hash <> p_otp_hash THEN
    UPDATE private.password_recovery_requests
    SET otp_attempts = otp_attempts + 1 WHERE id = p_id;
    INSERT INTO private.password_recovery_audit(request_id, event)
    VALUES (p_id, 'otp_rejected');
    RETURN false;
  END IF;
  UPDATE private.password_recovery_requests
  SET status = 'verified', otp_hash = NULL,
      reset_hash = p_reset_hash,
      reset_expires_at = least(now() + interval '10 minutes', expires_at)
  WHERE id = p_id;
  INSERT INTO private.password_recovery_audit(request_id, event)
  VALUES (p_id, 'otp_verified');
  RETURN true;
END;
$$;

CREATE OR REPLACE FUNCTION public.recovery_consume_reset(
  p_id uuid, p_request_hash text, p_reset_hash text
) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, private, public
AS $$
DECLARE
  v_account uuid;
BEGIN
  UPDATE private.password_recovery_requests r
  SET status = 'consumed', consumed_at = now(),
      reset_hash = NULL, image_bytes = NULL
  WHERE r.id = p_id AND r.request_hash = p_request_hash
    AND r.reset_hash = p_reset_hash AND r.status = 'verified'
    AND r.reset_expires_at > now() AND r.expires_at > now()
    AND EXISTS (SELECT 1 FROM public.profiles p
      JOIN auth.users u ON u.id = p.id WHERE p.id = r.account_id
      AND p.is_active AND NOT p.is_banned AND p.deleted_at IS NULL
      AND u.deleted_at IS NULL
      AND (u.banned_until IS NULL OR u.banned_until <= now()))
  RETURNING r.account_id INTO v_account;
  IF v_account IS NOT NULL THEN
    INSERT INTO private.password_recovery_audit(request_id, event)
    VALUES (p_id, 'reset_consumed');
  END IF;
  RETURN v_account;
END;
$$;

CREATE OR REPLACE FUNCTION private.cleanup_password_recovery()
RETURNS void LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, private
AS $$
BEGIN
  DELETE FROM private.password_recovery_requests
  WHERE expires_at < now() - interval '1 hour';
  DELETE FROM private.password_recovery_audit
  WHERE occurred_at < now() - interval '30 days';
END;
$$;

REVOKE ALL ON FUNCTION public.recovery_begin(text,text,text,text,text,text),
  public.recovery_put_image(uuid,text,text,text),
  public.recovery_issue_code(uuid,text,text),
  public.recovery_mark_sms(uuid,text,boolean),
  public.recovery_verify_code(uuid,text,text,text),
  public.recovery_consume_reset(uuid,text,text)
FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.recovery_begin(text,text,text,text,text,text),
  public.recovery_put_image(uuid,text,text,text),
  public.recovery_issue_code(uuid,text,text),
  public.recovery_mark_sms(uuid,text,boolean),
  public.recovery_verify_code(uuid,text,text,text),
  public.recovery_consume_reset(uuid,text,text)
TO service_role;
REVOKE ALL ON FUNCTION private.cleanup_password_recovery()
FROM PUBLIC, anon, authenticated;

-- Delete expired private evidence and short-lived request state hourly.
CREATE EXTENSION IF NOT EXISTS pg_cron WITH SCHEMA pg_catalog;
SELECT cron.schedule(
  'horus-password-recovery-cleanup',
  '0 * * * *',
  'SELECT private.cleanup_password_recovery()'
);
