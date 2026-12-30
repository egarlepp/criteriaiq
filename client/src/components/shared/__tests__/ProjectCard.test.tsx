// @vitest-environment happy-dom
//
// The progress ring: staff see progress by Internal Project Status, outside
// users (who don't receive it) the share of success criteria met.
import { act } from "react";
import { createRoot, type Root } from "react-dom/client";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("react-i18next", () => ({ useTranslation: () => ({ t: (key: string) => key }) }));
vi.mock("@/components/value-journey/JourneyStageTrack", () => ({ JourneyStageTrack: () => null }));

import { ProjectCard } from "../ProjectCard";

(globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }).IS_REACT_ACT_ENVIRONMENT = true;

let host: HTMLDivElement;
let root: Root;

beforeEach(() => {
  host = document.createElement("div");
  root = createRoot(host);
});
afterEach(() => act(() => root.unmount()));

const successCriteria = [{ status: "complete" }, { status: "complete" }, { status: "pending" }, { status: "pending", isActive: false }];

function ring(props: Partial<Parameters<typeof ProjectCard>[0]>) {
  act(() =>
    root.render(
      <ProjectCard
        project={{ id: 1, successCriteria, ...props.project }}
        customerStatusConfig={{ name: "On Time", color: "#15803d" }}
        onViewProject={() => {}}
        {...props}
      />,
    ),
  );
  return host.querySelector("svg + div span") as HTMLElement;
}

describe("ProjectCard ring", () => {
  it("shows outside users the share of criteria met, in the account status color", () => {
    const label = ring({ showInternalStatus: false });
    expect(label.textContent).toBe("67%");
    expect(label.getAttribute("style")).toContain("#15803d");
  });

  it("shows 0% without criteria", () => {
    expect(ring({ showInternalStatus: false, project: { id: 1, successCriteria: [] } }).textContent).toBe("0%");
  });

  it("shows outside users no ring when the criteria aren't shared with them", () => {
    expect(ring({ showInternalStatus: false, project: { id: 1 } })).toBeNull();
    expect(host.textContent).not.toContain("%");
  });

  it("drops the journey stages heading when the stages aren't shown", () => {
    ring({});
    expect(host.textContent).toContain("projectCard.journeyStages");
    ring({ showJourneyStages: false });
    expect(host.textContent).not.toContain("projectCard.journeyStages");
  });

  it("keeps the status-based progress for staff", () => {
    const label = ring({ project: { id: 1, status: "In Progress", successCriteria }, statusConfig: { name: "In Progress", color: "#2563eb" } });
    expect(label.textContent).toBe("40%");
    expect(label.getAttribute("style")).toContain("#2563eb");
  });
});
