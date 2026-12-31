// @vitest-environment node
//
// Staff comments through their real routes, storage and Postgres
// (DATABASE_URL; skipped without one):
//  - Customer, Partner and Guest users are refused on every route, even when
//    they have edit access to the project, and API keys are too.
//  - Staff need access to the project; an item of another project answers 404.
//  - Only staff who can open the project can be mentioned, and each person is
//    told once. Nobody outside the company is ever told, including someone
//    whose role changed after the notification was written.

import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import express from "express";
import type { AddressInfo } from "node:net";
import type { Server } from "node:http";
import { eq, inArray } from "drizzle-orm";
import { db } from "../db";
import {
  activityLogs, comments, mapPhases, mapSteps, mapTasks, projectGaps, projects, successCriteria, userNotifications, users,
} from "@shared/schema";
import { storage } from "../storage";
import { testId } from "../../test/ids";
import type { CommentThreadView } from "@shared/comments";

vi.mock("../auth/simpleAuth", () => ({ isAuthenticated: (_req: unknown, _res: unknown, next: () => void) => next() }));

const id = (name: string) => `comments-test-${name}`;
const PEOPLE = {
  admin: "Admin", author: "Engineer", primary: "Engineer", assignee: "Engineer", sales: "Sales", salesListed: "Sales",
  customer: "Customer", partner: "Partner", guest: "Guest",
} as const;
type Person = keyof typeof PEOPLE;

let server: Server;
let baseUrl = "";
let viewer: Person = "author";
let apiKey = false;
let projectId = "";
let otherProjectId = "";
const target = { gap: "", criterion: "", map_task: "" };

async function call(who: Person, method: string, path: string, body?: unknown) {
  viewer = who;
  const res = await fetch(`${baseUrl}/api/projects/${path}`, {
    method,
    headers: { "Content-Type": "application/json" },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const text = await res.text();
  return { status: res.status, json: text ? JSON.parse(text) : null };
}

const post = (who: Person, body: Record<string, unknown>, project = projectId) =>
  call(who, "POST", `${project}/comments`, { targetType: "project", targetId: project, body: "Hello", ...body });
const thread = async (type: string, targetId: string): Promise<CommentThreadView> =>
  (await call("author", "GET", `${projectId}/comments?targetType=${type}&targetId=${targetId}`)).json;
const told = async () =>
  (await db.select().from(userNotifications).where(inArray(userNotifications.projectId, [projectId, otherProjectId])))
    .map((row) => `${row.userId.replace(id(""), "")}:${row.kind}`)
    .sort();

describe.skipIf(!process.env.DATABASE_URL)("staff comments", () => {
  beforeAll(async () => {
    await db.insert(users).values(
      Object.entries(PEOPLE).map(([name, role]) => ({
        id: id(name), email: `${id(name)}@example.invalid`, firstName: name, lastName: "Test", role, isActive: true, isApproved: true,
      })),
    );
    const outsiders = (["customer", "partner", "guest"] as const).map((name) => ({
      userId: id(name), userEmail: `${id(name)}@example.invalid`, permission: "Edit",
    }));
    const values = { customerName: "Comments test", solutionName: "Test", primaryEngineerId: id("primary") };
    const rows = await db.insert(projects).values([
      { ...values, name: "One", customerUsers: outsiders, additionalAccess: [{ userId: id("salesListed"), permission: "View" }] },
      { ...values, name: "Two" },
    ] as Array<typeof projects.$inferInsert>).returning({ id: projects.id });
    [projectId, otherProjectId] = rows.map((row) => row.id);
    const [gap] = await db.insert(projectGaps).values({
      projectId, gapName: "Gap", impactedSolution: "Test", gapType: "Feature", description: "A gap", status: "Submitted", criticality: "Blocker",
    }).returning();
    const [criterion] = await db.insert(successCriteria).values({ projectId, criterion: "Criterion" }).returning();
    const [phase] = await db.insert(mapPhases).values({ projectId, name: "Phase" } as typeof mapPhases.$inferInsert).returning();
    const [step] = await db.insert(mapSteps).values({ projectId, phaseId: phase.id, name: "Step" } as typeof mapSteps.$inferInsert).returning();
    const [task] = await db.insert(mapTasks).values({
      projectId, phaseId: phase.id, stepId: step.id, name: "Task", assignedToUserId: id("assignee"),
    }).returning();
    Object.assign(target, { gap: gap.id, criterion: criterion.id, map_task: task.id });

    const { registerCommentsRoutes } = await import("../routes/comments-routes");
    const app = express();
    app.use(express.json());
    app.use((req, _res, next) => {
      Object.assign(req, {
        session: { user: { id: id(viewer), role: PEOPLE[viewer], email: `${id(viewer)}@example.invalid` } },
        ...(apiKey ? { apiKeyContext: { keyId: testId(1) } } : {}),
      });
      next();
    });
    registerCommentsRoutes(app);
    server = app.listen(0);
    await new Promise((resolve) => server.once("listening", resolve));
    baseUrl = `http://127.0.0.1:${(server.address() as AddressInfo).port}`;
  });

  beforeEach(async () => {
    apiKey = false;
    await db.delete(comments);
    await db.delete(userNotifications);
  });

  afterAll(async () => {
    await new Promise<void>((resolve) => server.close(() => resolve()));
    await db.delete(projects).where(inArray(projects.id, [projectId, otherProjectId]));
    await db.delete(users).where(inArray(users.id, Object.keys(PEOPLE).map(id)));
  });

  const everyRoute = (who: Person, commentId: string) =>
    Promise.all([
      ["GET", `${projectId}/comments?targetType=project&targetId=${projectId}`],
      ["GET", `${projectId}/comments/counts`],
      ["GET", `${projectId}/comments/people`],
      ["POST", `${projectId}/comments`],
      ["DELETE", `${projectId}/comments/${commentId}`],
    ].map(async ([method, path]) =>
      (await call(who, method, path, method === "POST" ? { targetType: "project", targetId: projectId, body: "Hi" } : undefined)).status));

  it.each(["customer", "partner", "guest"] as const)("refuses a %s with edit access to the project", async (who) => {
    const { json } = await post("author", {});
    expect(await everyRoute(who, json.id)).toEqual([403, 403, 403, 403, 403]);
  });

  it("refuses API keys and staff who can't open the project", async () => {
    const { json } = await post("author", {});
    expect(await everyRoute("sales", json.id)).toEqual([403, 403, 403, 403, 403]);
    apiKey = true;
    expect(await everyRoute("admin", json.id)).toEqual([403, 403, 403, 403, 403]);
  });

  it("keeps each item's comments apart and counts them", async () => {
    for (const [type, targetId] of Object.entries(target)) {
      expect((await post("author", { targetType: type, targetId, body: `On ${type}` })).status).toBe(201);
    }
    await post("salesListed", { body: "On project" });
    for (const [type, targetId] of Object.entries({ ...target, project: projectId })) {
      expect((await thread(type, targetId)).comments.map((comment) => comment.body)).toEqual([`On ${type}`]);
    }
    expect((await call("author", "GET", `${projectId}/comments/counts`)).json).toEqual({
      [`project:${projectId}`]: 1, [`gap:${target.gap}`]: 1, [`criterion:${target.criterion}`]: 1, [`map_task:${target.map_task}`]: 1,
    });
  });

  it("answers 404 for an item, a parent or a comment of somewhere else", async () => {
    const { json } = await post("author", { targetType: "gap", targetId: target.gap });
    expect((await post("author", { targetType: "gap", targetId: target.gap }, otherProjectId)).status).toBe(404);
    expect((await call("author", "GET", `${otherProjectId}/comments?targetType=gap&targetId=${target.gap}`)).status).toBe(404);
    expect((await call("author", "DELETE", `${otherProjectId}/comments/${json.id}`)).status).toBe(404);
    expect((await post("author", { parentId: json.id })).status).toBe(404);
  });

  it("moves a gap's comments with the gap", async () => {
    await post("author", { targetType: "gap", targetId: target.gap });
    await db.update(projectGaps).set({ projectId: otherProjectId }).where(eq(projectGaps.id, target.gap));
    try {
      expect(await storage.getCommentCounts(projectId)).toEqual({});
      expect(await storage.getCommentCounts(otherProjectId)).toEqual({ [`gap:${target.gap}`]: 1 });
    } finally {
      await db.update(projectGaps).set({ projectId }).where(eq(projectGaps.id, target.gap));
    }
  });

  it("allows one level of replies, and lets the author or an Admin delete", async () => {
    const first = (await post("author", { body: "First" })).json.id;
    const reply = (await post("primary", { body: "Reply", parentId: first })).json.id;
    expect((await post("author", { parentId: reply })).status).toBe(404);
    expect((await call("primary", "DELETE", `${projectId}/comments/${first}`)).status).toBe(403);

    expect((await call("author", "DELETE", `${projectId}/comments/${first}`)).status).toBe(204);
    // The deleted comment stays while it has a reply, without its text.
    expect((await thread("project", projectId)).comments.map(({ body, deletedAt }) => [body, deletedAt !== null])).toEqual([["", true], ["Reply", false]]);
    expect((await call("admin", "DELETE", `${projectId}/comments/${reply}`)).status).toBe(204);
    expect((await thread("project", projectId)).comments).toEqual([]);
  });

  it("offers and accepts only staff who can open the project as mentions", async () => {
    const people = (await call("author", "GET", `${projectId}/comments/people`)).json.map((person: { id: string }) => person.id);
    expect(people).toEqual(expect.arrayContaining(["admin", "author", "primary", "assignee", "salesListed"].map(id)));
    for (const name of ["sales", "customer", "partner", "guest"] as const) {
      expect(people).not.toContain(id(name));
      expect((await post("author", { mentionedUserIds: [id(name)] })).status).toBe(400);
    }
    expect(await db.select().from(comments)).toEqual([]);
  });

  it("tells each person once: the mentioned, the thread, or who works on the item", async () => {
    await post("author", { targetType: "map_task", targetId: target.map_task });
    await vi.waitFor(async () => expect(await told()).toEqual(["assignee:comment_posted"]));
    await db.delete(userNotifications);

    const first = (await post("author", { body: "@primary Test look", mentionedUserIds: [id("primary")] })).json.id;
    await vi.waitFor(async () => expect(await told()).toEqual(["primary:comment_mention"]));
    await db.delete(userNotifications);

    await post("primary", { parentId: first, mentionedUserIds: [id("salesListed")] });
    await vi.waitFor(async () => expect(await told()).toEqual(["author:comment_reply", "salesListed:comment_mention"]));
    // Nothing reaches the activity log, which customers can read in part.
    expect(await db.select().from(activityLogs).where(eq(activityLogs.projectId, projectId))).toEqual([]);
  });

  it("never tells an outside user, even one assigned to the task", async () => {
    await db.update(mapTasks).set({ assignedToUserId: id("customer") }).where(eq(mapTasks.id, target.map_task));
    try {
      await post("author", { targetType: "map_task", targetId: target.map_task, mentionedUserIds: [id("primary")] });
      await vi.waitFor(async () => expect(await told()).toContain("primary:comment_mention"));
      await new Promise((resolve) => setTimeout(resolve, 200));
      expect(await told()).toEqual(["primary:comment_mention"]);
    } finally {
      await db.update(mapTasks).set({ assignedToUserId: id("assignee") }).where(eq(mapTasks.id, target.map_task));
    }
  });

  it("hides comment notifications from someone who became an outside user, and removes them with the comment", async () => {
    const commentId = (await post("author", { mentionedUserIds: [id("primary")] })).json.id;
    await vi.waitFor(async () => expect(await told()).toHaveLength(1));
    const seen = async () => [
      (await storage.listUserNotifications(id("primary"))).length,
      await storage.countUnreadUserNotifications(id("primary")),
      (await storage.listUndigestedNotifications(id("primary"))).length,
    ];
    expect(await seen()).toEqual([1, 1, 1]);
    await db.update(users).set({ role: "Partner" }).where(eq(users.id, id("primary")));
    try {
      expect(await seen()).toEqual([0, 0, 0]);
    } finally {
      await db.update(users).set({ role: "Engineer" }).where(eq(users.id, id("primary")));
    }
    await call("author", "DELETE", `${projectId}/comments/${commentId}`);
    expect(await told()).toEqual([]);
  });
});
