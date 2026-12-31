import { describe, expect, it } from "vitest";
import { DELIVERABLE_TAB_DEFAULTS, isDeliverableTab, tabSharedWithOutsideUsers, type DeliverableTab } from "../deliverables-visibility";

const TABS = Object.keys(DELIVERABLE_TAB_DEFAULTS) as DeliverableTab[];

describe("tabSharedWithOutsideUsers", () => {
  it("falls back to each tab's default", () => {
    for (const visibility of [null, undefined, {}, { cardVisible: true, tabs: {} }]) {
      for (const tab of TABS) expect(tabSharedWithOutsideUsers(visibility, tab), tab).toBe(DELIVERABLE_TAB_DEFAULTS[tab]);
    }
    expect(tabSharedWithOutsideUsers(null, "gaps")).toBe(false);
    expect(tabSharedWithOutsideUsers(null, "projectiq-coach")).toBe(false);
  });

  it("follows the project's setting", () => {
    for (const tab of TABS) {
      expect(tabSharedWithOutsideUsers({ tabs: { [tab]: true } }, tab), tab).toBe(true);
      expect(tabSharedWithOutsideUsers({ tabs: { [tab]: false } }, tab), tab).toBe(false);
    }
  });

  it("shares nothing while the deliverables area is hidden", () => {
    for (const tab of TABS) expect(tabSharedWithOutsideUsers({ cardVisible: false, tabs: { [tab]: true } }, tab), tab).toBe(false);
  });
});

describe("isDeliverableTab", () => {
  it("knows the shareable tabs only", () => {
    expect(isDeliverableTab("map")).toBe(true);
    expect(isDeliverableTab("overview")).toBe(false);
    expect(isDeliverableTab("assumptions-dependencies")).toBe(false);
    expect(isDeliverableTab("toString")).toBe(false);
  });
});
