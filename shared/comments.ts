// Staff comments on a project, a gap, a success criterion or a MAP task.
// Customer, Partner and Guest users never get them; the conversation with the
// customer is project messages (shared/project-messages.ts). Plain text only;
// the page renders it as text, never as HTML.
import { z } from "zod";

export const COMMENT_TARGET_TYPES = ["project", "gap", "criterion", "map_task"] as const;
export type CommentTargetType = (typeof COMMENT_TARGET_TYPES)[number];

/** What a comment is about. For "project", the id is the project's. */
export interface CommentTarget {
  type: CommentTargetType;
  id: number;
}

/** Longest comment, in characters. */
export const COMMENT_MAX_LENGTH = 4000;

/** Most people one comment may mention. */
export const COMMENT_MAX_MENTIONS = 20;

export const commentTargetSchema = z.object({
  targetType: z.enum(COMMENT_TARGET_TYPES),
  targetId: z.coerce.number().int().positive(),
});

export const commentInputSchema = z.object({
  targetType: z.enum(COMMENT_TARGET_TYPES),
  targetId: z.number().int().positive(),
  body: z.string().trim().min(1).max(COMMENT_MAX_LENGTH),
  /** The top-level comment this one answers. */
  parentId: z.number().int().positive().optional(),
  mentionedUserIds: z.array(z.string().min(1).max(255)).max(COMMENT_MAX_MENTIONS).default([]),
});

export type CommentInput = z.input<typeof commentInputSchema>;

/** Someone a comment can mention: active staff who can open the project. */
export interface CommentPerson {
  id: string;
  name: string;
  /** Job title, or the role when there is none. Tells namesakes apart. */
  detail: string | null;
}

export interface CommentView {
  id: number;
  parentId: number | null;
  /** Empty once deleted. */
  body: string;
  authorId: string | null;
  authorName: string | null;
  mentions: Array<{ id: string; name: string }>;
  createdAt: string;
  deletedAt: string | null;
  /** The viewer wrote it (or is an Admin) and may delete it. */
  canDelete: boolean;
}

/** GET /api/projects/:projectId/comments */
export interface CommentThreadView {
  /** The gap's name, the criterion, the task's name or the project's. */
  targetName: string | null;
  /** Oldest first, replies included. */
  comments: CommentView[];
}

/** GET /api/projects/:projectId/comments/counts: comments not deleted, by `commentTargetKey`. */
export type CommentCounts = Record<string, number>;

/** "gap:12". Also the value of the page's `comments` URL parameter. */
export function commentTargetKey(target: CommentTarget): string {
  return `${target.type}:${target.id}`;
}

export function parseCommentTargetKey(value: string | null | undefined): CommentTarget | null {
  const [targetType, targetId, ...rest] = (value ?? "").split(":");
  if (rest.length > 0) return null;
  const parsed = commentTargetSchema.safeParse({ targetType, targetId });
  return parsed.success ? { type: parsed.data.targetType, id: parsed.data.targetId } : null;
}

const TARGET_TAB: Record<CommentTargetType, string | null> = {
  project: null,
  gap: "gaps",
  criterion: "success-criteria",
  map_task: "map",
};

/** The project page with this item's comments open. */
export function commentLinkPath(projectId: number, target: CommentTarget): string {
  const tab = TARGET_TAB[target.type];
  return `/project/${projectId}?${tab ? `tab=${tab}&` : ""}comments=${commentTargetKey(target)}`;
}

export type CommentTextPart = { text: string; mention: boolean };

/** Splits a comment at its "@Name" mentions, longest name first so "@Ann Lee" wins over "@Ann". */
export function splitMentions(body: string, names: readonly string[]): CommentTextPart[] {
  const tags = [...new Set(names)].filter(Boolean).map((name) => `@${name}`).sort((a, b) => b.length - a.length);
  const parts: CommentTextPart[] = [];
  let plain = "";
  let at = 0;
  while (at < body.length) {
    const tag = body[at] === "@" ? tags.find((candidate) => body.startsWith(candidate, at)) : undefined;
    if (!tag) {
      plain += body[at];
      at += 1;
      continue;
    }
    if (plain) parts.push({ text: plain, mention: false });
    plain = "";
    parts.push({ text: tag, mention: true });
    at += tag.length;
  }
  if (plain) parts.push({ text: plain, mention: false });
  return parts;
}

/** Notification kinds about comments. Only staff may ever receive or see them. */
export const COMMENT_NOTIFICATION_KINDS = ["comment_posted", "comment_reply", "comment_mention"] as const;
