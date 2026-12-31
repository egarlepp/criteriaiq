// @vitest-environment node
//
// Who gets an email about a support request and what it says, through the real
// routes, storage layer and email builder. Only the mail server is a stand-in.
// Real Postgres from DATABASE_URL; skipped without one.

import { shortId } from "@shared/ids";
import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import express from "express";
import multer from "multer";
import type { AddressInfo } from "node:net";
import type { Server } from "node:http";
import { eq, inArray, like } from "drizzle-orm";

const outbox = vi.hoisted(() => [] as Array<{ to: string; subject: string; text?: string; html?: string }>);
const undeliverable = vi.hoisted(() => new Set<string>());
vi.mock("../email/email-sender", async (original) => ({
  ...(await original<typeof import("../email/email-sender")>()),
  getEmailSender: () => ({
    send: async (mail: { to: string; subject: string; text?: string; html?: string }) => {
      if (undeliverable.has(mail.to)) throw new Error("mailbox unavailable");
      outbox.push(mail);
      return { messageId: `test-${outbox.length}`, accepted: [mail.to], rejected: [] };
    },
  }),
}));
// The real service, with each run kept so a test can wait for it.
const sending = vi.hoisted(() => [] as Array<Promise<void>>);
vi.mock("../services/support-request-emails", async (original) => {
  const real = await original<typeof import("../services/support-request-emails")>();
  const kept = (run: Promise<void>) => (sending.push(run), run);
  return {
    emailNewSupportRequest: (...args: Parameters<typeof real.emailNewSupportRequest>) => kept(real.emailNewSupportRequest(...args)),
    emailSupportRequestStatusChange: (...args: Parameters<typeof real.emailSupportRequestStatusChange>) => kept(real.emailSupportRequestStatusChange(...args)),
  };
});
vi.mock("../auth/simpleAuth", async (original) => ({
  ...(await original<typeof import("../auth/simpleAuth")>()),
  isAuthenticated: (_req: unknown, _res: unknown, next: () => void) => next(),
}));

import { db } from "../db";
import { customers, emailConfiguration, emailLogs, supportRequests, userNotifications, users } from "@shared/schema";

const ACCOUNT = "Support Email Test Account";
const PEOPLE = {
  admin: { role: "Admin" },
  engineer: { role: "Engineer" },
  support: { role: "Support" },
  proserv: { role: "ProServ" },
  sales: { role: "Sales" },
  customer: { role: "Customer" },
  partner: { role: "Partner" },
  stranger: { role: "Customer" },
  inactive: { role: "Engineer", isActive: false },
  unapproved: { role: "Support", isApproved: false },
  muted: { role: "Admin", receiveEmails: false },
} as const satisfies Record<string, { role: string; isActive?: boolean; isApproved?: boolean; receiveEmails?: boolean }>;
type Person = keyof typeof PEOPLE;
const NAMES = Object.keys(PEOPLE) as Person[];
const userId = (name: Person) => `support-email-${name}`;
const address = (name: Person) => `${userId(name)}@example.invalid`;

let server: Server;
let baseUrl = "";
let viewer: Person = "customer";
let customerId = 0;

async function cleanup(): Promise<void> {
  const ids = NAMES.map(userId);
  await db.delete(userNotifications).where(inArray(userNotifications.userId, ids));
  await db.delete(supportRequests).where(inArray(supportRequests.submittedByUserId, ids));
  await db.delete(emailLogs).where(like(emailLogs.toEmail, "support-email-%"));
  await db.delete(emailConfiguration).where(eq(emailConfiguration.fromAddress, "support-email-from@example.invalid"));
  await db.delete(customers).where(eq(customers.accountName, ACCOUNT));
  await db.delete(users).where(inArray(users.id, ids));
}

async function send(as: Person, method: string, path: string, body: Record<string, unknown>): Promise<{ status: number; body: { id: number } }> {
  viewer = as;
  const res = await fetch(`${baseUrl}${path}`, { method, headers: { "Content-Type": "application/json" }, body: JSON.stringify(body) });
  return { status: res.status, body: await res.json() };
}

const request = { type: "issue", title: "Sync fails", description: "It stops", priority: "high", applicationPage: "Dashboard" };

/** Everyone who got an email. They go out after the response, so this waits for the sending to end. */
async function recipients(): Promise<string[]> {
  await Promise.all(sending.splice(0));
  return outbox.map((mail) => mail.to).filter((to) => to.startsWith("support-email-")).sort();
}
const mailTo = (name: Person) => outbox.find((mail) => mail.to === address(name));

async function newRequest(as: Person, extra: Record<string, unknown> = {}): Promise<number> {
  const res = await send(as, "POST", "/api/support-requests", { ...request, customerId, ...extra });
  expect(res.status).toBe(201);
  await recipients();
  outbox.length = 0;
  return res.body.id;
}

describe.skipIf(!process.env.DATABASE_URL)("support request emails", () => {
  beforeAll(async () => {
    await cleanup();
    await db.insert(users).values(
      NAMES.map((name) => ({ isActive: true, isApproved: true, receiveEmails: true, ...PEOPLE[name], id: userId(name), email: address(name), firstName: name, lastName: "Tester" })),
    );
    const [customer] = await db
      .insert(customers)
      .values({ accountName: ACCOUNT, contactUsers: [{ userId: userId("customer") }, { userId: userId("partner") }] } as typeof customers.$inferInsert)
      .returning();
    customerId = customer.id;
    await db.insert(emailConfiguration).values({ provider: "custom", server: "mail.example.invalid", fromAddress: "support-email-from@example.invalid", enabled: true });

    const { registerSupportRequestsRoutes } = await import("../routes/support-requests-routes");
    const app = express();
    app.use(express.json());
    app.use((req, _res, next) => {
      Object.assign(req, { session: { user: { id: userId(viewer), role: PEOPLE[viewer].role, email: address(viewer), firstName: viewer, lastName: "Tester" } } });
      next();
    });
    registerSupportRequestsRoutes(app, { supportUpload: multer() });
    server = app.listen(0);
    await new Promise((resolve) => server.once("listening", resolve));
    baseUrl = `http://127.0.0.1:${(server.address() as AddressInfo).port}`;
  });

  afterAll(async () => {
    if (server) await new Promise<void>((resolve) => server.close(() => resolve()));
    await cleanup();
  });

  beforeEach(() => {
    outbox.length = 0;
    undeliverable.clear();
  });

  describe("a new request", () => {
    it("reaches the active Admin, Engineer, ProServ and Support users, and nobody else", async () => {
      expect((await send("customer", "POST", "/api/support-requests", { ...request, customerId })).status).toBe(201);
      expect(await recipients()).toEqual((["admin", "engineer", "proserv", "support"] as const).map(address).sort());
      expect(mailTo("admin")).toMatchObject({ subject: expect.stringMatching(/^New Support Request #[0-9a-f]{8}: Sync fails$/) });
      expect(mailTo("admin")?.text).toContain(`Customer: ${ACCOUNT}`);
      expect(mailTo("admin")?.text).toContain("customer Tester");
    });

    it("isn't sent to the staff member who submitted it", async () => {
      await send("engineer", "POST", "/api/support-requests", { ...request, customerId });
      expect(await recipients()).toEqual((["admin", "proserv", "support"] as const).map(address).sort());
    });

    it("reaches the others when one address fails", async () => {
      undeliverable.add(address("admin"));
      await send("customer", "POST", "/api/support-requests", { ...request, customerId });
      expect(await recipients()).toEqual((["engineer", "proserv", "support"] as const).map(address).sort());
    });

    it("shows what the customer typed as text, not as HTML", async () => {
      await send("customer", "POST", "/api/support-requests", { ...request, customerId, title: '<a href="https://evil.invalid">Click</a>', description: "Costs $& and <img src=x>" });
      await recipients();
      const html = mailTo("admin")?.html ?? "";
      expect(html).not.toContain("<a href=\"https://evil.invalid\"");
      expect(html).not.toContain("<img src=x>");
      expect(html).toContain("Costs $&amp; and &lt;img src=x&gt;");
    });
  });

  describe("a status change", () => {
    it.each(["customer", "partner", "sales"] as const)("reaches a %s submitter without the internal notes or a link", async (submitter) => {
      const id = await newRequest(submitter);
      expect((await send("engineer", "PATCH", `/api/support-requests/${id}`, { status: "In Progress", internalNotes: "STAFF-NOTE", assignedToUserId: userId("support") })).status).toBe(200);
      expect(await recipients()).toEqual([address("support"), address(submitter)].sort());
      const toSubmitter = mailTo(submitter)!;
      expect(toSubmitter.subject).toBe(`Request #${shortId(id)} In Progress: Sync fails`);
      expect(toSubmitter.text).toContain(`Hello ${submitter} Tester`);
      expect(toSubmitter.text).toContain("Previous Status: Not Started");
      for (const part of [toSubmitter.text, toSubmitter.html]) {
        expect(part).not.toContain("STAFF-NOTE");
        expect(part).not.toContain("tab=support-requests");
      }
      const toAssignee = mailTo("support")!;
      expect(toAssignee.text).toContain("Hello support Tester");
      expect(toAssignee.text).toContain("A support request assigned to you has been updated");
      expect(toAssignee.text).toContain("STAFF-NOTE");
      expect(toAssignee.text).toContain("tab=support-requests");
    });

    it("includes the internal notes only when they changed", async () => {
      const id = await newRequest("customer");
      await send("engineer", "PATCH", `/api/support-requests/${id}`, { internalNotes: "STAFF-NOTE", assignedToUserId: userId("support") });
      expect(await recipients()).toEqual([]);
      await send("engineer", "PATCH", `/api/support-requests/${id}`, { status: "Completed", internalNotes: "STAFF-NOTE" });
      await recipients();
      expect(mailTo("support")?.text).toContain("New Status: Completed");
      expect(mailTo("support")?.text).not.toContain("STAFF-NOTE");
    });

    it("isn't sent to the person who made it", async () => {
      const id = await newRequest("engineer");
      await send("engineer", "PATCH", `/api/support-requests/${id}`, { status: "Completed", assignedToUserId: userId("engineer") });
      expect(await recipients()).toEqual([]);
    });

    it("isn't sent to a submitter who can no longer open the account", async () => {
      const id = await newRequest("customer");
      await db.update(supportRequests).set({ submittedByUserId: userId("stranger") }).where(eq(supportRequests.id, id));
      await send("engineer", "PATCH", `/api/support-requests/${id}`, { status: "Completed" });
      expect(await recipients()).toEqual([]);
    });

    it("isn't claimed by an outside user, whose status is ignored", async () => {
      const id = await newRequest("customer");
      expect((await send("customer", "PATCH", `/api/support-requests/${id}`, { title: "New title", status: "Completed" })).status).toBe(200);
      expect(await recipients()).toEqual([]);
    });
  });
});
