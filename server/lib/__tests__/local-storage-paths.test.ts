// @vitest-environment node
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { afterAll, beforeAll, describe, expect, it, vi } from "vitest";

let root: string;
let storage: typeof import("../cloud-storage");

beforeAll(async () => {
  root = fs.mkdtempSync(path.join(os.tmpdir(), "local-storage-"));
  vi.spyOn(process, "cwd").mockReturnValue(root);
  vi.resetModules();
  storage = await import("../cloud-storage");
  fs.writeFileSync(path.join(root, "source.txt"), "hello");
});

afterAll(() => {
  vi.restoreAllMocks();
  fs.rmSync(root, { recursive: true, force: true });
});

const source = () => path.join(root, "source.txt");

describe("local file storage", () => {
  it("keeps an upload inside the uploads folder", async () => {
    await storage.uploadFile(source(), "documents/a.txt", "text/plain");
    expect(fs.readFileSync(path.join(root, "uploads/documents/a.txt"), "utf8")).toBe("hello");
  });

  it("refuses to write outside the uploads folder", async () => {
    await expect(storage.uploadFile(source(), "../escaped.txt", "text/plain")).rejects.toThrow();
    expect(fs.existsSync(path.join(root, "escaped.txt"))).toBe(false);
  });

  it("refuses to delete outside the uploads folder", async () => {
    await expect(storage.deleteFile("../source.txt")).rejects.toThrow();
    expect(fs.existsSync(source())).toBe(true);
  });
});
