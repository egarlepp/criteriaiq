// Staff comments on a project and on its gaps, success criteria and MAP tasks.
//
//   GET    /api/projects/:projectId/comments?targetType=&targetId=  one item's comments
//   POST   /api/projects/:projectId/comments        { targetType, targetId, body, parentId?, mentionedUserIds? }
//   DELETE /api/projects/:projectId/comments/:id    author or Admin
//   GET    /api/projects/:projectId/comments/counts comments per item
//   GET    /api/projects/:projectId/comments/people staff a comment can mention
//
// Who may do what: signed-in staff who can open the project. Customer, Partner
// and Guest users are refused here as well as by the outside user guard, and
// API keys are refused because a comment needs a person behind it. An item of
// another project answers 404. Only staff who can open the project can be
// mentioned, and only they are notified. Comments are left out of the activity
// log, live updates, webhooks and AI prompts, which outside users or systems
// can receive.
import type { Express, Request, RequestHandler } from "express";
import { z } from "zod";
import { storage } from "../storage";
import { isAuthenticated } from "../auth/simpleAuth";
import { isDemoPerson } from "../lib/demo-story";
import { requireInternalUser } from "../lib/internal-access";
import { filterProjectsForViewer } from "../lib/project-list-access";
import { requireProjectAccess } from "../lib/project-route-access";
import { notifyComment } from "../services/comment-notifications";
import { targetOfComment, type CommentRow } from "../storage/comments";
import {
  COMMENT_MAX_LENGTH,
  commentInputSchema,
  commentTargetSchema,
  type CommentPerson,
  type CommentTarget,
  type CommentThreadView,
  type CommentView,
} from "@shared/comments";

type SessionUser = { id: string; role: string; demoLogin?: string | null };

const idParam = z.coerce.number().int().positive();

function sessionUser(req: Request): SessionUser {
  return (req as unknown as { session: { user: SessionUser } }).session.user;
}

const requirePerson: RequestHandler = (req, res, next) => {
  if ((req as { apiKeyContext?: unknown }).apiKeyContext) {
    res.status(403).json({ message: "Comments are not available to API keys" });
    return;
  }
  next();
};

const staffOnProject: RequestHandler[] = [isAuthenticated, requireInternalUser, requirePerson, requireProjectAccess("projectId")];

function personName(person: { firstName: string | null; lastName: string | null; email: string | null }): string | null {
  const name = [person.firstName, person.lastName].map((part) => (part ?? "").trim()).filter(Boolean).join(" ");
  return name || person.email;
}

/** Staff who can open the project. A demo login sees demo people only. */
async function mentionablePeople(projectId: number, viewer: SessionUser): Promise<CommentPerson[]> {
  const project = await storage.getProjectMapAccessRow(projectId);
  if (!project) return [];
  const staff = await storage.listActiveStaff();
  return staff.flatMap((person) => {
    const name = personName(person);
    if (!name || filterProjectsForViewer([project], person.id, person.role, person.email).length === 0) return [];
    if (viewer.demoLogin && !isDemoPerson(person)) return [];
    return [{ id: person.id, name, detail: person.title?.trim() || person.role }];
  });
}

function toCommentView(row: CommentRow, viewer: SessionUser, names: ReadonlyMap<string, string>): CommentView {
  const deleted = row.deletedAt !== null;
  return {
    id: row.id,
    parentId: row.parentId,
    body: deleted ? "" : row.body,
    authorId: row.authorUserId,
    authorName: personName({ firstName: row.authorFirstName, lastName: row.authorLastName, email: row.authorEmail }),
    mentions: deleted
      ? []
      : row.mentionedUserIds.flatMap((id) => {
          const name = names.get(id);
          return name ? [{ id, name }] : [];
        }),
    createdAt: row.createdAt.toISOString(),
    deletedAt: row.deletedAt?.toISOString() ?? null,
    canDelete: !deleted && (viewer.role === "Admin" || row.authorUserId === viewer.id),
  };
}

/** The item when it is on this project, otherwise undefined. */
async function targetOnProject(target: CommentTarget, projectId: number) {
  const row = await storage.getCommentTarget(target);
  return row?.projectId === projectId ? row : undefined;
}

export function registerCommentsRoutes(app: Express) {
  app.get("/api/projects/:projectId/comments", ...staffOnProject, async (req, res) => {
    try {
      const projectId = Number(req.params.projectId);
      const parsed = commentTargetSchema.safeParse(req.query);
      if (!parsed.success) return res.status(400).json({ message: "Send targetType and targetId", errors: parsed.error.issues });
      const target = { type: parsed.data.targetType, id: parsed.data.targetId };
      const item = await targetOnProject(target, projectId);
      if (!item) return res.status(404).json({ message: "Item not found on this project" });

      const rows = await storage.listComments(target);
      const people = await storage.listUserNames([...new Set(rows.flatMap((row) => row.mentionedUserIds))]);
      const names = new Map(people.map((person) => [person.id, personName(person) ?? ""]));
      // A deleted comment stays only while it holds replies together.
      const answered = new Set(rows.filter((row) => !row.deletedAt).map((row) => row.parentId));
      const viewer = sessionUser(req);
      const body: CommentThreadView = {
        targetName: item.name,
        comments: rows.filter((row) => !row.deletedAt || answered.has(row.id)).map((row) => toCommentView(row, viewer, names)),
      };
      res.json(body);
    } catch (error) {
      console.error("Error fetching comments:", error);
      res.status(500).json({ message: "Failed to fetch comments" });
    }
  });

  app.get("/api/projects/:projectId/comments/counts", ...staffOnProject, async (req, res) => {
    try {
      res.json(await storage.getCommentCounts(Number(req.params.projectId)));
    } catch (error) {
      console.error("Error counting comments:", error);
      res.status(500).json({ message: "Failed to count comments" });
    }
  });

  app.get("/api/projects/:projectId/comments/people", ...staffOnProject, async (req, res) => {
    try {
      res.json(await mentionablePeople(Number(req.params.projectId), sessionUser(req)));
    } catch (error) {
      console.error("Error fetching people to mention:", error);
      res.status(500).json({ message: "Failed to fetch people" });
    }
  });

  app.post("/api/projects/:projectId/comments", ...staffOnProject, async (req, res) => {
    try {
      const projectId = Number(req.params.projectId);
      const parsed = commentInputSchema.safeParse(req.body);
      if (!parsed.success) {
        return res.status(400).json({ message: `Write a comment of up to ${COMMENT_MAX_LENGTH} characters`, errors: parsed.error.issues });
      }
      const { body, parentId } = parsed.data;
      const target = { type: parsed.data.targetType, id: parsed.data.targetId };
      const item = await targetOnProject(target, projectId);
      if (!item) return res.status(404).json({ message: "Item not found on this project" });

      const parent = parentId === undefined ? undefined : await storage.getComment(parentId);
      if (parentId !== undefined) {
        const on = parent && targetOfComment(parent);
        if (!parent || parent.deletedAt || parent.parentId !== null || on?.type !== target.type || on.id !== target.id) {
          return res.status(404).json({ message: "The comment you are replying to is gone" });
        }
      }

      const viewer = sessionUser(req);
      const mentionedUserIds = [...new Set(parsed.data.mentionedUserIds)];
      if (mentionedUserIds.length > 0) {
        const allowed = new Set((await mentionablePeople(projectId, viewer)).map((person) => person.id));
        if (mentionedUserIds.some((id) => !allowed.has(id))) {
          return res.status(400).json({ message: "Only staff who can open this project can be mentioned" });
        }
      }

      const comment = await storage.createComment({
        projectId,
        target,
        authorUserId: viewer.id,
        body,
        parentId: parent?.id ?? null,
        mentionedUserIds,
      });
      void notifyComment({ comment, projectId, target, item });
      res.status(201).json({ id: comment.id });
    } catch (error) {
      console.error("Error posting comment:", error);
      res.status(500).json({ message: "Failed to post the comment" });
    }
  });

  app.delete("/api/projects/:projectId/comments/:commentId", ...staffOnProject, async (req, res) => {
    try {
      const commentId = idParam.safeParse(req.params.commentId);
      if (!commentId.success) return res.status(400).json({ message: "Invalid comment ID" });
      const comment = await storage.getComment(commentId.data);
      if (!comment || !(await targetOnProject(targetOfComment(comment), Number(req.params.projectId)))) {
        return res.status(404).json({ message: "Comment not found" });
      }
      const viewer = sessionUser(req);
      if (viewer.role !== "Admin" && comment.authorUserId !== viewer.id) {
        return res.status(403).json({ message: "Only the author or an Admin can delete a comment" });
      }
      await storage.deleteComment(comment.id);
      res.status(204).end();
    } catch (error) {
      console.error("Error deleting comment:", error);
      res.status(500).json({ message: "Failed to delete the comment" });
    }
  });
}
