// @vitest-environment node
//
// Live updates: outside users never receive internal values.

import { beforeEach, describe, expect, it, vi } from "vitest";
import type { WebSocketServer } from "ws";
import { WebSocketBroadcaster } from "../websocket-broadcaster";

function client(userRole: string, projects: number[] = [1]) {
  return { readyState: 1, userId: userRole, userRole, authorizedProjects: new Set(projects), send: vi.fn() };
}

const engineer = client("Engineer");
const outside = ["Customer", "Guest", "Partner"].map((role) => client(role));
const broadcaster = new WebSocketBroadcaster({ clients: new Set([engineer, ...outside]) } as unknown as WebSocketServer);
const received = (c: ReturnType<typeof client>) => c.send.mock.calls.map(([text]) => JSON.parse(text as string));

beforeEach(() => {
  for (const c of [engineer, ...outside]) c.send.mockClear();
});

describe("WebSocketBroadcaster", () => {
  it("tells outside users that a project changed, not what changed", () => {
    broadcaster.broadcastMapUpdate({
      type: "map_update", action: "updated", targetType: "map_project", targetId: 1, projectId: 1, userId: "u1",
      data: { dimension: "internal", statusId: "Closed Lost" },
    });
    expect(received(engineer)[0].data).toEqual({ dimension: "internal", statusId: "Closed Lost" });
    for (const c of outside) expect(received(c)[0]).toMatchObject({ projectId: 1, data: {} });
  });

  it("tells outside users a MAP task changed, but not how", () => {
    broadcaster.broadcastTaskUpdate("updated", { id: 5, projectId: 1, name: "Install", status: "complete" }, "u1");
    for (const c of outside) expect(received(c)[0]).toMatchObject({ projectId: 1, targetId: 5, data: {} });
    expect(received(engineer)[0].data.task).toMatchObject({ id: 5, status: "complete" });
  });

  it("sends email automation updates to staff only", () => {
    broadcaster.broadcastEmailAutomationUpdate({
      type: "email_automation_update", action: "execution_created", targetType: "email_rule_audit", userId: "u1", data: { to: "x@example.com" },
    });
    expect(received(engineer)).toHaveLength(1);
    for (const c of outside) expect(c.send).not.toHaveBeenCalled();
  });
});
