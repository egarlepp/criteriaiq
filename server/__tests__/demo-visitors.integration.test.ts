// @vitest-environment node
//
// Demo visitors end to end: a personal access link and a signed reviewer pass
// each open the Demo Admin through the real auth stack (setupSimpleAuth),
// and the Demo Mode routes an Admin manages them with.
import { afterAll, beforeAll, describe, expect, it, vi } from "vitest";
import crypto from "node:crypto";
import express, { type Express, type Request } from "express";
import type { Server } from "node:http";
import { eq, inArray, like } from "drizzle-orm";
import { db, dbReady } from "../db";
import { auditLogins, demoVisitors, systemSettings, users } from "@shared/schema";
import { VISITOR_SESSION_MAX_MS, type DemoVisitorView } from "@shared/demo-visitors";
import { setupSimpleAuth } from "../auth/simpleAuth";
import { createDemoLogin, findDemoLogin, setDemoLoginEnabled } from "../lib/demo-logins";
import { VISITOR_LINKS_KEY } from "../lib/demo-visitors";
import { DEMO_APP_WIDE_KEY } from "../lib/demo-mode";
import { REVIEWER_ACCESS_KEY, signOutReviewersIfNotOffered } from "../lib/reviewer-pass";
import { registerDemoRoutes } from "../routes/demo-routes";
import { acquireDemoTestLock, releaseDemoTestLock } from "./_demo-test-lock";

// Longer than a visit, so it is the visitor's own limit that ends the session.
vi.hoisted(() => {
  process.env.SESSION_TTL_HOURS = "24";
  process.env.DEMO_REVIEWER_ACCESS = "on";
});

const SHOULD_RUN = Boolean(process.env.DATABASE_URL) && dbReady;
const TAG = `dv-${Date.now()}`;

const website = crypto.generateKeyPairSync("ed25519");
const publicPem = website.publicKey.export({ type: "spki", format: "pem" }).toString();
const seconds = () => Math.floor(Date.now() / 1000);

function pass(claims: Record<string, unknown> = {}, key = website.privateKey): string {
  const part = (value: unknown) => Buffer.from(JSON.stringify(value)).toString("base64url");
  const body = `${part({ alg: "EdDSA", typ: "JWT" })}.${part({
    aud: "criteriaiq",
    sub: `${TAG}-reviewer`,
    name: `${TAG} Robin`,
    iat: seconds(),
    exp: seconds() + 60,
    jti: crypto.randomUUID(),
    access_ends: seconds() + 30 * 86400,
    ...claims,
  })}`;
  return `${body}.${crypto.sign(null, Buffer.from(body), key).toString("base64url")}`;
}

describe.skipIf(!SHOULD_RUN)("demo visitors (HTTP integration)", () => {
  let server: Server;
  let base: string;
  let adminId: string;
  let madeLogin = false;
  let nodeEnv: string | undefined;

  const call = async (method: string, path: string, opts: { cookie?: string; body?: unknown; admin?: boolean } = {}) => {
    const res = await fetch(base + path, {
      method,
      headers: {
        "content-type": "application/json",
        ...(opts.cookie ? { cookie: opts.cookie } : {}),
        ...(opts.admin ? { "x-test-admin": "1" } : {}),
      },
      body: opts.body === undefined ? undefined : JSON.stringify(opts.body),
    });
    const text = await res.text();
    const cookie = (res.headers.get("set-cookie") ?? "").split(";")[0];
    return { status: res.status, cookie, json: text ? JSON.parse(text) : null };
  };
  const enter = (kind: "link" | "pass", value: string, cookie?: string) =>
    call("POST", "/api/auth/demo-visit", { body: { kind, value }, cookie });
  const makeLink = async (name: string) =>
    (await call("POST", "/api/demo/visitors", { admin: true, body: { name: `${TAG} ${name}`, days: 7 } })).json as { id: number; token: string };
  const visitors = async () => (await call("GET", "/api/demo/visitors", { admin: true })).json as DemoVisitorView[];
  const setLinks = (enabled: boolean) => call("PUT", "/api/demo/visitor-links", { admin: true, body: { enabled } });
  const setReviewerAccess = (body: unknown) => call("PUT", "/api/demo/reviewer-access", { admin: true, body });

  beforeAll(async () => {
    await acquireDemoTestLock("demo-visitors.integration");
    const [admin] = await db.select({ id: users.id }).from(users).where(eq(users.role, "Admin")).limit(1);
    if (!admin) throw new Error("Integration test needs at least one Admin user row");
    adminId = admin.id;
    if (!(await findDemoLogin("admin"))) {
      await createDemoLogin("admin", adminId);
      madeLogin = true;
    }

    const app: Express = express();
    app.use(express.json());
    await setupSimpleAuth(app);
    // Admin calls carry a header; the visitor's own calls use the real cookie.
    app.use((req: Request, _res, next) => {
      if (req.headers["x-test-admin"]) {
        (req.session as unknown as { user: unknown }).user = { id: adminId, role: "Admin" };
      }
      next();
    });
    registerDemoRoutes(app);
    server = await new Promise<Server>((resolve) => {
      const s = app.listen(0, "127.0.0.1", () => resolve(s));
    });
    base = `http://127.0.0.1:${(server.address() as { port: number }).port}`;
    nodeEnv = process.env.NODE_ENV;
  }, 60_000);

  afterAll(async () => {
    process.env.NODE_ENV = nodeEnv;
    await new Promise<void>((resolve) => server.close(() => resolve()));
    await db.delete(demoVisitors).where(like(demoVisitors.name, `${TAG}%`));
    await db.delete(systemSettings).where(inArray(systemSettings.key, [REVIEWER_ACCESS_KEY, VISITOR_LINKS_KEY, DEMO_APP_WIDE_KEY]));
    if (madeLogin) {
      const login = await findDemoLogin("admin");
      if (login) {
        await db.delete(auditLogins).where(eq(auditLogins.userId, login.id));
        await db.delete(users).where(eq(users.id, login.id));
      }
    }
    releaseDemoTestLock();
  });

  it("has personal links off until an Admin turns them on", async () => {
    await db.delete(systemSettings).where(eq(systemSettings.key, VISITOR_LINKS_KEY));
    expect((await call("GET", "/api/demo/visitor-links", { admin: true })).json).toEqual({ enabled: false });
    const refused = await call("POST", "/api/demo/visitors", { admin: true, body: { name: `${TAG} Early`, days: 7 } });
    expect([refused.status, refused.json.errorCode]).toEqual([409, "visitor_links_off"]);
    expect((await setLinks(true)).json).toEqual({ enabled: true });
  });

  it("opens the Demo Admin with a link, under the person's name and with no MFA step", async () => {
    const link = await makeLink("Jamie");
    const session = await enter("link", link.token);
    expect(session.status).toBe(200);

    process.env.NODE_ENV = "production"; // where MFA is enforced
    const me = await call("GET", "/api/auth/user", { cookie: session.cookie });
    process.env.NODE_ENV = nodeEnv;
    expect(me.status).toBe(200);
    expect(me.json).toMatchObject({ email: "demo.admin@criteriaiq.invalid", demoVisitor: true });

    const rows = await db.select().from(auditLogins).where(like(auditLogins.userName, `${TAG} Jamie%`));
    expect(rows.map((r) => r.loginMethod)).toEqual(["demo-link"]);
    const row = (await visitors()).find((v) => v.id === link.id)!;
    expect(row).toMatchObject({ source: "link", status: "active", useCount: 1 });
    expect(JSON.stringify(row)).not.toContain(link.token);
  });

  it("keeps a visitor off MFA, the demo pages and real settings", async () => {
    const { cookie } = await enter("link", (await makeLink("Guard")).token);
    for (const [method, path] of [
      ["POST", "/api/mfa/totp/setup"],
      ["GET", "/api/demo/visitors"],
      ["PUT", "/api/demo/reviewer-access"],
      ["PUT", "/api/demo/visitor-links"],
    ]) {
      expect((await call(method, path, { cookie, ...(method === "GET" ? {} : { body: {} }) })).status, path).toBe(403);
    }
  });

  it("ends an open session and refuses the link once it is revoked", async () => {
    const link = await makeLink("Revoked");
    const { cookie } = await enter("link", link.token);
    expect((await call("POST", `/api/demo/visitors/${link.id}/revoke`, { admin: true })).status).toBe(200);
    expect((await call("GET", "/api/auth/user", { cookie })).status).toBe(401);
    expect((await enter("link", link.token)).json.errorCode).toBe("visitor_invalid");
    expect((await call("POST", `/api/demo/visitors/${link.id}/revoke`, { admin: true })).status).toBe(404);
  });

  it("refuses an expired link", async () => {
    const link = await makeLink("Expired");
    await db.update(demoVisitors).set({ expiresAt: new Date(Date.now() - 1000) }).where(eq(demoVisitors.id, link.id));
    expect((await enter("link", link.token)).status).toBe(401);
  });

  it("takes only an Ed25519 public key, and needs one to turn on", async () => {
    const privatePem = website.privateKey.export({ type: "pkcs8", format: "pem" }).toString();
    const rsaPem = crypto.generateKeyPairSync("rsa", { modulusLength: 2048 }).publicKey.export({ type: "spki", format: "pem" }).toString();
    expect((await setReviewerAccess({ enabled: true, publicKey: privatePem })).json.errorCode).toBe("reviewer_key_private");
    expect((await setReviewerAccess({ enabled: true, publicKey: rsaPem })).json.errorCode).toBe("reviewer_key_invalid");
    expect((await setReviewerAccess({ enabled: true, publicKey: "" })).json.errorCode).toBe("reviewer_key_required");
  });

  it("lets a reviewer in once per pass, keeps one row per person, and signs all out when turned off", async () => {
    expect((await enter("pass", pass())).status).toBe(401); // off
    expect((await setReviewerAccess({ enabled: true, publicKey: publicPem })).status).toBe(200);

    const first = pass();
    const session = await enter("pass", first);
    expect(session.status).toBe(200);
    expect((await enter("pass", first)).status).toBe(401);
    expect((await enter("pass", pass({ name: `${TAG} Robin R` }))).status).toBe(200);
    const mine = (await visitors()).filter((v) => v.source === "website" && v.name.startsWith(TAG));
    expect(mine).toHaveLength(1);
    expect(mine[0]).toMatchObject({ name: `${TAG} Robin R`, useCount: 2, status: "active" });

    await setReviewerAccess({ enabled: false, publicKey: publicPem });
    expect((await call("GET", "/api/auth/user", { cookie: session.cookie })).status).toBe(401);
    expect((await enter("pass", pass())).status).toBe(401);
  });

  it("refuses a pass for another app, from another key, too long, or past its access", async () => {
    await setReviewerAccess({ enabled: true, publicKey: publicPem });
    const other = crypto.generateKeyPairSync("ed25519").privateKey;
    const refused = [
      pass({ aud: "impactiq" }),
      pass({}, other),
      pass({ exp: seconds() + 600 }),
      pass({ iat: seconds() - 200, exp: seconds() - 100 }),
      pass({ access_ends: seconds() - 1 }),
    ];
    for (const value of refused) expect((await enter("pass", value)).status).toBe(401);
  });

  it("ends the session at 8 hours, or when the person's access ends", async () => {
    await setReviewerAccess({ enabled: true, publicKey: publicPem });
    const { cookie } = await enter("pass", pass({ sub: `${TAG}-cap`, name: `${TAG} Cap` }));
    const realNow = Date.now;
    try {
      Date.now = () => realNow() + VISITOR_SESSION_MAX_MS + 1000;
      const late = await call("GET", "/api/auth/user", { cookie });
      expect([late.status, late.json.code]).toEqual([401, "DEMO_VISIT_ENDED"]);
    } finally {
      Date.now = realNow;
    }
    const brief = await enter("pass", pass({ sub: `${TAG}-brief`, name: `${TAG} Brief`, access_ends: seconds() + 60 }));
    try {
      Date.now = () => realNow() + 61_000;
      expect((await call("GET", "/api/auth/user", { cookie: brief.cookie })).json.code).toBe("DEMO_VISIT_ENDED");
    } finally {
      Date.now = realNow;
    }
  });

  it("turning links off signs link visitors out, keeps reviewers in, and the link works again once on", async () => {
    await setReviewerAccess({ enabled: true, publicKey: publicPem });
    const link = await makeLink("Switch");
    const visitor = await enter("link", link.token);
    const reviewer = await enter("pass", pass({ sub: `${TAG}-stay`, name: `${TAG} Stay` }));
    await setLinks(false);
    expect((await call("GET", "/api/auth/user", { cookie: visitor.cookie })).status).toBe(401);
    expect((await call("GET", "/api/auth/user", { cookie: reviewer.cookie })).status).toBe(200);
    expect((await enter("link", link.token)).json.errorCode).toBe("visitor_links_off");
    await setLinks(true);
    expect((await enter("link", link.token)).status).toBe(200);
  });

  it("turning app-wide demo mode off closes both ways in and signs every visitor out", async () => {
    await setReviewerAccess({ enabled: true, publicKey: publicPem });
    const link = await makeLink("Closed");
    const open = [await enter("link", link.token), await enter("pass", pass({ sub: `${TAG}-closed`, name: `${TAG} Closed` }))];
    expect(open.map((s) => s.status)).toEqual([200, 200]);
    await call("POST", "/api/demo/app-wide", { admin: true, body: { enabled: false } });
    for (const { cookie } of open) expect((await call("GET", "/api/auth/user", { cookie })).status).toBe(401);
    expect((await enter("link", link.token)).status).toBe(409);
    expect((await enter("pass", pass())).status).toBe(401);
    expect((await call("GET", "/api/demo/visitor-links", { admin: true })).json).toEqual({ enabled: false });
    const reviewers = (await call("GET", "/api/demo/reviewer-access", { admin: true })).json;
    expect(reviewers).toMatchObject({ enabled: false, publicKey: publicPem.trim() });
    await setLinks(true);
  });

  it("hides reviewer access and refuses passes where the server doesn't offer it", async () => {
    await setReviewerAccess({ enabled: true, publicKey: publicPem });
    const { cookie } = await enter("pass", pass({ sub: `${TAG}-hidden`, name: `${TAG} Hidden` }));
    process.env.DEMO_REVIEWER_ACCESS = "";
    try {
      expect((await call("GET", "/api/demo/reviewer-access", { admin: true })).json).toBeNull();
      expect((await setReviewerAccess({ enabled: true, publicKey: publicPem })).status).toBe(404);
      expect((await visitors()).some((v) => v.source === "website")).toBe(false);
      expect((await enter("pass", pass())).status).toBe(401);
      await signOutReviewersIfNotOffered();
      expect((await call("GET", "/api/auth/user", { cookie })).status).toBe(401);
    } finally {
      process.env.DEMO_REVIEWER_ACCESS = "on";
    }
  });

  it("lets nobody in while the Demo Admin is disabled", async () => {
    const link = await makeLink("Disabled");
    await setDemoLoginEnabled("admin", false, adminId);
    try {
      expect((await enter("link", link.token)).json.errorCode).toBe("visitor_no_login");
      expect((await call("POST", "/api/demo/visitors", { admin: true, body: { name: `${TAG} X`, days: 7 } })).status).toBe(409);
    } finally {
      await setDemoLoginEnabled("admin", true, adminId);
    }
  });

  it("stops an address after 20 failed tries, and answers 429", async () => {
    const statuses: number[] = [];
    for (let i = 0; i < 21; i++) statuses.push((await enter("link", crypto.randomBytes(32).toString("base64url"))).status);
    expect(statuses[0]).toBe(401);
    expect(statuses[20]).toBe(429);
    expect((await enter("link", "x".repeat(43))).json.errorCode).toBe("visitor_rate_limited");
  });
});
