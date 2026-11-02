BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.no_plan();

-- Inspect effective grants after the complete migration sequence, including
-- every present private column rather than a hard-coded sample of two fields.
SELECT extensions.ok(
  NOT has_table_privilege(actor, 'public.profiles', 'SELECT'),
  format('%s has no table-wide profile SELECT', actor)
) FROM unnest(ARRAY['anon', 'authenticated']) AS actor;

SELECT extensions.ok(
  NOT has_column_privilege(actor, 'public.profiles', attribute.attname, 'SELECT'),
  format('%s cannot directly select private profile column %s', actor, attribute.attname)
)
FROM pg_attribute AS attribute
CROSS JOIN unnest(ARRAY['anon', 'authenticated']) AS actor
WHERE attribute.attrelid = 'public.profiles'::regclass
  AND attribute.attnum > 0 AND NOT attribute.attisdropped
  AND attribute.attname <> ALL(ARRAY[
    'id', 'full_name', 'full_name_ar', 'avatar_url',
    'college_id', 'department_id', 'created_at', 'updated_at'
  ]);

UPDATE public.profiles SET phone = 'fixture-first-private'
 WHERE id = 'd0000000-0000-4000-8000-000000000008';
UPDATE public.profiles SET phone = 'fixture-second-private'
 WHERE id = 'd0000000-0000-4000-8000-000000000009';

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub', 'd0000000-0000-4000-8000-000000000008', true);
SELECT extensions.lives_ok(
  $$SELECT id, full_name, full_name_ar, avatar_url, college_id, department_id,
    created_at, updated_at FROM public.profiles
    WHERE id = 'd0000000-0000-4000-8000-000000000009'$$,
  'safe directory projection remains queryable without private grants'
);
SELECT extensions.throws_ok(
  $$SELECT * FROM public.profiles$$, '42501', NULL,
  'SELECT star cannot bypass the safe column contract'
);
SELECT extensions.is(
  (SELECT count(*)::integer FROM public.get_my_profile_private()
    WHERE phone = 'fixture-first-private'),
  1, 'private profile RPC returns the first caller own record'
);
SELECT extensions.is(
  (SELECT count(*)::integer FROM public.get_my_profile_private()
    WHERE phone = 'fixture-second-private'),
  0, 'private profile RPC does not disclose the second caller record'
);
SELECT set_config('request.jwt.claim.sub', 'd0000000-0000-4000-8000-000000000009', true);
SELECT extensions.is(
  (SELECT count(*)::integer FROM public.get_my_profile_private()
    WHERE phone = 'fixture-second-private'),
  1, 'private profile RPC follows the switched caller identity'
);
SELECT extensions.is(
  (SELECT count(*)::integer FROM public.get_my_profile_private()
    WHERE phone = 'fixture-first-private'),
  0, 'switched identity cannot retain the first caller private record'
);
RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
