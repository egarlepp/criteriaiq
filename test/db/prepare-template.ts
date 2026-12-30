// Run by global-setup.ts in its own process, with DATABASE_URL set to the
// template database.
import { resolveConnectionUrl } from "../../server/db-bootstrap";

if (resolveConnectionUrl().url !== process.env.DATABASE_URL) {
  throw new Error(
    "data/db-config.json overrides DATABASE_URL, so the database tests would run against that database. Move the file away while you run them.",
  );
}

const { db, pool } = await import("../../server/db");
const { runPendingMigrations } = await import("../../server/lib/migrations-runner");
const { seedDefaultEmailDesign, seedDefaultJourneyStages, seedDefaultRoles, seedSystemEmailTemplates } = await import(
  "../../server/storage"
);
const { roles, users } = await import("@shared/schema");

await runPendingMigrations(pool);

// The boot seeders the suites rely on (server/index.ts runs the full list).
await seedDefaultRoles();
await seedDefaultJourneyStages();
await seedDefaultEmailDesign();
await seedSystemEmailTemplates();

// The seeders log errors instead of throwing.
if ((await db.select({ id: roles.id }).from(roles).limit(1)).length === 0) {
  throw new Error("The boot seeders did not create any roles.");
}

// Demo Mode acts on behalf of an existing Admin.
await db.insert(users).values({
  id: "db-test-admin",
  email: "db-test-admin@example.com",
  firstName: "Database",
  lastName: "Admin",
  role: "Admin",
});

// Open connections would block the clones. Exit explicitly: server modules
// keep timers alive.
await pool.end();
process.exit(0);
