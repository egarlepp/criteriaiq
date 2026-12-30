-- Create the two tables that migrations 036 and 039 expect, when they are missing.
--
-- A fresh install creates its tables from the current Drizzle schema, which
-- has no report_executions or dashboard_metrics table, and then runs every
-- file in this folder. 036 alters report_executions and 039 inserts into
-- dashboard_metrics, so without this file a fresh install would stop there.
-- 140 drops both tables again.
--
-- On a database that already has the tables this does nothing.
-- Idempotent.

CREATE TABLE IF NOT EXISTS report_executions (
  id serial PRIMARY KEY,
  report_id integer NOT NULL,
  executed_by varchar NOT NULL
);

CREATE TABLE IF NOT EXISTS dashboard_metrics (
  id serial PRIMARY KEY,
  name text NOT NULL,
  description text,
  category text,
  type text NOT NULL,
  config jsonb NOT NULL,
  is_system boolean DEFAULT false
);
