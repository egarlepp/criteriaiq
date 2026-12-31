// @vitest-environment happy-dom
//
// Live MAP updates refresh everything on screen that is worked out from the
// plan, for the project the hook watches (or every project when given none).

import { act } from "react";
import { createRoot, type Root } from "react-dom/client";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { WebSocketManager } from "@/lib/websocket-manager";
import { useMapRealtime } from "../useMapRealtime";

(globalThis as unknown as { IS_REACT_ACT_ENVIRONMENT: boolean }).IS_REACT_ACT_ENVIRONMENT = true;

const manager = WebSocketManager.getInstance();
const receive = (message: { type: string }) => {
  manager.emit("message", message);
  manager.emit(message.type, message);
};
const mapUpdate = (projectId: number, targetId: number) => ({
  type: "map_update", action: "updated", targetType: "map_task", targetId, projectId, userId: "u", data: {}, timestamp: `t${targetId}`,
});

let queryClient: QueryClient;
let root: Root;
function Watcher({ projectId }: { projectId?: number }) {
  useMapRealtime({ projectId });
  return null;
}
const watch = (projectId?: number) =>
  act(() => root.render(<QueryClientProvider client={queryClient}><Watcher projectId={projectId} /></QueryClientProvider>));
const refreshed = (spy: ReturnType<typeof vi.spyOn>) =>
  spy.mock.calls.map(([filters]: unknown[]) => JSON.stringify((filters as { queryKey: unknown }).queryKey));

beforeEach(() => {
  vi.useFakeTimers();
  vi.spyOn(manager, "connect").mockResolvedValue();
  vi.spyOn(console, "log").mockImplementation(() => {});
  queryClient = new QueryClient();
  root = createRoot(document.createElement("div"));
});
afterEach(() => {
  act(() => root.unmount());
  vi.runAllTimers();
  vi.useRealTimers();
  vi.restoreAllMocks();
});

describe("useMapRealtime", () => {
  it("refreshes the plan and what is worked out from it, even when another message follows at once", () => {
    const spy = vi.spyOn(queryClient, "invalidateQueries");
    watch(7);
    act(() => {
      receive(mapUpdate(7, 101));
      receive({ type: "email_automation_update" });
    });
    act(() => void vi.advanceTimersByTime(150));
    expect(refreshed(spy)).toEqual(expect.arrayContaining([
      '["/api/projects",7,"map"]',
      '["/api/projects",7,"customer-actions"]',
      '["/api/customer-actions"]',
      '["/api/projects/7/journey"]',
      '["map-analytics",7]',
      '["project-activities",7]',
    ]));
  });

  it("ignores other projects when given one, and follows all of them when not", () => {
    const spy = vi.spyOn(queryClient, "invalidateQueries");
    watch(7);
    act(() => receive(mapUpdate(8, 102)));
    act(() => void vi.advanceTimersByTime(150));
    expect(spy).not.toHaveBeenCalled();

    watch();
    act(() => receive(mapUpdate(8, 103)));
    act(() => void vi.advanceTimersByTime(150));
    expect(refreshed(spy)).toContain('["/api/projects",8,"map"]');
  });
});
