BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(29);

INSERT INTO auth.users (id, aud, role, email, email_confirmed_at,
  phone, phone_confirmed_at, raw_user_meta_data)
VALUES
 ('c1000000-0000-4000-8000-000000000001','authenticated','authenticated','recovery-one@example.invalid',now(),'+201111111111',now(),'{}'),
 ('c1000000-0000-4000-8000-000000000002','authenticated','authenticated','recovery-two@example.invalid',now(),'+202222222222',now(),'{}'),
 ('c1000000-0000-4000-8000-000000000003','authenticated','authenticated','recovery-unverified@example.invalid',now(),'+203333333333',NULL,'{}');
UPDATE public.profiles SET student_id = 'REC-001' WHERE id = 'c1000000-0000-4000-8000-000000000001';
UPDATE public.profiles SET student_id = 'REC-002' WHERE id = 'c1000000-0000-4000-8000-000000000002';
UPDATE public.profiles SET student_id = 'REC-003' WHERE id = 'c1000000-0000-4000-8000-000000000003';

CREATE TEMP TABLE recovery_cases (name text PRIMARY KEY, id uuid);
INSERT INTO recovery_cases VALUES
 ('valid', public.recovery_begin('recovery-one@example.invalid','+201111111111','REC-001',repeat('a',64),repeat('1',64),repeat('2',64))),
 ('wrong_email', public.recovery_begin('wrong@example.invalid','+201111111111','REC-001',repeat('b',64),repeat('1',64),repeat('3',64))),
 ('wrong_student', public.recovery_begin('recovery-one@example.invalid','+201111111111','REC-002',repeat('c',64),repeat('1',64),repeat('4',64))),
 ('wrong_phone', public.recovery_begin('recovery-one@example.invalid','+202222222222','REC-001',repeat('d',64),repeat('1',64),repeat('5',64))),
 ('unverified', public.recovery_begin('recovery-unverified@example.invalid','+203333333333','REC-003',repeat('e',64),repeat('1',64),repeat('6',64)));
SELECT extensions.is((SELECT account_id FROM private.password_recovery_requests WHERE request_hash=repeat('a',64)),
 'c1000000-0000-4000-8000-000000000001'::uuid,'same-account identity matches');
SELECT extensions.ok((SELECT count(*)=4 FROM private.password_recovery_requests WHERE request_hash IN
 (repeat('b',64),repeat('c',64),repeat('d',64),repeat('e',64)) AND account_id IS NULL),
 'wrong email, student ID, phone and unverified phone have no account');
SELECT extensions.ok(public.recovery_put_image((SELECT id FROM recovery_cases WHERE name='wrong_email'),repeat('b',64),
 'image/png',encode(repeat('x',64)::bytea,'base64')),'unmatched upload has the same accepted response');
SELECT extensions.ok((SELECT image_bytes IS NULL AND image_mime IS NULL FROM private.password_recovery_requests
 WHERE request_hash=repeat('b',64)),'unmatched identity never persists private image');
SELECT extensions.is(public.recovery_issue_code((SELECT id FROM recovery_cases WHERE name='valid'),repeat('a',64),repeat('f',64)),
 NULL::text,'image is required before OTP');
SELECT extensions.ok(public.recovery_put_image((SELECT id FROM recovery_cases WHERE name='valid'),repeat('a',64),
 'image/png',encode(repeat('x',64)::bytea,'base64')),'private image upload accepted');
SELECT extensions.is(public.recovery_issue_code((SELECT id FROM recovery_cases WHERE name='valid'),repeat('a',64),repeat('f',64)),
 '+201111111111'::text,'OTP destination is stored verified phone');
SELECT public.recovery_mark_sms((SELECT id FROM recovery_cases WHERE name='valid'),repeat('a',64),true);
SELECT extensions.ok(NOT public.recovery_verify_code((SELECT id FROM recovery_cases WHERE name='valid'),repeat('a',64),repeat('0',64),repeat('9',64)),
 'incorrect OTP rejected');
SELECT extensions.ok(public.recovery_verify_code((SELECT id FROM recovery_cases WHERE name='valid'),repeat('a',64),repeat('f',64),repeat('9',64)),
 'correct OTP grants reset authorization');
SELECT extensions.ok(NOT public.recovery_verify_code((SELECT id FROM recovery_cases WHERE name='valid'),repeat('a',64),repeat('f',64),repeat('8',64)),
 'OTP replay rejected');
SELECT extensions.is(public.recovery_consume_reset((SELECT id FROM recovery_cases WHERE name='valid'),repeat('a',64),repeat('9',64)),
 'c1000000-0000-4000-8000-000000000001'::uuid,'reset authorization consumed for linked account');
SELECT extensions.is(public.recovery_consume_reset((SELECT id FROM recovery_cases WHERE name='valid'),repeat('a',64),repeat('9',64)),
 NULL::uuid,'duplicate reset rejected');
SELECT extensions.ok((SELECT image_bytes IS NULL FROM private.password_recovery_requests WHERE request_hash=repeat('a',64)),
 'image erased on successful reset');
SELECT extensions.ok(NOT has_function_privilege('anon','public.recovery_consume_reset(uuid,text,text)','EXECUTE'),
 'anonymous clients cannot call password reset RPC');
SELECT extensions.ok(NOT has_function_privilege('authenticated','public.recovery_begin(text,text,text,text,text,text)','EXECUTE'),
 'authenticated clients cannot call identity matching RPC');
SELECT extensions.ok(NOT has_table_privilege('anon','private.password_recovery_requests','SELECT'),
 'anonymous clients cannot inspect private evidence');
SELECT extensions.ok(NOT has_table_privilege('authenticated','private.password_recovery_audit','SELECT'),
 'authenticated clients cannot inspect audit history');
SELECT extensions.ok((SELECT count(*)=1 FROM private.password_recovery_audit
 WHERE event='reset_consumed' AND request_id=(SELECT id FROM recovery_cases WHERE name='valid')),
 'reset consumption is audited once');

INSERT INTO recovery_cases VALUES ('expired', public.recovery_begin(
 'recovery-one@example.invalid','+201111111111','REC-001',repeat('h',64),repeat('1',64),repeat('7',64)));
SELECT extensions.ok(public.recovery_put_image((SELECT id FROM recovery_cases WHERE name='expired'),
 repeat('h',64),'image/png',encode(repeat('x',64)::bytea,'base64')),
 'second request accepts private image');
SELECT public.recovery_issue_code((SELECT id FROM recovery_cases WHERE name='expired'),repeat('h',64),repeat('j',64));
SELECT public.recovery_mark_sms((SELECT id FROM recovery_cases WHERE name='expired'),repeat('h',64),true);
UPDATE private.password_recovery_requests SET otp_expires_at=now()-interval '1 second'
 WHERE request_hash=repeat('h',64);
SELECT extensions.ok(NOT public.recovery_verify_code((SELECT id FROM recovery_cases WHERE name='expired'),
 repeat('h',64),repeat('j',64),repeat('k',64)),'expired OTP rejected');
UPDATE private.password_recovery_requests SET otp_expires_at=now()+interval '5 minutes',
 expires_at=now()-interval '1 second' WHERE request_hash=repeat('h',64);
SELECT extensions.ok(NOT public.recovery_verify_code((SELECT id FROM recovery_cases WHERE name='expired'),
 repeat('h',64),repeat('j',64),repeat('k',64)),'expired recovery request rejected');

INSERT INTO recovery_cases VALUES ('attempts', public.recovery_begin(
 'recovery-one@example.invalid','+201111111111','REC-001',repeat('i',64),repeat('1',64),repeat('8',64)));
SELECT public.recovery_put_image((SELECT id FROM recovery_cases WHERE name='attempts'),
 repeat('i',64),'image/png',encode(repeat('x',64)::bytea,'base64'));
SELECT public.recovery_issue_code((SELECT id FROM recovery_cases WHERE name='attempts'),repeat('i',64),repeat('j',64));
SELECT public.recovery_mark_sms((SELECT id FROM recovery_cases WHERE name='attempts'),repeat('i',64),true);
DO $$ BEGIN
 FOR i IN 1..5 LOOP
  PERFORM public.recovery_verify_code((SELECT id FROM recovery_cases WHERE name='attempts'),
   repeat('i',64),repeat('z',64),repeat('k',64));
 END LOOP;
END $$;
SELECT extensions.ok(NOT public.recovery_verify_code((SELECT id FROM recovery_cases WHERE name='attempts'),
 repeat('i',64),repeat('j',64),repeat('k',64)),'correct OTP denied after five failed attempts');
SELECT extensions.is((SELECT otp_attempts FROM private.password_recovery_requests WHERE request_hash=repeat('i',64)),
 5,'OTP attempt counter capped at five');
SELECT extensions.is(public.recovery_issue_code((SELECT id FROM recovery_cases WHERE name='attempts'),
 repeat('i',64),repeat('j',64)),NULL::text,'immediate resend blocked by cooldown');

INSERT INTO recovery_cases VALUES ('sms_failed', public.recovery_begin(
 'recovery-one@example.invalid','+201111111111','REC-001',repeat('s',64),repeat('1',64),repeat('d',64)));
SELECT public.recovery_put_image((SELECT id FROM recovery_cases WHERE name='sms_failed'),
 repeat('s',64),'image/png',encode(repeat('x',64)::bytea,'base64'));
SELECT public.recovery_issue_code((SELECT id FROM recovery_cases WHERE name='sms_failed'),repeat('s',64),repeat('j',64));
SELECT public.recovery_mark_sms((SELECT id FROM recovery_cases WHERE name='sms_failed'),repeat('s',64),false);
SELECT extensions.is((SELECT status FROM private.password_recovery_requests WHERE request_hash=repeat('s',64)),
 'image_uploaded','failed SMS returns to retryable state');
SELECT extensions.ok(NOT public.recovery_verify_code((SELECT id FROM recovery_cases WHERE name='sms_failed'),
 repeat('s',64),repeat('j',64),repeat('k',64)),'failed SMS code cannot be verified');

DO $$ BEGIN
 FOR i IN 1..5 LOOP
  PERFORM public.recovery_begin('recovery-one@example.invalid','+201111111111','REC-001',
   lpad(i::text,64,'0'),repeat('X',64),repeat('Y',64));
 END LOOP;
END $$;
SELECT extensions.throws_ok($$SELECT public.recovery_begin(
 'recovery-one@example.invalid','+201111111111','REC-001',repeat('Z',64),repeat('X',64),repeat('Y',64))$$,
 'P0001','recovery_rate_limited','email-keyed request rate limit enforced');

UPDATE auth.users SET banned_until=now()+interval '1 day'
 WHERE id='c1000000-0000-4000-8000-000000000001';
INSERT INTO recovery_cases VALUES ('banned', public.recovery_begin(
 'recovery-one@example.invalid','+201111111111','REC-001',repeat('q',64),repeat('1',64),repeat('b',64)));
SELECT extensions.is((SELECT account_id FROM private.password_recovery_requests
 WHERE request_hash=repeat('q',64)),NULL::uuid,'Auth-banned account cannot match');
UPDATE auth.users SET banned_until=NULL
 WHERE id='c1000000-0000-4000-8000-000000000001';
INSERT INTO recovery_cases VALUES ('changed_phone', public.recovery_begin(
 'recovery-one@example.invalid','+201111111111','REC-001',repeat('r',64),repeat('1',64),repeat('c',64)));
SELECT public.recovery_put_image((SELECT id FROM recovery_cases WHERE name='changed_phone'),
 repeat('r',64),'image/png',encode(repeat('x',64)::bytea,'base64'));
UPDATE auth.users SET phone='+209999999999'
 WHERE id='c1000000-0000-4000-8000-000000000001';
SELECT extensions.is(public.recovery_issue_code((SELECT id FROM recovery_cases WHERE name='changed_phone'),
 repeat('r',64),repeat('j',64)),NULL::text,'changed phone cannot receive recovery code');
SELECT * FROM extensions.finish();
ROLLBACK;
