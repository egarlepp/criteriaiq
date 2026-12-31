// Who hears about a new staff comment. One notification per person:
//   • mentioned with @                      → comment_mention
//   • wrote in the thread being replied to  → comment_reply
//   • works on the item (a MAP task's staff assignees, otherwise the
//     project's primary engineer)           → comment_posted, for a new thread
// The author is never told. notifyProjectRecipients drops anyone who isn't
// active staff able to open the project.
import { storage } from "../storage";
import type { Comment } from "@shared/schema";
import { commentLinkPath, type CommentTarget } from "@shared/comments";
import type { CommentTargetRow } from "../storage/comments";
import { notifyProjectRecipients, type NotificationKind } from "./notifications";

const EXCERPT_LENGTH = 140;

function excerpt(body: string): string {
  const flat = body.replace(/\s+/g, " ").trim();
  return flat.length > EXCERPT_LENGTH ? `${flat.slice(0, EXCERPT_LENGTH - 1)}…` : flat;
}

/** Never throws. */
export async function notifyComment(input: {
  comment: Comment;
  projectId: number;
  target: CommentTarget;
  item: CommentTargetRow;
}): Promise<void> {
  const { comment, projectId, target, item } = input;
  try {
    const authorId = comment.authorUserId;
    if (!authorId) return;
    const author = await storage.getUser(authorId);
    const params = {
      commentId: String(comment.id),
      authorName: [author?.firstName, author?.lastName].filter(Boolean).join(" ") || null,
      excerpt: excerpt(comment.body),
      targetType: target.type,
      itemName: target.type === "project" ? null : item.name && excerpt(item.name),
    };
    const told = new Set([authorId]);
    const tell = async (kind: NotificationKind, ids: Array<string | null | undefined>) => {
      const recipients = ids.filter((id): id is string => !!id && !told.has(id));
      recipients.forEach((id) => told.add(id));
      if (recipients.length === 0) return;
      await notifyProjectRecipients({
        projectId, recipients, kind, actorUserId: authorId, staffOnly: true, params, linkPath: commentLinkPath(projectId, target),
      });
    };

    await tell("comment_mention", comment.mentionedUserIds);
    if (comment.parentId !== null) {
      const thread = (await storage.listComments(target)).filter((row) => row.id === comment.parentId || row.parentId === comment.parentId);
      await tell("comment_reply", thread.filter((row) => !row.deletedAt).map((row) => row.authorUserId));
    } else if (item.ownerIds.length > 0) {
      await tell("comment_posted", item.ownerIds);
    } else {
      await tell("comment_posted", [(await storage.getProjectById(projectId))?.primaryEngineerId]);
    }
  } catch (error) {
    console.error("[comments] Couldn't write notifications:", error);
  }
}
