// Reviewer passes: a website that keeps a list of reviewers signs a short,
// single-use pass, and CriteriaIQ opens the Demo Admin under that person's
// name. The website is the only place access is given or removed.
//
// A pass is a compact JWT signed with Ed25519 ({ alg: "EdDSA" }). CriteriaIQ
// holds only the public key, so nothing here can make a pass. The algorithm
// is fixed: the header never chooses how the pass is checked.
//
// The contract is in docs/admin/reviewer-access.md.

import crypto from "node:crypto";
import { eq, lt, sql } from "drizzle-orm";
import { z } from "zod";
import { db } from "../db";
import { demoVisitors, demoVisitorUsedPasses, systemSettings } from "@shared/schema";
import {
  REVIEWER_PASS_AUDIENCE,
  REVIEWER_PASS_CLOCK_SKEW_SECONDS,
  REVIEWER_PASS_MAX_SECONDS,
  VISITOR_NAME_MAX,
  type ReviewerAccessSettings,
} from "@shared/demo-visitors";
import { recordDemoEvent } from "./demo-events";
import {
  DemoVisitorError,
  getVisitorLinkSettings,
  saveVisitorLinkSettings,
  signOutVisitors,
  visitorAccountId,
  type AdmittedVisitor,
} from "./demo-visitors";

/**
 * Whether this install offers reviewer access at all. Few installs have a
 * website that signs passes, so unless the server sets DEMO_REVIEWER_ACCESS=on
 * the card is hidden, its settings can't be changed and every pass is refused.
 */
export function reviewerAccessOffered(): boolean {
  return process.env.DEMO_REVIEWER_ACCESS?.trim().toLowerCase() === "on";
}

/** At startup: an install that doesn't offer reviewer access keeps no reviewer signed in. */
export async function signOutReviewersIfNotOffered(): Promise<void> {
  if (!reviewerAccessOffered()) await signOutVisitors("website");
}

export const REVIEWER_ACCESS_KEY = "demo_reviewer_access";

const settingsSchema = z.object({ enabled: z.boolean(), publicKey: z.string().nullable() });

/** Read fresh every time: it is asked for only at a sign-in or on the Demo Mode page, and off must mean off at once. */
export async function getReviewerAccess(): Promise<ReviewerAccessSettings> {
  const [row] = await db
    .select({ value: systemSettings.value })
    .from(systemSettings)
    .where(eq(systemSettings.key, REVIEWER_ACCESS_KEY))
    .limit(1);
  const parsed = settingsSchema.safeParse(row?.value);
  return parsed.success ? parsed.data : { enabled: false, publicKey: null };
}

/** Saves the settings. Turning it off, or changing the key, signs out everyone the website sent. */
export async function saveReviewerAccess(next: ReviewerAccessSettings, actorId: string): Promise<void> {
  const before = await getReviewerAccess();
  await db
    .insert(systemSettings)
    .values({
      key: REVIEWER_ACCESS_KEY,
      value: next,
      description: "Reviewers sent by a website with a signed pass (Demo Mode page)",
      updatedBy: actorId,
    })
    .onConflictDoUpdate({
      target: systemSettings.key,
      set: { value: next, updatedBy: actorId, updatedAt: new Date() },
    });
  if (!next.enabled || next.publicKey !== before.publicKey) await signOutVisitors("website");
}

/**
 * App-wide demo mode was turned off: nobody outside the company gets into the
 * demo any more. Turns off personal links and reviewer access (its key is
 * kept) and signs every visitor out. An Admin can turn either on again.
 */
export async function closeVisitorAccess(actorId: string): Promise<void> {
  if ((await getVisitorLinkSettings()).enabled) {
    await saveVisitorLinkSettings({ enabled: false }, actorId);
    await recordDemoEvent(actorId, "demo_visitor_links_off");
  }
  const reviewers = await getReviewerAccess();
  if (reviewers.enabled) {
    await saveReviewerAccess({ ...reviewers, enabled: false }, actorId);
    await recordDemoEvent(actorId, "demo_reviewer_access_off");
  }
}

function ed25519PublicKey(pem: string): crypto.KeyObject | null {
  try {
    const key = crypto.createPublicKey(pem);
    return key.asymmetricKeyType === "ed25519" ? key : null;
  } catch {
    return null;
  }
}

export type PublicKeyReading = { ok: true; pem: string } | { ok: false; code: "reviewer_key_private" | "reviewer_key_invalid" };

/**
 * Pure: the key an Admin pasted, as PEM. Takes PEM or the bare base64 of it. A
 * private key is refused by name: it must stay on the website, and
 * createPublicKey() would otherwise accept it and quietly work.
 */
export function readPublicKey(input: string): PublicKeyReading {
  const text = input.trim();
  if (/PRIVATE KEY/i.test(text)) return { ok: false, code: "reviewer_key_private" };
  const pem = text.includes("BEGIN")
    ? text
    : `-----BEGIN PUBLIC KEY-----\n${text.replace(/\s+/g, "")}\n-----END PUBLIC KEY-----`;
  const key = ed25519PublicKey(pem);
  if (!key) return { ok: false, code: "reviewer_key_invalid" };
  return { ok: true, pem: key.export({ type: "spki", format: "pem" }).toString().trim() };
}

const claimsSchema = z.object({
  aud: z.literal(REVIEWER_PASS_AUDIENCE),
  /** The reviewer's id on the website. */
  sub: z.string().min(1).max(100),
  name: z.string().trim().min(1).max(200),
  iat: z.number().int(),
  exp: z.number().int(),
  /** Unique per pass, so it works once. */
  jti: z.string().min(16).max(100),
  /** When the reviewer's access ends, in seconds. */
  access_ends: z.number().int(),
});
export type ReviewerClaims = z.infer<typeof claimsSchema>;

function decodePart(part: string): unknown {
  return JSON.parse(Buffer.from(part, "base64url").toString("utf8"));
}

/** Pure: the claims of a genuine, current pass for this app, or null. Doesn't look at whether it was used. */
export function verifyReviewerPass(pass: string, publicKeyPem: string, now: Date): ReviewerClaims | null {
  const [header, payload, signature, ...rest] = pass.split(".");
  if (!header || !payload || !signature || rest.length > 0) return null;
  const key = ed25519PublicKey(publicKeyPem);
  if (!key) return null;
  try {
    const signed = Buffer.from(`${header}.${payload}`);
    if (!crypto.verify(null, signed, key, Buffer.from(signature, "base64url"))) return null;
    if (!z.object({ alg: z.literal("EdDSA") }).safeParse(decodePart(header)).success) return null;
    const parsed = claimsSchema.safeParse(decodePart(payload));
    if (!parsed.success) return null;
    const claims = parsed.data;
    const t = now.getTime() / 1000;
    if (claims.exp <= claims.iat || claims.exp - claims.iat > REVIEWER_PASS_MAX_SECONDS) return null;
    if (claims.iat > t + REVIEWER_PASS_CLOCK_SKEW_SECONDS) return null;
    if (claims.exp <= t - REVIEWER_PASS_CLOCK_SKEW_SECONDS) return null;
    if (claims.access_ends <= t) return null;
    return claims;
  } catch {
    return null;
  }
}

/** Checks a pass for sign-in and uses it up. */
export async function redeemReviewerPass(pass: string, now = new Date()): Promise<AdmittedVisitor> {
  const invalid = () => new DemoVisitorError("visitor_invalid", 401, "This sign-in has expired or was already used.");
  if (!reviewerAccessOffered()) throw invalid();
  const settings = await getReviewerAccess();
  if (!settings.enabled || !settings.publicKey) throw invalid();
  const claims = verifyReviewerPass(pass, settings.publicKey, now);
  if (!claims) throw invalid();
  const userId = await visitorAccountId();

  // Single use: the insert itself decides, so two requests with one pass
  // can't both win. Kept past the clock allowance, after which the pass is
  // refused anyway.
  await db.delete(demoVisitorUsedPasses).where(lt(demoVisitorUsedPasses.expiresAt, now));
  const used = await db
    .insert(demoVisitorUsedPasses)
    .values({ passId: claims.jti, expiresAt: new Date((claims.exp + REVIEWER_PASS_CLOCK_SKEW_SECONDS + 1) * 1000) })
    .onConflictDoNothing()
    .returning({ passId: demoVisitorUsedPasses.passId });
  if (used.length === 0) throw invalid();

  const name = claims.name.slice(0, VISITOR_NAME_MAX);
  const accessEndsAt = new Date(claims.access_ends * 1000);
  const [row] = await db
    .insert(demoVisitors)
    .values({ reviewerId: claims.sub, name, createdAt: now, expiresAt: accessEndsAt, lastUsedAt: now, useCount: 1 })
    .onConflictDoUpdate({
      target: demoVisitors.reviewerId,
      set: { name, expiresAt: accessEndsAt, lastUsedAt: now, useCount: sql`${demoVisitors.useCount} + 1` },
    })
    .returning({ id: demoVisitors.id });
  return { userId, visitorId: row.id, name, accessEndsAt };
}
