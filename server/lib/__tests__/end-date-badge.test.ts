// @vitest-environment node
//
// The badge the server picks for outside users: status-dependent flags apply
// without the status itself being returned.

import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

const state = vi.hoisted(() => ({ timezone: "America/New_York" as string | null }));

vi.mock("../../storage", () => ({
  storage: {
    getActiveEndDateFlags: vi.fn(async () => [
      { badgeText: "Due soon", badgeColor: "#f90", icon: "Clock", triggerType: "days_before", triggerValue: 7, priority: 1, isActive: true },
      { badgeText: "Testing ends", badgeColor: "#09f", icon: null, triggerType: "days_before", triggerValue: 7, priority: 5, isActive: true, projectStatuses: ["Testing"] },
      { badgeText: "Overdue", badgeColor: "#f00", triggerType: "days_after", triggerValue: 1, priority: 9, isActive: true },
    ]),
    getUser: vi.fn(async () => ({ timezone: state.timezone })),
    getHolidayDatesForUsers: vi.fn(async () => new Map()),
  },
}));

const { endDateBadgePicker, todayInTimezone } = await import("../end-date-badge");

beforeEach(() => {
  state.timezone = "America/New_York";
  vi.useFakeTimers({ now: new Date("2026-06-10T02:00:00Z"), toFake: ["Date"] });
});
afterEach(() => vi.useRealTimers());

describe("endDateBadgePicker", () => {
  it("picks by status and returns only what is drawn", async () => {
    const badgeFor = await endDateBadgePicker("u1");
    expect(badgeFor("2026-06-12", "Testing")).toEqual({ badgeText: "Testing ends", badgeColor: "#09f", icon: null });
    expect(badgeFor(new Date("2026-06-12T00:00:00Z"), "Planning")).toEqual({ badgeText: "Due soon", badgeColor: "#f90", icon: "Clock" });
  });

  it("shows nothing for a closed project, no date or a bad date", async () => {
    const badgeFor = await endDateBadgePicker("u1");
    expect(badgeFor("2026-01-01", "Closed Won")).toBeNull();
    expect(badgeFor(null, "Planning")).toBeNull();
    expect(badgeFor("soon", "Planning")).toBeNull();
  });

  it("counts from today in the viewer's time zone", async () => {
    // 02:00 UTC on June 10 is still June 9 in New York.
    expect((await endDateBadgePicker("u1"))("2026-06-09", "Planning")?.badgeText).toBe("Due soon");
    state.timezone = "Europe/Berlin";
    expect((await endDateBadgePicker("u1"))("2026-06-09", "Planning")?.badgeText).toBe("Overdue");
  });

  it("falls back to the default zone when the saved one isn't valid", () => {
    expect(todayInTimezone("Not/AZone", new Date("2026-06-10T02:00:00Z"))).toBe("2026-06-09");
  });
});
