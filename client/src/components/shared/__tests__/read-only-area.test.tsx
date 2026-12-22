// @vitest-environment happy-dom
import { act, useState, type ReactNode } from "react";
import { createRoot, type Root } from "react-dom/client";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

const { auth } = vi.hoisted(() => ({ auth: { user: null as { demoLogin: string | null } | null } }));
vi.mock("react-i18next", () => ({ useTranslation: () => ({ t: (key: string) => key }) }));
vi.mock("@/hooks/useAuth", () => ({ useAuth: () => auth }));

import { Dialog, DialogTrigger } from "@/components/ui/dialog";
import { DemoLoginReadOnly, ReadOnlyArea } from "../read-only-area";

(globalThis as unknown as { IS_REACT_ACT_ENVIRONMENT: boolean }).IS_REACT_ACT_ENVIRONMENT = true;

let container: HTMLDivElement;
let root: Root;

beforeEach(() => {
  container = document.createElement("div");
  document.body.appendChild(container);
  root = createRoot(container);
});

afterEach(() => {
  act(() => root.unmount());
  container.remove();
});

const render = (node: ReactNode) => act(() => root.render(node));
const get = (testId: string) => container.querySelector<HTMLElement>(`[data-testid="${testId}"]`)!;
const inert = (testId: string) => get(testId).hasAttribute("inert");

describe("ReadOnlyArea", () => {
  it("locks what changes settings and leaves what changes the view", () => {
    render(
      <ReadOnlyArea>
        <button data-testid="save">Save</button>
        <input data-testid="name" />
        <select data-testid="pick" />
        <button role="switch" data-testid="switch" />
        <button role="combobox" aria-expanded="false" data-testid="combobox" />
        <button aria-haspopup="menu" aria-expanded="false" data-testid="menu" />
        <button role="tab" data-testid="tab" />
        <button aria-expanded="false" data-testid="expander" />
        <div data-view-control=""><input data-testid="search" /></div>
        <table><thead><tr><th><button data-testid="sort" /></th></tr></thead></table>
      </ReadOnlyArea>,
    );
    for (const id of ["save", "name", "pick", "switch", "combobox", "menu"]) expect(inert(id), id).toBe(true);
    for (const id of ["tab", "expander", "search", "sort"]) expect(inert(id), id).toBe(false);
    expect(get("read-only-note").textContent).toBe("admin.demoReadOnly.note");
  });

  it("keeps a dialog closed when the trigger is an element around its button", () => {
    render(
      <ReadOnlyArea>
        <Dialog>
          <DialogTrigger asChild><div data-testid="trigger"><button data-testid="edit" /></div></DialogTrigger>
        </Dialog>
      </ReadOnlyArea>,
    );
    expect(inert("trigger")).toBe(true);
    expect(inert("edit")).toBe(true);
  });

  it("locks controls that appear later", async () => {
    function Page() {
      const [open, setOpen] = useState(false);
      return (
        <>
          <button aria-expanded={open} data-testid="expander" onClick={() => setOpen(true)} />
          {open && <button data-testid="later" />}
        </>
      );
    }
    render(<ReadOnlyArea><Page /></ReadOnlyArea>);
    act(() => get("expander").click());
    await vi.waitFor(() => expect(inert("later")).toBe(true));
  });

  it("doesn't let a label toggle a locked checkbox", () => {
    const onChange = vi.fn();
    render(
      <ReadOnlyArea>
        <label data-testid="label"><input type="checkbox" onChange={onChange} /> On</label>
      </ReadOnlyArea>,
    );
    act(() => get("label").click());
    expect(onChange).not.toHaveBeenCalled();
  });
});

describe("DemoLoginReadOnly", () => {
  const page = (readOnly?: boolean) => render(<DemoLoginReadOnly readOnly={readOnly}><button data-testid="save" /></DemoLoginReadOnly>);

  it("locks the page for a demo login only", () => {
    auth.user = { demoLogin: null };
    page();
    expect(inert("save")).toBe(false);
    auth.user = { demoLogin: "admin" };
    page();
    expect(inert("save")).toBe(true);
  });

  it("leaves a page the demo login may change", () => {
    auth.user = { demoLogin: "admin" };
    page(false);
    expect(inert("save")).toBe(false);
  });
});
