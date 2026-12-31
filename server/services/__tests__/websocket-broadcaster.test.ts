// @vitest-environment node
//
// Live updates: MAP updates go only to the people the lookup names, and
// outside users never receive internal values. Who the lookup names is
// covered against real rows in server/__tests__/map-live-updates-db.test.ts.

import { beforeEach, describe, expect, it, vi } from "vitest";
import type { WebSocketServer } from "ws";
import { WebSocketBroadcaster } from "../websocket-broadcaster";


function client(userRole: string) {
  return { readyState: 1, userId: userRole, userEmail: `${userRole}@example.invalid`, userRole, send: vi.fn() };
}

const engineer = client("Engineer");
const engineerSecondTab = client("Engineer");
const outside = ["Customer", "Guest", "Partner"].map((role) => client(role));
const all = [engineer, engineerSecondTab, ...outside];
const audience = vi.fn();
const broadcaster = new WebSocketBroadcaster({ clients: new Set(all) } as unknown as WebSocketServer, audience);
const received = (c: ReturnType<typeof client>) => c.send.mock.calls.map(([text]) => JSON.parse(text as string));
const everyone = () => new Map(all.map((c) => [c.userId, c.userRole]));
const statusChange = {
  type: "map_update", action: "updated", targetType: "map_project", targetId: 1, projectId: 1, userId: "u1",
  data: { dimension: "internal", statusId: "Closed Lost" },
} as const;

beforeEach(() => {
  for (const c of all) c.send.mockClear();
  audience.mockReset().mockResolvedValue(everyone());
});

describe("WebSocketBroadcaster", () => {
  it("tells outside users that a project changed, not what changed", async () => {
    await broadcaster.broadcastMapUpdate(statusChange);
    expect(received(engineer)[0].data).toEqual({ dimension: "internal", statusId: "Closed Lost" });
    for (const c of outside) expect(received(c)[0]).toMatchObject({ projectId: 1, data: {} });
  });

  it("tells outside users a MAP task changed, but not how", async () => {
    broadcaster.broadcastTaskUpdate("updated", { id: 5, projectId: 1, name: "Install", status: "complete" }, "u1");
    await vi.waitFor(() => expect(engineer.send).toHaveBeenCalled());
    for (const c of outside) expect(received(c)[0]).toMatchObject({ projectId: 1, targetId: 5, data: {} });
    expect(received(engineer)[0].data.task).toMatchObject({ id: 5, status: "complete" });
  });

  it("asks about each person once and reaches all their tabs, and nobody else", async () => {
    audience.mockResolvedValue(new Map([["Engineer", "Engineer"]]));
    await broadcaster.broadcastMapUpdate(statusChange);
    expect(audience).toHaveBeenCalledWith(1, all.filter((c) => c !== engineerSecondTab).map((c) => ({ id: c.userId, email: c.userEmail })));
    expect(engineer.send).toHaveBeenCalledTimes(1);
    expect(engineerSecondTab.send).toHaveBeenCalledTimes(1);
    for (const c of outside) expect(c.send).not.toHaveBeenCalled();
  });

  it("goes by the role the person has now, not the one they connected with", async () => {
    audience.mockResolvedValue(new Map([["Engineer", "Partner"]]));
    await broadcaster.broadcastMapUpdate(statusChange);
    expect(received(engineer)[0].data).toEqual({});
  });

  it("sends to nobody, without failing the caller, when the lookup fails", async () => {
    const log = vi.spyOn(console, "error").mockImplementation(() => {});
    audience.mockRejectedValue(new Error("database down"));
    await expect(broadcaster.broadcastMapUpdate(statusChange)).resolves.toBeUndefined();
    for (const c of all) expect(c.send).not.toHaveBeenCalled();
    log.mockRestore();
  });

  it("sends email automation updates to staff only", () => {
    broadcaster.broadcastEmailAutomationUpdate({
      type: "email_automation_update", action: "execution_created", targetType: "email_rule_audit", userId: "u1", data: { to: "x@example.com" },
    });
    expect(received(engineer)).toHaveLength(1);
    for (const c of outside) expect(c.send).not.toHaveBeenCalled();
  });
});
