// @vitest-environment node
//
// Who may call the gap, competitor, audit trail, metric, MAP dashboard,
// account lookup, database connection, tag and email automation routes:
//  - staff-only routes refuse Customer, Partner and Guest users before any
//    data is read;
//  - routes that name a project need access to that project, for every role;
//  - rows from many projects are cut down to the ones the viewer can open.
//
// The db mock answers each query with the next entry of state.rows (default
// none), so a request that gets past the guards never answers 403 by itself.

import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import express from "express";
import multer from "multer";
import type { AddressInfo } from "node:net";
import type { Server } from "node:http";

const { testId } = await vi.hoisted(() => import("../../../test/ids"));

const state = vi.hoisted(() => ({
  user: { id: "c1", role: "Customer", email: "c@example.com" },
  /** Projects the restricted roles in these tests can open. */
  openable: [testId(1)] as string[],
  rows: [] as unknown[][],
  writes: [] as string[],
  accountIds: [testId(10)] as string[],
  tabs: {} as Record<string, boolean>,
}));

const { dbMock, storageMock } = vi.hoisted(() => {
  const chain = (): unknown =>
    new Proxy(() => undefined, {
      get(_t, prop) {
        if (prop === "then") {
          const rows = state.rows.shift() ?? [];
          return (resolve: (v: unknown) => void) => resolve(rows);
        }
        return () => chain();
      },
      apply: () => chain(),
    });
  const db = {
    select: () => chain(),
    execute: async () => ({ rows: state.rows.shift() ?? [] }),
    insert: () => { state.writes.push("insert"); return chain(); },
    update: () => { state.writes.push("update"); return chain(); },
    delete: () => { state.writes.push("delete"); return chain(); },
    transaction: async () => { state.writes.push("transaction"); },
  };
  const fixed: Record<string, unknown> = {
    db,
    getProjectAccessRows: async () =>
      [testId(1), testId(2)].map((id) => ({ id, additionalAccess: state.openable.includes(id) ? [{ userId: state.user.id, permission: "View" }] : [] })),
    getCustomer: async (id: string) => ({ id, contactUsers: [], approvedEmailDomains: [] }),
    getProjectById: async (id: string) => ({ id, deliverablesVisibility: { cardVisible: true, tabs: state.tabs } }),
    getPoc: async (id: string) => ({ id, customerArtifacts: [] }),
    getUserPermissions: async () => [],
    updatePoc: async () => { state.writes.push("updatePoc"); },
    deleteTag: async () => { state.writes.push("deleteTag"); },
    updateTag: async () => { state.writes.push("updateTag"); return {}; },
    createTag: async () => { state.writes.push("createTag"); return {}; },
  };
  return {
    dbMock: db,
    storageMock: new Proxy(fixed, { get: (t, p: string) => t[p] ?? (async () => []) }),
  };
});

vi.mock("../../storage", () => ({ storage: storageMock, seedDefaultRoles: vi.fn() }));
vi.mock("../../db", () => ({ db: dbMock, pool: {} }));
vi.mock("../../lib/project-access", () => {
  const access = async (_id: string, role: string, _email: string, projectId: string) =>
    ["Admin", "Engineer"].includes(role) || state.openable.includes(projectId);
  return { hasProjectAccess: vi.fn(access), hasProjectEditAccess: vi.fn(access) };
});
vi.mock("../../lib/customer-access", () => ({
  getUserAccessibleCustomers: vi.fn(async () => state.accountIds),
  getExternalUserAccountIds: vi.fn(async () => state.accountIds),
  hasCustomerAccess: vi.fn(async () => true),
}));
vi.mock("../../services/metric-snapshot-service", () => ({
  metricSnapshotService: {
    getHistory: async () => [],
    getMultipleHistory: async () => ({}),
    captureAllMetrics: async () => { state.writes.push("snapshot"); return []; },
    getAllMetricDefinitions: () => [],
    calculateMetric: async () => 1,
    getMetricDefinition: () => undefined,
  },
}));
vi.mock("../../lib/db-driver", () => ({
  createPool: () => { state.writes.push("connect"); return { connect: async () => { throw new Error("no"); }, end: async () => undefined }; },
  readDriverOverride: () => "auto",
}));
vi.mock("../../email/email", () => ({
  sendEmail: vi.fn(async () => { state.writes.push("email"); return { success: true }; }),
  wrapEmailContent: (s: string) => s,
  processEmailDesignVariables: (s: string) => s,
}));
vi.mock("../../services/websocket-broadcaster", () => ({ getBroadcaster: () => null }));
vi.mock("../../services/automation-events", () => ({ emitProjectCreated: vi.fn(), emitProjectUpdated: vi.fn() }));
vi.mock("../../auditHelper", () => ({ trackProjectChanges: vi.fn(async () => undefined) }));
vi.mock("../../auth/simpleAuth", () => ({
  isAuthenticated: (_req: unknown, _res: unknown, next: () => void) => next(),
}));

const { registerGapAnalysisRoutes } = await import("../gap-analysis-routes");
const { registerCompetitorRoutes } = await import("../competitors-routes");
const { registerCriteriaDashboardRoutes } = await import("../criteria-dashboard-routes");
const { registerMapRoutes } = await import("../map-routes");
const { registerCustomersRoutes } = await import("../customers-routes");
const { registerProjectsRoutes } = await import("../projects-routes");
const { registerDbConnectionsRoutes } = await import("../db-connections-routes");
const { registerTagsRoutes } = await import("../tags-routes");
const { registerEmailTemplatesRoutes } = await import("../email-templates-routes");
const { registerEmailAutomationRoutes } = await import("../email-automation-routes");
const { registerAuditAndReportsRoutes } = await import("../audit-and-reports-routes");

let server: Server;
let baseUrl: string;

beforeAll(async () => {
  vi.spyOn(console, "error").mockImplementation(() => undefined);
  vi.spyOn(console, "log").mockImplementation(() => undefined);
  const app = express();
  app.use(express.json());
  app.use((req, _res, next) => {
    Object.assign(req, { session: { user: state.user } });
    next();
  });
  registerGapAnalysisRoutes(app);
  registerCompetitorRoutes(app);
  registerCriteriaDashboardRoutes(app);
  registerMapRoutes(app);
  registerCustomersRoutes(app);
  registerProjectsRoutes(app);
  registerDbConnectionsRoutes(app);
  registerTagsRoutes(app);
  registerEmailTemplatesRoutes(app);
  registerEmailAutomationRoutes(app);
  await registerAuditAndReportsRoutes(app, { upload: multer() });
  server = app.listen(0);
  await new Promise((resolve) => server.once("listening", resolve));
  baseUrl = `http://127.0.0.1:${(server.address() as AddressInfo).port}`;
});

afterAll(async () => {
  await new Promise<void>((resolve) => server.close(() => resolve()));
  vi.restoreAllMocks();
});

beforeEach(() => {
  as("Customer");
  state.openable = [testId(1)];
  state.rows = [];
  state.tabs = {};
  state.writes = [];
  state.accountIds = [testId(10)];
});

function as(role: string) {
  state.user = { id: `${role}-1`, role, email: `${role.toLowerCase()}@example.com` };
}

function send(route: string, body?: unknown) {
  const [method, path] = route.split(" ");
  return fetch(`${baseUrl}${path}`, {
    method,
    headers: { "Content-Type": "application/json" },
    body: method === "GET" ? undefined : JSON.stringify(body ?? {}),
  });
}

const EXTERNAL = ["Customer", "Partner", "Guest"];

/** Staff-only routes with no project in the path. */
const STAFF = [
  "GET /api/gaps",
  "POST /api/gaps",
  `PATCH /api/gaps/${testId(5)}`,
  `DELETE /api/gaps/${testId(5)}`,
  "GET /api/technology-spaces",
  "POST /api/technology-spaces",
  `PUT /api/technology-spaces/${testId(1)}`,
  `DELETE /api/technology-spaces/${testId(1)}`,
  "GET /api/competitors",
  "GET /api/competitors/analytics/summary",
  `GET /api/competitors/${testId(1)}`,
  "POST /api/competitors",
  `PUT /api/competitors/${testId(1)}`,
  `DELETE /api/competitors/${testId(1)}`,
  `POST /api/competitors/${testId(1)}/links`,
  "POST /api/project-competitors",
  `PUT /api/project-competitors/${testId(1)}`,
  `DELETE /api/project-competitors/${testId(1)}`,
  "GET /api/dashboard/stats",
  "GET /api/dashboard/map-stats",
  "GET /api/metrics/history/kpi.x",
  "POST /api/metrics/history/batch",
  "GET /api/metrics/definitions",
  "GET /api/metrics/current/kpi.x",
  "GET /api/map/dashboard-metrics",
  "GET /api/map/dashboard-projects",
  `GET /api/customers/${testId(10)}/competitors`,
  `GET /api/customers/${testId(10)}/approved-domains`,
  "POST /api/projects",
  "POST /api/projects/kanban/audit",
  "GET /api/tags",
  "GET /api/tags/system",
  "POST /api/tags",
  `PATCH /api/tags/${testId(1)}`,
  `DELETE /api/tags/${testId(1)}`,
  "GET /api/email-templates",
  `GET /api/email-templates/${testId(1)}`,
  "GET /api/email-templates/key/welcome",
  `GET /api/email-templates/${testId(1)}/preview`,
  "POST /api/email-templates/preview",
  "GET /api/email-automation/triggers",
  "GET /api/email-automation/rules",
  `GET /api/email-automation/rules/${testId(1)}`,
  "GET /api/email-automation/stats",
  "GET /api/email-automation/execution-feed",
  "GET /api/email-automation/action-types",
];

/** Staff-only routes that also need access to the project (":p"). */
const STAFF_PROJECT = [
  "GET /api/projects/:p/available-gaps",
  "POST /api/projects/:p/link-gaps",
  `DELETE /api/projects/:p/unlink-gap/${testId(3)}`,
  "GET /api/projects/:p/audit",
  "GET /api/projects/:p/audit/count",
  "GET /api/projects/:p/activity",
  "GET /api/project-competitors/:p",
  "PUT /api/project-competitors/sync/:p",
];

const ADMIN = [
  "GET /api/db-connections",
  `POST /api/db-connections/${testId(1)}/test`,
  "POST /api/db-connections/test-url",
  "POST /api/metrics/snapshot",
  "POST /api/test-email",
];

describe("staff-only routes", () => {
  it.each([...STAFF, ...STAFF_PROJECT.map((r) => r.replace(":p", testId(1))), ...ADMIN, `POST /api/email-templates/${testId(1)}/send-test`])(
    "%s refuses outside users, even on their own project",
    async (route) => {
      for (const role of EXTERNAL) {
        as(role);
        expect((await send(route)).status, role).toBe(403);
      }
      expect(state.writes).toEqual([]);
    },
  );

  it.each(STAFF)("%s lets an engineer through", async (route) => {
    as("Engineer");
    expect((await send(route)).status).not.toBe(403);
  });

  it.each(ADMIN)("%s is Admin only", async (route) => {
    as("Engineer");
    expect((await send(route)).status).toBe(403);
    expect(state.writes).toEqual([]);
    as("Admin");
    expect((await send(route, { connectionUrl: "postgres://x/y" })).status).not.toBe(403);
  });
});

describe("routes that name a project", () => {
  it.each(STAFF_PROJECT)("%s needs access to the project", async (route) => {
    as("Sales");
    expect((await send(route.replace(":p", testId(2)))).status).toBe(403);
    expect(state.writes).toEqual([]);
    expect((await send(route.replace(":p", testId(1)))).status).not.toBe(403);
    as("Engineer");
    expect((await send(route.replace(":p", testId(2)))).status).not.toBe(403);
  });

  it("answers 400 for a malformed project id", async () => {
    as("Engineer");
    expect((await send("GET /api/projects/abc/audit")).status).toBe(400);
  });

  it("lets a customer add a file only to a project they can open", async () => {
    const file = { fileName: "a.txt", fileType: "text/plain", fileData: "x" };
    expect((await send(`POST /api/projects/${testId(2)}/customer-artifacts`, file)).status).toBe(403);
    expect(state.writes).toEqual([]);
    state.tabs = { artifacts: false };
    expect((await send(`POST /api/projects/${testId(1)}/customer-artifacts`, file)).status).toBe(403);
    expect(state.writes).toEqual([]);
    state.tabs = {};
    expect((await send(`POST /api/projects/${testId(1)}/customer-artifacts`, file)).status).toBe(200);
    expect(state.writes).toEqual(["updatePoc"]);
  });
});

describe("GET /api/projects/:id/gaps", () => {
  const project = [{ id: testId(1), customerName: "Acme", solutionName: "S" }];

  it("refuses an outside user until the tab is shared", async () => {
    for (const tabs of [{}, { gaps: false }]) {
      state.tabs = tabs;
      state.rows = [project];
      expect((await send(`GET /api/projects/${testId(1)}/gaps`)).status).toBe(403);
    }
  });

  it("refuses an outside user on another project, shared or not", async () => {
    state.tabs = { gaps: true };
    state.rows = [project];
    expect((await send(`GET /api/projects/${testId(2)}/gaps`)).status).toBe(403);
  });

  it("gives an outside user only the gaps logged on the project", async () => {
    state.tabs = { gaps: true };
    state.rows = [project, [{ id: testId(10) }], [{ gap: { id: testId(5), projectId: testId(1) } }], [{ gap: { id: testId(6), projectId: testId(2) }, linkId: testId(1) }]];
    const body = await (await send(`GET /api/projects/${testId(1)}/gaps`)).json();
    expect(body.projectGaps.map((g: { id: string }) => g.id)).toEqual([testId(5)]);
    expect(body.relatedAccountGaps).toEqual([]);
  });

  it("gives staff linked gaps, and related gaps from projects they can open", async () => {
    const rows = () => [
      project,
      [{ id: testId(10) }],
      [{ gap: { id: testId(5), projectId: testId(1) } }],
      [{ gap: { id: testId(6), projectId: testId(2) }, linkId: testId(1) }],
      [{ gap: { id: testId(7), projectId: testId(2) } }],
    ];
    as("Engineer");
    state.rows = rows();
    const engineer = await (await send(`GET /api/projects/${testId(1)}/gaps`)).json();
    expect(engineer.projectGaps.map((g: { id: string }) => g.id)).toEqual([testId(5), testId(6)]);
    expect(engineer.relatedAccountGaps.map((g: { id: string }) => g.id)).toEqual([testId(7)]);
    as("Sales");
    state.rows = rows();
    const sales = await (await send(`GET /api/projects/${testId(1)}/gaps`)).json();
    expect(sales.relatedAccountGaps).toEqual([]);
  });
});

describe("gap lists and changes by staff", () => {
  it("lists only gaps on projects the viewer can open, plus gaps with no project", async () => {
    const rows = [{ gap: { id: testId(1), projectId: testId(1) } }, { gap: { id: testId(2), projectId: testId(2) } }, { gap: { id: testId(3), projectId: null } }];
    as("Sales");
    state.rows = [rows];
    expect((await (await send("GET /api/gaps")).json()).map((g: { id: string }) => g.id)).toEqual([testId(1), testId(3)]);
    as("Engineer");
    state.rows = [rows];
    expect((await (await send("GET /api/gaps")).json()).map((g: { id: string }) => g.id)).toEqual([1, 2, 3].map(testId));
  });

  it("refuses to change, move or delete a gap on a project the viewer can't open", async () => {
    as("Sales");
    state.rows = [[{ projectId: testId(2) }]];
    expect((await send(`PATCH /api/gaps/${testId(5)}`, { gapName: "Missing SCIM support" })).status).toBe(403);
    state.rows = [[{ projectId: testId(1) }]];
    expect((await send(`PATCH /api/gaps/${testId(5)}`, { projectId: testId(2) })).status).toBe(403);
    state.rows = [[{ projectId: testId(2) }]];
    expect((await send(`DELETE /api/gaps/${testId(5)}`)).status).toBe(403);
    expect(state.writes).toEqual([]);
  });

  it("refuses to log a gap on a project the viewer can't open", async () => {
    as("Sales");
    const gap = { gapName: "Missing SCIM support", impactedSolution: "S", description: "No SCIM provisioning yet" };
    expect((await send("POST /api/gaps", { ...gap, projectId: testId(2) })).status).toBe(403);
    expect(state.writes).toEqual([]);
    expect((await send("POST /api/gaps", { ...gap, projectId: testId(1) })).status).toBe(201);
  });

  it("refuses to link a gap from a project the viewer can't open", async () => {
    as("Sales");
    state.rows = [[{ id: testId(1) }], [{ projectId: testId(2) }]];
    expect((await send(`POST /api/projects/${testId(1)}/link-gaps`, { gapIds: [testId(5)] })).status).toBe(403);
    expect(state.writes).toEqual([]);
  });

  it("changes a gap on an openable project", async () => {
    as("Sales");
    state.rows = [[{ projectId: testId(1) }], [{ id: testId(5), gapName: "Missing SCIM support" }]];
    expect((await send(`PATCH /api/gaps/${testId(5)}`, { gapName: "Missing SCIM support" })).status).toBe(200);
    expect(state.writes).toEqual(["update"]);
  });
});

describe("project competitor rows", () => {
  it("can't be changed or removed on a project the viewer can't open", async () => {
    as("Sales");
    state.rows = [[{ projectId: testId(2) }]];
    expect((await send(`PUT /api/project-competitors/${testId(1)}`, { projectId: testId(1) })).status).toBe(403);
    state.rows = [[{ projectId: testId(2) }]];
    expect((await send(`DELETE /api/project-competitors/${testId(1)}`)).status).toBe(403);
    expect(state.writes).toEqual([]);
  });
});

describe("GET /api/map/dashboard-projects", () => {
  it("lists only the projects a restricted role can open", async () => {
    const rows = [{ id: testId(1), name: "A" }, { id: testId(2), name: "B" }];
    as("CX");
    state.rows = [rows];
    expect((await (await send("GET /api/map/dashboard-projects")).json()).map((p: { id: string }) => p.id)).toEqual([testId(1)]);
    as("Engineer");
    state.rows = [rows];
    expect(await (await send("GET /api/map/dashboard-projects")).json()).toHaveLength(2);
  });
});

describe("GET /api/customers/:id/customer-users", () => {
  it("answers an outside user only for their own account", async () => {
    for (const role of EXTERNAL) {
      as(role);
      expect((await send(`GET /api/customers/${testId(11)}/customer-users`)).status).toBe(404);
      expect((await send(`GET /api/customers/${testId(10)}/customer-users`)).status).toBe(200);
    }
    as("Sales");
    expect((await send(`GET /api/customers/${testId(11)}/customer-users`)).status).toBe(200);
  });
});
