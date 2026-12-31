// @vitest-environment node
//
// The approved list of routes for outside users. The list against the real
// app, and what the approved routes send, are checked in
// server/__tests__/external-access-db.test.ts.

import { testId } from "../../../test/ids";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import type { NextFunction, Request, Response } from "express";

const recordExternalAccessNotice = vi.fn().mockResolvedValue(undefined);
vi.mock("../../storage", () => ({ storage: { recordExternalAccessNotice } }));

import {
  EXTERNAL_ROUTE_BLOCKED_CODE, EXTERNAL_ROUTES, externalAccessGuard, externalAccessMode, isApprovedForExternalUsers, routeShape, shouldRecord,
} from "../external-access-guard";

function run(role: string | null, method: string, path: string) {
  const next = vi.fn();
  const res = { statusCode: 200, body: undefined as unknown, status(code: number) { this.statusCode = code; return this; }, json(body: unknown) { this.body = body; } };
  const req = { method, path, session: role ? { user: { role } } : {} };
  externalAccessGuard(req as unknown as Request, res as unknown as Response, next as unknown as NextFunction);
  return { passed: next.mock.calls.length === 1, res };
}

beforeEach(() => vi.spyOn(console, "warn").mockImplementation(() => undefined));
afterEach(() => {
  vi.unstubAllEnvs();
  vi.restoreAllMocks();
  recordExternalAccessNotice.mockClear();
});

describe("isApprovedForExternalUsers", () => {
  it("matches routes the way Express does", () => {
    expect(isApprovedForExternalUsers("GET", `/api/projects/${testId(12)}`)).toBe(true);
    expect(isApprovedForExternalUsers("get", `/api/Projects/${testId(12)}/`)).toBe(true);
    expect(isApprovedForExternalUsers("HEAD", "/api/projects")).toBe(true);
    expect(isApprovedForExternalUsers("GET", `/api/files/accounts/${testId(3)}/a.png`)).toBe(true);
    expect(isApprovedForExternalUsers("GET", "/api/user-permissions/user_1")).toBe(true);
  });

  it("goes by method", () => {
    expect(isApprovedForExternalUsers("DELETE", `/api/projects/${testId(12)}`)).toBe(false);
    expect(isApprovedForExternalUsers("POST", "/api/projects")).toBe(false);
  });

  it("takes only an id where a record's id goes", () => {
    for (const id of ["kanban", "12", `${testId(12)}a`, `${testId(12)}%2Faudit`, testId(12).replaceAll("-", ""), ""]) {
      expect(isApprovedForExternalUsers("GET", `/api/projects/${id}/map`), id).toBe(false);
    }
  });

  it("refuses anything it doesn't know", () => {
    for (const path of ["/api/status-configs", `/api/projects/${testId(12)}/audit`, "/api/brand-new", "/api", "/api//projects", `/api/projects/${testId(12)}/map/x`]) {
      expect(isApprovedForExternalUsers("GET", path), path).toBe(false);
    }
  });

  it("lists each route once", () => {
    expect(new Set(EXTERNAL_ROUTES).size).toBe(EXTERNAL_ROUTES.length);
  });
});

describe("externalAccessGuard", () => {
  it.each(["Customer", "Partner", "Guest"])("refuses %s on an unapproved route when enforcing", (role) => {
    vi.stubEnv("EXTERNAL_ACCESS_GUARD", "enforce");
    const { passed, res } = run(role, "GET", "/api/status-configs");
    expect(passed).toBe(false);
    expect(res.statusCode).toBe(403);
    expect(res.body).toMatchObject({ code: EXTERNAL_ROUTE_BLOCKED_CODE });
    expect(run(role, "GET", "/api/projects").passed).toBe(true);
    expect(run(role, "GET", "/account").passed).toBe(true);
  });

  it.each(["Admin", "Engineer", "Sales", "ApiKey", null])("never limits %s", (role) => {
    vi.stubEnv("EXTERNAL_ACCESS_GUARD", "enforce");
    expect(run(role, "GET", "/api/status-configs").passed).toBe(true);
  });

  it("only logs by default, without saying who or which record", async () => {
    vi.stubEnv("EXTERNAL_ACCESS_GUARD", "");
    expect(run("Customer", "GET", `/api/projects/${testId(4821)}/audit`).passed).toBe(true);
    expect(run("Customer", "GET", `/api/projects/${testId(77)}/audit`).passed).toBe(true);
    const notices = () => recordExternalAccessNotice.mock.calls.map(([notice]) => notice).filter((notice) => notice.route.endsWith("/audit"));
    await vi.waitFor(() => expect(notices()).toHaveLength(1));
    expect(notices()[0]).toMatchObject({
      route: "GET /api/projects/:id/audit",
      message: "Customer: GET /api/projects/:id/audit is not an approved route for outside users (allowed for now)",
      httpStatus: null,
    });
  });

  it("keeps the request going when the notice can't be saved", async () => {
    const error = vi.spyOn(console, "error").mockImplementation(() => undefined);
    recordExternalAccessNotice.mockRejectedValueOnce(new Error("down"));
    expect(run("Partner", "GET", "/api/roles").passed).toBe(true);
    await vi.waitFor(() => expect(error).toHaveBeenCalled());
  });
});

describe("notices", () => {
  it("enforces only on the exact word", () => {
    expect(externalAccessMode(" Enforce ")).toBe("enforce");
    for (const value of [undefined, "", "log", "true"]) expect(externalAccessMode(value)).toBe("log");
  });

  it("keeps route words and hides the rest", () => {
    expect(routeShape(`/api/v1/Projects/${testId(12)}`)).toBe("/api/v1/projects/:id");
    expect(routeShape("/api/users/user_1778517437101_p/role")).toBe("/api/users/:id/role");
    expect(routeShape("/api/x/jane@example.invalid")).toBe("/api/x/:id");
  });

  it("records a route once a day, up to a limit", () => {
    const day = 24 * 60 * 60 * 1000;
    const later = Date.now() + 10 * day;
    expect(shouldRecord("a", later)).toBe(true);
    expect(shouldRecord("a", later)).toBe(false);
    for (let i = 0; i < 199; i++) shouldRecord(`k${i}`, later);
    expect(shouldRecord("one too many", later)).toBe(false);
    expect(shouldRecord("a", later + day)).toBe(true);
  });
});
