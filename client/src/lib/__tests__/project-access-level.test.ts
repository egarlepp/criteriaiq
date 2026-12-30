import { describe, expect, it } from "vitest";
import { mapAccessLevel } from "../project-access-level";

const viewer = { id: "c1", email: "Buyer@Example.com", role: "Customer" };

describe("mapAccessLevel", () => {
  it("reads the permission from the people the API returns and from stored rows", () => {
    expect(mapAccessLevel({ customerUsers: [{ id: "c1", permission: "View" }] }, viewer)).toBe("view");
    expect(mapAccessLevel({ customerUsers: [{ id: "x", email: "buyer@example.com", permission: "Edit" }] }, viewer)).toBe("edit");
    expect(mapAccessLevel({ customerUsers: [{ userId: "c1", permission: "read" }] }, viewer)).toBe("read");
    expect(mapAccessLevel({ customerUsers: [], additionalAccess: [{ userEmail: "buyer@example.com", permission: "View" }] }, viewer)).toBe("view");
  });

  it("gives an outside user nothing while the MAP isn't shared, or without an entry", () => {
    const customerUsers = [{ id: "c1", permission: "Edit" }];
    expect(mapAccessLevel({ customerUsers, deliverablesVisibility: { tabs: { map: false } } }, viewer)).toBe("none");
    expect(mapAccessLevel({ customerUsers, deliverablesVisibility: { cardVisible: false } }, viewer)).toBe("none");
    expect(mapAccessLevel({ customerUsers: [{ id: "someone-else", permission: "Edit" }] }, viewer)).toBe("none");
  });

  it("never matches people by a missing email", () => {
    expect(mapAccessLevel({ customerUsers: [{ id: "x", permission: "Edit" }] }, { id: "c1", role: "Guest" })).toBe("none");
  });

  it("lets staff edit whatever is shared, and nobody in without a user", () => {
    expect(mapAccessLevel({ deliverablesVisibility: { cardVisible: false } }, { id: "s1", role: "Engineer" })).toBe("edit");
    expect(mapAccessLevel({}, null)).toBe("none");
  });
});
