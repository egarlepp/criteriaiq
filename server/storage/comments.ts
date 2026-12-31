// Staff comments — mixin for DatabaseStorage.
//
// Comments on a project, a gap, a success criterion or a MAP task (comments,
// migration 141). Routes check who may read and write; this layer only reads
// and writes rows. A gap can move to another project and its comments go with
// it, so a gap comment's project is always read from the gap.
import { db } from "../db";
import { and, asc, eq, inArray, isNull, notInArray, or, sql } from "drizzle-orm";
import { comments, mapTasks, projectGaps, projects, successCriteria, userNotifications, users } from "@shared/schema";
import type { Comment } from "@shared/schema";
import { COMMENT_NOTIFICATION_KINDS, commentTargetKey, type CommentCounts, type CommentTarget } from "@shared/comments";
import { EXTERNAL_ROLES } from "../lib/internal-access";

export interface CommentRow extends Comment {
  authorFirstName: string | null;
  authorLastName: string | null;
  authorEmail: string | null;
}

export interface CommentTargetRow {
  projectId: number | null;
  name: string | null;
  /** Who works on the item: a MAP task's staff assignees. */
  ownerIds: string[];
}

export interface StaffRow {
  id: string;
  email: string | null;
  firstName: string | null;
  lastName: string | null;
  title: string | null;
  role: string | null;
  demoLogin: string | null;
}

function targetColumns(target: CommentTarget) {
  return {
    gapId: target.type === "gap" ? target.id : null,
    criterionId: target.type === "criterion" ? target.id : null,
    mapTaskId: target.type === "map_task" ? target.id : null,
  };
}

function onTarget(target: CommentTarget) {
  switch (target.type) {
    case "gap":
      return eq(comments.gapId, target.id);
    case "criterion":
      return eq(comments.criterionId, target.id);
    case "map_task":
      return eq(comments.mapTaskId, target.id);
    case "project":
      return and(eq(comments.projectId, target.id), isNull(comments.gapId), isNull(comments.criterionId), isNull(comments.mapTaskId));
  }
}

/** What a stored comment is on. */
export function targetOfComment(row: Pick<Comment, "projectId" | "gapId" | "criterionId" | "mapTaskId">): CommentTarget {
  if (row.gapId !== null) return { type: "gap", id: row.gapId };
  if (row.criterionId !== null) return { type: "criterion", id: row.criterionId };
  if (row.mapTaskId !== null) return { type: "map_task", id: row.mapTaskId };
  return { type: "project", id: row.projectId };
}

export class CommentsStorageMixin {
  /** The item a comment is about, with the project it is on now. Undefined when it doesn't exist. */
  async getCommentTarget(target: CommentTarget): Promise<CommentTargetRow | undefined> {
    if (target.type === "map_task") {
      const [row] = await db
        .select({
          projectId: mapTasks.projectId,
          name: mapTasks.name,
          assignee: mapTasks.assignedToUserId,
          additional: mapTasks.additionalInternalUserId,
        })
        .from(mapTasks)
        .where(eq(mapTasks.id, target.id))
        .limit(1);
      return row && {
        projectId: row.projectId,
        name: row.name,
        ownerIds: [row.assignee, row.additional].filter((id): id is string => !!id),
      };
    }
    const query =
      target.type === "gap"
        ? db.select({ projectId: projectGaps.projectId, name: projectGaps.gapName }).from(projectGaps).where(eq(projectGaps.id, target.id))
        : target.type === "criterion"
          ? db.select({ projectId: successCriteria.projectId, name: successCriteria.criterion }).from(successCriteria).where(eq(successCriteria.id, target.id))
          : db.select({ projectId: projects.id, name: sql<string | null>`coalesce(${projects.name}, ${projects.solutionName})` }).from(projects).where(eq(projects.id, target.id));
    const [row] = await query.limit(1);
    return row && { ...row, ownerIds: [] };
  }

  /** Every comment on the item, oldest first, with author names. */
  async listComments(target: CommentTarget): Promise<CommentRow[]> {
    return await db
      .select({
        id: comments.id,
        projectId: comments.projectId,
        gapId: comments.gapId,
        criterionId: comments.criterionId,
        mapTaskId: comments.mapTaskId,
        parentId: comments.parentId,
        authorUserId: comments.authorUserId,
        body: comments.body,
        mentionedUserIds: comments.mentionedUserIds,
        createdAt: comments.createdAt,
        deletedAt: comments.deletedAt,
        authorFirstName: users.firstName,
        authorLastName: users.lastName,
        authorEmail: users.email,
      })
      .from(comments)
      .leftJoin(users, eq(users.id, comments.authorUserId))
      .where(onTarget(target))
      .orderBy(asc(comments.createdAt), asc(comments.id));
  }

  /** How many comments the project and each of its items have, deleted ones left out. */
  async getCommentCounts(projectId: number): Promise<CommentCounts> {
    const rows = await db
      .select({
        gapId: comments.gapId,
        criterionId: comments.criterionId,
        mapTaskId: comments.mapTaskId,
        count: sql<number>`count(*)::int`,
      })
      .from(comments)
      .leftJoin(projectGaps, eq(projectGaps.id, comments.gapId))
      .where(
        and(
          isNull(comments.deletedAt),
          or(and(isNull(comments.gapId), eq(comments.projectId, projectId)), eq(projectGaps.projectId, projectId)),
        ),
      )
      .groupBy(comments.gapId, comments.criterionId, comments.mapTaskId);
    return Object.fromEntries(rows.map((row) => [commentTargetKey(targetOfComment({ ...row, projectId })), Number(row.count)]));
  }

  async getComment(id: number): Promise<Comment | undefined> {
    const [row] = await db.select().from(comments).where(eq(comments.id, id)).limit(1);
    return row;
  }

  async createComment(input: {
    projectId: number;
    target: CommentTarget;
    authorUserId: string;
    body: string;
    parentId: number | null;
    mentionedUserIds: string[];
  }): Promise<Comment> {
    const { target, ...values } = input;
    const [row] = await db.insert(comments).values({ ...values, ...targetColumns(target) }).returning();
    return row;
  }

  /**
   * Clears the text and marks the comment deleted, and removes the
   * notifications that quote it. False when already deleted or missing.
   */
  async deleteComment(id: number): Promise<boolean> {
    return await db.transaction(async (tx) => {
      const updated = await tx
        .update(comments)
        .set({ body: "", mentionedUserIds: [], deletedAt: new Date() })
        .where(and(eq(comments.id, id), isNull(comments.deletedAt)))
        .returning({ id: comments.id });
      await tx
        .delete(userNotifications)
        .where(
          and(
            inArray(userNotifications.kind, [...COMMENT_NOTIFICATION_KINDS]),
            sql`${userNotifications.params}->>'commentId' = ${String(id)}`,
          ),
        );
      return updated.length > 0;
    });
  }

  /** Active, approved users with a staff role. */
  async listActiveStaff(): Promise<StaffRow[]> {
    return await db
      .select({
        id: users.id,
        email: users.email,
        firstName: users.firstName,
        lastName: users.lastName,
        title: users.title,
        role: users.role,
        demoLogin: users.demoLogin,
      })
      .from(users)
      .where(and(eq(users.isActive, true), eq(users.isApproved, true), notInArray(users.role, [...EXTERNAL_ROLES])))
      .orderBy(asc(users.firstName), asc(users.lastName));
  }

  /** Names of these users, whatever their state. */
  async listUserNames(ids: string[]): Promise<Array<Pick<StaffRow, "id" | "email" | "firstName" | "lastName">>> {
    if (ids.length === 0) return [];
    return await db
      .select({ id: users.id, email: users.email, firstName: users.firstName, lastName: users.lastName })
      .from(users)
      .where(inArray(users.id, ids));
  }
}
