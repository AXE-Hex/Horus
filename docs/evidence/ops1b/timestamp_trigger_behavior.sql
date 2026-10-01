-- OPS1-B controlled experiment. LOCAL DATABASE ONLY.
-- Run with: podman exec -i supabase_db_Horus psql -U postgres -d postgres -X -v ON_ERROR_STOP=1 < this-file
-- All helper/table creation is inside an explicit transaction that rolls back.
-- Do not run this script against a linked/remote project.
BEGIN;
SET LOCAL TIME ZONE 'Pacific/Kiritimati';

DO $$
BEGIN
  IF to_regprocedure('public.horus_set_updated_at()') IS NOT NULL THEN
    RAISE EXCEPTION 'Local reset already defines horus_set_updated_at(); stop and inspect before running this experiment';
  END IF;
END;
$$;

CREATE TEMP TABLE ops1b_moddatetime_probe (
  id integer PRIMARY KEY,
  updated_at timestamptz NOT NULL
) ON COMMIT DROP;

CREATE TEMP TABLE ops1b_horus_probe (
  id integer PRIMARY KEY,
  updated_at timestamptz NOT NULL
) ON COMMIT DROP;

CREATE FUNCTION public.horus_set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
AS $function$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$function$;

CREATE TRIGGER ops1b_moddatetime_updated_at
BEFORE UPDATE ON ops1b_moddatetime_probe
FOR EACH ROW EXECUTE FUNCTION public.moddatetime(updated_at);

CREATE TRIGGER ops1b_horus_updated_at
BEFORE UPDATE ON ops1b_horus_probe
FOR EACH ROW EXECUTE FUNCTION public.horus_set_updated_at();

INSERT INTO ops1b_moddatetime_probe VALUES
  (1, '2001-01-01 00:00:00+00'), (2, '2001-01-01 00:00:00+00'), (3, '2001-01-01 00:00:00+00');
INSERT INTO ops1b_horus_probe VALUES
  (1, '2001-01-01 00:00:00+00'), (2, '2001-01-01 00:00:00+00'), (3, '2001-01-01 00:00:00+00');

UPDATE ops1b_moddatetime_probe SET updated_at = '2002-01-01 00:00:00+00' WHERE id = 1;
UPDATE ops1b_horus_probe SET updated_at = '2002-01-01 00:00:00+00' WHERE id = 1;
UPDATE ops1b_moddatetime_probe SET updated_at = NULL WHERE id = 2;
UPDATE ops1b_horus_probe SET updated_at = NULL WHERE id = 2;

DO $$
DECLARE
  min_m timestamptz;
  max_m timestamptz;
  min_h timestamptz;
  max_h timestamptz;
BEGIN
  IF (SELECT count(*) FROM ops1b_moddatetime_probe WHERE updated_at > '2025-01-01 00:00:00+00') <> 2 THEN
    RAISE EXCEPTION 'moddatetime did not replace supplied/null values with a current timestamp';
  END IF;
  IF (SELECT count(*) FROM ops1b_horus_probe WHERE updated_at > '2025-01-01 00:00:00+00') <> 2 THEN
    RAISE EXCEPTION 'horus helper did not replace supplied/null values with a current timestamp';
  END IF;

  UPDATE ops1b_moddatetime_probe SET updated_at = '1900-01-01 00:00:00+00';
  UPDATE ops1b_horus_probe SET updated_at = '1900-01-01 00:00:00+00';
  SELECT min(updated_at), max(updated_at) INTO min_m, max_m FROM ops1b_moddatetime_probe;
  SELECT min(updated_at), max(updated_at) INTO min_h, max_h FROM ops1b_horus_probe;
  IF min_m < transaction_timestamp() - interval '2 seconds' OR max_m > clock_timestamp() + interval '2 seconds' THEN
    RAISE EXCEPTION 'moddatetime timestamp is outside current instant tolerance';
  END IF;
  IF min_h < transaction_timestamp() - interval '2 seconds' OR max_h > clock_timestamp() + interval '2 seconds' THEN
    RAISE EXCEPTION 'horus helper timestamp is outside current instant tolerance';
  END IF;
  IF (SELECT count(*) FROM ops1b_moddatetime_probe WHERE updated_at > '2025-01-01 00:00:00+00') <> 3
     OR (SELECT count(*) FROM ops1b_horus_probe WHERE updated_at > '2025-01-01 00:00:00+00') <> 3 THEN
    RAISE EXCEPTION 'one or more rows did not receive a current timestamp in the multi-row update';
  END IF;
  IF max_m - min_m > interval '2 seconds' OR max_h - min_h > interval '2 seconds' THEN
    RAISE EXCEPTION 'timestamps within a multi-row statement exceeded the allowed spread';
  END IF;
  RAISE NOTICE 'multi-row spread seconds: moddatetime=%, horus=%', extract(epoch from max_m-min_m), extract(epoch from max_h-min_h);
END;
$$;

DO $$
DECLARE
  before_m timestamptz;
  after_m timestamptz;
  before_h timestamptz;
  after_h timestamptz;
BEGIN
  SELECT updated_at INTO before_m FROM ops1b_moddatetime_probe WHERE id = 1;
  SELECT updated_at INTO before_h FROM ops1b_horus_probe WHERE id = 1;
  PERFORM pg_sleep(0.1);
  UPDATE ops1b_moddatetime_probe SET updated_at = '1900-01-01 00:00:00+00' WHERE id = 1;
  UPDATE ops1b_horus_probe SET updated_at = '1900-01-01 00:00:00+00' WHERE id = 1;
  SELECT updated_at INTO after_m FROM ops1b_moddatetime_probe WHERE id = 1;
  SELECT updated_at INTO after_h FROM ops1b_horus_probe WHERE id = 1;
  RAISE NOTICE 'same-transaction second-update delta seconds: moddatetime=%, horus=%',
    extract(epoch from after_m-before_m), extract(epoch from after_h-before_h);
  IF after_h <> before_h THEN
    RAISE EXCEPTION 'horus now() timestamp unexpectedly changed within one transaction';
  END IF;
  IF after_m <> before_m THEN
    RAISE EXCEPTION 'moddatetime timestamp changed within one transaction';
  END IF;
  IF after_h <> transaction_timestamp() OR after_m <> transaction_timestamp() THEN
    RAISE EXCEPTION 'helper output did not equal transaction timestamp in selected timezone';
  END IF;
END;
$$;

ROLLBACK;
