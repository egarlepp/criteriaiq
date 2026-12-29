// @vitest-environment node
//
// The global limiter as server/routes.ts mounts it: express-rate-limit with
// live settings, then the RateLimit-* headers.
import type { AddressInfo } from "node:net";
import type { Server } from "node:http";
import express from "express";
import { rateLimit } from "express-rate-limit";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { dynamicRateLimitOptions, rateLimitHeaders, type DynamicRateLimitSettings } from "../rate-limiter";

let settings: DynamicRateLimitSettings;
let server: Server;
let base: string;

beforeEach(async () => {
  settings = { enabled: true, max: 2, windowMs: 60_000 };
  const app = express();
  app.use(rateLimit(dynamicRateLimitOptions({
    getSettings: () => settings,
    keyFn: (req) => String(req.headers["x-session"] ?? "none"),
    appliesTo: (req) => req.path.startsWith("/api/"),
    label: "API request",
  })));
  app.use(rateLimitHeaders);
  app.use((_req, res) => { res.json({ ok: true }); });
  await new Promise<void>((resolve) => { server = app.listen(0, "127.0.0.1", () => resolve()); });
  base = `http://127.0.0.1:${(server.address() as AddressInfo).port}`;
});

afterEach(async () => {
  vi.restoreAllMocks();
  await new Promise((resolve) => server.close(resolve));
});

const hit = (session = "a", path = "/api/ping") => fetch(base + path, { headers: { "x-session": session } });

describe("global rate limiter", () => {
  it("counts each key on its own and answers 429 over the limit", async () => {
    expect((await hit()).status).toBe(200);
    expect((await hit()).status).toBe(200);
    const refused = await hit();
    expect(refused.status).toBe(429);
    const seconds = Number(refused.headers.get("retry-after"));
    expect(seconds).toBeGreaterThan(0);
    expect(seconds).toBeLessThanOrEqual(60);
    expect(await refused.json()).toEqual({
      message: `Too many API requests, please retry in ${seconds} seconds.`,
      code: "RATE_LIMITED",
    });
    expect((await hit("b")).status).toBe(200);
  });

  it("sends the RateLimit headers on allowed and refused requests", async () => {
    const first = await hit();
    expect(first.headers.get("ratelimit-limit")).toBe("2");
    expect(first.headers.get("ratelimit-remaining")).toBe("1");
    expect(Number(first.headers.get("ratelimit-reset"))).toBeGreaterThan(0);
    await hit();
    expect((await hit()).headers.get("ratelimit-remaining")).toBe("0");
  });

  it("applies a new limit and switching off at once", async () => {
    await hit();
    await hit();
    expect((await hit()).status).toBe(429);
    settings = { ...settings, max: 100 };
    expect((await hit()).status).toBe(200);
    settings = { ...settings, max: 1 };
    expect((await hit()).status).toBe(429);
    settings = { ...settings, enabled: false };
    const off = await hit();
    expect(off.status).toBe(200);
    expect(off.headers.get("ratelimit-limit")).toBeNull();
  });

  it("uses a new window length from the next window", async () => {
    const start = Date.now();
    const clock = vi.spyOn(Date, "now").mockReturnValue(start);
    await hit();
    settings = { ...settings, windowMs: 600_000 };
    expect((await hit()).headers.get("ratelimit-reset")).toBe("60");
    expect((await hit()).status).toBe(429);
    clock.mockReturnValue(start + 60_000);
    const next = await hit();
    expect(next.status).toBe(200);
    expect(next.headers.get("ratelimit-reset")).toBe("600");
  });

  it("leaves other paths alone", async () => {
    for (let i = 0; i < 4; i += 1) expect((await hit("a", "/dashboard")).status).toBe(200);
    expect((await hit()).headers.get("ratelimit-remaining")).toBe("1");
  });
});
