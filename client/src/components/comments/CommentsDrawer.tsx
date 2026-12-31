// The comments of a project, gap, success criterion or MAP task: threads oldest
// first, one level of replies, and a box that suggests staff after "@". The
// text is drawn as text, never as HTML.
import { useState } from "react";
import { useTranslation } from "react-i18next";
import { CornerDownRight, MessageSquareLock, Send, Trash2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { ConfirmationDialog } from "@/components/ui/confirmation-dialog";
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { Skeleton } from "@/components/ui/skeleton";
import { cn } from "@/lib/utils";
import { COMMENT_MAX_LENGTH, splitMentions, type CommentPerson, type CommentTarget, type CommentView } from "@shared/comments";
import { MentionTextarea } from "./MentionTextarea";
import { mentionedIds } from "./mention-utils";
import { useCommentPeople, useCommentThread, useDeleteComment, usePostComment } from "./use-comments";

interface CommentsDrawerProps {
  projectId: number;
  target: CommentTarget;
  timezone?: string | null;
  onClose: () => void;
}

export function CommentsDrawer({ projectId, target, timezone, onClose }: CommentsDrawerProps) {
  const { t, i18n } = useTranslation();
  const { data, isLoading, isError } = useCommentThread(projectId, target);
  const { data: people = [] } = useCommentPeople(projectId, true);
  const remove = useDeleteComment(projectId);
  const [replyTo, setReplyTo] = useState<number | null>(null);
  const [pendingDelete, setPendingDelete] = useState<number | null>(null);

  const all = data?.comments ?? [];
  const threads = all.filter((comment) => comment.parentId === null);
  const timeFormat = new Intl.DateTimeFormat(i18n.language, {
    month: "short",
    day: "numeric",
    hour: "numeric",
    minute: "2-digit",
    timeZone: timezone || undefined,
  });

  return (
    <Sheet open onOpenChange={(open) => { if (!open) onClose(); }}>
      <SheetContent
        side="right"
        className="flex w-full flex-col gap-0 p-0 sm:max-w-md"
        data-testid="comments-drawer"
        onEscapeKeyDown={(event) => {
          // The sheet hears Escape before the comment box does. An open list of
          // names takes it, and the drawer stays.
          if (event.target instanceof Element && event.target.hasAttribute("data-mention-open")) event.preventDefault();
        }}
      >
        <SheetHeader className="space-y-1 border-b border-slate-200 px-5 py-4 pr-12 text-left dark:border-slate-800">
          <SheetTitle className="flex items-center gap-2 text-base">
            <MessageSquareLock className="h-5 w-5 shrink-0 text-primary" aria-hidden="true" />
            {t(`comments.title.${target.type}`)}
          </SheetTitle>
          {data?.targetName ? <p className="line-clamp-2 text-sm font-medium text-slate-800 dark:text-slate-200">{data.targetName}</p> : null}
          <SheetDescription className="text-xs">{t("comments.staffOnly")}</SheetDescription>
        </SheetHeader>

        <div className="flex-1 overflow-y-auto px-5 py-4">
          {isLoading ? (
            <div className="flex flex-col gap-3">
              <Skeleton className="h-14" />
              <Skeleton className="h-14" />
            </div>
          ) : isError ? (
            <p className="text-sm text-red-700 dark:text-red-400" role="alert">{t("comments.loadFailed")}</p>
          ) : threads.length === 0 ? (
            <p className="text-sm text-slate-600 dark:text-slate-400" data-testid="comments-empty">{t("comments.empty")}</p>
          ) : (
            <ol className="flex flex-col gap-5">
              {threads.map((thread) => (
                <li key={thread.id} className="flex flex-col gap-3">
                  <CommentItem comment={thread} timeFormat={timeFormat} onDelete={setPendingDelete} />
                  <div className="ml-3 flex flex-col gap-3 border-l-2 border-slate-200 pl-3 dark:border-slate-700">
                    {all
                      .filter((reply) => reply.parentId === thread.id)
                      .map((reply) => <CommentItem key={reply.id} comment={reply} timeFormat={timeFormat} onDelete={setPendingDelete} />)}
                    {replyTo === thread.id ? (
                      <CommentComposer projectId={projectId} target={target} people={people} parentId={thread.id} onDone={() => setReplyTo(null)} />
                    ) : thread.deletedAt ? null : (
                      <button
                        type="button"
                        onClick={() => setReplyTo(thread.id)}
                        className="inline-flex w-fit items-center gap-1 rounded-md text-xs font-semibold text-slate-600 hover:text-slate-900 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring dark:text-slate-400 dark:hover:text-slate-100"
                        data-testid={`comment-reply-${thread.id}`}
                      >
                        <CornerDownRight className="h-3.5 w-3.5" aria-hidden="true" />
                        {t("comments.reply")}
                      </button>
                    )}
                  </div>
                </li>
              ))}
            </ol>
          )}
        </div>

        <div className="border-t border-slate-200 px-5 py-4 dark:border-slate-800">
          <CommentComposer projectId={projectId} target={target} people={people} />
        </div>

        <ConfirmationDialog
          open={pendingDelete !== null}
          onOpenChange={(open) => {
            if (!open) setPendingDelete(null);
          }}
          title={t("comments.deleteTitle")}
          description={t("comments.deleteDescription")}
          confirmLabel={t("comments.delete")}
          cancelLabel={t("common.cancel")}
          variant="destructive"
          onConfirm={() => {
            if (pendingDelete !== null) remove.mutate(pendingDelete);
            setPendingDelete(null);
          }}
        />
      </SheetContent>
    </Sheet>
  );
}

function CommentItem({ comment, timeFormat, onDelete }: { comment: CommentView; timeFormat: Intl.DateTimeFormat; onDelete: (id: number) => void }) {
  const { t } = useTranslation();
  if (comment.deletedAt) {
    return <p className="text-sm italic text-slate-500 dark:text-slate-400">{t("comments.deleted")}</p>;
  }
  return (
    <article className="group flex flex-col gap-0.5" data-testid={`comment-${comment.id}`}>
      <div className="flex items-center gap-1.5 text-xs text-slate-600 dark:text-slate-400">
        <span className="truncate text-sm font-semibold text-slate-900 dark:text-slate-100">{comment.authorName ?? t("comments.unknownAuthor")}</span>
        <span aria-hidden="true">·</span>
        <time className="shrink-0" dateTime={comment.createdAt}>{timeFormat.format(new Date(comment.createdAt))}</time>
        {comment.canDelete ? (
          <button
            type="button"
            onClick={() => onDelete(comment.id)}
            className="ml-auto rounded-md p-1 text-slate-500 opacity-60 transition-opacity hover:text-red-700 hover:opacity-100 focus-visible:opacity-100 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring dark:text-slate-400 dark:hover:text-red-400"
            aria-label={t("comments.delete")}
            title={t("comments.delete")}
            data-testid={`comment-delete-${comment.id}`}
          >
            <Trash2 className="h-3.5 w-3.5" />
          </button>
        ) : null}
      </div>
      <p className="whitespace-pre-wrap break-words text-sm text-slate-800 dark:text-slate-200">
        {splitMentions(comment.body, comment.mentions.map((mention) => mention.name)).map((part, index) =>
          part.mention ? (
            <span key={index} className="rounded bg-blue-100 px-1 font-medium text-blue-800 dark:bg-blue-900/50 dark:text-blue-200">{part.text}</span>
          ) : (
            part.text
          ),
        )}
      </p>
    </article>
  );
}

interface CommentComposerProps {
  projectId: number;
  target: CommentTarget;
  people: CommentPerson[];
  /** Set for a reply. */
  parentId?: number;
  /** After a reply is posted or given up. */
  onDone?: () => void;
}

function CommentComposer({ projectId, target, people, parentId, onDone }: CommentComposerProps) {
  const { t } = useTranslation();
  const [draft, setDraft] = useState("");
  const [picked, setPicked] = useState<CommentPerson[]>([]);
  const post = usePostComment(projectId);
  const isReply = parentId !== undefined;
  const body = draft.trim();
  const tooLong = body.length > COMMENT_MAX_LENGTH;
  const blocked = !body || tooLong || post.isPending;

  const submit = () => {
    if (blocked) return;
    post.mutate(
      { targetType: target.type, targetId: target.id, body, parentId, mentionedUserIds: mentionedIds(body, picked) },
      {
        onSuccess: () => {
          setDraft("");
          setPicked([]);
          onDone?.();
        },
      },
    );
  };

  return (
    <form
      onSubmit={(event) => {
        event.preventDefault();
        submit();
      }}
      className="flex flex-col gap-2"
    >
      <MentionTextarea
        value={draft}
        onChange={setDraft}
        onMention={(person) => setPicked((previous) => [...previous, person])}
        onSubmit={submit}
        people={people}
        label={isReply ? t("comments.replyLabel") : t("comments.inputLabel")}
        placeholder={isReply ? t("comments.replyPlaceholder") : t("comments.placeholder")}
        invalid={tooLong}
        autoFocus={isReply}
        listBelow={isReply}
      />
      <div className="flex items-center justify-between gap-2">
        <span className={cn("text-xs", tooLong ? "font-semibold text-red-700 dark:text-red-400" : "text-slate-600 dark:text-slate-400")}>
          {tooLong ? t("comments.tooLong", { max: COMMENT_MAX_LENGTH }) : isReply ? null : t("comments.mentionHint")}
        </span>
        <span className="flex gap-2">
          {isReply ? (
            <Button type="button" size="sm" variant="ghost" onClick={onDone}>{t("common.cancel")}</Button>
          ) : null}
          <Button type="submit" size="sm" disabled={blocked} data-testid={isReply ? "comment-reply-send" : "comment-send"}>
            <Send className="mr-1.5 h-3.5 w-3.5" />
            {isReply ? t("comments.reply") : t("comments.post")}
          </Button>
        </span>
      </div>
    </form>
  );
}
