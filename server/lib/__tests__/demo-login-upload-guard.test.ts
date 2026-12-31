// @vitest-environment node
//
// Upload forms from a demo login: the ids in the form must name demo data.
// The first guard runs before multer has read the form, so each upload route
// mounts demoLoginUploadGuard right after it.

import { testId } from "../../../test/ids";
import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import express from "express";
import { rateLimit } from "express-rate-limit";
import fs from "node:fs";
import multer from "multer";
import path from "node:path";
import type { AddressInfo } from "node:net";
import type { Server } from "node:http";

const state = vi.hoisted(() => ({ demoLogin: "admin" as string | null, isDemo: false }));
vi.mock("../../db", () => ({ db: { execute: async () => ({ rows: [{ is_demo: state.isDemo }] }) } }));

import { decideDemoLoginRequest, demoLoginGuard, demoLoginUploadGuard } from "../demo-login-guard";
import { dynamicRateLimitOptions } from "../rate-limiter";
import { ensureQuarantineDir, QUARANTINE_DIR } from "../upload-config";

const PREFIX = `demo-upload-test-${process.pid}-`;
const leftovers = () => fs.readdirSync(QUARANTINE_DIR).filter((name) => name.startsWith(PREFIX));
const clear = () => leftovers().forEach((name) => fs.unlinkSync(path.join(QUARANTINE_DIR, name)));

let server: Server;
let base: string;
let handled = 0;

beforeAll(async () => {
  ensureQuarantineDir();
  let n = 0;
  const upload = multer({
    storage: multer.diskStorage({ destination: QUARANTINE_DIR, filename: (_req, _file, cb) => cb(null, `${PREFIX}${n++}`) }),
  });
  const app = express();
  // Same order as the app: the global limiter, the session, the guard.
  app.use(rateLimit(dynamicRateLimitOptions({ getSettings: () => ({ enabled: true, max: 100, windowMs: 60_000 }) })));
  app.use((req, _res, next) => {
    (req as unknown as { session: unknown }).session = { user: { id: "someone", demoLogin: state.demoLogin } };
    next();
  });
  app.use(demoLoginGuard);
  app.post("/api/documents", upload.single("file"), demoLoginUploadGuard, (_req, res) => {
    handled++;
    res.status(201).json({ ok: true });
  });
  await new Promise<void>((resolve) => { server = app.listen(0, "127.0.0.1", () => resolve()); });
  base = `http://127.0.0.1:${(server.address() as AddressInfo).port}`;
});

afterAll(async () => {
  clear();
  await new Promise((resolve) => server.close(resolve));
});

beforeEach(() => {
  clear();
  handled = 0;
  state.demoLogin = "admin";
  state.isDemo = false;
});

async function send(fields: Record<string, string>): Promise<number> {
  const form = new FormData();
  for (const [key, value] of Object.entries(fields)) form.append(key, value);
  form.append("file", new Blob(["hello"], { type: "text/plain" }), "a.txt");
  return (await fetch(`${base}/api/documents`, { method: "POST", body: form })).status;
}

describe("demoLoginUploadGuard", () => {
  it("refuses a form that names a real account and removes the file", async () => {
    expect(await send({ customerId: testId(7) })).toBe(404);
    expect(await send({ accountIds: JSON.stringify([testId(7)]) })).toBe(404);
    expect(await send({ "accountIds[]": testId(7) })).toBe(404);
    expect(handled).toBe(0);
    expect(leftovers()).toEqual([]);
  });

  it("lets a form through that names demo data, or nothing", async () => {
    expect(await send({ accountIds: "[]" })).toBe(201);
    state.isDemo = true;
    expect(await send({ accountIds: JSON.stringify([testId(7)]) })).toBe(201);
    expect(leftovers()).toHaveLength(2);
  });

  it("leaves everyone else alone", async () => {
    state.demoLogin = null;
    expect(await send({ customerId: testId(7) })).toBe(201);
  });
});

describe("upload routes", () => {
  it("mount the guard after multer wherever a demo login may upload", () => {
    const dir = path.resolve(import.meta.dirname, "../../routes");
    const files = fs.readdirSync(dir).filter((name) => name.endsWith(".ts")).map((name) => path.join(dir, name));
    const reachable: string[] = [];
    for (const file of files) {
      // One chunk per route: from its app.<method>("path" to the next one.
      const chunks = fs.readFileSync(file, "utf8").split(/(?=\bapp\.(?:get|post|put|patch|delete)\()/);
      for (const chunk of chunks) {
        const upload = /\.(?:single|array|fields|any|none)\((?:["'\[]|\))/.exec(chunk);
        const route = /^app\.(\w+)\(\s*["'`]([^"'`]+)/.exec(chunk);
        if (!upload || !route || !/[uU]pload\.(?:single|array|fields|any|none)\(/.test(chunk)) continue;
        const url = route[2].replace(/:\w+/g, "1");
        if (!decideDemoLoginRequest({ method: route[1], path: url, userId: "u" }).allow) continue;
        reachable.push(route[2]);
        expect(chunk.indexOf("demoLoginUploadGuard"), `${path.basename(file)} ${route[2]}`).toBeGreaterThan(upload.index);
      }
    }
    expect(reachable).toHaveLength(11);
  });
});
