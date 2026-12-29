// @vitest-environment node
//
// POST /api/users/import: every created user gets a temporary password of
// their own, returned once on that user's result row, and must change it at
// first sign-in.

import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import express from "express";
import bcrypt from "bcryptjs";
import type { AddressInfo } from "node:net";
import type { Server } from "node:http";
import { validateAdminPasswordField } from "@shared/admin-validation";

interface CreatedUser {
  email: string;
  password: string;
  forcePasswordChange: boolean;
}

interface ImportResponse {
  created: number;
  skipped: number;
  results: { email: string; status: string; temporaryPassword?: string }[];
}

const created = vi.hoisted(() => [] as CreatedUser[]);

const storageMock = vi.hoisted(() => ({
  getUserByEmail: vi.fn(async (email: string) => (email === "taken@acme.example" ? { id: "old", email } : undefined)),
  getInternalAccountForEmailDomain: vi.fn(async () => undefined),
  checkDomainAllowed: vi.fn(async () => true),
  createUser: vi.fn(async (user: CreatedUser) => {
    created.push(user);
    return user;
  }),
}));
const sendWelcomeEmail = vi.hoisted(() => vi.fn(async (..._args: unknown[]) => true));

vi.mock("../../storage", () => ({ storage: storageMock }));
vi.mock("../../db", () => ({ db: {} }));
vi.mock("../../email/email", () => ({ sendWelcomeEmail, sendPasswordResetEmail: vi.fn() }));
vi.mock("../../auth/session-revocation", () => ({ revokeUserAccess: vi.fn() }));
vi.mock("../../auth/simpleAuth", () => ({
  isAuthenticated: (_req: unknown, _res: unknown, next: () => void) => next(),
  getPasswordHistorySize: () => 5,
  isPasswordInHistory: vi.fn(async () => false),
  buildNextPasswordHistory: () => [],
}));

const { registerUsersRoutes } = await import("../users-routes");
const { scrubUserCredentialsMiddleware } = await import("../../lib/safe-user");

let server: Server;
let url: string;

beforeAll(async () => {
  const app = express();
  app.use(express.json());
  app.use(scrubUserCredentialsMiddleware);
  app.use((req, _res, next) => {
    Object.assign(req, { session: { user: { id: "a1", role: "Admin", email: "admin@acme.example" } } });
    next();
  });
  registerUsersRoutes(app);
  server = app.listen(0);
  await new Promise((resolve) => server.once("listening", resolve));
  url = `http://127.0.0.1:${(server.address() as AddressInfo).port}/api/users/import`;
});

afterAll(() => new Promise<void>((resolve) => server.close(() => resolve())));

beforeEach(() => {
  created.length = 0;
  vi.clearAllMocks();
});

const row = (name: string) => ({ firstName: name, lastName: "Test", email: `${name}@acme.example`, role: "Customer" });

async function importUsers(names: string[]): Promise<ImportResponse> {
  const res = await fetch(url, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ users: names.map(row) }),
  });
  expect(res.status).toBe(200);
  return (await res.json()) as ImportResponse;
}

describe("POST /api/users/import passwords", () => {
  it("gives each user a different temporary password that signs in only that user", async () => {
    const body = await importUsers(["ann", "bob", "cy"]);
    const passwords = body.results.map((r) => r.temporaryPassword ?? "");

    expect(new Set(passwords).size).toBe(3);
    for (let i = 0; i < 3; i++) {
      expect(validateAdminPasswordField(passwords[i])).toBeNull();
      for (let j = 0; j < 3; j++) {
        expect(await bcrypt.compare(passwords[i], created[j].password)).toBe(i === j);
      }
    }
  });

  it("makes every imported user change the password at first sign-in", async () => {
    await importUsers(["ann", "bob"]);
    expect(created.map((u) => u.forcePasswordChange)).toEqual([true, true]);
  });

  it("returns no password for a skipped row or for the batch", async () => {
    const body = await importUsers(["taken", "ann"]);
    expect(body.results[0]).toMatchObject({ email: "taken@acme.example", status: "skipped" });
    expect(body.results[0]).not.toHaveProperty("temporaryPassword");
    expect(body).not.toHaveProperty("defaultPassword");
  });

  it("keeps the password out of the welcome email", async () => {
    const body = await importUsers(["ann"]);
    const password = body.results[0].temporaryPassword;
    expect(password).toBeTruthy();
    expect(sendWelcomeEmail).toHaveBeenCalledTimes(1);
    expect(JSON.stringify(sendWelcomeEmail.mock.calls)).not.toContain(password);
  });
});
