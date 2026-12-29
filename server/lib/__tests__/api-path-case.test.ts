// @vitest-environment node
import { readFileSync } from "node:fs";
import path from "node:path";
import type { AddressInfo } from "node:net";
import type { Server } from "node:http";
import express from "express";
import { afterEach, beforeEach, describe, expect, it } from "vitest";
import { requireLowercaseApiPrefix } from "../api-path-case";
import { rateLimit } from "express-rate-limit";
import { dynamicRateLimitOptions } from "../rate-limiter";

let server: Server;
let base: string;

// Same order as registerRoutes: the prefix check, then the global limiter.
beforeEach(async () => {
  const app = express();
  const limiter = rateLimit(dynamicRateLimitOptions({
    getSettings: () => ({ enabled: true, max: 1, windowMs: 60_000 }),
    appliesTo: (req) => req.path.startsWith("/api/"),
  }));
  app.use(requireLowercaseApiPrefix);
  app.use(limiter);
  app.get("/api/ping", (_req, res) => { res.json({ ok: true }); });
  app.get("/apiary", (_req, res) => { res.json({ ok: true }); });
  await new Promise<void>((resolve) => { server = app.listen(0, "127.0.0.1", () => resolve()); });
  base = `http://127.0.0.1:${(server.address() as AddressInfo).port}`;
});

afterEach(async () => {
  await new Promise((resolve) => server.close(resolve));
});

const status = async (url: string) => (await fetch(base + url)).status;

describe("requireLowercaseApiPrefix", () => {
  it("leaves lowercase API paths to the rate limiter", async () => {
    expect(await status("/api/ping")).toBe(200);
    expect(await status("/api/ping")).toBe(429);
  });

  it("refuses any other casing, so it can't skip the limiter", async () => {
    for (const url of ["/API/ping", "/Api/ping", "/aPi/ping", "/API"]) {
      expect(await status(url), url).toBe(404);
    }
  });

  it("ignores paths outside the API", async () => {
    expect(await status("/APIary")).toBe(200);
  });

  it("is mounted ahead of the limiter, CSRF and session checks", () => {
    const routes = readFileSync(path.resolve(import.meta.dirname, "../../routes.ts"), "utf8");
    const at = (call: string) => routes.indexOf(call);
    expect(at("app.use(requireLowercaseApiPrefix)")).toBeGreaterThan(-1);
    for (const later of ["app.use(apiKeyAuth)", "app.use(apiGlobalRateLimiter)", "app.use(requireCsrfTokenMiddleware)", "await setupSimpleAuth(app)"]) {
      expect(at(later), later).toBeGreaterThan(at("app.use(requireLowercaseApiPrefix)"));
    }
  });
});
