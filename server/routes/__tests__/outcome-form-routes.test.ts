// @vitest-environment node
//
// Outcome form v2 routes: the form's data, the AI draft and the reason codes
// admins manage. The AI draft reads deal notes and internal messages, so it
// needs project edit access and is never open to outside users.
import { testId } from "../../../test/ids";
import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import express from "express";
import type { AddressInfo } from "node:net";
import type { Server } from "node:http";

const state = vi.hoisted(() => ({
  user: { id: "u1", role: "Engineer", email: "e@example.com" },
  access: true,
  edit: true,
  aiConfigured: true,
  aiReply: "{}",
}));

const storageMock = vi.hoisted(() => ({
  getOutcomeRequest: vi.fn(async () => null),
  getOutcomeSnapshotInput: vi.fn(async () => null),
  getOutcomeFormOptions: vi.fn(async () => ({ competitors: [], criteria: [], gaps: [] })),
  listOutcomeReasonCodes: vi.fn(async () => [{ id: testId(1), outcomeType: "lost", code: "Pricing", label: null, sortOrder: 10, isActive: true }]),
  ensureDefaultOutcomeReasonCodes: vi.fn(async () => undefined),
  createOutcomeReasonCode: vi.fn(async (outcomeType: string, label: string) =>
    label === "Dup" ? null : { id: testId(9), outcomeType, code: label, label, sortOrder: 20, isActive: true },
  ),
  getOutcomeReasonCode: vi.fn(async (id: number) =>
    id === testId(1) ? { id: testId(1), code: "Pricing", label: null } : id === testId(9) ? { id: testId(9), code: "Mine", label: "Mine" } : null,
  ),
  updateOutcomeReasonCode: vi.fn(async (id: number, data: Record<string, unknown>) => ({ id, ...data })),
  getOutcomeAiMaterial: vi.fn(async () => ({
    project: {
      customerName: "Acme",
      solutionName: "Platform",
      opportunityName: null,
      businessProblem: null,
      customerObjective: null,
      notes: "Lost on price.",
      engineerNotes: null,
      mgmtNotes: null,
      currentSituation: null,
      feedbackComments: null,
      salesStage: null,
      updatedAt: null,
    },
    criteria: [],
    gaps: [],
    competitors: [],
    messages: [],
  })),
}));

const chat = vi.hoisted(() => vi.fn(async () => ({ content: state.aiReply, model: "m", provider: "p" })));

vi.mock("../../storage", () => ({ storage: storageMock }));
vi.mock("../../db", () => ({ db: {} }));
vi.mock("../../auth/simpleAuth", () => ({
  isAuthenticated: (_req: unknown, _res: unknown, next: () => void) => next(),
}));
vi.mock("../../lib/project-access", () => ({
  hasProjectAccess: vi.fn(async () => state.access),
  hasProjectEditAccess: vi.fn(async () => state.edit),
}));
vi.mock("../../ai/ai-service", () => ({ aiService: { isConfigured: vi.fn(async () => state.aiConfigured), chat } }));

const { registerOutcomeFormRoutes } = await import("../outcome-form-routes");

let server: Server;
let baseUrl: string;

beforeAll(async () => {
  const app = express();
  app.use(express.json());
  app.use((req, _res, next) => {
    Object.assign(req, { session: { user: state.user } });
    next();
  });
  registerOutcomeFormRoutes(app);
  server = app.listen(0);
  await new Promise((resolve) => server.once("listening", resolve));
  baseUrl = `http://127.0.0.1:${(server.address() as AddressInfo).port}`;
});

afterAll(() => new Promise<void>((resolve) => server.close(() => resolve())));

beforeEach(() => {
  state.user = { id: `u${Math.random()}`, role: "Engineer", email: "e@example.com" };
  state.access = true;
  state.edit = true;
  state.aiConfigured = true;
  state.aiReply = "{}";
  vi.clearAllMocks();
});

const send = (method: string, path: string, body?: unknown) =>
  fetch(`${baseUrl}${path}`, {
    method,
    headers: { "Content-Type": "application/json" },
    body: body === undefined ? undefined : JSON.stringify(body),
  });

describe("outcome form routes", () => {
  it("refuse outside users", async () => {
    for (const role of ["Customer", "Partner", "Guest"]) {
      state.user = { id: "x", role, email: "x@example.com" };
      expect((await send("GET", `/api/projects/${testId(5)}/outcome-form`)).status).toBe(403);
      expect((await send("POST", `/api/projects/${testId(5)}/outcome-ai-draft`, { outcomeType: "lost" })).status).toBe(403);
      expect((await send("GET", "/api/outcome-reason-codes")).status).toBe(403);
    }
    expect(chat).not.toHaveBeenCalled();
  });

  it("return the form data to people who can see the project", async () => {
    state.access = false;
    expect((await send("GET", `/api/projects/${testId(5)}/outcome-form`)).status).toBe(403);
    state.access = true;
    const res = await send("GET", `/api/projects/${testId(5)}/outcome-form`);
    expect(res.status).toBe(200);
    expect(await res.json()).toMatchObject({ aiAvailable: true, reasonCodes: [{ code: "Pricing" }] });
  });

  it("only draft for people who can edit the project", async () => {
    state.edit = false;
    expect((await send("POST", `/api/projects/${testId(5)}/outcome-ai-draft`, { outcomeType: "lost" })).status).toBe(403);
    expect(chat).not.toHaveBeenCalled();
  });

  it("say when no AI provider is set up", async () => {
    state.aiConfigured = false;
    const res = await send("POST", `/api/projects/${testId(5)}/outcome-ai-draft`, { outcomeType: "lost" });
    expect(res.status).toBe(409);
    expect((await res.json()).errorCode).toBe("ai_not_configured");
  });

  it("validate the draft request", async () => {
    expect((await send("POST", `/api/projects/${testId(5)}/outcome-ai-draft`, { outcomeType: "maybe" })).status).toBe(400);
    expect((await send("POST", `/api/projects/${testId(5)}/outcome-ai-draft`, { outcomeType: "lost", language: "en; DROP" })).status).toBe(400);
  });

  it("return only cited answers from the AI", async () => {
    state.aiReply = JSON.stringify({
      primaryReasonCode: { value: "Pricing", why: "Lost on price.", sources: ["note:project"] },
      executiveSummary: { value: "Made up.", sources: [] },
    });
    const res = await send("POST", `/api/projects/${testId(5)}/outcome-ai-draft`, { outcomeType: "lost", language: "de-DE" });
    expect(res.status).toBe(200);
    const body = await res.json();
    expect(body.values).toEqual({ primaryReasonCode: "Pricing" });
    expect(body.noEvidence).toContain("executiveSummary");
    expect(chat).toHaveBeenCalledOnce();
  });

  it("keep reason code changes Admin-only", async () => {
    expect((await send("POST", "/api/outcome-reason-codes", { outcomeType: "lost", label: "Security review" })).status).toBe(403);
    state.user = { id: "a", role: "Admin", email: "a@example.com" };
    expect((await send("POST", "/api/outcome-reason-codes", { outcomeType: "lost", label: "Security review" })).status).toBe(201);
    expect((await send("POST", "/api/outcome-reason-codes", { outcomeType: "lost", label: "Dup" })).status).toBe(409);
    expect((await send("POST", "/api/outcome-reason-codes", { outcomeType: "lost", label: "" })).status).toBe(400);
  });

  it("rename only reasons an admin added; any can be switched off", async () => {
    state.user = { id: "a", role: "Admin", email: "a@example.com" };
    expect((await send("PATCH", `/api/outcome-reason-codes/${testId(1)}`, { label: "Cost" })).status).toBe(400);
    expect((await send("PATCH", `/api/outcome-reason-codes/${testId(1)}`, { isActive: false })).status).toBe(200);
    expect((await send("PATCH", `/api/outcome-reason-codes/${testId(9)}`, { label: "Renamed" })).status).toBe(200);
    expect((await send("PATCH", `/api/outcome-reason-codes/${testId(77)}`, { isActive: true })).status).toBe(404);
  });
});
