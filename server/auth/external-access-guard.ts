// Approved routes for outside users (Customer, Partner, Guest). An API route
// that isn't listed in EXTERNAL_ROUTES is closed to them, so a new route is
// staff-only until someone adds it here. The list says which routes they may
// call; each route still checks which records and fields they get.
//
// Adding a route: if the Account Portal, the project page, My Settings or
// sign-in calls it for outside users, list it below exactly as it is
// registered. Otherwise add it to __tests__/staff-only-routes.txt.
// server/__tests__/external-access-db.test.ts fails until it is in one of them.
//
// Mode, from EXTERNAL_ACCESS_GUARD:
//   "log" (default)  lets the request through and records it once a day per
//                    role and route in Admin › Error Log.
//   "enforce"        answers 403 with code EXTERNAL_ROUTE_NOT_APPROVED.
//
// Mounted in setupSimpleAuth after the View As and demo login guards, ahead of
// every route. View As is covered too: the session's user is then the person
// viewed, so an Admin gets the same answers that person would.
// See docs/features/outside-user-access.md.

import crypto from "node:crypto";
import type { NextFunction, Request, Response } from "express";
import { trimTrailingChar } from "@shared/trim-edge";
import { isExternalRole } from "../lib/internal-access";

/** `code` of the 403 answer. */
export const EXTERNAL_ROUTE_BLOCKED_CODE = "EXTERNAL_ROUTE_NOT_APPROVED";

/** "METHOD /path" as registered in Express. HEAD follows GET. */
export const EXTERNAL_ROUTES: readonly string[] = [
  // Signing in and out. A session can already exist when these are called.
  "GET /api/auth/user",
  "GET /api/auth/sso/azure/callback",
  "GET /api/auth/sso/azure/login",
  "GET /api/auth/sso/callback",
  "GET /api/auth/sso/login",
  "GET /api/auth/sso/status",
  "GET /api/public/products",
  "GET /api/setup/status",
  "POST /api/auth/demo-visit",
  "POST /api/auth/request-password-reset",
  "POST /api/auth/reset-password",
  "POST /api/auth/sso/link-confirm",
  "POST /api/auth/sso/logout",
  "POST /api/auth/sso/mfa-pending",
  "POST /api/login",
  "POST /api/logout",
  "POST /api/mfa/challenge",
  "POST /api/register",
  "POST /api/validate-access-code",
  "POST /api/webauthn/authenticate/begin",
  "POST /api/webauthn/authenticate/cancel",

  // View As: the Admin behind the session ends or switches it.
  "GET /api/view-as/options",
  "DELETE /api/view-as",
  "POST /api/view-as",

  // Every page: branding, banners, menu and usage tracking.
  "GET /api/branding/display",
  "GET /api/branding/public",
  "GET /api/branding/sidebar-logo-url",
  "GET /api/crm/me",
  "GET /api/crm/provider",
  "GET /api/demo/status",
  "GET /api/email-configuration/outlook-status",
  "GET /api/files/*key",
  "GET /api/maintenance",
  "GET /api/notifications",
  "GET /api/outlook/me",
  "GET /api/themes/active",
  "GET /api/user-permissions",
  "GET /api/user-permissions/:userId",
  "GET /api/user/flight-deck-data",
  "GET /api/validation-record/label",
  "GET /api/version",
  "POST /api/error-logs",
  "POST /api/notifications/:id/read",
  "POST /api/notifications/read-all",
  "POST /api/page-views",
  "PUT /api/user/flight-deck-preference",

  // My Settings: the person's own profile, calendar and sign-in security.
  "GET /api/holiday-calendars/default-dates",
  "GET /api/holiday-calendars/me",
  "GET /api/me/security",
  "GET /api/me/stats",
  "GET /api/mfa/status/:userId",
  "GET /api/users/me",
  "GET /api/users/me/aligned-customers",
  "GET /api/users/me/email-preferences",
  "GET /api/users/me/notification-preferences",
  "GET /api/users/me/sessions",
  "GET /api/webauthn/credentials/:userId",
  "GET /api/work-schedule/me",
  "DELETE /api/webauthn/credentials/:credentialId",
  "DELETE /api/work-schedule/me",
  "DELETE /api/work-schedule/me/time-off/:id",
  "POST /api/mfa/disable",
  "POST /api/mfa/recovery/regenerate",
  "POST /api/mfa/totp/setup",
  "POST /api/mfa/totp/verify",
  "POST /api/users/me/password",
  "POST /api/users/me/sessions/revoke",
  "POST /api/webauthn/register/begin",
  "POST /api/webauthn/register/cancel",
  "POST /api/webauthn/register/finish",
  "POST /api/work-schedule/me/time-off",
  "PUT /api/users/me",
  "PUT /api/users/me/email-preferences",
  "PUT /api/users/me/notification-preferences",
  "PUT /api/work-schedule/me",

  // Account Portal: accounts, projects, resources, messages and requests.
  "GET /api/code-scripts",
  "GET /api/compliance",
  "GET /api/compliance-regulations",
  "GET /api/criteria/counts",
  "GET /api/customer-actions",
  "GET /api/customer-status-configs",
  "GET /api/customers",
  "GET /api/customers/:customerId/documents",
  "GET /api/customers/:id",
  "GET /api/customers/accessible",
  "GET /api/documents",
  "GET /api/documents/:id/download",
  "GET /api/evaluation-requests",
  "GET /api/evaluation-requests/:id",
  "GET /api/evaluation-requests/count",
  "GET /api/industries",
  "GET /api/links",
  "GET /api/portal-resources/cards",
  "GET /api/products",
  "GET /api/project-messages",
  "GET /api/project-messages/unread",
  "GET /api/projects",
  "GET /api/users",
  "DELETE /api/documents/:id",
  "DELETE /api/evaluation-requests/:id",
  "PATCH /api/evaluation-requests/:id",
  "POST /api/customers/:customerId/documents",
  "POST /api/evaluation-requests",
  "POST /api/support-requests",
  "POST /api/support-requests/upload",

  // Project page.
  "GET /api/customer-access/:pocId",
  "GET /api/journey-stages",
  "GET /api/projects/:id",
  "GET /api/projects/:id/gaps",
  "GET /api/projects/:projectId/criteria-agreement",
  "GET /api/projects/:projectId/customer-actions",
  "GET /api/projects/:projectId/journey",
  "GET /api/projects/:projectId/messages",
  "DELETE /api/projects/:projectId/messages/:messageId",
  "PATCH /api/projects/:id",
  "POST /api/projects/:id/customer-artifacts",
  "POST /api/projects/:projectId/criteria-agreement/agree",
  "POST /api/projects/:projectId/customer-actions/:taskId/status",
  "POST /api/projects/:projectId/messages",
  "POST /api/projects/:projectId/messages/read",

  // Project page: Mutual Action Plan. Changes need Edit access to the project.
  "GET /api/map/templates",
  "GET /api/map/templates/:id",
  "GET /api/map/templates/:id/content",
  "GET /api/projects/:projectId/activities",
  "GET /api/projects/:projectId/map",
  "GET /api/projects/:projectId/map/analytics",
  "GET /api/projects/:projectId/map/assignments",
  "DELETE /api/map/phases/:id",
  "DELETE /api/map/steps/:id",
  "DELETE /api/map/tasks/:id",
  "POST /api/projects/:projectId/map/from-template",
  "POST /api/projects/:projectId/map/items",
  "POST /api/projects/:projectId/map/quick",
  "PUT /api/map/phases/:id",
  "PUT /api/map/steps/:id",
  "PUT /api/map/tasks/:id",
  "PUT /api/projects/:projectId/map/name",

  // Project page: Assumptions & Dependencies. Changes and the library need a
  // Role Management grant, which each route checks.
  "GET /api/assumption-categories",
  "GET /api/assumptions",
  "GET /api/dependencies",
  "GET /api/dependency-categories",
  "GET /api/project-assumptions",
  "GET /api/project-dependencies",
  "DELETE /api/project-assumptions/:id",
  "DELETE /api/project-dependencies/:id",
  "PATCH /api/project-assumptions/:id",
  "PATCH /api/project-dependencies/:id",
  "POST /api/project-assumptions",
  "POST /api/project-dependencies",
];

/**
 * Parameters that hold text. Every other one is a record number, so an
 * approved "/api/projects/:id" doesn't also open "/api/projects/<word>".
 */
const TEXT_PARAMS: ReadonlySet<string> = new Set(["userId", "credentialId"]);

function segmentPattern(segment: string): string {
  if (segment.startsWith("*")) return ".+";
  if (segment.startsWith(":")) return TEXT_PARAMS.has(segment.slice(1)) ? "[^/]+" : "\\d+";
  return segment.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}

function compileRoute(route: string): { method: string; pattern: RegExp } {
  const [method = "", path = ""] = route.split(" ");
  // Express matches routes in any letter case.
  return { method, pattern: new RegExp(`^${path.split("/").map(segmentPattern).join("/")}$`, "i") };
}

const COMPILED = EXTERNAL_ROUTES.map(compileRoute);

/** Pure: whether outside users may call this route. */
export function isApprovedForExternalUsers(method: string, path: string): boolean {
  const verb = method.toUpperCase();
  if (verb === "OPTIONS") return true;
  const wanted = verb === "HEAD" ? "GET" : verb;
  const trimmed = trimTrailingChar(path, "/");
  return COMPILED.some((route) => route.method === wanted && route.pattern.test(trimmed));
}

export type ExternalAccessMode = "log" | "enforce";

export function externalAccessMode(value = process.env.EXTERNAL_ACCESS_GUARD): ExternalAccessMode {
  return value?.trim().toLowerCase() === "enforce" ? "enforce" : "log";
}

/** The path without anything that identifies a record: only plain words stay. */
export function routeShape(path: string): string {
  return path
    .slice(0, 300)
    .split("/")
    .map((segment) => (segment === "" || /^[a-z]+\d?[a-z-]*$/i.test(segment) ? segment.toLowerCase() : ":id"))
    .join("/");
}

const DAY_MS = 24 * 60 * 60 * 1000;
/** Callers choose the path, so a day never stores more rows than this. */
const MAX_RECORDS_PER_DAY = 200;
let recordedDay = 0;
const recorded = new Set<string>();

/** True the first time today that this role and route come up. */
export function shouldRecord(key: string, now = Date.now()): boolean {
  const day = Math.floor(now / DAY_MS);
  if (day !== recordedDay) {
    recordedDay = day;
    recorded.clear();
  }
  if (recorded.has(key) || recorded.size >= MAX_RECORDS_PER_DAY) return false;
  recorded.add(key);
  return true;
}

async function recordUnapproved(role: string, method: string, path: string, mode: ExternalAccessMode): Promise<void> {
  const route = `${method.toUpperCase()} ${routeShape(path)}`;
  if (!shouldRecord(`${role} ${route}`)) return;
  const outcome = mode === "enforce" ? "refused" : "allowed for now";
  const message = `${role}: ${route} is not an approved route for outside users (${outcome})`;
  console.warn(`[external-access] ${message}`);
  try {
    // Loaded here, not at the top: every request passes this guard, and only
    // an unapproved one needs the database.
    const [{ storage }, { getVersionInfo }] = await Promise.all([import("../storage"), import("../lib/version-info")]);
    await storage.recordExternalAccessNotice({
      message,
      route,
      errorHash: crypto.createHash("sha256").update(`external-access\n${role}\n${route}`).digest("hex"),
      httpStatus: mode === "enforce" ? 403 : null,
      appVersion: getVersionInfo().version,
    });
  } catch (error) {
    console.error("[external-access] could not save the notice:", error);
  }
}

/** Express middleware, mounted ahead of every route. */
export function externalAccessGuard(req: Request, res: Response, next: NextFunction): void {
  const role = (req as Request & { session?: { user?: { role?: string | null } } }).session?.user?.role;
  if (!role || !isExternalRole(role)) return next();
  if (!/^\/api(\/|$)/i.test(req.path) || isApprovedForExternalUsers(req.method, req.path)) return next();

  const mode = externalAccessMode();
  // Not awaited: saving the notice must not delay or fail the request.
  void recordUnapproved(role, req.method, req.path, mode);
  if (mode === "log") return next();
  res.status(403).json({ message: "Your role doesn't have access to this", code: EXTERNAL_ROUTE_BLOCKED_CODE });
}
