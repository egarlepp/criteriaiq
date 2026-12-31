/**
 * Task #723 — Admin-gated Demo Mode endpoints.
 *
 * Mounted from `registerRoutes()` after `setupSimpleAuth()` so
 * `req.session.user` is populated. Every endpoint enforces
 * `req.session.user.role === "Admin"` (mirrors `requireAdmin` in
 * system-routes.ts) — non-admins receive 403 even if they discover the
 * URL. Each toggle/seed/wipe writes a `demo_mode_events` row, listed under
 * Recent activity on the Demo Mode page.
 *
 * /api/demo/status            GET   — { active, source, sessionFlag,
 *                                       userFlag, appWideFlag, excluded }
 * /api/demo/session/enter|exit POST — toggle session flag for caller.
 * /api/demo/users/:id/(enter|exit) POST — toggle per-user flag.
 * /api/demo/app-wide          POST  — { enabled } updates system_settings; off
 *                                       also closes visitor access.
 * /api/demo/seed              POST  — { customers?, projectsPerCustomer?,
 *                                       mapDepth?, includeAi? } returns counts;
 *                                       409 when demo data already exists.
 * /api/demo/reseed            POST  — { confirm: "RESEED DEMO DATA", ...seed
 *                                       options } wipes, then seeds afresh.
 * /api/demo/wipe              POST  — DELETEs is_demo=true rows; returns counts.
 * /api/demo/logins            GET   — the two demo logins with their passwords.
 * /api/demo/logins/:kind      POST  — create the Demo Admin or Demo Engineer.
 * /api/demo/logins/:kind/regenerate POST — new password, MFA cleared,
 *                                       sessions ended.
 * /api/demo/logins/:kind/(enable|disable) POST — turn sign-in on or off.
 * /api/demo/visitors          GET   — people with a personal link, and website
 *                                       reviewers.
 * /api/demo/visitors          POST  — { name, days } makes a link; the token
 *                                       is in this answer only.
 * /api/demo/visitors/:id/revoke POST — revoke a link, or sign a reviewer out.
 * /api/demo/visitor-links     GET|PUT — { enabled } for personal links.
 * /api/demo/reviewer-access   GET|PUT — { enabled, publicKey } for the website
 *                                       that signs reviewer passes; null where the
 *                                       server doesn't offer it.
 */
import { isUuid } from "@shared/ids";
import type { Express, Request, Response, NextFunction } from "express";
import { db } from "../db";
import {
  users,
  customers,
  projects,
  mapTemplates,
  tags,
} from "@shared/schema";
import { eq, sql } from "drizzle-orm";
import { z } from "zod";
import {
  getAppWideDemoEnabled,
  setAppWideDemoEnabled,
  getUserDemoForcedOn,
  setUserDemoForcedOn,
} from "../lib/demo-mode";
import { listDemoEvents, recordDemoEvent } from "../lib/demo-events";
import {
  createDemoLogin,
  demoLoginUserId,
  DemoLoginConflictError,
  listDemoLogins,
  regenerateDemoLogin,
  setDemoLoginEnabled,
} from "../lib/demo-logins";
import {
  createVisitorLink,
  DemoVisitorError,
  getVisitorLinkSettings,
  listDemoVisitors,
  revokeDemoVisitor,
  saveVisitorLinkSettings,
} from "../lib/demo-visitors";
import {
  closeVisitorAccess,
  getReviewerAccess,
  readPublicKey,
  reviewerAccessOffered,
  saveReviewerAccess,
} from "../lib/reviewer-pass";
import { isDemoLoginKind, type DemoLoginKind } from "@shared/demo-login";
import { demoDataExists, reseedDemoData, seedDemoData, wipeDemoData, type SeedOptions } from "../lib/demo-seeder";

function requireAdmin(req: Request, res: Response, next: NextFunction) {
  const session = (req as Request & { session?: { user?: { role?: string; id?: string; demoLogin?: string | null } } }).session;
  const user = session?.user;
  if (!user) {
    return res.status(401).json({ error: "Authentication required", errorCode: "unauthenticated" });
  }
  // A demo login signs in as an Admin but never runs Demo Mode.
  if (user.role !== "Admin" || user.demoLogin) {
    return res.status(403).json({ error: "Admin role required", errorCode: "forbidden" });
  }
  return next();
}

function seedOptionsFrom(body: unknown): SeedOptions {
  const b = (body ?? {}) as Record<string, unknown>;
  return {
    customers: Number(b.customers),
    projectsPerCustomer: Number(b.projectsPerCustomer),
    mapDepth: Number(b.mapDepth),
    includeAi: Boolean(b.includeAi),
  };
}

export function registerDemoRoutes(app: Express): void {
  /**
   * Surface the resolved demo state to the client. Used by both the
   * persistent banner and the Demo Mode page status card. The banner
   * polls every 30s so an app-wide flip propagates without a manual
   * refresh.
   */
  app.get("/api/demo/status", async (req: Request, res: Response) => {
    const session = (req as unknown as { session?: { demoMode?: boolean; user?: { id?: string; role?: string; demoLogin?: string | null } } }).session;
    const userId = session?.user?.id;
    const role = session?.user?.role ?? null;
    const demoLogin = session?.user?.demoLogin ?? null;
    const isAdmin = role === "Admin" && !demoLogin;

    let userFlag = false;
    let appWide = false;
    let forcedUsers: Array<{ id: string; email: string | null; firstName: string | null; lastName: string | null }> = [];
    try {
      const [u, a, fu] = await Promise.all([
        userId ? getUserDemoForcedOn(userId) : Promise.resolve(false),
        getAppWideDemoEnabled(),
        // The forced-user list is admin-only — non-admins still get
        // their own per-user flag in `userFlag` but must not learn
        // about other accounts.
        isAdmin
          ? db.select({
              id: users.id,
              email: users.email,
              firstName: users.firstName,
              lastName: users.lastName,
            }).from(users).where(eq(users.demoModeForcedOn, true))
          : Promise.resolve([] as typeof forcedUsers),
      ]);
      userFlag = u;
      appWide = a;
      forcedUsers = fu as typeof forcedUsers;
    } catch (err) {
      console.error("[demo-mode] status resolve error:", err);
    }

    const sessionFlag = Boolean(session?.demoMode);
    const sources: string[] = [];
    if (sessionFlag) sources.push("session");
    if (userFlag) sources.push("user");
    if (appWide) sources.push("app_wide");
    const active = sources.length > 0;
    const source = sources.length === 0 ? "none" : sources.join("+");

    // `excluded` is decided client-side per current route — see
    // client/src/lib/demoExcluded.ts. The /api/demo/status request
    // path is itself always excluded, so the server can't answer.
    res.json({
      active,
      source,
      sessionFlag,
      userFlag,
      appWideFlag: appWide,
      role,
      isAdmin,
      demoLogin,
      forcedUsers,
    });
  });

  app.post("/api/demo/session/enter", requireAdmin, async (req: Request, res: Response) => {
    const session = (req as unknown as { session: { demoMode?: boolean; user: { id: string } } }).session;
    session.demoMode = true;
    await recordDemoEvent(session.user.id, "demo_session_enter");
    res.json({ ok: true, sessionFlag: true });
  });

  app.post("/api/demo/session/exit", requireAdmin, async (req: Request, res: Response) => {
    const session = (req as unknown as { session: { demoMode?: boolean; user: { id: string } } }).session;
    session.demoMode = false;
    await recordDemoEvent(session.user.id, "demo_session_exit");
    res.json({ ok: true, sessionFlag: false });
  });

  app.post("/api/demo/users/:id/enter", requireAdmin, async (req: Request, res: Response) => {
    const targetId = String(req.params.id ?? "");
    const session = (req as unknown as { session: { user: { id: string } } }).session;
    await setUserDemoForcedOn(targetId, true);
    await recordDemoEvent(session.user.id, "demo_user_enter", { targetUserId: targetId });
    res.json({ ok: true, userId: targetId, demoModeForcedOn: true });
  });

  app.post("/api/demo/users/:id/exit", requireAdmin, async (req: Request, res: Response) => {
    const targetId = String(req.params.id ?? "");
    const session = (req as unknown as { session: { user: { id: string } } }).session;
    const [target] = await db.select({ demoLogin: users.demoLogin }).from(users).where(eq(users.id, targetId)).limit(1);
    if (target?.demoLogin) {
      return res.status(409).json({ error: "A demo login is always in Demo Mode.", errorCode: "demo_login_always_demo" });
    }
    await setUserDemoForcedOn(targetId, false);
    await recordDemoEvent(session.user.id, "demo_user_exit", { targetUserId: targetId });
    res.json({ ok: true, userId: targetId, demoModeForcedOn: false });
  });

  app.post("/api/demo/app-wide", requireAdmin, async (req: Request, res: Response) => {
    const enabled = Boolean(req.body?.enabled);
    const session = (req as unknown as { session: { user: { id: string } } }).session;
    await setAppWideDemoEnabled(enabled, session.user.id);
    await recordDemoEvent(session.user.id, enabled ? "demo_app_wide_enable" : "demo_app_wide_disable");
    if (!enabled) await closeVisitorAccess(session.user.id);
    res.json({ ok: true, appWideFlag: enabled });
  });

  /**
   * GET /api/demo/users — admin list of users with their demoModeForcedOn
   * flag, used by the per-user table on the Demo Mode page. Returns id,
   * name, email, role, isActive, demoModeForcedOn.
   */
  app.get("/api/demo/users", requireAdmin, async (_req: Request, res: Response) => {
    const rows = await db
      .select({
        id: users.id,
        email: users.email,
        firstName: users.firstName,
        lastName: users.lastName,
        role: users.role,
        isActive: users.isActive,
        demoModeForcedOn: users.demoModeForcedOn,
        demoLogin: users.demoLogin,
      })
      .from(users)
      .orderBy(users.email);
    res.json(rows);
  });

  app.post("/api/demo/seed", requireAdmin, async (req: Request, res: Response) => {
    const session = (req as unknown as { session: { user: { id: string } } }).session;
    try {
      if (await demoDataExists()) {
        return res.status(409).json({
          error: "Demo data already exists. Reseed to replace it with a fresh set.",
          errorCode: "demo_data_exists",
        });
      }
      const counts = await seedDemoData(seedOptionsFrom(req.body), session.user.id);
      await recordDemoEvent(session.user.id, "demo_seed", { counts: { ...counts } });
      res.json({ ok: true, counts });
    } catch (err: unknown) {
      console.error("[demo-mode] seed failed:", err);
      const message = err instanceof Error ? err.message : "Seed failed";
      res.status(500).json({ error: message });
    }
  });

  /**
   * POST /api/demo/reseed — wipe, then seed a fresh set with the given
   * options, in one call. Same typed-confirm guard as the wipe.
   */
  app.post("/api/demo/reseed", requireAdmin, async (req: Request, res: Response) => {
    const session = (req as unknown as { session: { user: { id: string } } }).session;
    if (String(req.body?.confirm ?? "") !== "RESEED DEMO DATA") {
      return res.status(400).json({
        error: 'Confirmation phrase missing. Send body { "confirm": "RESEED DEMO DATA", ...seed options }',
      });
    }
    try {
      const { wiped, seeded } = await reseedDemoData(seedOptionsFrom(req.body), session.user.id);
      await recordDemoEvent(session.user.id, "demo_reseed", { counts: { ...seeded }, wiped: { ...wiped } });
      res.json({ ok: true, counts: seeded, wiped });
    } catch (err: unknown) {
      console.error("[demo-mode] reseed failed:", err);
      const message = err instanceof Error ? err.message : "Reseed failed";
      res.status(500).json({ error: message });
    }
  });

  app.post("/api/demo/wipe", requireAdmin, async (req: Request, res: Response) => {
    const session = (req as unknown as { session: { user: { id: string } } }).session;
    const confirm = String(req.body?.confirm ?? "");
    if (confirm !== "WIPE DEMO DATA") {
      return res.status(400).json({
        error: 'Confirmation phrase missing. Send body { "confirm": "WIPE DEMO DATA" }',
      });
    }
    try {
      const counts = await wipeDemoData();
      await recordDemoEvent(session.user.id, "demo_wipe", { wiped: { ...counts } });
      res.json({ ok: true, counts });
    } catch (err: unknown) {
      console.error("[demo-mode] wipe failed:", err);
      const message = err instanceof Error ? err.message : "Wipe failed";
      res.status(500).json({ error: message });
    }
  });

  /**
   * GET /api/demo/counts — admin-only quick row counts of is_demo=true
   * for the headline tagged tables. Backs the Demo Mode page's
   * "no demo data — seed first" warning toast detection so it doesn't
   * have to scrape the audit log to figure out whether anything has
   * been seeded. Cheap (4 indexed COUNT(*) WHERE is_demo) so we don't
   * cache it server-side.
   */
  app.get("/api/demo/counts", requireAdmin, async (_req: Request, res: Response) => {
    try {
      const [c] = await db.select({ n: sql<number>`count(*)::int` }).from(customers).where(eq(customers.isDemo, true));
      const [p] = await db.select({ n: sql<number>`count(*)::int` }).from(projects).where(eq(projects.isDemo, true));
      const [m] = await db.select({ n: sql<number>`count(*)::int` }).from(mapTemplates).where(eq(mapTemplates.isDemo, true));
      const [t] = await db.select({ n: sql<number>`count(*)::int` }).from(tags).where(eq(tags.isDemo, true));
      const counts = {
        customers: Number(c?.n ?? 0),
        projects: Number(p?.n ?? 0),
        mapTemplates: Number(m?.n ?? 0),
        tags: Number(t?.n ?? 0),
      };
      const total = counts.customers + counts.projects + counts.mapTemplates + counts.tags;
      res.json({ counts, total, hasAny: total > 0 });
    } catch (err: unknown) {
      console.error("[demo-mode] counts failed:", err);
      res.status(500).json({ error: err instanceof Error ? err.message : "Counts failed" });
    }
  });

  /**
   * GET /api/demo/audit — the last 50 Demo Mode events (DemoEventView:
   * action, time, who did it and whom it was about by name, and the seed
   * or wipe counts). Backs the Recent Activity table on the Demo Mode page.
   */
  app.get("/api/demo/audit", requireAdmin, async (_req: Request, res: Response) => {
    try {
      res.json(await listDemoEvents(50));
    } catch (err: unknown) {
      console.error("[demo-mode] event list failed:", err);
      res.status(500).json({ error: err instanceof Error ? err.message : "Event list failed" });
    }
  });

  // ── Demo logins (server/lib/demo-logins.ts) ──────────────────────────────
  // Real Admins only (requireAdmin refuses a demo login). The list carries
  // the readable passwords, so it is never cached by the browser.

  function loginKind(req: Request, res: Response): DemoLoginKind | null {
    const kind = String(req.params.kind ?? "");
    if (isDemoLoginKind(kind)) return kind;
    res.status(404).json({ error: "Unknown demo login", errorCode: "demo_login_unknown" });
    return null;
  }

  function sendLoginError(res: Response, err: unknown, label: string) {
    if (err instanceof DemoLoginConflictError) {
      return res.status(409).json({ error: err.message, errorCode: "demo_login_conflict" });
    }
    console.error(`[demo-mode] demo login ${label} failed:`, err);
    return res.status(500).json({ error: err instanceof Error ? err.message : `Demo login ${label} failed` });
  }

  app.get("/api/demo/logins", requireAdmin, async (_req: Request, res: Response) => {
    try {
      res.setHeader("Cache-Control", "no-store");
      res.json(await listDemoLogins());
    } catch (err: unknown) {
      sendLoginError(res, err, "list");
    }
  });

  app.post("/api/demo/logins/:kind", requireAdmin, async (req: Request, res: Response) => {
    const kind = loginKind(req, res);
    if (!kind) return;
    const session = (req as unknown as { session: { user: { id: string } } }).session;
    try {
      await createDemoLogin(kind, session.user.id);
      await recordDemoEvent(session.user.id, "demo_login_create", { targetUserId: (await demoLoginUserId(kind)) ?? undefined });
      res.json({ ok: true });
    } catch (err: unknown) {
      sendLoginError(res, err, "create");
    }
  });

  app.post("/api/demo/logins/:kind/regenerate", requireAdmin, async (req: Request, res: Response) => {
    const kind = loginKind(req, res);
    if (!kind) return;
    const session = (req as unknown as { session: { user: { id: string } } }).session;
    try {
      await regenerateDemoLogin(kind, session.user.id);
      await recordDemoEvent(session.user.id, "demo_login_regenerate", { targetUserId: (await demoLoginUserId(kind)) ?? undefined });
      res.json({ ok: true });
    } catch (err: unknown) {
      sendLoginError(res, err, "regenerate");
    }
  });

  for (const action of ["enable", "disable"] as const) {
    app.post(`/api/demo/logins/:kind/${action}`, requireAdmin, async (req: Request, res: Response) => {
      const kind = loginKind(req, res);
      if (!kind) return;
      const session = (req as unknown as { session: { user: { id: string } } }).session;
      try {
        await setDemoLoginEnabled(kind, action === "enable", session.user.id);
        await recordDemoEvent(session.user.id, action === "enable" ? "demo_login_enable" : "demo_login_disable", {
          targetUserId: (await demoLoginUserId(kind)) ?? undefined,
        });
        res.json({ ok: true });
      } catch (err: unknown) {
        sendLoginError(res, err, action);
      }
    });
  }

  // ── Demo visitors (server/lib/demo-visitors.ts, reviewer-pass.ts) ────────
  // Real Admins only, like the demo logins.

  const actorId = (req: Request) => (req as unknown as { session: { user: { id: string } } }).session.user.id;

  function sendVisitorError(res: Response, err: unknown, label: string) {
    if (err instanceof DemoVisitorError) {
      return res.status(err.status).json({ error: err.message, message: err.message, errorCode: err.code });
    }
    console.error(`[demo-mode] ${label} failed:`, err);
    return res.status(500).json({ error: `${label} failed`, errorCode: "visitor_failed" });
  }

  app.get("/api/demo/visitors", requireAdmin, async (_req: Request, res: Response) => {
    try {
      res.setHeader("Cache-Control", "no-store");
      const visitors = await listDemoVisitors();
      res.json(reviewerAccessOffered() ? visitors : visitors.filter((v) => v.source === "link"));
    } catch (err: unknown) {
      sendVisitorError(res, err, "Visitor list");
    }
  });

  app.get("/api/demo/visitor-links", requireAdmin, async (_req: Request, res: Response) => {
    try {
      res.json(await getVisitorLinkSettings());
    } catch (err: unknown) {
      sendVisitorError(res, err, "Link settings read");
    }
  });

  app.put("/api/demo/visitor-links", requireAdmin, async (req: Request, res: Response) => {
    try {
      const body = z.object({ enabled: z.boolean() }).safeParse(req.body);
      if (!body.success) return res.status(400).json({ error: "enabled must be true or false", errorCode: "visitor_failed" });
      await saveVisitorLinkSettings(body.data, actorId(req));
      await recordDemoEvent(actorId(req), body.data.enabled ? "demo_visitor_links_on" : "demo_visitor_links_off");
      res.json(body.data);
    } catch (err: unknown) {
      sendVisitorError(res, err, "Link settings save");
    }
  });

  const linkSchema = z.object({ name: z.string(), days: z.number() });

  app.post("/api/demo/visitors", requireAdmin, async (req: Request, res: Response) => {
    try {
      const body = linkSchema.safeParse(req.body);
      if (!body.success) throw new DemoVisitorError("visitor_name_invalid", 400, "A name and a number of days are needed.");
      const link = await createVisitorLink({ ...body.data, actorId: actorId(req) });
      await recordDemoEvent(actorId(req), "demo_visitor_create", { visitorName: link.name });
      res.setHeader("Cache-Control", "no-store");
      res.status(201).json(link);
    } catch (err: unknown) {
      sendVisitorError(res, err, "Link create");
    }
  });

  app.post("/api/demo/visitors/:id/revoke", requireAdmin, async (req: Request, res: Response) => {
    try {
      const id = req.params.id as string;
      const revoked = isUuid(id) ? await revokeDemoVisitor(id) : null;
      if (!revoked) return res.status(404).json({ error: "Not found", errorCode: "visitor_not_found" });
      const action = revoked.source === "link" ? "demo_visitor_revoke" : "demo_visitor_sign_out";
      await recordDemoEvent(actorId(req), action, { visitorName: revoked.name });
      res.json({ ok: true });
    } catch (err: unknown) {
      sendVisitorError(res, err, "Revoke");
    }
  });

  app.get("/api/demo/reviewer-access", requireAdmin, async (_req: Request, res: Response) => {
    try {
      res.json(reviewerAccessOffered() ? await getReviewerAccess() : null);
    } catch (err: unknown) {
      sendVisitorError(res, err, "Reviewer access read");
    }
  });

  const reviewerAccessSchema = z.object({ enabled: z.boolean(), publicKey: z.string().max(2000).nullable() });

  app.put("/api/demo/reviewer-access", requireAdmin, async (req: Request, res: Response) => {
    if (!reviewerAccessOffered()) return res.status(404).json({ error: "Not found", errorCode: "visitor_failed" });
    const refuse = (errorCode: string) => res.status(400).json({ error: errorCode, errorCode });
    try {
      const body = reviewerAccessSchema.safeParse(req.body);
      if (!body.success) return refuse("reviewer_key_invalid");
      const pasted = body.data.publicKey?.trim() ?? "";
      let publicKey: string | null = null;
      if (pasted) {
        const read = readPublicKey(pasted);
        if (!read.ok) return refuse(read.code);
        publicKey = read.pem;
      }
      if (body.data.enabled && !publicKey) return refuse("reviewer_key_required");
      const next = { enabled: body.data.enabled, publicKey };
      await saveReviewerAccess(next, actorId(req));
      await recordDemoEvent(actorId(req), next.enabled ? "demo_reviewer_access_on" : "demo_reviewer_access_off");
      res.json(next);
    } catch (err: unknown) {
      sendVisitorError(res, err, "Reviewer access save");
    }
  });
}
