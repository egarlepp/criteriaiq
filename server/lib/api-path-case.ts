// Refuses /API/..., /Api/... and so on. Express matches routes without regard
// to letter case, but the rate limiter, the CSRF check and the session guards
// recognize an API request by its path starting with "/api/". Without this,
// a differently cased path would reach the route and skip all of them.
//
// Mounted first in registerRoutes, ahead of those checks.

import type { NextFunction, Request, Response } from "express";

const ANY_CASE_API = /^\/api(?=\/|$)/i;

/** Express middleware: 404 for an API path whose prefix isn't lowercase. */
export function requireLowercaseApiPrefix(req: Request, res: Response, next: NextFunction): void {
  if (ANY_CASE_API.test(req.path) && !req.path.startsWith("/api")) {
    res.status(404).json({ message: "Not found" });
    return;
  }
  next();
}
