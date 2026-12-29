// @vitest-environment happy-dom
//
// The results step of Import Users: each created user's own temporary
// password is on their row and in the downloaded CSV.

import React, { act } from "react";
import { createRoot, type Root } from "react-dom/client";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import i18n from "@/i18n";
import ImportUsersResults, { type ImportResult } from "../ImportUsersResults";

(globalThis as unknown as { IS_REACT_ACT_ENVIRONMENT: boolean }).IS_REACT_ACT_ENVIRONMENT = true;

const RESULT: ImportResult = {
  success: true,
  created: 2,
  failed: 0,
  skipped: 1,
  results: [
    { rowNumber: 2, email: "ann@acme.example", status: "created", temporaryPassword: "Pw-for-ann" },
    { rowNumber: 3, email: "bob@acme.example", status: "created", temporaryPassword: "Pw-for-bob" },
    { rowNumber: 4, email: "taken@acme.example", status: "skipped", reason: "Email already exists" },
  ],
};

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
  vi.restoreAllMocks();
});

const render = (result: ImportResult) => act(() => root.render(<ImportUsersResults result={result} onClose={() => {}} />));
const rowText = (email: string) =>
  Array.from(container.querySelectorAll("tbody tr")).find((tr) => tr.textContent?.includes(email))?.textContent ?? "";
const downloadButton = () => container.querySelector<HTMLButtonElement>('[data-testid="button-download-passwords"]');

describe("ImportUsersResults", () => {
  it("shows each password on its own user's row", () => {
    render(RESULT);
    expect(rowText("ann@")).toContain("Pw-for-ann");
    expect(rowText("ann@")).not.toContain("Pw-for-bob");
    expect(rowText("bob@")).toContain("Pw-for-bob");
    expect(rowText("taken@")).not.toContain("Pw-for");
  });

  it("downloads one line per created user", async () => {
    let blob: Blob | undefined;
    vi.spyOn(URL, "createObjectURL").mockImplementation((b) => {
      blob = b as Blob;
      return "blob:x";
    });
    vi.spyOn(URL, "revokeObjectURL").mockImplementation(() => {});
    vi.spyOn(HTMLAnchorElement.prototype, "click").mockImplementation(() => {});
    render(RESULT);
    act(() => downloadButton()!.click());
    const lines = (await blob!.text()).replace("\uFEFF", "").split("\r\n");
    expect(lines).toHaveLength(3);
    expect(lines[1]).toBe("ann@acme.example,Pw-for-ann");
    expect(lines[2]).toBe("bob@acme.example,Pw-for-bob");
  });

  it("offers no download when nobody was created", () => {
    render({ ...RESULT, created: 0, results: [RESULT.results[2]] });
    expect(downloadButton()).toBeNull();
  });
});
