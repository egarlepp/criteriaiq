// @vitest-environment node
//
// Who receives a live MAP update, through the real storage layer: everyone
// who can open the project's MAP, judged at the moment of the update.
// Real Postgres from DATABASE_URL; skipped without one.

import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { eq, inArray } from "drizzle-orm";
import type { WebSocketServer } from "ws";
import { db } from "../db";
import { projects, users } from "@shared/schema";
import { storage } from "../storage";
import { forgetUserAuthState, resetSessionRevalidationForTests } from "../auth/session-revocation";
import { mapLiveAudience } from "../lib/map-live-audience";
import { WebSocketBroadcaster } from "../services/websocket-broadcaster";

const ACCOUNT = "Live MAP Test Account";
const OUTSIDE = ["Customer", "Partner", "Guest"];
const LIMITED_STAFF = ["Sales", "CX", "Product"];
const OPEN_STAFF = ["Admin", "Engineer"];
const ROLES = [...OPEN_STAFF, ...LIMITED_STAFF, ...OUTSIDE];
const userId = (role: string) => `live-map-${role.toLowerCase()}`;
const email = (role: string) => `${userId(role)}@example.invalid`;

const clients = ROLES.map((role) => ({ readyState: 1, userId: userId(role), userEmail: email(role), userRole: role, role, send: vi.fn() }));
const broadcaster = new WebSocketBroadcaster({ clients: new Set(clients) } as unknown as WebSocketServer, mapLiveAudience);
const ids = { granted: 0, other: 0 };

async function cleanup(): Promise<void> {
  await db.delete(projects).where(eq(projects.customerName, ACCOUNT));
  await db.delete(users).where(inArray(users.id, ROLES.map(userId)));
}

async function addProject(name: string, customerUsers: unknown[]): Promise<number> {
  const [row] = await db
    .insert(projects)
    .values({
      name, customerName: ACCOUNT, solutionName: "Live", status: "Active", customerUsers,
      deliverablesVisibility: { cardVisible: true, tabs: { map: true } },
    } as unknown as typeof projects.$inferInsert)
    .returning();
  return row.id;
}

async function rolesReached(projectId: number): Promise<string[]> {
  for (const c of clients) c.send.mockClear();
  await broadcaster.broadcastMapUpdate({
    type: "map_update", action: "updated", targetType: "map_task", targetId: 1, projectId, userId: userId("Admin"), data: {},
  });
  return clients.filter((c) => c.send.mock.calls.length > 0).map((c) => c.role);
}

describe.skipIf(!process.env.DATABASE_URL)("live MAP updates", () => {
  beforeAll(async () => {
    await cleanup();
    await db.insert(users).values(
      ROLES.map((role) => ({ id: userId(role), email: email(role), firstName: "Live", lastName: role, role, isActive: true, isApproved: true })),
    );
    ids.granted = await addProject(
      "Granted",
      [...LIMITED_STAFF, ...OUTSIDE].map((role) => ({ userId: userId(role), userEmail: email(role), permission: "View" })),
    );
    ids.other = await addProject("Other", []);
  });

  beforeEach(async () => {
    resetSessionRevalidationForTests();
    await db.update(projects).set({ deliverablesVisibility: { cardVisible: true, tabs: { map: true } } }).where(eq(projects.id, ids.granted));
  });

  afterAll(cleanup);

  it("reach every role that can open the project", async () => {
    expect(await rolesReached(ids.granted)).toEqual(ROLES);
  });

  it("skip people who can't open the project", async () => {
    expect(await rolesReached(ids.other)).toEqual(OPEN_STAFF);
  });

  it("stop for outside users as soon as the MAP is no longer shared", async () => {
    await db.update(projects).set({ deliverablesVisibility: { cardVisible: true, tabs: { map: false } } }).where(eq(projects.id, ids.granted));
    expect(await rolesReached(ids.granted)).toEqual([...OPEN_STAFF, ...LIMITED_STAFF]);
  });

  it("cover a project created, and access given, after people connected", async () => {
    const late = await addProject("Late", []);
    expect(await rolesReached(late)).toEqual(OPEN_STAFF);
    await db
      .update(projects)
      .set({ customerUsers: [{ userId: userId("Customer"), permission: "View" }] } as unknown as Partial<typeof projects.$inferInsert>)
      .where(eq(projects.id, late));
    expect(await rolesReached(late)).toEqual([...OPEN_STAFF, "Customer"]);
  });

  it("stop for a deactivated user whose page is still open", async () => {
    await db.update(users).set({ isActive: false }).where(eq(users.id, userId("Engineer")));
    forgetUserAuthState(userId("Engineer"));
    try {
      expect(await rolesReached(ids.granted)).not.toContain("Engineer");
    } finally {
      await db.update(users).set({ isActive: true }).where(eq(users.id, userId("Engineer")));
    }
  });

  it("getUserAccessibleProjects returns the projects each role sees in lists", async () => {
    const visible = async (role: string) => new Set((await storage.getUserAccessibleProjects(userId(role))).map((p) => p.id));
    for (const role of ROLES) {
      const seen = await visible(role);
      expect(seen.has(ids.granted), role).toBe(true);
      expect(seen.has(ids.other), role).toBe(OPEN_STAFF.includes(role));
    }
  });
});
