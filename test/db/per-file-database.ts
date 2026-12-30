import { randomBytes } from "node:crypto";
import { inject } from "vitest";
import { resolveConnectionUrl } from "../../server/db-bootstrap";
import { runAdminStatement, withDatabase } from "./connection";

// Runs before each test file. Suites wipe tables, change settings and count
// rows, so files running side by side in one database break each other.
const serverUrl = inject("dbTestServerUrl");
const prefix = inject("dbTestPrefix");
const database = `${prefix}_${randomBytes(4).toString("hex")}`;

await runAdminStatement(serverUrl, `CREATE DATABASE "${database}" TEMPLATE "${prefix}_template"`);
process.env.DATABASE_URL = withDatabase(serverUrl, database);

// data/db-config.json outranks DATABASE_URL, and these suites delete rows.
if (resolveConnectionUrl().url !== process.env.DATABASE_URL) {
  throw new Error(
    "data/db-config.json overrides DATABASE_URL, so the database tests would run against that database. Move the file away while you run them.",
  );
}

// Demo logins and stored credentials encrypt their secrets.
process.env.ENCRYPTION_KEY ??= randomBytes(32).toString("hex");
