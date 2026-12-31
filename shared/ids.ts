/** Regular expression source for one record id, to build path patterns with. */
export const UUID_PATTERN = "[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}";

const UUID_RE = new RegExp(`^${UUID_PATTERN}$`, "i");

/** True for a value that can be a record id. Postgres rejects anything else. */
export function isUuid(value: unknown): value is string {
  return typeof value === "string" && UUID_RE.test(value);
}

/** A stable number for an id, for seeding generators that must repeat their result. */
export function idSeed(id: string): number {
  let hash = 0;
  for (let i = 0; i < id.length; i++) hash = (Math.imul(hash, 31) + id.charCodeAt(i)) >>> 0;
  return hash;
}

/** The first eight characters of an id: enough to tell records apart on screen. */
export function shortId(id: string | null | undefined): string {
  return (id ?? "").slice(0, 8);
}
