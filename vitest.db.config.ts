import fs from "node:fs";
import path from "node:path";
import { defineConfig, mergeConfig } from "vitest/config";
import baseConfig from "./vitest.config.ts";
import { FailOnSkippedReporter } from "./test/db/fail-on-skipped-reporter.ts";

// Database-backed suites only (`npm run test:db`). They skip themselves in a
// plain `npx vitest run` without DATABASE_URL; this config runs them against
// a real Postgres, giving every test file its own throwaway database.
// See docs/guides/local-dev-setup.md.

// A suite belongs here when it is gated on the database, so a new one is
// picked up without editing a list.
const DB_GATE = /\.skipIf\(\s*!\s*(?:dbReady|SHOULD_RUN|process\.env\.DATABASE_URL)\s*\)/;

function findDbSuites(): string[] {
  const root = import.meta.dirname;
  return fs
    .readdirSync(path.join(root, "server"), { recursive: true, encoding: "utf8" })
    .map((file) => path.posix.join("server", file.replaceAll("\\", "/")))
    .filter((file) => file.endsWith(".test.ts"))
    .filter((file) => DB_GATE.test(fs.readFileSync(path.join(root, file), "utf8")))
    .sort();
}

const merged = mergeConfig(
  baseConfig,
  defineConfig({
    test: {
      globalSetup: ["./test/db/global-setup.ts"],
      reporters: ["default", new FailOnSkippedReporter()],
      // Seeding and wiping real rows is slower than the mocked unit suites.
      testTimeout: 30_000,
      hookTimeout: 60_000,
    },
  }),
);

// Assigned, not merged: mergeConfig appends to arrays.
merged.test.include = findDbSuites();
// First, so DATABASE_URL points at this file's database before any test
// imports server/db.
merged.test.setupFiles = ["./test/db/per-file-database.ts", "./vitest.setup.ts"];

export default merged;
