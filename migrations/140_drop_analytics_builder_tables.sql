-- 140: Drop the Report, Dashboard and Metric Builder tables, role rows and
-- the seeded layouts no page renders.
--
-- Nothing in the app reads or writes these tables. dashboard_layouts (the
-- Home dashboard), custom_reports and metric_snapshots stay.
--
-- Production applies migrations at boot via `server/lib/migrations-runner.ts`
-- (one transaction per file); drizzle-kit push is NOT run on redeploy.
-- Idempotent: every statement is a no-op once its target is gone.

DO $$
DECLARE
  builder_sections text[] := ARRAY[
    'analytics.report-builder',
    'analytics.dashboard-builder',
    'analytics.metric-builder',
    'analytics.calendar'
  ];
BEGIN
  IF to_regclass('public.role_permissions') IS NOT NULL THEN
    DELETE FROM role_permissions WHERE section = ANY (builder_sections);
  END IF;
  IF to_regclass('public.user_permissions') IS NOT NULL THEN
    DELETE FROM user_permissions WHERE section = ANY (builder_sections);
  END IF;
  IF to_regclass('public.dashboard_layouts') IS NOT NULL THEN
    DELETE FROM dashboard_layouts
    WHERE is_protected AND page_key IN ('account_portal', 'project_validation', 'support');
  END IF;
END $$;

DROP TABLE IF EXISTS widget_configs;
DROP TABLE IF EXISTS dashboard_configs;
DROP TABLE IF EXISTS dashboard_metrics;
DROP TABLE IF EXISTS report_executions;
