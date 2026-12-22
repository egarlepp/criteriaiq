// Demo visitors: named people from outside the company who open the Demo
// Admin account without its password. Two ways in:
//
// - A personal access link an Admin makes on the Demo Mode page.
// - A reviewer pass, signed by the website that keeps the reviewer list.
//
// Server: server/lib/demo-visitors.ts, server/lib/reviewer-pass.ts. Client:
// DemoVisitorsCard, ReviewerAccessCard and the sign-in page. See
// docs/admin/demo-mode.md "Personal access".

/** How long a new link lasts, in days. */
export const VISITOR_LINK_DAY_CHOICES = [1, 7, 30] as const;
export type VisitorLinkDays = (typeof VISITOR_LINK_DAY_CHOICES)[number];
export const DEFAULT_VISITOR_LINK_DAYS: VisitorLinkDays = 7;

/** Longest name a visitor can have. */
export const VISITOR_NAME_MAX = 80;

/** Most links that can be open (not expired, not revoked) at once. */
export const MAX_OPEN_VISITOR_LINKS = 25;

/** A visitor is signed out after this long, however active, or when their access ends if sooner. */
export const VISITOR_SESSION_MAX_MS = 8 * 60 * 60 * 1000;

/** The `aud` a pass for CriteriaIQ carries. A pass for another app is refused. */
export const REVIEWER_PASS_AUDIENCE = "criteriaiq";

/** Longest a pass may be valid for, from `iat` to `exp`. */
export const REVIEWER_PASS_MAX_SECONDS = 120;

/** Allowed difference between the website's clock and this server's. */
export const REVIEWER_PASS_CLOCK_SKEW_SECONDS = 30;

export const VISITOR_ENTRY_KINDS = ["link", "pass"] as const;
export type VisitorEntryKind = (typeof VISITOR_ENTRY_KINDS)[number];

/**
 * The link or pass travels in the URL fragment, which browsers never send to
 * the server, so it stays out of access logs and Referer headers.
 */
const HASH_KEYS: Record<VisitorEntryKind, string> = { link: "demo-access", pass: "demo-pass" };

export type DemoVisitorStatus = "active" | "expired" | "revoked";

export interface DemoVisitorView {
  id: number;
  /** `link` was made here; `website` is a reviewer who came in with a signed pass. */
  source: "link" | "website";
  name: string;
  createdAt: string;
  createdByName: string | null;
  expiresAt: string;
  revokedAt: string | null;
  lastUsedAt: string | null;
  useCount: number;
  status: DemoVisitorStatus;
}

/** Whether personal access links work at all. Off until an Admin turns them on. */
export interface VisitorLinkSettings {
  enabled: boolean;
}

export interface ReviewerAccessSettings {
  enabled: boolean;
  /** The website's Ed25519 public key as PEM, or null when none is saved. Not a secret. */
  publicKey: string | null;
}

/** The sign-in URL for a link's token. `origin` has no trailing slash. */
export function visitorLinkUrl(origin: string, token: string): string {
  return `${origin}/#${HASH_KEYS.link}=${encodeURIComponent(token)}`;
}

/** Pure: the link or pass in a location hash, or null. */
export function visitorEntryFromHash(hash: string): { kind: VisitorEntryKind; value: string } | null {
  for (const part of hash.replace(/^#/, "").split("&")) {
    const at = part.indexOf("=");
    if (at <= 0) continue;
    const kind = VISITOR_ENTRY_KINDS.find((k) => HASH_KEYS[k] === part.slice(0, at));
    if (!kind) continue;
    try {
      const value = decodeURIComponent(part.slice(at + 1));
      return value ? { kind, value } : null;
    } catch {
      return null;
    }
  }
  return null;
}
