// @vitest-environment node
//
// Tab sharing on the server, through the real routes and storage layer: turn
// each project tab off and its data is gone from every route for Customer,
// Partner and Guest users; turn it on and the data is back. Staff always get
// it. Each tab's rows carry a marker, looked for in the raw responses.
// Real Postgres from DATABASE_URL; skipped without one.

import { afterAll, beforeAll, describe, expect, it, vi } from "vitest";
import express from "express";
import multer from "multer";
import type { AddressInfo } from "node:net";
import type { Server } from "node:http";
import { eq, inArray } from "drizzle-orm";

vi.mock("../auth/simpleAuth", async (original) => ({
  ...(await original<typeof import("../auth/simpleAuth")>()),
  isAuthenticated: (_req: unknown, _res: unknown, next: () => void) => next(),
}));

import { db } from "../db";
import {
  activityLogs, assumptions, customers, dependencies, documents, mapPhases, mapSteps, mapTasks, mapTaskCriteria,
  projectAssumptions, projectDependencies, projectGaps, projects, successCriteria, users,
} from "@shared/schema";
import type { DeliverableTab } from "@shared/deliverables-visibility";

const MARKERS = {
  map: "TABMARK-PLAN",
  "success-criteria": "TABMARK-CRITERION",
  artifacts: "TABMARK-ARTIFACT",
  gaps: "TABMARK-GAP",
} as const satisfies Partial<Record<DeliverableTab, string>>;
type TestedTab = keyof typeof MARKERS;
const TABS = Object.keys(MARKERS) as TestedTab[];
const STAFF_MARKER = "TABMARK-STAFFONLY";
/** Assumptions & Dependencies: staff only, whatever is shared. */
const ASSUMPTION_MARKER = "TABMARK-ASSUMPTION";
const INTERNAL_STATUS = "TABMARK-STATUS";
const ACCOUNT_DOCUMENT = "TABDOC-ACCOUNT";
const ACCOUNT = "Shared Tabs Test Account";

const OUTSIDE = ["Customer", "Partner", "Guest"] as const;
const userId = (role: string) => `shared-tabs-${role.toLowerCase()}`;
const ALL_ROLES = [...OUTSIDE, "Admin"];

let server: Server;
let baseUrl = "";
let role = "Customer";
const ids = { project: 0, customer: 0, criterion: 0, phase: 0, step: 0, task: 0, assumption: 0, dependency: 0, libraryAssumption: 0, libraryDependency: 0 };

async function cleanup(): Promise<void> {
  if (!db) return;
  const rows = await db.select({ id: projects.id }).from(projects).where(eq(projects.customerName, ACCOUNT));
  const projectIds = rows.map((r) => r.id);
  await db.delete(documents).where(inArray(documents.uploadedByUserId, ALL_ROLES.map(userId)));
  if (projectIds.length > 0) {
    await db.update(users).set({ lastAccessedProjectId: null }).where(inArray(users.lastAccessedProjectId, projectIds));
    await db.delete(activityLogs).where(inArray(activityLogs.projectId, projectIds));
    await db.delete(mapTaskCriteria).where(inArray(mapTaskCriteria.projectId, projectIds));
    await db.delete(mapTasks).where(inArray(mapTasks.projectId, projectIds));
    await db.delete(mapSteps).where(inArray(mapSteps.projectId, projectIds));
    await db.delete(projectGaps).where(inArray(projectGaps.projectId, projectIds));
    await db.delete(projectAssumptions).where(inArray(projectAssumptions.projectId, projectIds));
    await db.delete(projectDependencies).where(inArray(projectDependencies.projectId, projectIds));
    await db.delete(successCriteria).where(inArray(successCriteria.projectId, projectIds));
    await db.delete(mapPhases).where(inArray(mapPhases.projectId, projectIds));
    await db.delete(projects).where(inArray(projects.id, projectIds));
  }
  await db.delete(assumptions).where(eq(assumptions.title, ASSUMPTION_MARKER));
  await db.delete(dependencies).where(eq(dependencies.title, ASSUMPTION_MARKER));
  await db.delete(customers).where(eq(customers.accountName, ACCOUNT));
  await db.delete(users).where(inArray(users.id, ALL_ROLES.map(userId)));
}

async function share(tabs: Partial<Record<DeliverableTab, boolean>>, cardVisible = true): Promise<void> {
  await db.update(projects).set({ deliverablesVisibility: { cardVisible, tabs } }).where(eq(projects.id, ids.project));
}
const everyTab = (value: boolean) => Object.fromEntries(TABS.map((tab) => [tab, value])) as Record<TestedTab, boolean>;

async function send(method: string, path: string, body?: unknown): Promise<{ status: number; text: string }> {
  const res = await fetch(`${baseUrl}${path}`, {
    method,
    headers: { "Content-Type": "application/json" },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  return { status: res.status, text: await res.text() };
}

const readRoutes = () => {
  const p = ids.project;
  return [
    "/api/projects",
    `/api/projects/${p}`,
    `/api/projects/${p}/map`,
    `/api/projects/${p}/map/analytics`,
    `/api/projects/${p}/customer-actions`,
    `/api/customer-actions?projectIds=${p}`,
    `/api/projects/${p}/activities`,
    `/api/projects/${p}/activities?targetTypes=project&targetTypes=map_task`,
    `/api/projects/${p}/journey`,
    `/api/projects/${p}/criteria-agreement`,
    `/api/projects/${p}/gaps`,
    `/api/projects/${p}/assumptions`,
    `/api/projects/${p}/dependencies`,
    `/api/project-assumptions?projectId=${p}`,
    `/api/project-dependencies?projectId=${p}`,
    "/api/project-assumptions/all",
    "/api/project-dependencies/all",
    "/api/map/projects-summary",
    "/api/documents",
    `/api/customers/${ids.customer}/documents?limit=100`,
  ];
};

/** Every read route's response, with the ones that failed outright. */
async function readAll(): Promise<{ text: string; byRoute: Map<string, string>; broken: string[] }> {
  const byRoute = new Map<string, string>();
  const broken: string[] = [];
  for (const route of readRoutes()) {
    const res = await send("GET", route);
    byRoute.set(route, res.text);
    if (res.status >= 500 || res.status === 404) broken.push(`${res.status} ${route}: ${res.text.slice(0, 200)}`);
  }
  return { text: [...byRoute.values()].join("\n"), byRoute, broken };
}

describe.skipIf(!process.env.DATABASE_URL)("project tab sharing", () => {
  beforeAll(async () => {
    await cleanup();
    await db.insert(users).values(
      ALL_ROLES.map((r) => ({ id: userId(r), email: `${userId(r)}@example.invalid`, firstName: "Tabs", lastName: r, role: r, isActive: true, isApproved: true })),
    );
    const [customer] = await db
      .insert(customers)
      .values({ accountName: ACCOUNT, contactUsers: OUTSIDE.map((r) => ({ userId: userId(r) })) } as typeof customers.$inferInsert)
      .returning();
    ids.customer = customer.id;
    const [project] = await db
      .insert(projects)
      .values({
        name: "Shared tabs project",
        customerName: ACCOUNT,
        solutionName: "Tabs",
        status: INTERNAL_STATUS,
        customerUsers: OUTSIDE.map((r) => ({ userId: userId(r), userEmail: `${userId(r)}@example.invalid`, permission: "Edit" })),
        customerArtifacts: [{ fileName: MARKERS.artifacts }],
        projectLinks: [{ url: `https://example.invalid/${MARKERS.artifacts}` }],
      } as unknown as typeof projects.$inferInsert)
      .returning();
    ids.project = project.id;
    const projectId = project.id;
    const [phase] = await db.insert(mapPhases).values({ projectId, name: MARKERS.map, orderIndex: 0 } as typeof mapPhases.$inferInsert).returning();
    const [step] = await db.insert(mapSteps).values({ projectId, phaseId: phase.id, name: MARKERS.map, orderIndex: 0 } as typeof mapSteps.$inferInsert).returning();
    const [task] = await db
      .insert(mapTasks)
      .values({ projectId, phaseId: phase.id, stepId: step.id, name: MARKERS.map, teamOwned: "Customer", orderIndex: 0 } as typeof mapTasks.$inferInsert)
      .returning();
    const [criterion] = await db
      .insert(successCriteria)
      .values({ projectId, criterion: MARKERS["success-criteria"], expectedOutcome: MARKERS["success-criteria"], mapPhaseId: phase.id } as typeof successCriteria.$inferInsert)
      .returning();
    await db.insert(mapTaskCriteria).values({ projectId, taskId: task.id, criterionId: criterion.id });
    Object.assign(ids, { phase: phase.id, step: step.id, task: task.id, criterion: criterion.id });

    const title = ASSUMPTION_MARKER;
    const [libraryAssumption] = await db.insert(assumptions).values({ title, notes: STAFF_MARKER }).returning();
    const [libraryDependency] = await db.insert(dependencies).values({ title, notes: STAFF_MARKER }).returning();
    const [assumption] = await db.insert(projectAssumptions).values({ projectId, assumptionId: libraryAssumption.id, notes: STAFF_MARKER }).returning();
    const [dependency] = await db
      .insert(projectDependencies)
      .values({ projectId, dependencyId: libraryDependency.id, notes: STAFF_MARKER, validationCheck: STAFF_MARKER, dueDate: new Date() } as typeof projectDependencies.$inferInsert)
      .returning();
    Object.assign(ids, { assumption: assumption.id, dependency: dependency.id, libraryAssumption: libraryAssumption.id, libraryDependency: libraryDependency.id });

    const gap = { impactedSolution: "Tabs", gapType: "feature", description: "d", status: "open", criticality: "low" };
    await db.insert(projectGaps).values({ ...gap, projectId, customerId: customer.id, gapName: MARKERS.gaps } as typeof projectGaps.$inferInsert);
    const file = { mimeType: "text/plain", fileSize: 1, uploadedByUserId: userId("Customer"), customerId: customer.id, documentType: "Other" };
    await db.insert(documents).values([
      { ...file, projectId, originalName: "a", fileName: "a", givenName: MARKERS.artifacts },
      { ...file, projectId: null, originalName: "b", fileName: "b", givenName: ACCOUNT_DOCUMENT },
    ] as Array<typeof documents.$inferInsert>);
    await db.insert(activityLogs).values([
      { projectId, userId: userId("Admin"), action: MARKERS.map, targetType: "map_task", targetId: task.id },
      { projectId, userId: userId("Admin"), action: STAFF_MARKER, targetType: "project", targetId: projectId },
    ] as Array<typeof activityLogs.$inferInsert>);

    const app = express();
    app.use(express.json());
    app.use((req, _res, next) => {
      Object.assign(req, { session: { user: { id: userId(role), role, email: `${userId(role)}@example.invalid` } } });
      next();
    });
    const { registerProjectsRoutes } = await import("../routes/projects-routes");
    const { registerMapProjectRoutes } = await import("../routes/map-project-routes");
    const { registerMapManagementRoutes } = await import("../routes/map-management-routes");
    const { registerValueJourneyRoutes } = await import("../routes/value-journey-routes");
    const { registerCriteriaDashboardRoutes } = await import("../routes/criteria-dashboard-routes");
    const { registerGapAnalysisRoutes } = await import("../routes/gap-analysis-routes");
    const { registerAssumptionsDependenciesRoutes } = await import("../routes/assumptions-dependencies-routes");
    const { registerMiscRoutes } = await import("../routes/misc-routes");
    registerProjectsRoutes(app);
    registerMapProjectRoutes(app);
    registerMapManagementRoutes(app);
    registerValueJourneyRoutes(app);
    registerCriteriaDashboardRoutes(app);
    registerGapAnalysisRoutes(app);
    registerAssumptionsDependenciesRoutes(app);
    const { registerDocumentsRoutes } = await import("../routes/documents-routes");
    const upload = { upload: multer(), handleMulterError: (_err: unknown, _req: unknown, _res: unknown, next: () => void) => next() };
    await registerMiscRoutes(app, upload);
    registerDocumentsRoutes(app, upload);
    server = app.listen(0);
    await new Promise((resolve) => server.once("listening", resolve));
    baseUrl = `http://127.0.0.1:${(server.address() as AddressInfo).port}`;
  }, 60_000);

  afterAll(async () => {
    if (server) await new Promise<void>((resolve) => server.close(() => resolve()));
    await cleanup();
  });

  describe.each(OUTSIDE)("%s", (viewer) => {
    it("gets every tab's data while all are shared", async () => {
      role = viewer;
      await share(everyTab(true));
      const { text, byRoute, broken } = await readAll();
      expect(broken).toEqual([]);
      for (const tab of TABS) expect(text, tab).toContain(MARKERS[tab]);
      expect(text).not.toContain(STAFF_MARKER);
      expect(text).not.toContain(INTERNAL_STATUS);
      expect(byRoute.get(`/api/projects/${ids.project}/map`)).toContain(MARKERS["success-criteria"]);
      expect(byRoute.get(`/api/projects/${ids.project}/journey`)).toContain(MARKERS["success-criteria"]);
      // Shared or not, assumptions and dependencies stay with staff.
      expect(text).not.toContain(ASSUMPTION_MARKER);
    });

    it.each(TABS)("gets nothing of %s anywhere while it is hidden, and the rest stays", async (hidden) => {
      role = viewer;
      await share({ ...everyTab(true), [hidden]: false });
      const { text, broken } = await readAll();
      expect(broken).toEqual([]);
      expect(text).not.toContain(MARKERS[hidden]);
      expect(text).not.toContain(STAFF_MARKER);
      for (const tab of TABS.filter((t) => t !== hidden)) expect(text, tab).toContain(MARKERS[tab]);
    });

    it("gets nothing of any tab while the whole area is hidden", async () => {
      role = viewer;
      await share(everyTab(true), false);
      const { text } = await readAll();
      for (const tab of TABS) expect(text, tab).not.toContain(MARKERS[tab]);
      // A document of the account, not of a project, is on the portal's Resources tab.
      expect(text).toContain(ACCOUNT_DOCUMENT);
    });

    it("can't change a tab that is hidden, even with edit access", async () => {
      role = viewer;
      await share(everyTab(false));
      const p = ids.project;
      const writes: Array<[string, string, unknown?]> = [
        ["PUT", `/api/map/phases/${ids.phase}`, { name: "x" }],
        ["PUT", `/api/map/steps/${ids.step}`, { name: "x" }],
        ["PUT", `/api/map/tasks/${ids.task}`, { name: "x" }],
        ["DELETE", `/api/map/tasks/${ids.task}`],
        ["DELETE", `/api/map/steps/${ids.step}`],
        ["DELETE", `/api/map/phases/${ids.phase}`],
        ["POST", `/api/projects/${p}/map/quick`, {}],
        ["PATCH", `/api/success-criteria/${ids.criterion}`, { status: "complete" }],
        ["DELETE", `/api/success-criteria/${ids.criterion}`],
        ["POST", "/api/success-criteria", { projectId: p, criterion: "x" }],
        ["POST", `/api/projects/${p}/criteria-agreement/agree`, {}],
        ["POST", `/api/projects/${p}/customer-artifacts`, { fileName: "a.txt", fileType: "text/plain", fileData: "x" }],
      ];
      for (const [method, path, body] of writes) expect((await send(method, path, body)).status, `${method} ${path}`).toBe(403);
      const [task] = await db.select().from(mapTasks).where(eq(mapTasks.id, ids.task));
      expect(task.name).toBe(MARKERS.map);
    });

    it("is refused on every Assumptions & Dependencies route, even with everything shared", async () => {
      role = viewer;
      await share({ ...everyTab(true), "assumptions-dependencies": true } as Record<TestedTab, boolean>);
      const p = ids.project;
      const routes: Array<[string, string, unknown?]> = [
        ["GET", "/api/assumption-categories"],
        ["GET", "/api/dependency-categories"],
        ["GET", "/api/assumptions"],
        ["GET", "/api/dependencies"],
        ["GET", "/api/dependencies/stats"],
        ["GET", `/api/projects/${p}/assumptions`],
        ["GET", `/api/projects/${p}/dependencies`],
        ["GET", `/api/project-assumptions?projectId=${p}`],
        ["GET", `/api/project-dependencies?projectId=${p}`],
        ["POST", "/api/project-assumptions", { projectId: p, assumptionId: ids.libraryAssumption }],
        ["PATCH", `/api/project-assumptions/${ids.assumption}`, { description: "x" }],
        ["DELETE", `/api/project-assumptions/${ids.assumption}`],
        ["POST", "/api/project-dependencies", { projectId: p, dependencyId: ids.libraryDependency }],
        ["PATCH", `/api/project-dependencies/${ids.dependency}`, { description: "x" }],
        ["DELETE", `/api/project-dependencies/${ids.dependency}`],
      ];
      for (const [method, path, body] of routes) expect((await send(method, path, body)).status, `${method} ${path}`).toBe(403);
      expect(await db.select().from(projectAssumptions).where(eq(projectAssumptions.projectId, p))).toHaveLength(1);
      expect(await db.select().from(projectDependencies).where(eq(projectDependencies.projectId, p))).toHaveLength(1);
    });
  });

  it("never limits staff", async () => {
    role = "Admin";
    await share(everyTab(false), false);
    const { text, broken } = await readAll();
    expect(broken).toEqual([]);
    for (const tab of TABS) expect(text, tab).toContain(MARKERS[tab]);
    expect(text).toContain(STAFF_MARKER);
    expect(text).toContain(ASSUMPTION_MARKER);
  });
});
