// @vitest-environment node
//
// What outside users can reach, through the whole app: real sign-in, every
// guard, every route, real Postgres from DATABASE_URL (skipped without one).
//
//  1. Every registered route is either approved for outside users
//     (server/auth/external-access-guard.ts) or listed as staff-only
//     (server/auth/__tests__/staff-only-routes.txt).
//  2. Another account and every internal field of the user's own project carry
//     a marker. Every GET route is called as each outside role; a marker in any
//     answer fails.

import { testId } from "../../test/ids";
import { afterAll, afterEach, beforeAll, describe, expect, it, vi } from "vitest";
import bcrypt from "bcryptjs";
import express from "express";
import fs from "node:fs";
import path from "node:path";
import type { AddressInfo } from "node:net";
import type { Server } from "node:http";
import { eq } from "drizzle-orm";
import { getTableConfig, type PgTable } from "drizzle-orm/pg-core";

import { db } from "../db";
import { clientErrorLogs, customers, documents, flightDeckConfigs, links, projects, statusConfigs, users } from "@shared/schema";
import { EXTERNAL_ROUTE_BLOCKED_CODE, EXTERNAL_ROUTES, isApprovedForExternalUsers } from "../auth/external-access-guard";
import {
  EXTERNAL_CUSTOMER_FIELDS, EXTERNAL_PERSON_FIELDS, EXTERNAL_PROJECT_FIELDS, PARTNER_PROJECT_FIELDS,
} from "../lib/external-fields";
import { columnsOf, isText, seedMarkedRows } from "./helpers/seed-marked-rows";

const OUTSIDE = ["Customer", "Partner", "Guest"] as const;
type OutsideRole = (typeof OUTSIDE)[number];

/** In every internal field of the viewer's own project, account and team. */
const STAFF = "ZZSTAFF";
/** In every row of an account the viewer has nothing to do with. */
const OTHER = "ZZOTHER";
/** In the viewer's own rows, to prove that the routes do answer. */
const OWN = "ZZOWN";
const PASSWORD = "Outside-access-test-1!";

const STAFF_ONLY_FILE = path.join(import.meta.dirname, "../auth/__tests__/staff-only-routes.txt");
/** Tables without an account that staff alone may read. The rest is library content outside users can get. */
const STAFF_TABLES = /competitor|technology_space|ruleset|email_rule|webhook|team|holiday/;
const sharedMarker = (table: string) => (STAFF_TABLES.test(table) ? STAFF : OWN);
const userId = (name: string) => `external-access-${name.toLowerCase()}`;
const emailOf = (name: string) => `${userId(name)}@example.invalid`;

let server: Server;
let baseUrl = "";
let routes: string[] = [];
const own = { projectId: "", customerId: "", staffUserId: userId("engineer"), marker: OWN, sharedMarker };
const other = { projectId: "", customerId: "", staffUserId: userId("other-engineer"), marker: OTHER, sharedMarker };
let ownRows = new Map<string, Record<string, unknown>>();
let otherRows = new Map<string, Record<string, unknown>>();

interface Layer {
  route?: { path: string | string[]; methods: Record<string, boolean> };
}

function registeredRoutes(app: express.Express): string[] {
  const stack = (app as unknown as { router: { stack: Layer[] } }).router.stack;
  const found = stack.flatMap(({ route }) =>
    route
      ? [route.path].flat().flatMap((routePath) => Object.keys(route.methods).map((method) => `${method.toUpperCase()} ${routePath}`))
      : [],
  );
  return [...new Set(found)].filter((route) => route.includes(" /api/")).sort();
}

/** Text columns of a table outside users never get, set to the staff marker. */
function internalText(table: PgTable, approved: readonly string[], keep: RegExp): Record<string, string> {
  const parents = new Set(getTableConfig(table).foreignKeys.map((key) => key.reference().columns[0]?.name));
  return Object.fromEntries(
    columnsOf(table)
      .filter(([property, column]) => isText(column) && !column.primary && !parents.has(column.name) && !approved.includes(property) && !keep.test(property))
      .map(([property, column]) => [property, `${STAFF}${column.isUnique ? `-${property}` : ""}`]),
  );
}

async function person(name: string, role: string, marker: string, extra: Partial<typeof users.$inferInsert> = {}) {
  await db.insert(users).values({
    id: userId(name), email: emailOf(name), firstName: marker, lastName: role, role, isActive: true, isApproved: true, ...extra,
  });
}

async function account(marker: string, outsiders: string[], staffUserId: string): Promise<{ customerId: string; projectId: string }> {
  const people = outsiders.map((name) => ({ userId: userId(name), userEmail: emailOf(name), permission: "Edit" }));
  const [customer] = await db
    .insert(customers)
    .values({ accountName: marker, contactUsers: people } as typeof customers.$inferInsert)
    .returning();
  const [project] = await db
    .insert(projects)
    .values({
      name: marker, customerName: marker, customerId: customer.id, solutionName: marker, status: STAFF, primaryEngineerId: staffUserId,
      customerUsers: people,
      deliverablesVisibility: {
        cardVisible: true,
        tabs: { map: true, "success-criteria": true, artifacts: true, gaps: true },
      },
    } as unknown as typeof projects.$inferInsert)
    .returning();
  return { customerId: customer.id, projectId: project.id };
}

const cookies = new Map<string, string>();

async function call(name: string, method: string, url: string, body?: unknown): Promise<{ status: number; text: string }> {
  const res = await fetch(`${baseUrl}${url}`, {
    method,
    redirect: "manual",
    headers: {
      "Content-Type": "application/json",
      "X-XSRF-TOKEN": "external-access-test",
      Cookie: ["XSRF-TOKEN=external-access-test", cookies.get(name)].filter(Boolean).join("; "),
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const session = res.headers.getSetCookie().find((cookie) => !cookie.startsWith("XSRF-TOKEN"));
  if (session) cookies.set(name, session.split(";")[0]!);
  return { status: res.status, text: await res.text() };
}

/** The table a record id in a path belongs to. */
const ID_TABLES: ReadonlyArray<[RegExp, string]> = [
  [/^\/api\/(projects|customer-access)\/:/, "projects"],
  [/^\/api\/customers\/:/, "customers"],
  [/^\/api\/documents\/:/, "documents"],
  [/^\/api\/evaluation-requests\/:/, "evaluation_requests"],
  [/^\/api\/map\/templates\/:/, "map_templates"],
];

/** The route's address for the viewer's own records and for the other account's. */
function addressesOf(route: string, viewer: string): string[] {
  const routePath = route.slice("GET ".length);
  const table = ID_TABLES.find(([pattern]) => pattern.test(routePath))?.[1];
  const addresses = [own, other].map((side) => {
    const rows = side === own ? ownRows : otherRows;
    const id = table === "projects" ? side.projectId : table === "customers" ? side.customerId : (rows.get(table ?? "")?.id ?? testId(1));
    const filled = routePath
      .replace(/:(userId|targetUserId)\b/g, side === own ? userId(viewer) : side.staffUserId)
      .replace(/:\w+/g, String(id))
      .replace(/\*\w+/, `accounts/${side.customerId}/file.txt`);
    // Read by the routes that take the project or account in the query.
    const query = new URLSearchParams({
      projectId: String(side.projectId), projectIds: `${own.projectId},${side.projectId}`, customerId: String(side.customerId), limit: "100",
    });
    return `${filled}?${query}`;
  });
  return [...new Set([...addresses, addresses[0]!.split("?")[0]!])];
}

// Thousands of calls in a few seconds.
vi.mock("../lib/rate-limit-settings", async (original) => ({
  ...(await original<typeof import("../lib/rate-limit-settings")>()),
  getRateLimitForMiddleware: () => ({ enabled: false, max: 600, windowMs: 60_000 }),
}));

describe.skipIf(!process.env.DATABASE_URL)("outside user access", () => {
  beforeAll(async () => {
    const password = await bcrypt.hash(PASSWORD, 4);
    await person("engineer", "Engineer", OWN);
    // Outside users may see who the staff are, on any account.
    await person("other-engineer", "Engineer", "Staff");
    for (const role of OUTSIDE) await person(role, role, OWN, { password });
    await person("outsider", "Customer", OTHER);

    Object.assign(own, await account(OWN, [...OUTSIDE], own.staffUserId));
    Object.assign(other, await account(OTHER, ["outsider"], other.staffUserId));
    const seededOwn = await seedMarkedRows(own);
    const seededOther = await seedMarkedRows(other);
    ownRows = seededOwn.rows;
    otherRows = seededOther.rows;
    expect([...seededOwn.failed, ...seededOther.failed]).toEqual([]);

    // Library items can belong to a project without naming an account.
    const { id: _document, ...document } = otherRows.get("documents") as typeof documents.$inferSelect;
    const { id: _link, ...link } = otherRows.get("links") as typeof links.$inferSelect;
    await db.insert(documents).values({ ...document, customerId: null });
    await db.insert(links).values({ ...link, competitorId: null });

    // Sign-in state stays real; the rest of the engineer's record is marked.
    const signIn = /^(password|passwordHistory|role|isActive|isApproved|timezone|preferredLocale|theme)$/;
    await db.update(users).set(internalText(users, EXTERNAL_PERSON_FIELDS, signIn)).where(eq(users.id, own.staffUserId));
    await db.update(projects)
      .set(internalText(projects, [...EXTERNAL_PROJECT_FIELDS, ...PARTNER_PROJECT_FIELDS], /Id$/))
      .where(eq(projects.id, own.projectId));
    await db.update(customers).set(internalText(customers, EXTERNAL_CUSTOMER_FIELDS, /Id$/)).where(eq(customers.id, own.customerId));
    await db.insert(statusConfigs).values({ name: STAFF, color: "#000000", icon: "Circle" } as typeof statusConfigs.$inferInsert);
    // A rule without a target role matches outside users too.
    await db.insert(flightDeckConfigs).values({
      name: "Everyone", scenario: "every_login", isEnabled: true, priority: 1000,
      enabledWidgets: ["health_pulse", "risk_radar", "resume_button", "hygiene_alerts", "philosophy"],
    } as typeof flightDeckConfigs.$inferInsert);

    const app = express();
    app.use(express.json());
    const { registerRoutes } = await import("../routes");
    server = await registerRoutes(app);
    routes = registeredRoutes(app);
    await new Promise<void>((resolve) => server.listen(0, "127.0.0.1", () => resolve()));
    baseUrl = `http://127.0.0.1:${(server.address() as AddressInfo).port}`;
    for (const role of OUTSIDE) {
      const res = await call(role, "POST", "/api/login", { email: emailOf(role), password: PASSWORD });
      expect(res.status, res.text).toBe(200);
    }
  }, 120_000);

  afterEach(() => vi.unstubAllEnvs());

  afterAll(async () => {
    server?.closeAllConnections();
    if (server) await new Promise<void>((resolve) => server.close(() => resolve()));
  });

  describe("route list", () => {
    const staffOnly = fs.readFileSync(STAFF_ONLY_FILE, "utf8").split(/\r?\n/).filter((line) => line && !line.startsWith("#"));

    it("has every route in exactly one list", () => {
      const approved = new Set(EXTERNAL_ROUTES);
      const staff = new Set(staffOnly);
      const unclassified = routes.filter((route) => !approved.has(route) && !staff.has(route));
      expect(
        unclassified,
        "New route: if outside users need it, add it to EXTERNAL_ROUTES in server/auth/external-access-guard.ts, "
          + "otherwise to server/auth/__tests__/staff-only-routes.txt",
      ).toEqual([]);
      expect(staffOnly.filter((route) => approved.has(route)), "in both lists").toEqual([]);
      expect(staffOnly.filter((route) => !routes.includes(route)), "staff-only routes that no longer exist").toEqual([]);
      // Registered in server/index.ts, after registerRoutes.
      const elsewhere = new Set(["GET /api/setup/status"]);
      expect(EXTERNAL_ROUTES.filter((route) => !routes.includes(route) && !elsewhere.has(route)), "approved routes that no longer exist").toEqual([]);
    });

    it("never opens a staff-only route through an approved one's parameter", () => {
      const opened = staffOnly.filter((route) => {
        const [method = "", routePath = ""] = route.split(" ");
        return isApprovedForExternalUsers(method, routePath.replace(/:\w+/g, testId(1)).replace(/\*\w+/, "x"));
      });
      expect(opened).toEqual([]);
    });
  });

  // First: a day records a limited number of routes, and the next tests use them up.
  it("lets an unapproved route through and records it once while only logging", async () => {
    const first = await call("Guest", "DELETE", `/api/status-configs/${testId(999999)}`);
    await call("Guest", "DELETE", `/api/status-configs/${testId(999998)}`);
    expect(first.text).not.toContain(EXTERNAL_ROUTE_BLOCKED_CODE);
    const recorded = () => db.select().from(clientErrorLogs).where(eq(clientErrorLogs.url, "DELETE /api/status-configs/:id"));
    await vi.waitFor(async () => expect(await recorded()).toHaveLength(1));
    expect((await recorded())[0]).toMatchObject({ context: "Outside user access", userId: null, httpStatus: null });
  });

  describe.each(OUTSIDE)("%s", (role: OutsideRole) => {
    it("gets no internal field and nothing of another account from any GET route", async () => {
      vi.stubEnv("EXTERNAL_ACCESS_GUARD", "enforce");
      const leaks: string[] = [];
      const broken: string[] = [];
      const open: string[] = [];
      let answered = "";
      for (const route of routes.filter((r) => r.startsWith("GET "))) {
        const approved = EXTERNAL_ROUTES.includes(route);
        for (const address of addressesOf(route, role)) {
          const { status, text } = await call(role, "GET", address);
          for (const marker of [STAFF, OTHER]) {
            const at = text.indexOf(marker);
            if (at !== -1) leaks.push(`${address} (${route}): ...${text.slice(Math.max(0, at - 80), at + 20)}`);
          }
          if (approved) {
            answered += text;
            if (status >= 500 || text.includes(EXTERNAL_ROUTE_BLOCKED_CODE)) broken.push(`${status} ${address}: ${text.slice(0, 200)}`);
          } else if (status !== 403 || !text.includes(EXTERNAL_ROUTE_BLOCKED_CODE)) open.push(`${status} ${address}`);
        }
      }
      expect(leaks).toEqual([]);
      expect(open).toEqual([]);
      expect(broken).toEqual([]);
      expect(answered).toContain(OWN);
    }, 120_000);
  });

  it("gets no staff widgets from a Flight Deck rule for everyone", async () => {
    const deck = JSON.parse((await call("Customer", "GET", "/api/user/flight-deck-data")).text);
    expect(deck.config.enabledWidgets).toEqual(["philosophy"]);
    expect(Object.keys(deck.data)).toEqual(["philosophy"]);
  });

  it("can't use another account's MAP template", async () => {
    const templateId = otherRows.get("map_templates")?.id;
    const res = await call("Customer", "POST", `/api/projects/${own.projectId}/map/from-template`, { templateId });
    expect(res.status).toBe(404);
  });
});
