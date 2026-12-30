// @vitest-environment node
//
// The end-date badge sent to outside users, read through the real storage
// layer. Real Postgres from DATABASE_URL; skipped without one.

import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { eq } from "drizzle-orm";

import { db } from "../db";
import { endDateBadgePicker, todayInTimezone } from "../lib/end-date-badge";
import { endDateFlags, users } from "@shared/schema";

const VIEWER_ID = "end-date-badge-test-viewer";
const FLAG_NAME = "END-DATE-BADGE-TEST";
const TIMEZONE = "Pacific/Auckland";

async function cleanup(): Promise<void> {
  if (!db) return;
  await db.delete(endDateFlags).where(eq(endDateFlags.name, FLAG_NAME));
  await db.delete(users).where(eq(users.id, VIEWER_ID));
}

describe.skipIf(!process.env.DATABASE_URL)("endDateBadgePicker", () => {
  beforeAll(async () => {
    await cleanup();
    await db.insert(users).values({
      id: VIEWER_ID,
      email: "end-date-badge-test@example.invalid",
      firstName: "Badge",
      lastName: "Viewer",
      role: "Customer",
      timezone: TIMEZONE,
    });
    await db.insert(endDateFlags).values({
      name: FLAG_NAME,
      badgeText: "Test window",
      badgeColor: "#0f766e",
      triggerType: "days_before",
      triggerValue: 5,
      priority: 1000,
      projectStatuses: ["Badge Test Status"],
    });
  });
  afterAll(cleanup);

  it("picks the flag for the project's status without returning the status", async () => {
    const badgeFor = await endDateBadgePicker(VIEWER_ID);
    const today = todayInTimezone(TIMEZONE);
    expect(badgeFor(today, "Badge Test Status")).toEqual({ badgeText: "Test window", badgeColor: "#0f766e", icon: null });
    expect(badgeFor(today, "Another Status")?.badgeText).not.toBe("Test window");
    expect(badgeFor(null, "Badge Test Status")).toBeNull();
  });
});
