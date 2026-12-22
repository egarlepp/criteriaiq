// Demo visitors: named people who open the Demo Admin account without its
// password, with a personal access link made on the Demo Mode page or a pass
// signed by the website that keeps the reviewer list (./reviewer-pass.ts).
//
// - Only the Demo Admin can be opened this way. It is found by
//   users.demo_login, which no screen can change, so neither way in can sign
//   anyone in as a real person, and the demo sandbox always applies.
// - Only the SHA-256 of a link's token is stored; the link is shown once.
// - signed_out_at ends a visitor's sessions. Every request compares it with
//   the session's start (server/auth/demo-visitor-session.ts), so signing
//   someone out works whatever session store is in use.
//
// See docs/admin/demo-mode.md "Personal access".

import crypto from "node:crypto";
import { and, desc, eq, gt, isNotNull, isNull, sql } from "drizzle-orm";
import { z } from "zod";
import { db } from "../db";
import { demoVisitors, sessions, systemSettings, users } from "@shared/schema";
import {
  MAX_OPEN_VISITOR_LINKS,
  VISITOR_LINK_DAY_CHOICES,
  VISITOR_NAME_MAX,
  type DemoVisitorView,
  type VisitorLinkSettings,
} from "@shared/demo-visitors";
import { findDemoLogin } from "./demo-logins";

const TOKEN_BYTES = 32;
const DAY_MS = 24 * 60 * 60 * 1000;

export type DemoVisitorErrorCode =
  | "visitor_name_invalid"
  | "visitor_days_invalid"
  | "visitor_no_login"
  | "visitor_too_many"
  | "visitor_links_off"
  | "visitor_invalid";

export class DemoVisitorError extends Error {
  constructor(
    readonly code: DemoVisitorErrorCode,
    readonly status: number,
    message: string,
  ) {
    super(message);
    this.name = "DemoVisitorError";
  }
}

/** What a sign-in gets back: who came in, and when their access ends. */
export interface AdmittedVisitor {
  userId: string;
  visitorId: number;
  name: string;
  accessEndsAt: Date;
}

export function hashVisitorToken(token: string): string {
  return crypto.createHash("sha256").update(token).digest("hex");
}

export const VISITOR_LINKS_KEY = "demo_visitor_links";

const linkSettingsSchema = z.object({ enabled: z.boolean() });

/** Read fresh every time, like the reviewer settings: off must mean off at once. */
export async function getVisitorLinkSettings(): Promise<VisitorLinkSettings> {
  const [row] = await db
    .select({ value: systemSettings.value })
    .from(systemSettings)
    .where(eq(systemSettings.key, VISITOR_LINKS_KEY))
    .limit(1);
  const parsed = linkSettingsSchema.safeParse(row?.value);
  return parsed.success ? parsed.data : { enabled: false };
}

/** Turns personal links on or off. Off signs out everyone who used one; the links stay and work again once it is on. */
export async function saveVisitorLinkSettings(next: VisitorLinkSettings, actorId: string): Promise<void> {
  await db
    .insert(systemSettings)
    .values({
      key: VISITOR_LINKS_KEY,
      value: next,
      description: "Personal access links to the Demo Admin (Demo Mode page)",
      updatedBy: actorId,
    })
    .onConflictDoUpdate({
      target: systemSettings.key,
      set: { value: next, updatedBy: actorId, updatedAt: new Date() },
    });
  if (!next.enabled) await signOutVisitors("link");
}

async function requireLinksOn(): Promise<void> {
  if (!(await getVisitorLinkSettings()).enabled) {
    throw new DemoVisitorError("visitor_links_off", 409, "Personal access links are turned off.");
  }
}

/** The account visitors open. Throws when it isn't there or is turned off. */
export async function visitorAccountId(): Promise<string> {
  const login = await findDemoLogin("admin");
  if (!login || login.isActive === false) {
    throw new DemoVisitorError("visitor_no_login", 409, "The Demo Admin login doesn't exist or is disabled.");
  }
  return login.id;
}

/** Pure: a visitor row as the Demo Mode page shows it. */
export function visitorStatus(row: { revokedAt: Date | null; expiresAt: Date }, now: Date): DemoVisitorView["status"] {
  if (row.revokedAt) return "revoked";
  return row.expiresAt.getTime() > now.getTime() ? "active" : "expired";
}

/** Every visitor, newest first. */
export async function listDemoVisitors(now = new Date()): Promise<DemoVisitorView[]> {
  const rows = await db
    .select({
      id: demoVisitors.id,
      reviewerId: demoVisitors.reviewerId,
      name: demoVisitors.name,
      createdAt: demoVisitors.createdAt,
      creatorFirstName: users.firstName,
      creatorLastName: users.lastName,
      expiresAt: demoVisitors.expiresAt,
      revokedAt: demoVisitors.revokedAt,
      lastUsedAt: demoVisitors.lastUsedAt,
      useCount: demoVisitors.useCount,
    })
    .from(demoVisitors)
    .leftJoin(users, eq(users.id, demoVisitors.createdBy))
    .orderBy(desc(demoVisitors.createdAt));
  return rows.map((row) => ({
    id: row.id,
    source: row.reviewerId === null ? "link" : "website",
    name: row.name,
    createdAt: row.createdAt.toISOString(),
    createdByName: [row.creatorFirstName, row.creatorLastName].filter(Boolean).join(" ") || null,
    expiresAt: row.expiresAt.toISOString(),
    revokedAt: row.revokedAt?.toISOString() ?? null,
    lastUsedAt: row.lastUsedAt?.toISOString() ?? null,
    useCount: row.useCount,
    status: visitorStatus(row, now),
  }));
}

/** Makes a link for one person. The token is returned here and never again. */
export async function createVisitorLink(
  args: { name: string; days: number; actorId: string },
  now = new Date(),
): Promise<{ id: number; name: string; token: string; expiresAt: string }> {
  const name = args.name.trim();
  if (!name || name.length > VISITOR_NAME_MAX) {
    throw new DemoVisitorError("visitor_name_invalid", 400, `Enter a name of up to ${VISITOR_NAME_MAX} characters.`);
  }
  if (!(VISITOR_LINK_DAY_CHOICES as readonly number[]).includes(args.days)) {
    throw new DemoVisitorError("visitor_days_invalid", 400, "Choose how long the link lasts.");
  }
  await requireLinksOn();
  await visitorAccountId();
  const open = await db
    .select({ id: demoVisitors.id })
    .from(demoVisitors)
    .where(and(isNotNull(demoVisitors.tokenHash), isNull(demoVisitors.revokedAt), gt(demoVisitors.expiresAt, now)));
  if (open.length >= MAX_OPEN_VISITOR_LINKS) {
    throw new DemoVisitorError("visitor_too_many", 409, `There are already ${MAX_OPEN_VISITOR_LINKS} open links.`);
  }
  const token = crypto.randomBytes(TOKEN_BYTES).toString("base64url");
  const expiresAt = new Date(now.getTime() + args.days * DAY_MS);
  const [row] = await db
    .insert(demoVisitors)
    .values({ name, tokenHash: hashVisitorToken(token), createdBy: args.actorId, createdAt: now, expiresAt })
    .returning({ id: demoVisitors.id });
  return { id: row.id, name, token, expiresAt: expiresAt.toISOString() };
}

/** Deletes the stored sessions of these visitors. */
async function deleteVisitorSessions(visitorIds: number[]): Promise<void> {
  for (const id of visitorIds) {
    await db.delete(sessions).where(sql`${sessions.sess}->'demoVisitor'->>'id' = ${String(id)}`);
  }
}

/**
 * Revokes a link and signs its person out. A website reviewer is only signed
 * out: the website decides who has access, so removing them there is what
 * stops them coming back. Null when there is no such open visitor.
 */
export async function revokeDemoVisitor(
  id: number,
  now = new Date(),
): Promise<{ name: string; source: DemoVisitorView["source"] } | null> {
  const [row] = await db
    .select({ name: demoVisitors.name, reviewerId: demoVisitors.reviewerId, revokedAt: demoVisitors.revokedAt })
    .from(demoVisitors)
    .where(eq(demoVisitors.id, id))
    .limit(1);
  if (!row || row.revokedAt) return null;
  const source = row.reviewerId === null ? "link" : "website";
  await db
    .update(demoVisitors)
    .set({ signedOutAt: now, ...(source === "link" ? { revokedAt: now } : {}) })
    .where(eq(demoVisitors.id, id));
  await deleteVisitorSessions([id]);
  return { name: row.name, source };
}

/** Signs out everyone who came in with a personal link, or everyone the website sent. */
export async function signOutVisitors(source: DemoVisitorView["source"], now = new Date()): Promise<void> {
  const rows = await db
    .update(demoVisitors)
    .set({ signedOutAt: now })
    .where(source === "website" ? isNotNull(demoVisitors.reviewerId) : isNull(demoVisitors.reviewerId))
    .returning({ id: demoVisitors.id });
  await deleteVisitorSessions(rows.map((r) => r.id));
}

/** Checks a link's token for sign-in and counts the use. */
export async function redeemVisitorLink(token: string, now = new Date()): Promise<AdmittedVisitor> {
  const [link] = await db
    .select()
    .from(demoVisitors)
    .where(eq(demoVisitors.tokenHash, hashVisitorToken(token)))
    .limit(1);
  if (!link || visitorStatus(link, now) !== "active") {
    throw new DemoVisitorError("visitor_invalid", 401, "This link isn't valid, has expired or was revoked.");
  }
  await requireLinksOn();
  const userId = await visitorAccountId();
  await db
    .update(demoVisitors)
    .set({ lastUsedAt: now, useCount: sql`${demoVisitors.useCount} + 1` })
    .where(eq(demoVisitors.id, link.id));
  return { userId, visitorId: link.id, name: link.name, accessEndsAt: link.expiresAt };
}

/** Whether a session this visitor opened at `startedAt` may go on. */
export async function visitorSessionOpen(visitorId: number, startedAt: number): Promise<boolean> {
  const [row] = await db
    .select({ signedOutAt: demoVisitors.signedOutAt })
    .from(demoVisitors)
    .where(eq(demoVisitors.id, visitorId))
    .limit(1);
  return !!row && (row.signedOutAt === null || row.signedOutAt.getTime() < startedAt);
}
