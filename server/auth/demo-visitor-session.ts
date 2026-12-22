// Demo visitor sessions: the sign-in for a personal access link or a reviewer
// pass, and the check that ends such a session on time.
//
// The session is the Demo Admin's, plus `demoVisitor`: who it really is and
// when it ends. Login History names the person, not the shared account. There
// is no MFA step (server/auth/mfa-enforcement.ts): the link or the pass is the
// way in, and the demo sandbox (server/lib/demo-login-guard.ts) keeps a
// visitor off the account's MFA. See docs/admin/demo-mode.md "Personal access".

import type { Express, NextFunction, Request, Response } from "express";
import { rateLimit } from "express-rate-limit";
import { z } from "zod";
import { VISITOR_ENTRY_KINDS, VISITOR_SESSION_MAX_MS } from "@shared/demo-visitors";
import { toSafeUser } from "../lib/safe-user";
import { storage } from "../storage";
import { SESSION_COOKIE_NAME, recordFailedLogin, recordSuccessfulLogin } from "./simpleAuth";

export interface DemoVisitorSession {
  /** demo_visitors.id */
  id: number;
  name: string;
  /** Epoch ms of the sign-in. */
  startedAt: number;
  /** Epoch ms the session ends at, however active it is. */
  endsAt: number;
}

// Failed tries only, so people behind one office address don't lock each other
// out. A known library rather than server/lib/rate-limiter.ts or the login
// limiter: code scanning recognizes it on a sign-in route.
const failedTriesLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 20,
  skipSuccessfulRequests: true,
  standardHeaders: true,
  legacyHeaders: false,
  message: { message: "Too many attempts. Please try again later.", errorCode: "visitor_rate_limited" },
});

/** Ends a visitor's session once its time is up or an Admin signed them out. */
export async function demoVisitorSessionMiddleware(req: Request, res: Response, next: NextFunction): Promise<void> {
  const visitor = req.session?.demoVisitor;
  if (!visitor || !req.path.startsWith("/api/")) return next();
  try {
    const { visitorSessionOpen } = await import("../lib/demo-visitors");
    if (Date.now() < visitor.endsAt && (await visitorSessionOpen(visitor.id, visitor.startedAt))) return next();
  } catch (error) {
    return next(error);
  }
  req.session.destroy((err) => {
    if (err) console.error("[demo-visitor] session.destroy error:", err);
    res.clearCookie(SESSION_COOKIE_NAME);
    res.status(401).json({ message: "Your demo session has ended.", code: "DEMO_VISIT_ENDED" });
  });
}

const entrySchema = z.object({ kind: z.enum(VISITOR_ENTRY_KINDS), value: z.string().min(20).max(4000) });

/** POST /api/auth/demo-visit: { kind: "link" | "pass", value }. */
export function registerDemoVisitorSignIn(app: Express): void {
  app.post("/api/auth/demo-visit", failedTriesLimiter, async (req: Request, res: Response) => {
    // Taken before the link or pass is checked, so an Admin who signs the
    // person out while this runs still ends the session it opens.
    const now = new Date();
    // Loaded on use, as the other demo code in the auth stack is: they open the database.
    const { DemoVisitorError, redeemVisitorLink } = await import("../lib/demo-visitors");
    const { redeemReviewerPass } = await import("../lib/reviewer-pass");
    const { DEMO_LOGIN_SPECS } = await import("../lib/demo-logins");
    let method = "demo-link";
    try {
      const entry = entrySchema.safeParse(req.body);
      if (!entry.success) throw new DemoVisitorError("visitor_invalid", 401, "This link isn't valid.");
      const { kind, value } = entry.data;
      if (kind === "pass") method = "demo-pass";
      const admitted = kind === "link" ? await redeemVisitorLink(value, now) : await redeemReviewerPass(value, now);
      const user = await storage.getUser(admitted.userId);
      if (!user) throw new DemoVisitorError("visitor_no_login", 409, "The Demo Admin login doesn't exist.");

      // A fresh session id, so nobody can plant one beforehand.
      await new Promise<void>((resolve, reject) => req.session.regenerate((err) => (err ? reject(err) : resolve())));
      const startedAt = now.getTime();
      req.session.demoVisitor = {
        id: admitted.visitorId,
        name: admitted.name,
        startedAt,
        endsAt: Math.min(startedAt + VISITOR_SESSION_MAX_MS, admitted.accessEndsAt.getTime()),
      };
      await recordSuccessfulLogin(req, user, method, admitted.name);
      (req.session as unknown as { user: unknown }).user = toSafeUser(user);
      await new Promise<void>((resolve, reject) => req.session.save((err) => (err ? reject(err) : resolve())));
      return res.json({ ok: true });
    } catch (error) {
      if (error instanceof DemoVisitorError) {
        // Every refusal, not only a bad link: Login History then says why a
        // visitor couldn't get in (no Demo Admin login, links turned off).
        await recordFailedLogin(req, { email: DEMO_LOGIN_SPECS.admin.email }, method, error.message);
        return res.status(error.status).json({ message: error.message, errorCode: error.code });
      }
      console.error("[demo-visitor] sign-in failed:", error);
      return res.status(500).json({ message: "Sign-in failed", errorCode: "visitor_failed" });
    }
  });
}
