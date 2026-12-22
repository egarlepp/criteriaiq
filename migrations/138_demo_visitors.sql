-- Migration 138: demo visitors.
--
-- One row per outside person who opens the Demo Engineer account without its
-- password: a personal access link (token_hash, the SHA-256 of the link's
-- token) or a reviewer from the website that signs passes (reviewer_id, the
-- person's id there). signed_out_at ends every session opened before it.
-- demo_visitor_used_passes makes a signed pass work once.
-- See docs/admin/demo-mode.md "Personal access".

CREATE TABLE IF NOT EXISTS demo_visitors (
  id serial PRIMARY KEY,
  token_hash varchar(64),
  reviewer_id varchar(100),
  name varchar(80) NOT NULL,
  created_by varchar REFERENCES users(id) ON DELETE SET NULL,
  created_at timestamp NOT NULL DEFAULT now(),
  expires_at timestamp NOT NULL,
  revoked_at timestamp,
  signed_out_at timestamp,
  last_used_at timestamp,
  use_count integer NOT NULL DEFAULT 0
);

CREATE UNIQUE INDEX IF NOT EXISTS demo_visitors_token_hash_unique ON demo_visitors (token_hash);
CREATE UNIQUE INDEX IF NOT EXISTS demo_visitors_reviewer_id_unique ON demo_visitors (reviewer_id);

CREATE TABLE IF NOT EXISTS demo_visitor_used_passes (
  pass_id varchar(100) PRIMARY KEY,
  expires_at timestamp NOT NULL
);
