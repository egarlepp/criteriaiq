-- Migration 141: staff comments on projects, gaps, success criteria and MAP
-- tasks.
--
-- One row per comment. project_id is always set; at most one of gap_id,
-- criterion_id and map_task_id is, and none means the comment is on the
-- project itself. parent_id makes a comment a reply. mentioned_user_ids holds
-- the staff named with @ in the text. author_user_id is a soft reference to
-- users.id (like project_messages) so archived users keep their comments.
-- Deleting a comment sets deleted_at and clears the text. Rows go when their
-- project or item goes.
--
-- Production applies migrations at boot via
-- `server/lib/migrations-runner.ts`; drizzle-kit push is NOT run on
-- redeploy. Idempotent: IF NOT EXISTS.

CREATE TABLE IF NOT EXISTS comments (
  id serial PRIMARY KEY,
  project_id integer NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  gap_id integer REFERENCES project_gaps(id) ON DELETE CASCADE,
  criterion_id integer REFERENCES success_criteria(id) ON DELETE CASCADE,
  map_task_id integer REFERENCES map_tasks(id) ON DELETE CASCADE,
  parent_id integer REFERENCES comments(id) ON DELETE CASCADE,
  author_user_id varchar,
  body text NOT NULL,
  mentioned_user_ids text[] NOT NULL DEFAULT '{}'::text[],
  created_at timestamp NOT NULL DEFAULT now(),
  deleted_at timestamp
);

CREATE INDEX IF NOT EXISTS idx_comments_project_created ON comments (project_id, created_at);
CREATE INDEX IF NOT EXISTS idx_comments_gap ON comments (gap_id);
CREATE INDEX IF NOT EXISTS idx_comments_criterion ON comments (criterion_id);
CREATE INDEX IF NOT EXISTS idx_comments_map_task ON comments (map_task_id);
CREATE INDEX IF NOT EXISTS idx_comments_parent ON comments (parent_id);
