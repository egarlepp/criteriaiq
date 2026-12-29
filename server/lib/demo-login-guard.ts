// Demo login sandbox (Demo Mode, "Demo logins"). The two shared demo
// accounts (users.demo_login, server/lib/demo-logins.ts) are always in Demo
// Mode, so lists already show demo rows only. This guard closes the rest:
//
// - Pages with real records, and people, teams, roles and Demo Mode itself,
//   are refused outright (BLOCKED).
// - Changes are allowed only on demo data and the visitor's own sign-in and
//   page state (WRITABLE). Every other change is refused, so real settings
//   are read-only.
// - A record named by id in the path, query or body (a project, an account,
//   a library item, a MAP task...) must be a demo row. Fetches by id aren't
//   filtered by mode, so without this a demo login could open or change a
//   real project by guessing its id.
//
// Mounted in setupSimpleAuth right after the View As guard, ahead of every
// route. An upload form's fields aren't read yet at that point, so each upload
// route also mounts demoLoginUploadGuard right after multer. Refusals are 403 with code DEMO_LOGIN_READ_ONLY; a real record
// asked for by id is a 404, as if it didn't exist.
// See docs/admin/demo-mode.md "Demo logins".

import type { NextFunction, Request, Response } from "express";
import { sql } from "drizzle-orm";
import { DEMO_LOGIN_BLOCKED_CODE, isDemoLoginKind } from "@shared/demo-login";
import { trimTrailingChar } from "@shared/trim-edge";
import { discardQuarantinedUpload } from "./upload-config";

const READ_METHODS = new Set(["GET", "HEAD", "OPTIONS"]);

function under(path: string, prefix: string): boolean {
  return path === prefix || path.startsWith(`${prefix}/`);
}

/** Refused for every method: real records, people admin, secrets, connection settings, live CRM data. */
const BLOCKED: readonly string[] = [
  "/api/demo",
  "/api/audit",
  "/api/audit-logins",
  "/api/archive",
  "/api/archived",
  "/api/db-connections",
  "/api/setup",
  "/api/view-as",
  "/api/v1",
  "/api/pending-users",
  "/api/approve-user",
  "/api/reject-user",
  "/api/users/import",
  "/api/users/me/password",
  "/api/email-logs",
  "/api/customers/debug",
  "/api/system/secrets",
  "/api/system/env-status",
  "/api/admin/schema-migrations",
  "/api/admin/sso",
  "/api/admin/api-keys",
  // Connection settings name real accounts, tenants and hosts.
  "/api/admin/hubspot",
  "/api/admin/impactiq",
  "/api/admin/outlook-signin",
  "/api/admin/rate-limit",
  "/api/email-configuration",
  "/api/admin/backup",
  "/api/admin/runtime-info",
  "/api/admin/runtime-apply-database-url",
  "/api/admin/users",
  "/api/admin/access-codes",
  "/api/admin/page-usage",
  "/api/admin/storage",
  "/api/admin/audit-logins-cleanup",
  "/api/salesforce",
  "/api/crm/accounts",
  "/api/crm/opportunities",
  "/api/crm/projects",
  "/api/crm/validation-records",
  "/api/auth/salesforce",
  "/api/auth/microsoft",
];

/** Reads still allowed under a BLOCKED prefix. */
const READ_EXCEPTIONS: readonly string[] = ["/api/demo/status", "/api/email-configuration/outlook-status"];

/** Reads refused even though writes are allowed (the error log is real). */
const BLOCKED_READS: readonly string[] = ["/api/error-logs"];

/** Changes a demo login may make: its own sign-in and page state, and demo data. */
const WRITABLE: readonly string[] = [
  // Sign-in, MFA enrollment and the visitor's own page state.
  "/api/login",
  "/api/logout",
  "/api/mfa",
  "/api/webauthn",
  "/api/auth/sso/logout",
  "/api/page-views",
  "/api/error-logs",
  "/api/notifications",
  "/api/board-preferences",
  "/api/board-audit",
  "/api/user-report-favorites",
  "/api/user/flight-deck-preference",
  "/api/upload-images",
  // Demo data: every row these change carries is_demo, or hangs off a demo
  // project or account (checked by id below).
  "/api/projects",
  "/api/project-messages",
  "/api/customers",
  "/api/map",
  "/api/competitors",
  "/api/project-competitors",
  "/api/technology-spaces",
  "/api/email-automation/rules",
  "/api/email-automation/schedules",
  "/api/success-criteria",
  "/api/tags",
  "/api/email-templates",
  "/api/validation-criteria-templates",
  "/api/templates",
  "/api/support-requests",
  "/api/evaluation-requests",
  "/api/documents",
  "/api/links",
  "/api/code-scripts",
  "/api/components",
  "/api/value-mappings",
  "/api/products",
  "/api/criteria",
  "/api/outcomes",
  "/api/actions",
  "/api/project-outcomes",
  "/api/project-dependencies",
  "/api/project-assumptions",
  "/api/assumptions",
  "/api/dependencies",
  "/api/gaps",
  "/api/infrastructure-profiles",
  "/api/custom-reports",
  "/api/dashboard/layouts",
];

/**
 * Changes under a WRITABLE prefix that still reach real things: the CRM,
 * outbound email, AI spend, or app-wide system tags.
 */
const WRITE_EXCEPTIONS: readonly RegExp[] = [
  /^\/api\/customers\/crm-link/,
  /^\/api\/customers\/[^/]+\/crm-refresh/,
  /^\/api\/customers\/[^/]+\/approved-domains/,
  /\/send-test$/,
  /^\/api\/tags\/system(\/|$)/,
  /\/analyze-risk$/,
  /\/outcome-ai-draft$/,
  /^\/api\/email-automation\/schedules\/[^/]+\/trigger/,
];

/**
 * Changes a demo visitor may not make on top of the above: they came in with
 * a link or a pass, so the account's MFA belongs to whoever has its password,
 * and signing in as someone else starts with signing out.
 */
const VISITOR_BLOCKED_WRITES: readonly string[] = ["/api/login", "/api/mfa", "/api/webauthn"];

/** Fields of PUT /api/users/me a demo login may change. */
const OWN_PREFERENCE_KEYS: ReadonlySet<string> = new Set(["timezone", "preferredLocale", "theme", "sidebarCollapsed", "showFlightDeck"]);

/** A record a request names by id, and how to tell whether it is demo data. */
export interface DemoIdCheck {
  table: string;
  /** A number for data rows; a user id or a passkey's credential id (text) for "users" and "webauthn_credentials". */
  id: number | string;
  /** For "webauthn_credentials": the user the passkey must belong to. */
  ownerId?: string;
  /** Set when the row has no is_demo of its own: the parent it belongs to. */
  via?: { column: "project_id" | "customer_id"; table: "projects" | "customers" };
}

interface IdRoute {
  prefix: string;
  table: string;
  via?: DemoIdCheck["via"];
  /** For reads, the id in the path is the parent project's (GET /api/project-outcomes/:projectId). */
  readsByProject?: boolean;
}

const VIA_PROJECT = { column: "project_id", table: "projects" } as const;
const VIA_CUSTOMER = { column: "customer_id", table: "customers" } as const;

// Longest prefixes first, so map/tasks wins over a shorter match.
const ID_ROUTES: readonly IdRoute[] = [
  { prefix: "/api/project-outcomes/check-required", table: "projects" },
  { prefix: "/api/project-competitors/sync", table: "projects" },
  { prefix: "/api/email-automation/rules", table: "email_rules" },
  { prefix: "/api/email-automation/schedules", table: "email_schedules" },
  { prefix: "/api/customer-access", table: "projects" },
  { prefix: "/api/risk/predictions", table: "projects" },
  { prefix: "/api/dashboard/layouts", table: "dashboard_layouts" },
  { prefix: "/api/map/templates", table: "map_templates" },
  { prefix: "/api/map/tasks", table: "map_tasks" },
  { prefix: "/api/map/steps", table: "map_steps" },
  { prefix: "/api/map/phases", table: "map_phases" },
  { prefix: "/api/project-competitors", table: "project_competitors", via: VIA_PROJECT, readsByProject: true },
  { prefix: "/api/project-outcomes", table: "project_outcomes", via: VIA_PROJECT, readsByProject: true },
  { prefix: "/api/project-assumptions", table: "project_assumptions", via: VIA_PROJECT },
  { prefix: "/api/project-dependencies", table: "project_dependencies", via: VIA_PROJECT },
  { prefix: "/api/success-criteria", table: "success_criteria", via: VIA_PROJECT },
  { prefix: "/api/gaps", table: "project_gaps", via: VIA_PROJECT },
  { prefix: "/api/support-requests", table: "support_requests", via: VIA_CUSTOMER },
  { prefix: "/api/evaluation-requests", table: "evaluation_requests", via: VIA_CUSTOMER },
  { prefix: "/api/infrastructure-profiles", table: "infrastructure_profiles", via: VIA_CUSTOMER },
  { prefix: "/api/validation-criteria-templates", table: "validation_criteria_templates" },
  { prefix: "/api/technology-spaces", table: "technology_spaces" },
  { prefix: "/api/email-templates", table: "email_templates" },
  { prefix: "/api/value-mappings", table: "value_mappings" },
  { prefix: "/api/custom-reports", table: "custom_reports" },
  { prefix: "/api/code-scripts", table: "code_scripts" },
  { prefix: "/api/competitors", table: "competitors" },
  { prefix: "/api/components", table: "components" },
  { prefix: "/api/assumptions", table: "assumptions" },
  { prefix: "/api/dependencies", table: "dependencies" },
  { prefix: "/api/customers", table: "customers" },
  { prefix: "/api/documents", table: "documents" },
  { prefix: "/api/templates", table: "project_templates" },
  { prefix: "/api/products", table: "products" },
  { prefix: "/api/projects", table: "projects" },
  { prefix: "/api/criteria", table: "criteria_library" },
  { prefix: "/api/outcomes", table: "expected_outcomes" },
  { prefix: "/api/actions", table: "action_items" },
  { prefix: "/api/links", table: "links" },
  { prefix: "/api/tags", table: "tags" },
];

/** Every table name the guard may put in SQL. */
export const DEMO_GUARD_TABLES: ReadonlySet<string> = new Set([
  ...ID_ROUTES.map((r) => r.table),
  "projects",
  "customers",
]);

const PROJECT_KEYS = ["projectId", "pocId"] as const;
const CUSTOMER_KEYS = ["customerId", "accountId"] as const;

/** The same ids as lists: an array, a JSON array or comma-separated text. */
const PROJECT_LIST_KEYS = ["projectIds", "pocIds"] as const;
const CUSTOMER_LIST_KEYS = ["customerIds", "accountIds"] as const;

/** More ids than any page sends; a longer list is refused rather than looked up. */
const MAX_IDS_PER_REQUEST = 500;

/**
 * An id as the routes will read it. They use parseInt, Number or a Zod coerce,
 * which all accept more than plain digits, so a value that any of them turns
 * into an id but isn't written as one is "invalid" and the request is refused.
 * null: not an id at all ("me", "by-solution", empty).
 */
function readId(value: unknown): number | "invalid" | null {
  if (value === null || value === undefined || typeof value === "boolean") return null;
  const text = String(value);
  if (/^[1-9]\d*$/.test(text)) {
    const n = Number(text);
    return Number.isSafeInteger(n) ? n : "invalid";
  }
  return Number.parseInt(text, 10) > 0 || Number.parseInt(text) > 0 || Number(text) > 0 ? "invalid" : null;
}

/** Every id in a list, whether it came as an array, JSON text or "1,2". */
function readIdList(value: unknown): Array<number | "invalid" | null> {
  if (Array.isArray(value)) return value.flatMap(readIdList);
  if (typeof value !== "string") return [readId(value)];
  const text = value.trim();
  if (text.startsWith("[") || text.startsWith('"')) {
    try {
      return readIdList(JSON.parse(text));
    } catch {
      // Not JSON: read it as comma-separated text.
    }
  }
  return text.split(",").map((part) => readId(part.trim()));
}

/** One path segment as Express hands it to the route, or null when it can't be decoded. */
function decodeSegment(segment: string): string | null {
  try {
    return decodeURIComponent(segment);
  } catch {
    return null;
  }
}

/** Files a demo login may open: demo uploads, branding and its own documents. */
function fileKeyAllowed(key: string, userId: string): { ok: boolean; customerId?: number } {
  if (key.startsWith("demo/") || key.startsWith("system/branding/") || key.startsWith("system/email-assets/")) return { ok: true };
  if (key.startsWith("system/rich-text/")) return { ok: true };
  if (key.startsWith(`system/documents/${userId}/`)) return { ok: true };
  const account = /^accounts\/(\d+)\//.exec(key);
  if (account) return { ok: true, customerId: Number(account[1]) };
  return { ok: false };
}

export type DemoLoginDecision =
  | { allow: false; status: 403 | 404 }
  | { allow: true; checks: DemoIdCheck[] };

export interface DemoLoginRequest {
  method: string;
  path: string;
  userId: string;
  query?: Record<string, unknown>;
  body?: unknown;
  /** Signed in with a personal link or a reviewer pass. */
  visitor?: boolean;
}

/** Pure: what the guard does with one request from a demo login. */
export function decideDemoLoginRequest(req: DemoLoginRequest): DemoLoginDecision {
  const method = req.method.toUpperCase();
  const isRead = READ_METHODS.has(method);
  // Express matches routes in any letter case and decodes each parameter, so
  // rules compare the lowercase path and ids are read from decoded segments.
  // rawPath keeps the case, which user ids, passkey ids and file keys need.
  const rawPath = trimTrailingChar(req.path, "/") || "/";
  const path = rawPath.toLowerCase();
  if (!path.startsWith("/api/")) return { allow: true, checks: [] };

  const readException = isRead && READ_EXCEPTIONS.some((p) => under(path, p));
  if (!readException && BLOCKED.some((p) => under(path, p))) return { allow: false, status: 403 };
  if (isRead && BLOCKED_READS.some((p) => under(path, p))) return { allow: false, status: 403 };
  if (isRead && path === "/api/user-permissions") return { allow: false, status: 403 };
  if (method === "PUT" && path === "/api/users/me") {
    // Display preferences only: the name and title are shared by every visitor.
    const keys = req.body && typeof req.body === "object" ? Object.keys(req.body as object) : [];
    return keys.every((k) => OWN_PREFERENCE_KEYS.has(k)) ? { allow: true, checks: [] } : { allow: false, status: 403 };
  }
  if (!isRead) {
    if (!WRITABLE.some((p) => under(path, p))) return { allow: false, status: 403 };
    if (WRITE_EXCEPTIONS.some((re) => re.test(path))) return { allow: false, status: 403 };
    if (req.visitor && VISITOR_BLOCKED_WRITES.some((p) => under(path, p))) return { allow: false, status: 403 };
  }

  const checks: DemoIdCheck[] = [];

  const segments = rawPath.split("/").map(decodeSegment);
  if (segments.includes(null)) return { allow: false, status: 404 };

  // One person's record: the visitor's own or a demo person's. Permissions:
  // the visitor's own only.
  const area = path.split("/")[2];
  if ((area === "users" || area === "user-permissions") && segments[3]) {
    const target = segments[3];
    const keyword = target.toLowerCase();
    if (keyword !== "me" && keyword !== "by-roles" && target !== req.userId) {
      if (area === "user-permissions" || !isRead) return { allow: false, status: 403 };
      checks.push({ table: "users", id: target });
    }
  }

  // Sign-in security: the visitor's own only. The Demo Admin has the Admin
  // role, which these routes would otherwise accept for anyone's account.
  const passkey = under(path, "/api/webauthn/credentials") ? segments[4] : undefined;
  if (passkey && method === "DELETE") {
    checks.push({ table: "webauthn_credentials", id: passkey, ownerId: req.userId });
  } else {
    const securityTarget = passkey
      ?? (under(path, "/api/mfa/status") ? segments[4] : undefined)
      ?? (under(path, "/api/webauthn/register") ? segments[5] : undefined);
    if (securityTarget && securityTarget !== req.userId) return { allow: false, status: 403 };
  }

  let invalidId = false;
  const addId = (id: ReturnType<typeof readId>, check: Omit<DemoIdCheck, "id">) => {
    if (id === "invalid") invalidId = true;
    else if (id !== null) checks.push({ ...check, id });
  };

  const route = ID_ROUTES.find((r) => under(path, r.prefix));
  if (route) {
    const id = readId(segments[route.prefix.split("/").length]);
    if (route.readsByProject && isRead) addId(id, { table: "projects" });
    else addId(id, { table: route.table, ...(route.via ? { via: route.via } : {}) });
  }
  // GET /api/criteria/by-solution/:solutionId and the like.
  const bySolution = path.split("/").indexOf("by-solution");
  if (bySolution !== -1) addId(readId(segments[bySolution + 1]), { table: "products" });

  const sources: unknown[] = [req.query];
  if (!isRead && req.body && typeof req.body === "object" && !Array.isArray(req.body)) sources.push(req.body);
  for (const source of sources) {
    if (!source || typeof source !== "object") continue;
    const record = source as Record<string, unknown>;
    for (const key of PROJECT_KEYS) addId(readId(record[key]), { table: "projects" });
    for (const key of CUSTOMER_KEYS) addId(readId(record[key]), { table: "customers" });
    addId(readId(record.supportRequestId), { table: "support_requests", via: VIA_CUSTOMER });
    addId(readId(record.competitorId), { table: "competitors" });
    for (const key of PROJECT_LIST_KEYS) for (const id of readIdList(record[key])) addId(id, { table: "projects" });
    for (const key of CUSTOMER_LIST_KEYS) for (const id of readIdList(record[key])) addId(id, { table: "customers" });
  }
  if (invalidId || checks.length > MAX_IDS_PER_REQUEST) return { allow: false, status: 404 };

  if (under(path, "/api/files")) {
    let key = rawPath.slice("/api/files/".length);
    try {
      key = decodeURIComponent(key);
    } catch {
      return { allow: false, status: 404 };
    }
    const file = fileKeyAllowed(key, req.userId);
    if (!file.ok) return { allow: false, status: 404 };
    if (file.customerId) checks.push({ table: "customers", id: file.customerId });
  }

  return { allow: true, checks };
}

/** True when the row is demo data, or doesn't exist (the route answers 404 itself). */
async function passesCheck(check: DemoIdCheck): Promise<boolean> {
  // Loaded here, not at the top: setupSimpleAuth mounts this guard for every
  // request, and only a demo login ever reaches a check.
  const { db } = await import("../db");
  if (check.table === "users") {
    const { DEMO_USER_EMAIL_DOMAIN } = await import("./demo-story");
    // Demo people (Demo Staff and Customer users) and the demo logins.
    const result = await db.execute(
      sql`SELECT (lower(email) LIKE ${`%@${DEMO_USER_EMAIL_DOMAIN}`} OR demo_login IS NOT NULL) AS is_demo FROM users WHERE id = ${String(check.id)} LIMIT 1`,
    );
    const row = (result as unknown as { rows: Array<{ is_demo: boolean | null }> }).rows[0];
    return !row || row.is_demo === true;
  }
  if (check.table === "webauthn_credentials") {
    const result = await db.execute(
      sql`SELECT user_id FROM webauthn_credentials WHERE credential_id = ${String(check.id)} LIMIT 1`,
    );
    const row = (result as unknown as { rows: Array<{ user_id: string }> }).rows[0];
    return !row || row.user_id === check.ownerId;
  }
  if (!DEMO_GUARD_TABLES.has(check.table)) return false;
  const table = sql.identifier(check.table);
  if (check.via) {
    const parent = sql.identifier(check.via.table);
    const column = sql.identifier(check.via.column);
    const result = await db.execute(
      sql`SELECT p.is_demo AS is_demo FROM ${table} c LEFT JOIN ${parent} p ON p.id = c.${column} WHERE c.id = ${check.id} LIMIT 1`,
    );
    const row = (result as unknown as { rows: Array<{ is_demo: boolean | null }> }).rows[0];
    return !row || row.is_demo === true;
  }
  const result = await db.execute(sql`SELECT is_demo FROM ${table} WHERE id = ${check.id} LIMIT 1`);
  const row = (result as unknown as { rows: Array<{ is_demo: boolean | null }> }).rows[0];
  return !row || row.is_demo === true;
}

/**
 * Answers a refused request and returns false; true lets it through. Always
 * true for everyone but a signed-in demo login.
 */
async function admitDemoLogin(req: Request, res: Response): Promise<boolean> {
  const session = (req as unknown as { session?: { user?: { id?: string; demoLogin?: string | null }; demoVisitor?: unknown } }).session;
  const user = session?.user;
  if (!user?.id || !isDemoLoginKind(user.demoLogin)) return true;

  const decision = decideDemoLoginRequest({
    method: req.method,
    path: req.path,
    userId: user.id,
    query: req.query as Record<string, unknown>,
    body: req.body,
    visitor: !!session?.demoVisitor,
  });
  if (!decision.allow) {
    if (decision.status === 404) {
      res.status(404).json({ message: "Not found" });
      return false;
    }
    res.status(403).json({
      message: "The demo login can't open or change this. It works with demo data only.",
      code: DEMO_LOGIN_BLOCKED_CODE,
    });
    return false;
  }
  for (const check of decision.checks) {
    if (!(await passesCheck(check))) {
      res.status(404).json({ message: "Not found" });
      return false;
    }
  }
  return true;
}

/** Express middleware, mounted ahead of every route. */
export async function demoLoginGuard(req: Request, res: Response, next: NextFunction): Promise<void> {
  if (await admitDemoLogin(req, res)) next();
}

/**
 * The same check for an upload form, mounted right after multer: only then are
 * the form's fields in req.body. Removes the uploaded file when it refuses.
 */
export async function demoLoginUploadGuard(req: Request, res: Response, next: NextFunction): Promise<void> {
  let admitted = false;
  try {
    admitted = await admitDemoLogin(req, res);
  } finally {
    if (!admitted) discardQuarantinedUpload(req.file?.path);
  }
  if (admitted) next();
}
