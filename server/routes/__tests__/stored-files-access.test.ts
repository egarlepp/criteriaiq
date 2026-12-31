// @vitest-environment node
//
// GET /api/files/<key> serves a file only to someone who may see the account
// or document it belongs to; shared pictures load for every signed-in user.

import { testId } from "../../../test/ids";
import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import express from "express";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import type { AddressInfo } from "node:net";
import type { Server } from "node:http";

interface SessionUser { id: string; role: string; email: string }
interface DocumentRow { gcsPath: string; customerId?: number; accountIds?: number[]; documentType?: string; deletedAt?: Date; uploadedByUserId?: string }

const state = vi.hoisted(() => ({ user: null as SessionUser | null, documents: [] as DocumentRow[] }));

vi.mock("../../storage", () => ({
  storage: {
    getAllCustomersIncludingInactive: async () => [
      { id: testId(7), contactUsers: [{ userId: "buyer-7" }] },
      { id: testId(8), contactUsers: [{ userId: "buyer-8" }] },
    ],
    getUserAccounts: async () => [],
    getProjectIdsWithHiddenArtifacts: async () => [],
    getProjectAccessRows: async () => [],
    getUser: async () => undefined,
    // A partner who was given one project of account 7.
    getAccessibleCustomerIds: async (userId: string) => (userId === "partner" ? [testId(7)] : []),
    getAccountIdsByLogoKey: async (key: string) => (key === "accounts/logos/seven.png" ? [testId(7)] : []),
    getDocumentsByObjectKey: async (key: string) => state.documents.filter((d) => d.gcsPath === key),
  },
}));
vi.mock("../../db", () => ({ db: {} }));
vi.mock("../../lib/files-db", () => ({ isFilesDbReady: () => false }));
vi.mock("../../auth/simpleAuth", () => ({
  isAuthenticated: (_req: unknown, res: express.Response, next: () => void) => {
    if (state.user) next();
    else res.status(401).json({ message: "Unauthorized" });
  },
}));

const { registerMiscRoutes } = await import("../misc-routes");
const { mountBundledAssets } = await import("../../lib/bundled-assets");

const BUYER_7: SessionUser = { id: "buyer-7", role: "Customer", email: "a@example.com" };
const BUYER_8: SessionUser = { id: "buyer-8", role: "Customer", email: "b@example.com" };
const PARTNER: SessionUser = { id: "partner", role: "Partner", email: "p@example.com" };
const STAFF: SessionUser = { id: "staff", role: "Sales", email: "s@example.com" };

const FILES = [
  "system/branding/login_logo/light/logo.png",
  "system/branding/sidebar/light/logo.png",
  "system/email-assets/banner.png",
  "system/flight-deck/banner.png",
  "system/solution-icons/My Icon.png",
  "accounts/logos/seven.png",
  `accounts/${testId(7)}/logo/new.png`,
  `accounts/${testId(7)}/documents/plan.pdf`,
  `accounts/${testId(7)}/documents/orphan.pdf`,
  `accounts/${testId(7)}/support-attachments/log.txt`,
  "system/documents/staff/datasheet.pdf",
  "system/documents/staff/battlecard.pdf",
  "system/documents/staff/deleted.pdf",
  "system/support-attachments/log.txt",
  "system/rich-text/shot.png",
  "other/file.txt",
];

let root: string;
let server: Server;
let baseUrl: string;

beforeAll(async () => {
  root = fs.mkdtempSync(path.join(os.tmpdir(), "stored-files-"));
  const put = (file: string) => {
    fs.mkdirSync(path.dirname(path.join(root, file)), { recursive: true });
    fs.writeFileSync(path.join(root, file), "content");
  };
  for (const key of FILES) put(path.join("uploads", key));
  put("attached_assets/quarantine/upload.pdf");
  put("attached_assets/system/branding/logo.png");
  vi.spyOn(process, "cwd").mockReturnValue(root);

  const app = express();
  mountBundledAssets(app);
  app.use((req, _res, next) => {
    Object.assign(req, { session: state.user ? { user: state.user } : {} });
    next();
  });
  const pass = (_req: unknown, _res: unknown, next: () => void) => next();
  await registerMiscRoutes(app, { upload: { single: () => pass } as never, handleMulterError: pass });
  server = app.listen(0);
  await new Promise((resolve) => server.once("listening", resolve));
  baseUrl = `http://127.0.0.1:${(server.address() as AddressInfo).port}`;
});

afterAll(async () => {
  await new Promise<void>((resolve) => server.close(() => resolve()));
  vi.restoreAllMocks();
  fs.rmSync(root, { recursive: true, force: true });
});

beforeEach(() => {
  state.user = null;
  state.documents = [
    { gcsPath: `accounts/${testId(7)}/documents/plan.pdf`, customerId: testId(7), accountIds: [testId(7)] },
    { gcsPath: "system/documents/staff/datasheet.pdf", accountIds: [], documentType: "Datasheet" },
    { gcsPath: "system/documents/staff/battlecard.pdf", accountIds: [], documentType: "Battlecard" },
    { gcsPath: "system/documents/staff/deleted.pdf", accountIds: [], deletedAt: new Date() },
    { gcsPath: "system/rich-text/shot.png", accountIds: [], uploadedByUserId: "buyer-7" },
  ];
});

const open = async (user: SessionUser | null, key: string) => {
  state.user = user;
  return (await fetch(`${baseUrl}/api/files/${encodeURIComponent(key)}`)).status;
};

describe("GET /api/files/<key>", () => {
  it("shows login-screen branding before sign-in, and nothing else", async () => {
    expect(await open(null, "system/branding/login_logo/light/logo.png")).toBe(200);
    for (const key of FILES.slice(1)) expect(await open(null, key), key).toBe(401);
  });

  it.each(FILES.slice(0, 5))("lets every signed-in user load %s", async (key) => {
    for (const user of [BUYER_7, BUYER_8, PARTNER, STAFF]) expect(await open(user, key)).toBe(200);
  });

  it.each(["accounts/logos/seven.png", `accounts/${testId(7)}/logo/new.png`])("shows the logo %s to its account, its project members and staff", async (key) => {
    expect(await open(BUYER_7, key)).toBe(200);
    expect(await open(PARTNER, key)).toBe(200);
    expect(await open(STAFF, key)).toBe(200);
    expect(await open(BUYER_8, key)).toBe(404);
  });

  it("serves a document by the library's rule", async () => {
    expect(await open(BUYER_7, `accounts/${testId(7)}/documents/plan.pdf`)).toBe(200);
    expect(await open(STAFF, `accounts/${testId(7)}/documents/plan.pdf`)).toBe(200);
    expect(await open(BUYER_8, `accounts/${testId(7)}/documents/plan.pdf`)).toBe(404);
    expect(await open(BUYER_8, "system/documents/staff/datasheet.pdf")).toBe(200);
    expect(await open(BUYER_8, "system/documents/staff/battlecard.pdf")).toBe(404);
    expect(await open(STAFF, "system/documents/staff/battlecard.pdf")).toBe(200);
  });

  it("follows the document when it is moved to another account", async () => {
    state.documents = [{ gcsPath: `accounts/${testId(7)}/documents/plan.pdf`, accountIds: [testId(8)] }];
    expect(await open(BUYER_7, `accounts/${testId(7)}/documents/plan.pdf`)).toBe(404);
    expect(await open(BUYER_8, `accounts/${testId(7)}/documents/plan.pdf`)).toBe(200);
  });

  it("serves support attachments to their account, or to staff when they have none", async () => {
    expect(await open(BUYER_7, `accounts/${testId(7)}/support-attachments/log.txt`)).toBe(200);
    expect(await open(BUYER_8, `accounts/${testId(7)}/support-attachments/log.txt`)).toBe(404);
    expect(await open(STAFF, "system/support-attachments/log.txt")).toBe(200);
    expect(await open(BUYER_7, "system/support-attachments/log.txt")).toBe(404);
  });

  it("serves a rich-text picture to its uploader and staff", async () => {
    expect(await open(BUYER_7, "system/rich-text/shot.png")).toBe(200);
    expect(await open(STAFF, "system/rich-text/shot.png")).toBe(200);
    expect(await open(BUYER_8, "system/rich-text/shot.png")).toBe(404);
  });

  it("refuses deleted, unlinked and unknown files for everyone", async () => {
    for (const key of ["system/documents/staff/deleted.pdf", `accounts/${testId(7)}/documents/orphan.pdf`, "other/file.txt"]) {
      expect(await open(STAFF, key), key).toBe(404);
    }
  });

  it("refuses other spellings of a path", async () => {
    for (const key of [
      `system/branding/login_logo/../../../accounts/${testId(7)}/documents/plan.pdf`,
      `system/branding/../../accounts/${testId(7)}/documents/plan.pdf`,
      `system//branding/../../accounts/${testId(7)}/documents/plan.pdf`,
      "accounts/./7/documents/plan.pdf",
      "accounts//7/documents/plan.pdf",
      "system/branding/..\\..\\accounts\\7\\documents\\plan.pdf",
      `system/branding/%2e%2e/%2e%2e/accounts/${testId(7)}/documents/plan.pdf`,
    ]) {
      expect(await open(BUYER_8, key), key).toBe(404);
      expect(await open(null, key), key).toBe(401);
    }
  });

  it("accepts slashes written plainly in the URL", async () => {
    state.user = BUYER_8;
    expect((await fetch(`${baseUrl}/api/files/system/solution-icons/My%20Icon.png`)).status).toBe(200);
    expect((await fetch(`${baseUrl}/api/files/accounts/${testId(7)}/documents/plan.pdf`)).status).toBe(404);
  });
});

describe("/attached_assets", () => {
  it("serves the shipped pictures and nothing else in the folder", async () => {
    expect((await fetch(`${baseUrl}/attached_assets/system/branding/logo.png`)).status).toBe(200);
    expect((await fetch(`${baseUrl}/attached_assets/quarantine/upload.pdf`)).status).toBe(404);
    expect((await fetch(`${baseUrl}/attached_assets/system/branding/..%2f..%2fquarantine/upload.pdf`)).status).not.toBe(200);
  });
});
