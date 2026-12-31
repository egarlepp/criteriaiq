import fs from "node:fs";
import path from "node:path";
import pg from "pg";
import { runAdminStatement } from "./connection";

/** The database of the first public release (v0.12.0) with a little demo data. */
const BASELINE_FILE = path.join(import.meta.dirname, "upgrade-baseline.sql");

/** Create `databaseUrl` and fill it with the baseline install. */
export async function restoreUpgradeBaseline(serverUrl: string, databaseUrl: string): Promise<void> {
  const database = new URL(databaseUrl).pathname.slice(1);
  // Lines starting with a backslash are psql commands that pg_dump adds.
  const dump = fs
    .readFileSync(BASELINE_FILE, "utf8")
    .replaceAll("\r\n", "\n")
    .replace(/^\\(?:un)?restrict .*$/gm, "");

  await runAdminStatement(serverUrl, `CREATE DATABASE "${database}"`);
  const client = new pg.Client({ connectionString: databaseUrl });
  await client.connect();
  try {
    await client.query(dump);
  } finally {
    await client.end();
  }
}

/**
 * Every column, constraint and index in the database, one readable line each.
 * Left out on purpose: column order, because a migration always adds a column
 * at the end; foreign key names, because Drizzle and hand-written SQL name them
 * differently; and text casts and brackets in CHECK rules, because Postgres
 * rewrites them when it restores a dump.
 */
export async function describeStructure(client: pg.Client): Promise<string[]> {
  const { rows } = await client.query<{ line: string }>(`
    SELECT format('column %s.%s %s%s%s', c.relname, a.attname, format_type(a.atttypid, a.atttypmod),
                  CASE WHEN a.attnotnull THEN ' not null' ELSE '' END,
                  coalesce(' default ' || pg_get_expr(d.adbin, d.adrelid), '')) AS line
      FROM pg_attribute a
      JOIN pg_class c ON c.oid = a.attrelid AND c.relkind = 'r' AND c.relnamespace = 'public'::regnamespace
      LEFT JOIN pg_attrdef d ON d.adrelid = a.attrelid AND d.adnum = a.attnum
     WHERE a.attnum > 0 AND NOT a.attisdropped
    UNION ALL
    SELECT format('constraint %s %s%s', conrelid::regclass, CASE WHEN contype = 'f' THEN '' ELSE conname || ' ' END,
                  CASE WHEN contype = 'c'
                       THEN regexp_replace(pg_get_constraintdef(oid), '::(character varying|text)(\\[\\])?|[()]', '', 'g')
                       ELSE pg_get_constraintdef(oid) END)
      FROM pg_constraint
     WHERE connamespace = 'public'::regnamespace
    UNION ALL
    SELECT 'index ' || indexdef FROM pg_indexes WHERE schemaname = 'public'
  `);
  return rows.map((row) => row.line).sort();
}
