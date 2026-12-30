// @vitest-environment happy-dom
import { act } from "react";
import { createRoot, type Root } from "react-dom/client";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { Route } from "wouter";

const auth = vi.hoisted(() => ({ role: "Customer" }));
vi.mock("@/hooks/useAuth", () => ({ useAuth: () => ({ user: { id: "u", role: auth.role } }) }));

import { StaffPage } from "../staff-page";

(globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }).IS_REACT_ACT_ENVIRONMENT = true;

let host: HTMLDivElement;
let root: Root;

beforeEach(() => {
  host = document.createElement("div");
  root = createRoot(host);
});

afterEach(() => act(() => root.unmount()));

function open(role: string, url: string) {
  auth.role = role;
  window.history.replaceState(null, "", url);
  act(() =>
    root.render(
      <>
        <Route path="/"><StaffPage><p>dashboard</p></StaffPage></Route>
        <Route path="/account"><p>portal</p></Route>
      </>,
    ),
  );
}

describe("StaffPage", () => {
  it.each(["Customer", "Partner", "Guest"])("sends a %s to the Account Portal and keeps the query", (role) => {
    open(role, "/?profile=security");
    expect(host.textContent).toBe("portal");
    expect(window.location.search).toBe("?profile=security");
  });

  it.each(["Admin", "Engineer", "Sales"])("shows the page to a %s", (role) => {
    open(role, "/");
    expect(host.textContent).toBe("dashboard");
  });
});
