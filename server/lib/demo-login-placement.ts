// Demo Mode: puts the demo logins (Demo Admin, Demo Engineer) on the demo
// projects, so a visitor who signs in with one sees "my projects" views and
// a bell with something in it, the same way the presenter does.
//
// - Demo Engineer supports the projects the presenter isn't on, Demo Admin
//   the ones the presenter is (the seeder puts the presenter on every other
//   project), so each login is on about half the demo projects.
// - Each login gets a copy of the bell notifications on its projects.
//
// Runs at the end of a seed and when a demo login is created while demo
// data exists. It is idempotent: a login already on a project is left as is.
// Everything it writes hangs off a demo project and goes with it on wipe.
// See docs/admin/demo-mode.md "Demo logins".

import { and, asc, eq, isNotNull, ne } from "drizzle-orm";
import { db } from "../db";
import { projects, userNotifications, users } from "@shared/schema";
import type { DemoLoginKind } from "@shared/demo-login";

/**
 * Pure: which demo login kind supports the demo project at this position
 * (0-based, projects in id order). The seeder puts the presenter on the
 * even positions, so Demo Engineer takes the odd ones.
 */
export function demoLoginKindForProject(position: number): DemoLoginKind {
  return position % 2 === 0 ? "admin" : "engineer";
}

export interface DemoLoginPlacement {
  projects: number;
  notifications: number;
}

/** Adds every demo login to its share of the demo projects. */
export async function placeDemoLoginsOnDemoProjects(): Promise<DemoLoginPlacement> {
  const logins = await db
    .select({ id: users.id, kind: users.demoLogin })
    .from(users)
    .where(isNotNull(users.demoLogin));
  const result: DemoLoginPlacement = { projects: 0, notifications: 0 };
  if (logins.length === 0) return result;

  const demoProjects = await db
    .select({ id: projects.id, supportingEngineers: projects.supportingEngineers })
    .from(projects)
    .where(eq(projects.isDemo, true))
    .orderBy(asc(projects.createdAt), asc(projects.id));

  for (let position = 0; position < demoProjects.length; position++) {
    const project = demoProjects[position];
    const login = logins.find((l) => l.kind === demoLoginKindForProject(position));
    if (!login) continue;
    const team = project.supportingEngineers ?? [];
    if (team.includes(login.id)) continue;
    await db
      .update(projects)
      .set({ supportingEngineers: [...team, login.id] })
      .where(eq(projects.id, project.id));
    result.projects++;
    result.notifications += await copyProjectNotifications(project.id, login.id);
  }
  return result;
}

/** Gives the login one copy of each distinct notification on the project. */
async function copyProjectNotifications(projectId: string, userId: string): Promise<number> {
  const existing = await db
    .select({ id: userNotifications.id })
    .from(userNotifications)
    .where(and(eq(userNotifications.projectId, projectId), eq(userNotifications.userId, userId)))
    .limit(1);
  if (existing.length > 0) return 0;
  const rows = await db
    .select({
      kind: userNotifications.kind,
      params: userNotifications.params,
      linkPath: userNotifications.linkPath,
      actorUserId: userNotifications.actorUserId,
      createdAt: userNotifications.createdAt,
    })
    .from(userNotifications)
    .where(and(eq(userNotifications.projectId, projectId), ne(userNotifications.userId, userId)));
  const seen = new Set<string>();
  const copies = rows.filter((row) => {
    const key = `${row.kind}|${JSON.stringify(row.params)}|${row.createdAt.getTime()}`;
    if (seen.has(key)) return false;
    seen.add(key);
    return true;
  });
  if (copies.length === 0) return 0;
  await db.insert(userNotifications).values(copies.map((row) => ({ ...row, userId, projectId })));
  return copies.length;
}

