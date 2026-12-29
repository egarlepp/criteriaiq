// @vitest-environment happy-dom
//
// Choosing a valid CSV in Import Users reaches the preview step.

import React, { act } from "react";
import { createRoot, type Root } from "react-dom/client";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import i18n from "@/i18n";

vi.mock("@/hooks/useAuth", () => ({ useAuth: () => ({ user: { id: "a1", role: "Admin" } }) }));

const { default: ImportUsersDialog } = await import("../ImportUsersDialog");

(globalThis as unknown as { IS_REACT_ACT_ENVIRONMENT: boolean }).IS_REACT_ACT_ENVIRONMENT = true;

let container: HTMLDivElement;
let root: Root;

beforeEach(async () => {
  await i18n.changeLanguage("en-US");
  container = document.createElement("div");
  document.body.appendChild(container);
  root = createRoot(container);
});

afterEach(() => {
  act(() => root.unmount());
  container.remove();
});

describe("ImportUsersDialog preview", () => {
  it("lists the parsed users after a CSV is chosen", async () => {
    const client = new QueryClient({ defaultOptions: { queries: { queryFn: async () => [], retry: false } } });
    await act(async () => {
      root.render(
        <QueryClientProvider client={client}>
          <ImportUsersDialog isOpen onClose={() => {}} />
        </QueryClientProvider>,
      );
    });
    const input = document.querySelector<HTMLInputElement>('input[type="file"]')!;
    const csv = "firstName,lastName,email,role,title,department,region\nAnn,Test,ann@acme.example,Customer,Analyst,IT,Europe";
    Object.defineProperty(input, "files", { value: [new File([csv], "users.csv", { type: "text/csv" })] });
    act(() => {
      input.dispatchEvent(new Event("change", { bubbles: true }));
    });
    await vi.waitFor(async () => {
      await act(async () => {});
      expect(document.body.textContent).toContain("ann@acme.example");
    });
  });
});
