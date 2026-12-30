import { execFileSync } from "node:child_process";
import { randomBytes } from "node:crypto";
import path from "node:path";
import pg from "pg";
import type { TestProject } from "vitest/node";
import { runAdminStatement, withDatabase } from "./connection";

const ROOT = path.resolve(import.meta.dirname, "..", "..");

function runNode(args: string[], databaseUrl: string): void {
  try {
    execFileSync(process.execPath, args, {
      cwd: ROOT,
      env: { ...process.env, DATABASE_URL: databaseUrl },
      encoding: "utf8",
      stdio: "pipe",
    });
  } catch (error) {
    const { stdout, stderr } = error as { stdout?: string; stderr?: string };
    throw new Error(`Preparing the test database failed: node ${args.join(" ")}\n${stdout ?? ""}\n${stderr ?? ""}`);
  }
}

/**
 * Builds one template database the way a new install gets its schema: Drizzle
 * push, then every migration, then the boot seeders. Each test file clones it
 * (per-file-database.ts). The database named in DATABASE_URL is only used to
 * connect; nothing in it is read or changed.
 */
export default async function setup(project: TestProject): Promise<() => Promise<void>> {
  const serverUrl = process.env.DATABASE_URL;
  if (!serverUrl) {
    throw new Error("npm run test:db needs DATABASE_URL to point at a Postgres server. See docs/guides/local-dev-setup.md.");
  }

  const prefix = `criteriaiq_test_${randomBytes(4).toString("hex")}`;
  const templateUrl = withDatabase(serverUrl, `${prefix}_template`);

  const dropAll = async (): Promise<void> => {
    const client = new pg.Client({ connectionString: serverUrl });
    await client.connect();
    try {
      const { rows } = await client.query<{ datname: string }>(
        "SELECT datname FROM pg_database WHERE starts_with(datname, $1)",
        [`${prefix}_`],
      );
      for (const { datname } of rows) {
        await client.query(`DROP DATABASE IF EXISTS "${datname}" WITH (FORCE)`);
      }
    } finally {
      await client.end();
    }
  };

  await runAdminStatement(serverUrl, `CREATE DATABASE "${prefix}_template"`);
  try {
    runNode([path.join("node_modules", "drizzle-kit", "bin.cjs"), "push", "--force"], templateUrl);
    runNode(["--import", "tsx/esm", path.join("test", "db", "prepare-template.ts")], templateUrl);
  } catch (error) {
    await dropAll();
    throw error;
  }

  project.provide("dbTestServerUrl", serverUrl);
  project.provide("dbTestPrefix", prefix);
  return dropAll;
}
