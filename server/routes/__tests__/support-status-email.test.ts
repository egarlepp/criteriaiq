// @vitest-environment node
//
// Status emails for a support request carry the internal notes only to the
// roles that may read them in the app (Admin, Engineer, ProServ, Support).

import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import express from "express";
import multer from "multer";
import type { AddressInfo } from "node:net";
import type { Server } from "node:http";

const state = vi.hoisted(() => ({ submitterRole: "Customer", assigneeRole: "Support" }));
const sendUpdate = vi.hoisted(() => vi.fn(async (_details: { updateNote?: string }, _to: string, _canOpen: boolean) => true));

const request = {
  id: 1, type: "Support", priority: "High", title: "T", description: "D", status: "open",
  customerId: 10, submittedByUserId: "submitter", assignedToUserId: "assignee",
};

vi.mock("../../storage", () => ({
  storage: {
    getSupportRequestById: vi.fn(async () => request),
    updateSupportRequest: vi.fn(async (_id: number, u: Record<string, unknown>) => ({ ...request, ...u })),
    getCustomer: vi.fn(async () => ({ id: 10, contactUsers: [] })),
    getUserById: vi.fn(async (id: string) => ({
      id, firstName: id, lastName: "X", email: `${id}@example.com`,
      role: id === "submitter" ? state.submitterRole : id === "assignee" ? state.assigneeRole : "Engineer",
    })),
  },
}));
vi.mock("../../db", () => ({ db: {} }));
vi.mock("../../services/notifications", () => ({ notifySupportRequestUpdated: vi.fn() }));
vi.mock("../../email/email", () => ({
  sendNewSupportRequestNotification: vi.fn(async () => true),
  sendSupportRequestUpdateNotification: sendUpdate,
}));
vi.mock("../../auth/simpleAuth", () => ({
  isAuthenticated: (_req: unknown, _res: unknown, next: () => void) => next(),
}));

const { registerSupportRequestsRoutes } = await import("../support-requests-routes");

let server: Server;
let baseUrl: string;

beforeAll(async () => {
  const app = express();
  app.use(express.json());
  app.use((req, _res, next) => {
    Object.assign(req, { session: { user: { id: "engineer", role: "Engineer", email: "engineer@example.com" } } });
    next();
  });
  registerSupportRequestsRoutes(app, { supportUpload: multer() });
  server = app.listen(0);
  await new Promise((resolve) => server.once("listening", resolve));
  baseUrl = `http://127.0.0.1:${(server.address() as AddressInfo).port}`;
});

afterAll(() => new Promise<void>((resolve) => server.close(() => resolve())));

beforeEach(() => sendUpdate.mockClear());

async function changeStatus(): Promise<Map<string, { updateNote?: string }>> {
  const res = await fetch(`${baseUrl}/api/support-requests/1`, {
    method: "PATCH",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ status: "resolved", internalNotes: "staff only" }),
  });
  expect(res.status).toBe(200);
  return new Map(sendUpdate.mock.calls.map(([details, to]) => [to, details]));
}

describe("support request status emails", () => {
  it.each(["Customer", "Partner", "Guest", "Sales"])("leave the internal notes out for a %s", async (role) => {
    state.submitterRole = role;
    const sent = await changeStatus();
    expect(sent.get("submitter@example.com")).toMatchObject({ newStatus: "resolved" });
    expect(sent.get("submitter@example.com")).not.toHaveProperty("updateNote");
    expect(sent.get("assignee@example.com")).toMatchObject({ updateNote: "staff only" });
  });

  it("include them for a staff submitter", async () => {
    state.submitterRole = "Engineer";
    expect((await changeStatus()).get("submitter@example.com")).toMatchObject({ updateNote: "staff only" });
  });
});
