-- Migration 142: UUID primary keys
--
-- Every record id becomes a uuid, with the columns that point at one. Names
-- say which columns those are: `id`, `*_id`, `*_ids` and
-- projects.compliance_regulations. The one-row settings tables keep their
-- integer id, and users.id was already text.
--
-- An old number becomes the same uuid everywhere it is stored, so links
-- between rows still match. The uuids come from a random salt that is not
-- kept, so they can't be worked out from the old numbers. Ids inside JSON
-- columns are left alone: reset the demo data after this migration.
--
-- Foreign keys are dropped and put back unchanged. Indexes, unique
-- constraints and NOT NULL survive a type change on their own.
--
-- Idempotent: only integer columns are touched, so a database created from
-- the current schema has nothing to convert.

-- How far a user has read becomes a time: uuids have no order to compare.
ALTER TABLE project_message_reads
  ADD COLUMN IF NOT EXISTS last_read_at timestamp NOT NULL DEFAULT now(),
  DROP COLUMN IF EXISTS last_read_message_id;

-- These two defaults read the old number sequences.
ALTER TABLE map_template_phases ALTER COLUMN local_key SET DEFAULT 'phase_' || gen_random_uuid()::text;
ALTER TABLE map_template_steps ALTER COLUMN local_key SET DEFAULT 'step_' || gen_random_uuid()::text;

DO $$
DECLARE
  salt text := gen_random_uuid()::text;
  tbl record;
  fk record;
  fks jsonb := '[]'::jsonb;
BEGIN
  CREATE TEMP TABLE uuid_columns ON COMMIT DROP AS
    SELECT c.oid AS relid, c.oid::regclass::text AS tbl, a.attnum, a.attname AS col,
           a.atttypid = 'integer[]'::regtype AS is_array,
           pg_get_expr(d.adbin, d.adrelid) AS dflt,
           pg_get_serial_sequence(c.oid::regclass::text, a.attname) AS seq
      FROM pg_class c
      JOIN pg_attribute a ON a.attrelid = c.oid AND a.attnum > 0 AND NOT a.attisdropped
      LEFT JOIN pg_attrdef d ON d.adrelid = c.oid AND d.adnum = a.attnum
     WHERE c.relnamespace = 'public'::regnamespace
       AND c.relkind = 'r'
       AND a.atttypid IN ('integer'::regtype, 'integer[]'::regtype)
       AND (a.attname = 'id' OR a.attname ~ '_ids?$' OR a.attname = 'compliance_regulations')
       AND NOT (a.attname = 'id' AND c.relname IN (
         'app_state', 'audit_logins_cleanup_state', 'email_automation_config', 'hubspot_connection',
         'impactiq_connection', 'outlook_signin_config', 'sso_config'));

  IF NOT EXISTS (SELECT 1 FROM uuid_columns) THEN
    RETURN;
  END IF;

  EXECUTE format($f$
    CREATE FUNCTION pg_temp.id_to_uuid(n integer) RETURNS uuid LANGUAGE sql IMMUTABLE STRICT AS $body$
      SELECT overlay(overlay(md5(%L || n) PLACING '4' FROM 13 FOR 1) PLACING 'a' FROM 17 FOR 1)::uuid
    $body$
  $f$, salt);
  CREATE FUNCTION pg_temp.ids_to_uuids(ns integer[]) RETURNS uuid[] LANGUAGE sql IMMUTABLE STRICT AS $body$
    SELECT COALESCE(array_agg(pg_temp.id_to_uuid(n) ORDER BY i), '{}') FROM unnest(ns) WITH ORDINALITY AS u(n, i)
  $body$;

  FOR fk IN
    SELECT DISTINCT con.conrelid::regclass::text AS tbl, con.conname, pg_get_constraintdef(con.oid) AS def
      FROM pg_constraint con
      JOIN uuid_columns u
        ON (u.relid = con.conrelid AND u.attnum = ANY (con.conkey))
        OR (u.relid = con.confrelid AND u.attnum = ANY (con.confkey))
     WHERE con.contype = 'f'
  LOOP
    fks := fks || jsonb_build_object('tbl', fk.tbl, 'name', fk.conname, 'def', fk.def);
    EXECUTE format('ALTER TABLE %s DROP CONSTRAINT %I', fk.tbl, fk.conname);
  END LOOP;

  FOR tbl IN
    SELECT u.tbl AS name,
           string_agg(
             CASE WHEN u.dflt IS NOT NULL THEN format('ALTER COLUMN %I DROP DEFAULT, ', u.col) ELSE '' END
             || format('ALTER COLUMN %I TYPE %s USING pg_temp.%s(%I)', u.col,
                  CASE WHEN u.is_array THEN 'uuid[]' ELSE 'uuid' END,
                  CASE WHEN u.is_array THEN 'ids_to_uuids' ELSE 'id_to_uuid' END, u.col)
             || CASE
                  WHEN u.dflt LIKE 'nextval(%' THEN format(', ALTER COLUMN %I SET DEFAULT gen_random_uuid()', u.col)
                  WHEN u.is_array AND u.dflt IS NOT NULL
                    THEN format(', ALTER COLUMN %I SET DEFAULT %s', u.col, replace(u.dflt, 'integer[]', 'uuid[]'))
                  ELSE ''
                END, ', ') AS changes
      FROM uuid_columns u
     GROUP BY u.tbl
  LOOP
    EXECUTE format('ALTER TABLE %s %s', tbl.name, tbl.changes);
  END LOOP;

  FOR tbl IN SELECT seq FROM uuid_columns WHERE seq IS NOT NULL LOOP
    EXECUTE format('DROP SEQUENCE IF EXISTS %s', tbl.seq);
  END LOOP;

  FOR fk IN SELECT * FROM jsonb_to_recordset(fks) AS f(tbl text, name text, def text) LOOP
    EXECUTE format('ALTER TABLE %s ADD CONSTRAINT %I %s', fk.tbl, fk.name, fk.def);
  END LOOP;
END $$;
