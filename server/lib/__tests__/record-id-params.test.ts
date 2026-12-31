// @vitest-environment node
import express from "express";
import type { Server } from "node:http";
import type { AddressInfo } from "node:net";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { testId } from "../../../test/ids";
import { registerRecordIdParams } from "../record-id-params";

let server: Server;
let base: string;

beforeAll(async () => {
  const app = express();
  registerRecordIdParams(app);
  const ok = (_req: express.Request, res: express.Response) => {
    res.json({ ok: true });
  };
  app.get("/api/projects/:id", ok);
  app.get("/api/customers/:customerId/documents", ok);
  app.get("/api/competitors/:id/links/:linkId", ok);
  app.get("/api/admin/users/:id/security", ok);
  app.get("/api/archive/users/:id", ok);
  app.get("/api/users/:userId", ok);
  app.get("/api/db-connections/:id", ok);
  app.get("/api/built-in-reports/:reportId/results", ok);
  server = app.listen(0);
  await new Promise((resolve) => server.once("listening", resolve));
  base = `http://127.0.0.1:${(server.address() as AddressInfo).port}`;
});

afterAll(() => new Promise((resolve) => server.close(resolve)));

const status = async (path: string) => (await fetch(base + path)).status;

describe("record id parameters", () => {
  it.each([
    "/api/projects/42",
    "/api/projects/not-an-id",
    "/api/customers/42/documents",
    `/api/competitors/${testId(1)}/links/42`,
  ])("answers 404 for %s, which can't name a record", async (path) => {
    expect(await status(path)).toBe(404);
  });

  it.each([
    `/api/projects/${testId(1)}`,
    `/api/customers/${testId(1)}/documents`,
    `/api/competitors/${testId(1)}/links/${testId(2)}`,
  ])("lets %s through", async (path) => {
    expect(await status(path)).toBe(200);
  });

  it.each([
    "/api/admin/users/user_abc/security",
    "/api/archive/users/user_abc",
    "/api/users/user_abc",
    "/api/db-connections/primary",
    "/api/built-in-reports/project-status/results",
  ])("leaves %s alone, because its id is not a UUID", async (path) => {
    expect(await status(path)).toBe(200);
  });
});
