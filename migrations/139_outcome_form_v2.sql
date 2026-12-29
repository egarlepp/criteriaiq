-- Migration 139: Outcome Intelligence form v2
-- (docs/features/outcome-intelligence-system.md).
--
-- project_outcomes gains the "did the validation decide it" answer, other
-- reasons, structured competitors (ids from the project's competitors and
-- the one that won), failed criteria that cost the deal, the project
-- snapshot taken at close, and which fields the AI drafted. The free-text
-- competitors column is dropped (structured competitors replace it).
--
-- outcome_requests gains the snapshot taken when the close is detected.
-- outcome_reason_codes holds the reason codes admins manage; the built-in
-- codes are added by the app the first time the list is read.
--
-- Production applies migrations at boot via
-- `server/lib/migrations-runner.ts`; drizzle-kit push is NOT run on
-- redeploy. Idempotent: every statement checks before it creates.

ALTER TABLE project_outcomes ADD COLUMN IF NOT EXISTS validation_influence VARCHAR(20);
ALTER TABLE project_outcomes ADD COLUMN IF NOT EXISTS secondary_reason_codes TEXT[];
ALTER TABLE project_outcomes ADD COLUMN IF NOT EXISTS competitor_ids INTEGER[];
ALTER TABLE project_outcomes ADD COLUMN IF NOT EXISTS winning_competitor_id INTEGER;
ALTER TABLE project_outcomes ADD COLUMN IF NOT EXISTS linked_criteria_ids INTEGER[];
ALTER TABLE project_outcomes ADD COLUMN IF NOT EXISTS close_snapshot JSONB;
ALTER TABLE project_outcomes ADD COLUMN IF NOT EXISTS ai_assist JSONB;
ALTER TABLE project_outcomes DROP COLUMN IF EXISTS competitors;

ALTER TABLE outcome_requests ADD COLUMN IF NOT EXISTS snapshot JSONB;

CREATE TABLE IF NOT EXISTS outcome_reason_codes (
  id SERIAL PRIMARY KEY,
  outcome_type VARCHAR(20) NOT NULL,
  code VARCHAR(100) NOT NULL,
  label VARCHAR(100),
  sort_order INTEGER NOT NULL DEFAULT 0,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'outcome_reason_codes_type_code_unique'
  ) THEN
    ALTER TABLE outcome_reason_codes
      ADD CONSTRAINT outcome_reason_codes_type_code_unique UNIQUE (outcome_type, code);
  END IF;
END $$;
