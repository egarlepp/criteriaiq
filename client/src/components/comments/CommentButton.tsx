import { useTranslation } from "react-i18next";
import { MessageSquareLock } from "lucide-react";
import { Tooltip, TooltipContent, TooltipProvider, TooltipTrigger } from "@/components/ui/tooltip";
import { cn } from "@/lib/utils";
import { commentTargetKey, type CommentTargetType } from "@shared/comments";
import { useComments } from "./CommentsProvider";

interface CommentButtonProps {
  type: CommentTargetType;
  id: number;
  /** The item's name, for screen readers. */
  name?: string | null;
  className?: string;
  /** Leave the button out until the item has a comment. */
  hideWhenEmpty?: boolean;
}

/** Icon button with the item's comment count; opens its comments. Draws nothing for outside users. */
export function CommentButton({ type, id, name, className, hideWhenEmpty }: CommentButtonProps) {
  const { t } = useTranslation();
  const comments = useComments();
  if (!comments) return null;
  const count = comments.counts[commentTargetKey({ type, id })] ?? 0;
  if (hideWhenEmpty && count === 0) return null;
  const label = count > 0 ? t("comments.button.count", { count }) : t("comments.button.none");
  return (
    <TooltipProvider delayDuration={200}>
      <Tooltip>
        <TooltipTrigger asChild>
          <button
            type="button"
            onClick={(event) => {
              event.stopPropagation();
              comments.open({ type, id });
            }}
            onKeyDown={(event) => event.stopPropagation()}
            aria-label={name ? `${label}: ${name}` : label}
            className={cn(
              "inline-flex h-7 shrink-0 items-center gap-1 rounded-md px-1.5 text-xs font-semibold tabular-nums transition-colors",
              "hover:bg-slate-200/70 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring dark:hover:bg-slate-700/70",
              count > 0 ? "text-slate-700 dark:text-slate-200" : "text-slate-400 hover:text-slate-700 dark:text-slate-500 dark:hover:text-slate-200",
              className,
            )}
            data-testid={`comment-button-${type}-${id}`}
          >
            <MessageSquareLock className="h-4 w-4" aria-hidden="true" />
            {count > 0 ? count : null}
          </button>
        </TooltipTrigger>
        <TooltipContent>
          <p>{label}</p>
        </TooltipContent>
      </Tooltip>
    </TooltipProvider>
  );
}
