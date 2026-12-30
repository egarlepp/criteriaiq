// @vitest-environment happy-dom
//
// Outside users get no tile for a tab that no active project shares with
// them; staff always get every tile.
import { act } from "react";
import { createRoot, type Root } from "react-dom/client";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("react-i18next", () => ({ useTranslation: () => ({ t: (key: string) => key, i18n: { language: "en-US" } }) }));
vi.mock("../PortalMessagesCard", () => ({ PortalMessagesCard: () => null, useProjectMessageUnread: () => new Map() }));
vi.mock("../RoadmapChart", () => ({ RoadmapChart: () => null }));
vi.mock("../WorkspaceCalendarCard", () => ({ WorkspaceCalendarCard: () => null }));
vi.mock("../WorkspaceAside", () => ({ WorkspaceTodoList: () => <div data-testid="todos" /> }));
vi.mock("@/components/value-journey/use-value-journey", () => ({ useProjectJourneys: () => new Map() }));

import { PortalWorkspaceHome, type PortalProject } from "../PortalWorkspaceHome";

(globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }).IS_REACT_ACT_ENVIRONMENT = true;

let host: HTMLDivElement;
let root: Root;

beforeEach(() => {
  host = document.createElement("div");
  root = createRoot(host);
});
afterEach(() => act(() => root.unmount()));

const project = (id: number, tabs: Record<string, boolean>): PortalProject => ({ id, name: `P${id}`, isClosed: false, deliverablesVisibility: { cardVisible: true, tabs } });

function shown(projects: PortalProject[], isExternalViewer = true): string[] {
  act(() =>
    root.render(
      <PortalWorkspaceHome
        accountName="Acme"
        projects={projects}
        actions={[]}
        actionsLoading={false}
        isExternalViewer={isExternalViewer}
        onOpenProject={() => {}}
        projectHref={(id) => `/project/${id}`}
        timezone="UTC"
      />,
    ),
  );
  return ["portal-tile-active", "portal-tile-waiting", "portal-tile-deadline", "portal-tile-criteria", "todos"].filter((id) =>
    host.querySelector(`[data-testid="${id}"]`),
  );
}

describe("PortalWorkspaceHome tiles", () => {
  it("leaves out what no active project shares", () => {
    expect(shown([project(1, { map: false })])).toEqual(["portal-tile-active", "portal-tile-criteria"]);
    expect(shown([project(1, { "success-criteria": false })])).toEqual(["portal-tile-active", "portal-tile-waiting", "portal-tile-deadline", "todos"]);
  });

  it("keeps a tile while one active project shares the tab", () => {
    expect(shown([project(1, { map: false, "success-criteria": false }), project(2, {})])).toHaveLength(5);
  });

  it("shows staff everything", () => {
    expect(shown([project(1, { map: false, "success-criteria": false })], false)).toHaveLength(5);
  });
});
