import { act } from "react";
import { createRoot, type Root } from "react-dom/client";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { commentLinkPath, parseCommentTargetKey, splitMentions } from "@shared/comments";
import { applyMention, findMentionQuery, matchPeople, mentionedIds } from "../mention-utils";

const api = vi.hoisted(() => vi.fn());
vi.mock("@/lib/queryClient", () => ({ apiRequest: api }));

const { CommentsProvider } = await import("../CommentsProvider");
const { CommentButton } = await import("../CommentButton");

const ANN = { id: "u1", name: "Ann Lee", detail: "Solutions Engineer" };
const ANNA = { id: "u2", name: "Anna Leeds", detail: "Admin" };

describe("mention helpers", () => {
  it("finds the @ being typed, but not an email address", () => {
    expect(findMentionQuery("Hi @an", 6)).toEqual({ start: 3, end: 6, text: "an" });
    expect(findMentionQuery("ann@example", 11)).toBeNull();
  });

  it("matches any part of the name and stops after a finished one", () => {
    expect(matchPeople([ANN, ANNA], "le")).toEqual([ANN, ANNA]);
    expect(matchPeople([ANN, ANNA], "anna l")).toEqual([ANNA]);
    expect(matchPeople([ANN, ANNA], "Ann Lee ")).toEqual([]);
  });

  it("puts the name in place and drops people whose name was removed again", () => {
    expect(applyMention("Hi @an there", { start: 3, end: 6, text: "an" }, "Ann Lee")).toEqual({ text: "Hi @Ann Lee there", caret: 12 });
    expect(mentionedIds("Hi @Ann Lee", [ANN, ANN, ANNA])).toEqual(["u1"]);
  });

  it("splits text at the longest matching name", () => {
    expect(splitMentions("@Ann Lee ask @Ann", ["Ann", "Ann Lee"])).toEqual([
      { text: "@Ann Lee", mention: true }, { text: " ask ", mention: false }, { text: "@Ann", mention: true },
    ]);
  });

  it("round-trips the link to an item", () => {
    expect(commentLinkPath(4, { type: "map_task", id: 9 })).toBe("/project/4?tab=map&comments=map_task:9");
    expect(parseCommentTargetKey("map_task:9")).toEqual({ type: "map_task", id: 9 });
    expect(parseCommentTargetKey("user:9")).toBeNull();
    expect(parseCommentTargetKey(null)).toBeNull();
  });
});

(globalThis as unknown as { IS_REACT_ACT_ENVIRONMENT: boolean }).IS_REACT_ACT_ENVIRONMENT = true;

let container: HTMLDivElement;
let root: Root;

const byTestId = (id: string) => document.querySelector<HTMLElement>(`[data-testid="${id}"]`);

async function page(enabled: boolean) {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  await act(async () =>
    root.render(
      <QueryClientProvider client={client}>
        <CommentsProvider projectId={4} enabled={enabled}>
          <CommentButton type="gap" id={12} name="SSO gap" />
        </CommentsProvider>
      </QueryClientProvider>,
    ),
  );
}

/** Waits inside act, so queries and mutations settle first. */
const until = (check: () => void) => vi.waitFor(() => act(async () => check()));

async function type(input: HTMLTextAreaElement, value: string) {
  await act(async () => {
    Object.getOwnPropertyDescriptor(HTMLTextAreaElement.prototype, "value")!.set!.call(input, value);
    input.setSelectionRange(value.length, value.length);
    input.dispatchEvent(new Event("input", { bubbles: true }));
  });
}

const press = (element: Element, key: string) =>
  act(async () => void element.dispatchEvent(new KeyboardEvent("keydown", { key, bubbles: true, cancelable: true })));

describe("comments on the page", () => {
  beforeEach(() => {
    container = document.createElement("div");
    document.body.appendChild(container);
    root = createRoot(container);
    window.history.replaceState(null, "", "/project/4");
    api.mockReset();
    api.mockImplementation(async (method: string, url: string) => {
      if (method !== "GET") return { id: 1 };
      if (url.endsWith("/counts")) return { "gap:12": 3 };
      if (url.endsWith("/people")) return [ANN, ANNA];
      return { targetName: "SSO gap", comments: [] };
    });
  });

  afterEach(() => {
    act(() => root.unmount());
    container.remove();
  });

  it("draws and asks for nothing when the viewer is not staff, even from a link", async () => {
    window.history.replaceState(null, "", "/project/4?comments=gap:12");
    await page(false);
    expect(byTestId("comment-button-gap-12")).toBeNull();
    expect(byTestId("comments-drawer")).toBeNull();
    expect(api).not.toHaveBeenCalled();
  });

  it("posts a comment with the person picked from the list", async () => {
    await page(true);
    await until(() => expect(byTestId("comment-button-gap-12")?.textContent).toBe("3"));
    await act(async () => byTestId("comment-button-gap-12")!.click());
    await until(() => expect(byTestId("comments-empty")).not.toBeNull());
    const input = byTestId("comment-input") as HTMLTextAreaElement;
    await type(input, "@lee");
    await until(() => expect(byTestId("mention-list")?.children).toHaveLength(2));
    await press(input, "Enter");
    expect(input.value).toBe("@Ann Lee ");
    await type(input, "@Ann Lee please check");
    await press(input, "Enter");
    await until(() =>
      expect(api).toHaveBeenCalledWith("POST", "/api/projects/4/comments", {
        targetType: "gap", targetId: 12, body: "@Ann Lee please check", parentId: undefined, mentionedUserIds: ["u1"],
      }));
    expect(input.value).toBe("");
  });

  it("opens from a notification's link and clears it on close", async () => {
    window.history.replaceState(null, "", "/project/4?tab=gaps&comments=gap:12");
    await page(true);
    await until(() => expect(byTestId("comments-drawer")).not.toBeNull());
    await press(byTestId("comment-input")!, "Escape");
    await until(() => expect(byTestId("comments-drawer")).toBeNull());
    expect(window.location.search).toBe("?tab=gaps");
  });

  it("closes only the list of names on the first Escape", async () => {
    window.history.replaceState(null, "", "/project/4?comments=gap:12");
    await page(true);
    await until(() => expect(byTestId("comment-input")).not.toBeNull());
    const input = byTestId("comment-input") as HTMLTextAreaElement;
    await type(input, "@lee");
    await until(() => expect(byTestId("mention-list")).not.toBeNull());
    await press(input, "Escape");
    expect(byTestId("mention-list")).toBeNull();
    expect(byTestId("comments-drawer")).not.toBeNull();
    expect(input.value).toBe("@lee");
  });
});
