// @vitest-environment node
//
// Upgrading an existing install must end in the same place as installing
// fresh. Every other database suite runs on a new install, where Drizzle push
// builds the tables, so a missing or wrong migration goes unnoticed there and
// only breaks installs that already exist.
import { afterAll, beforeAll, describe, expect, inject, it } from "vitest";
import pg from "pg";
import { randomBytes } from "node:crypto";
import { dbReady } from "../db";
import { listKnownMigrationFiles, runPendingMigrations, type RunMigrationsResult } from "../lib/migrations-runner";
import { withDatabase } from "../../test/db/connection";
import { describeStructure, restoreUpgradeBaseline } from "../../test/db/upgrade-baseline";

/** Core records that no migration may add to or remove from. */
const KEPT_TABLES = ["users", "customers", "projects", "map_phases", "map_steps", "map_tasks", "success_criteria", "documents"];

async function countRows(pool: pg.Pool): Promise<Record<string, number>> {
  const counts: Record<string, number> = {};
  for (const table of KEPT_TABLES) {
    const { rows } = await pool.query<{ n: number }>(`SELECT count(*)::int AS n FROM "${table}"`);
    counts[table] = rows[0]!.n;
  }
  return counts;
}

/** Which record each link leads to, by name, since the ids themselves may change. */
const LINKS: Record<string, string> = {
  "project to account": `SELECT p.name AS a, c.account_name AS b FROM projects p JOIN customers c ON c.id = p.customer_id`,
  "step to phase": `SELECT s.name AS a, p.name AS b FROM map_steps s JOIN map_phases p ON p.id = s.phase_id`,
  "task to step": `SELECT t.name AS a, s.name AS b FROM map_tasks t JOIN map_steps s ON s.id = t.step_id`,
  "criterion to project": `SELECT sc.criterion AS a, p.name AS b FROM success_criteria sc JOIN projects p ON p.id = sc.project_id`,
};

async function readLinks(pool: pg.Pool): Promise<Record<string, string[]>> {
  const links: Record<string, string[]> = {};
  for (const [name, query] of Object.entries(LINKS)) {
    const { rows } = await pool.query<{ a: string; b: string }>(query);
    links[name] = rows.map((row) => `${row.a} -> ${row.b}`).sort();
  }
  return links;
}

async function structureOf(url: string): Promise<string[]> {
  const client = new pg.Client({ connectionString: url });
  await client.connect();
  try {
    return await describeStructure(client);
  } finally {
    await client.end();
  }
}

describe.skipIf(!dbReady)("upgrading an install from the first public release", () => {
  let upgradedUrl: string;
  let pool: pg.Pool;
  let alreadyApplied: string[];
  let rowsBefore: Record<string, number>;
  let linksBefore: Record<string, string[]>;
  let firstRun: RunMigrationsResult;

  beforeAll(async () => {
    const serverUrl = inject("dbTestServerUrl");
    // Shares the run's prefix, so the global teardown drops it.
    upgradedUrl = withDatabase(serverUrl, `${inject("dbTestPrefix")}_${randomBytes(4).toString("hex")}`);
    await restoreUpgradeBaseline(serverUrl, upgradedUrl);

    pool = new pg.Pool({ connectionString: upgradedUrl });
    const { rows } = await pool.query<{ filename: string }>("SELECT filename FROM schema_migrations");
    alreadyApplied = rows.map((row) => row.filename);
    rowsBefore = await countRows(pool);
    linksBefore = await readLinks(pool);
    firstRun = await runPendingMigrations(pool);
  });

  afterAll(async () => {
    await pool?.end();
  });

  it("applies exactly the migrations added since that release", () => {
    const added = listKnownMigrationFiles().filter((file) => !alreadyApplied.includes(file));
    expect(added.length).toBeGreaterThan(0);
    expect(firstRun.applied).toEqual(added);
  });

  it("ends with the same tables, constraints and indexes as a fresh install", async () => {
    const [upgraded, fresh] = await Promise.all([structureOf(upgradedUrl), structureOf(process.env.DATABASE_URL!)]);
    expect({
      missingAfterUpgrade: fresh.filter((line) => !upgraded.includes(line)),
      leftOverAfterUpgrade: upgraded.filter((line) => !fresh.includes(line)),
    }).toEqual({ missingAfterUpgrade: [], leftOverAfterUpgrade: [] });
  });

  it("keeps the existing records", async () => {
    expect(Object.values(rowsBefore).every((count) => count > 0)).toBe(true);
    expect(await countRows(pool)).toEqual(rowsBefore);
  });

  it("keeps the links between records", async () => {
    for (const [name, links] of Object.entries(linksBefore)) expect(links.length, name).toBeGreaterThan(0);
    expect(await readLinks(pool)).toEqual(linksBefore);
  });

  it("changes nothing when it runs again", async () => {
    expect((await runPendingMigrations(pool)).applied).toEqual([]);
  });
});
