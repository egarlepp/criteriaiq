// @vitest-environment node
//
// MAP Management's one-request list: which plans each role gets, and counts
// that match the per-project analytics route. Real Postgres from
// DATABASE_URL; skipped without one.

import { afterAll, beforeAll, describe, expect, it, vi } from "vitest";
import express from "express";
import type { AddressInfo } from "node:net";
import type { Server } from "node:http";
import { eq, inArray } from "drizzle-orm";
import type { MapProjectSummary } from "@shared/map-summary";

vi.mock("../auth/simpleAuth", async (original) => ({
  ...(await original<typeof import("../auth/simpleAuth")>()),
  isAuthenticated: (_req: unknown, _res: unknown, next: () => void) => next(),
}));

import { db } from "../db";
import { mapPhases, mapSteps, mapTasks, projectMaps, projects, users } from "@shared/schema";

const ACCOUNT = "MAP Summary Test Account";
const ROLES = ["Admin", "Engineer", "Sales", "Customer", "Partner", "Guest"];
const userId = (role: string) => `map-summary-${role.toLowerCase()}`;
const email = (role: string) => `${userId(role)}@example.invalid`;
const DAY_MS = 24 * 60 * 60 * 1000;
const past = new Date(Date.now() - 2 * DAY_MS);
const future = new Date(Date.now() + 2 * DAY_MS);

let server: Server;
let baseUrl = "";
let role = "Admin";
const ids = { shared: 0, other: 0, noPlan: 0, demo: 0 };

async function cleanup(): Promise<void> {
  await db.delete(projects).where(eq(projects.customerName, ACCOUNT));
  await db.delete(users).where(inArray(users.id, ROLES.map(userId)));
}

async function addProject(values: Record<string, unknown>): Promise<number> {
  const [row] = await db
    .insert(projects)
    .values({ customerName: ACCOUNT, solutionName: "Summary", status: "Active", ...values } as unknown as typeof projects.$inferInsert)
    .returning();
  return row.id;
}

async function addPhase(projectId: number, status: string): Promise<number> {
  const [row] = await db.insert(mapPhases).values({ projectId, name: "Phase", status } as typeof mapPhases.$inferInsert).returning();
  return row.id;
}

async function get(path: string): Promise<Response> {
  return fetch(`${baseUrl}${path}`);
}

async function mine(): Promise<MapProjectSummary[]> {
  const res = await get("/api/map/projects-summary");
  expect(res.status).toBe(200);
  return ((await res.json()) as MapProjectSummary[]).filter((row) => row.customerName === ACCOUNT);
}

describe.skipIf(!process.env.DATABASE_URL)("GET /api/map/projects-summary", () => {
  beforeAll(async () => {
    await cleanup();
    await db.insert(users).values(
      ROLES.map((r) => ({ id: userId(r), email: email(r), firstName: "Map", lastName: r, role: r, isActive: true, isApproved: true })),
    );
    ids.shared = await addProject({
      name: "Shared",
      primaryEngineerId: userId("Engineer"),
      startDate: past,
      endDate: future,
      customerUsers: ["Sales", "Customer", "Partner", "Guest"].map((r) => ({ userId: userId(r), userEmail: email(r), permission: "View" })),
    });
    ids.other = await addProject({ name: "Other" });
    ids.noPlan = await addProject({ name: "No plan" });
    ids.demo = await addProject({ name: "Demo", isDemo: true });

    const projectId = ids.shared;
    await db.insert(projectMaps).values({ projectId, mapName: "Rollout plan" });
    await addPhase(projectId, "complete");
    const phaseId = await addPhase(projectId, "in_progress");
    const [step] = await db
      .insert(mapSteps)
      .values([
        { projectId, phaseId, name: "a", status: "completed" },
        { projectId, phaseId, name: "b", status: "not_started" },
        { projectId, phaseId, name: "c", status: "blocked" },
      ] as Array<typeof mapSteps.$inferInsert>)
      .returning();
    await db.insert(mapTasks).values(
      [
        { status: "complete", dueDate: past },
        { status: "in_progress", dueDate: past },
        { status: "not_started", dueDate: future },
        { status: "not_started" },
      ].map((task, i) => ({ projectId, phaseId, stepId: step.id, name: `t${i}`, ...task })) as Array<typeof mapTasks.$inferInsert>,
    );
    await addPhase(ids.other, "not_started");
    await addPhase(ids.demo, "not_started");

    const app = express();
    app.use((req, _res, next) => {
      Object.assign(req, { session: { user: { id: userId(role), role, email: email(role) } } });
      next();
    });
    const { registerMapProjectRoutes } = await import("../routes/map-project-routes");
    const { registerMapManagementRoutes } = await import("../routes/map-management-routes");
    registerMapProjectRoutes(app);
    registerMapManagementRoutes(app);
    server = app.listen(0);
    await new Promise((resolve) => server.once("listening", resolve));
    baseUrl = `http://127.0.0.1:${(server.address() as AddressInfo).port}`;
  });

  afterAll(async () => {
    if (server) await new Promise<void>((resolve) => server.close(() => resolve()));
    await cleanup();
  });

  it("gives the plan's name, owner, dates and counts", async () => {
    role = "Admin";
    const row = (await mine()).find((r) => r.projectId === ids.shared);
    expect(row).toEqual({
      projectId: ids.shared,
      mapName: "Rollout plan",
      customerName: ACCOUNT,
      solutionName: "Summary",
      status: "Active",
      startDate: past.toISOString(),
      endDate: future.toISOString(),
      primaryEngineer: { id: userId("Engineer"), firstName: "Map", lastName: "Engineer" },
      phases: { total: 2, completed: 1 },
      steps: { total: 3, completed: 1 },
      tasks: { total: 4, completed: 1 },
      overdueTasks: 1,
      tasksWithDueDates: 3,
      overallProgress: 38,
    });
  });

  it("matches the project's own analytics", async () => {
    role = "Admin";
    for (const row of await mine()) {
      const analytics = await (await get(`/api/projects/${row.projectId}/map/analytics`)).json();
      expect(row.overallProgress).toBe(analytics.overallProgress);
      expect({ phases: row.phases, steps: row.steps, tasks: row.tasks }).toEqual(analytics.completion);
      expect(row.overdueTasks).toBe(analytics.timeline.overdueTasks);
      expect(row.tasksWithDueDates).toBe(analytics.timeline.tasksWithDueDates);
    }
  });

  it("leaves out projects without a plan, and demo projects", async () => {
    role = "Engineer";
    expect((await mine()).map((r) => r.projectId).sort()).toEqual([ids.shared, ids.other].sort());
  });

  it("gives limited staff only the projects they can open", async () => {
    role = "Sales";
    expect((await mine()).map((r) => r.projectId)).toEqual([ids.shared]);
  });

  it.each(["Customer", "Partner", "Guest"])("refuses a %s", async (outside) => {
    role = outside;
    expect((await get("/api/map/projects-summary")).status).toBe(403);
  });
});
