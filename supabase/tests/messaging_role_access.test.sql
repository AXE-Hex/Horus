BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.no_plan();

CREATE TEMP TABLE messaging_role_fixtures AS
 SELECT code, ('ba000000-0000-4000-8000-'||lpad(row_number() OVER (ORDER BY code)::text,12,'0'))::uuid user_id,
 code NOT IN ('guest','parent','recruiter') eligible
 FROM public.role_definitions WHERE is_active;
GRANT SELECT ON messaging_role_fixtures TO authenticated;
INSERT INTO auth.users(id,aud,role,email,raw_user_meta_data)
 SELECT user_id,'authenticated','authenticated',code||'@messaging-test.invalid',jsonb_build_object('full_name','Synthetic '||code,'roles',jsonb_build_array('rector'))
 FROM messaging_role_fixtures;
INSERT INTO public.colleges(id,code,name_en,name_ar)
 VALUES('ba100000-0000-4000-8000-000000000001','MSG-ROLES','Synthetic messaging faculty','كلية اختبار');
UPDATE public.profiles SET college_id='ba100000-0000-4000-8000-000000000001'
 WHERE id IN (SELECT user_id FROM messaging_role_fixtures);
DELETE FROM public.user_roles WHERE user_id IN (SELECT user_id FROM messaging_role_fixtures);
INSERT INTO public.user_roles(user_id,role_id)
 SELECT f.user_id,r.id FROM messaging_role_fixtures f JOIN public.role_definitions r ON r.code=f.code;

SELECT extensions.is((SELECT count(*) FROM messaging_role_fixtures),21::bigint,'all 21 canonical roles are exercised');
SELECT extensions.ok(NOT EXISTS(SELECT 1 FROM public.permissions WHERE code='messaging.access'),
 'older clients retain a closed canonical permission catalog without unknown codes');
SELECT extensions.ok(NOT has_table_privilege('authenticated','private.messaging_role_access','SELECT'),
 'clients cannot enumerate or modify trusted messaging capability grants');
SELECT extensions.ok(NOT has_function_privilege('authenticated','private.messaging_user_eligible(uuid)','EXECUTE'),
 'arbitrary-user eligibility helper is private');
SELECT extensions.ok(NOT has_function_privilege('anon','public.can_access_messaging()','EXECUTE'),
 'anonymous caller cannot use messaging eligibility');
SELECT extensions.ok(NOT has_function_privilege('anon','public.open_college_direct_conversation(uuid)','EXECUTE'),
 'anonymous caller cannot create conversations');

CREATE FUNCTION pg_temp.messaging_role_checks() RETURNS SETOF text LANGUAGE plpgsql AS $checks$
DECLARE actor record; eligible_count bigint;
BEGIN
 FOR actor IN SELECT * FROM messaging_role_fixtures ORDER BY code LOOP
  PERFORM set_config('request.jwt.claim.sub',actor.user_id::text,true);
  RETURN NEXT extensions.ok(public.can_access_messaging()=actor.eligible,actor.code||' eligibility uses canonical assignments');
  IF actor.eligible THEN
   SELECT count(*) INTO eligible_count FROM public.search_college_message_people('',NULL,NULL,0,100);
   RETURN NEXT extensions.is(eligible_count,17::bigint,actor.code||' sees all other 17 internal roles, never external users');
  ELSE
   RETURN NEXT extensions.throws_ok('SELECT * FROM public.search_college_message_people()', '42501',NULL,actor.code||' discovery denied without institutional relationship');
  END IF;
 END LOOP;
END;
$checks$;
GRANT EXECUTE ON FUNCTION pg_temp.messaging_role_checks() TO authenticated;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','',true);
SELECT extensions.ok(NOT public.can_access_messaging(),'missing caller identity fails closed');
SELECT * FROM pg_temp.messaging_role_checks();
RESET ROLE;
-- Prove revocation acts on an existing membership without erasing its records.
INSERT INTO public.conversations(id,created_by)
 SELECT 'ba200000-0000-4000-8000-000000000001',user_id FROM messaging_role_fixtures WHERE code='professor';
INSERT INTO public.conversation_members(conversation_id,user_id)
 SELECT 'ba200000-0000-4000-8000-000000000001',user_id FROM messaging_role_fixtures WHERE code IN ('professor','dean');
DELETE FROM private.messaging_role_access WHERE role_id=(SELECT id FROM public.role_definitions WHERE code='professor');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub',(SELECT user_id::text FROM messaging_role_fixtures WHERE code='professor'),true);
SELECT extensions.ok(NOT public.can_access_messaging(),'revoked capability fails closed despite active professor role');
SELECT extensions.is((SELECT count(*) FROM public.conversations WHERE id='ba200000-0000-4000-8000-000000000001'),0::bigint,'revoked capability hides existing history');
SELECT extensions.ok(NOT public.can_access_storage_conversation('ba200000-0000-4000-8000-000000000001'),'revoked capability denies conversation storage too');
SELECT extensions.throws_ok($sql$INSERT INTO public.messages(conversation_id,sender_id,content)
 VALUES('ba200000-0000-4000-8000-000000000001',auth.uid(),'Denied after revocation')$sql$,
 '42501',NULL,'revoked member cannot send through direct table API');
RESET ROLE;
SELECT extensions.is((SELECT count(*) FROM public.conversation_members WHERE conversation_id='ba200000-0000-4000-8000-000000000001'),2::bigint,'revocation preserves existing conversation membership records');
RESET ROLE;
INSERT INTO private.messaging_role_access(role_id)
 SELECT id FROM public.role_definitions WHERE code='professor';
INSERT INTO public.messages(conversation_id,sender_id,content)
 SELECT 'ba200000-0000-4000-8000-000000000001',user_id,'Private retained history'
 FROM messaging_role_fixtures WHERE code='dean';
DELETE FROM public.conversation_members WHERE conversation_id='ba200000-0000-4000-8000-000000000001'
 AND user_id=(SELECT user_id FROM messaging_role_fixtures WHERE code='professor');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub',(SELECT user_id::text FROM messaging_role_fixtures WHERE code='professor'),true);
SELECT extensions.is((SELECT count(*) FROM public.conversations WHERE id='ba200000-0000-4000-8000-000000000001'),0::bigint,
 'former creator cannot read retained previews after leaving');
SELECT extensions.lives_ok($sql$INSERT INTO public.conversations(created_by) VALUES(auth.uid()) RETURNING id$sql$,
 'legacy empty-conversation INSERT RETURNING remains usable');
RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
