// Options for the global /api rate limiter, built on express-rate-limit.
//
// The limiter itself is created with `rateLimit(...)` and mounted directly
// in server/routes.ts: GitHub code scanning only recognizes a limiter made
// by a package it knows, mounted on the app ahead of the routes.
//
// The package fixes its window length at startup, but Admin › Integrations ›
// Overview › Rate Limiting can change it live, so counts live in our own
// store, which reads the settings when a window starts.
//
// Counts are in memory: CriteriaIQ self-hosted runs as one Express instance
// per container. A multi-replica setup would need a shared store (Redis or
// the database).

import type { Request, RequestHandler, Response } from "express";
import type { IncrementResponse, Options, RateLimitInfo, Store } from "express-rate-limit";

/** Live limits, read on every request. */
export interface DynamicRateLimitSettings {
  enabled: boolean;
  max: number;
  windowMs: number;
}

interface DynamicRateLimitOptions {
  /** Called per request so an admin change applies without a restart. */
  getSettings: () => DynamicRateLimitSettings;
  /** Bucket key; defaults to the client IP. */
  keyFn?: (req: Request) => string;
  /** Requests this returns false for are neither counted nor limited. */
  appliesTo?: (req: Request) => boolean;
  /** Identifier used in the response message. */
  label?: string;
}

const SWEEP_INTERVAL_MS = 60_000;

/** A bucket keeps the window it started with; a new length applies from the next one. */
class LiveWindowStore implements Store {
  readonly localKeys = true;
  private readonly buckets = new Map<string, { count: number; resetAt: number }>();
  private readonly sweep: NodeJS.Timeout;

  constructor(private readonly getSettings: () => DynamicRateLimitSettings) {
    // Drops ended windows, so one-shot clients don't grow the map forever.
    this.sweep = setInterval(() => {
      const now = Date.now();
      for (const [key, bucket] of this.buckets) {
        if (bucket.resetAt <= now) this.buckets.delete(key);
      }
    }, SWEEP_INTERVAL_MS);
    this.sweep.unref?.();
  }

  increment(key: string): IncrementResponse {
    const now = Date.now();
    let bucket = this.buckets.get(key);
    if (!bucket || bucket.resetAt <= now) {
      bucket = { count: 0, resetAt: now + this.getSettings().windowMs };
      this.buckets.set(key, bucket);
    }
    bucket.count += 1;
    return { totalHits: bucket.count, resetTime: new Date(bucket.resetAt) };
  }

  decrement(key: string): void {
    const bucket = this.buckets.get(key);
    if (bucket && bucket.count > 0) bucket.count -= 1;
  }

  resetKey(key: string): void {
    this.buckets.delete(key);
  }

  shutdown(): void {
    clearInterval(this.sweep);
  }
}

function clientIp(req: Request): string {
  // `req.ip` honours `trust proxy`, which simpleAuth configures via
  // `resolveSessionConfig().trustProxyHops`.
  return req.ip || req.socket.remoteAddress || "unknown";
}

function rateLimitInfo(req: Request): RateLimitInfo | undefined {
  return (req as Request & { rateLimit?: RateLimitInfo }).rateLimit;
}

/** Sets the `RateLimit-*` headers and returns the seconds left in the window. */
function setRateLimitHeaders(res: Response, info: RateLimitInfo): number {
  const resetAt = info.resetTime?.getTime() ?? Date.now();
  const secondsLeft = Math.max(1, Math.ceil((resetAt - Date.now()) / 1000));
  res.setHeader("RateLimit-Limit", String(info.limit));
  res.setHeader("RateLimit-Remaining", String(info.remaining));
  res.setHeader("RateLimit-Reset", String(secondsLeft));
  return secondsLeft;
}

/** Options for `rateLimit()`: live settings, our 429 body and our bucket keys. */
export function dynamicRateLimitOptions(opts: DynamicRateLimitOptions): Partial<Options> {
  const { getSettings, keyFn = clientIp, appliesTo = () => true, label = "request" } = opts;
  return {
    store: new LiveWindowStore(getSettings),
    limit: () => getSettings().max,
    skip: (req) => {
      const { enabled, max } = getSettings();
      return !enabled || max <= 0 || !appliesTo(req);
    },
    keyGenerator: (req) => keyFn(req),
    // The package's own headers would name the startup window; see rateLimitHeaders.
    standardHeaders: false,
    legacyHeaders: false,
    handler: (req, res) => {
      const info = rateLimitInfo(req);
      const retryAfterSec = info ? setRateLimitHeaders(res, info) : 1;
      res.setHeader("Retry-After", String(retryAfterSec));
      res.status(429).json({
        message: `Too many ${label}s, please retry in ${retryAfterSec} seconds.`,
        code: "RATE_LIMITED",
      });
    },
  };
}

/** Mount right after the limiter: adds `RateLimit-*` headers to allowed requests. */
export const rateLimitHeaders: RequestHandler = (req, res, next) => {
  const info = rateLimitInfo(req);
  if (info) setRateLimitHeaders(res, info);
  next();
};
