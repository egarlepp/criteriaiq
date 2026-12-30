// The end-date badge an outside user sees on a project, or the due-date badge
// on one of its dependencies. Flags (Admin ›
// Configuration › Field Settings › End Date Flags) can depend on the Internal
// Project Status, which outside users never receive, so the server picks the
// badge for them. Same rule as the staff badge: shared/end-date-flags.ts.
import { pickEndDateFlag } from "@shared/end-date-flags";
import { storage } from "../storage";

export interface EndDateBadge {
  badgeText: string;
  badgeColor: string;
  icon: string | null;
}

export type EndDateBadgePicker = (
  endDate: Date | string | null | undefined,
  projectStatus: string | null | undefined,
  /** The date the flag must be set up for; a project's end date when left out. */
  targetField?: string,
) => EndDateBadge | null;

const DEFAULT_TIMEZONE = "America/New_York";

/** Today as YYYY-MM-DD in a time zone; the default zone when it isn't valid. */
export function todayInTimezone(timezone: string | null | undefined, now: Date = new Date()): string {
  const format = (timeZone: string) =>
    new Intl.DateTimeFormat("en-CA", { timeZone, year: "numeric", month: "2-digit", day: "2-digit" }).format(now);
  try {
    return format(timezone || DEFAULT_TIMEZONE);
  } catch {
    return format(DEFAULT_TIMEZONE);
  }
}

/** Loads the flags, days off and the viewer's time zone once for a whole list. */
export async function endDateBadgePicker(viewerId: string): Promise<EndDateBadgePicker> {
  const [flags, viewer] = await Promise.all([storage.getActiveEndDateFlags(), storage.getUser(viewerId)]);
  const todayIso = todayInTimezone(viewer?.timezone);
  const until = new Date(Date.now() + 400 * 86_400_000).toISOString().slice(0, 10);
  const holidays = (await storage.getHolidayDatesForUsers([null], todayIso, until)).get(null) ?? new Set<string>();

  return (endDate, projectStatus, targetField) => {
    if (!endDate) return null;
    const dueIso = (endDate instanceof Date ? endDate.toISOString() : endDate).slice(0, 10);
    if (!/^\d{4}-\d{2}-\d{2}$/.test(dueIso)) return null;
    const flag = pickEndDateFlag(flags, { todayIso, dueIso, projectStatus, targetField, calendar: { holidays } });
    return flag ? { badgeText: flag.badgeText, badgeColor: flag.badgeColor, icon: flag.icon ?? null } : null;
  };
}
