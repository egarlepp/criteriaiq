// A comment box that suggests staff after "@". Arrow keys move, Enter or Tab
// picks, Escape closes the list. Enter otherwise posts; Shift+Enter adds a line.
import { useId, useRef, useState, type KeyboardEvent } from "react";
import { useTranslation } from "react-i18next";
import { Textarea } from "@/components/ui/textarea";
import { cn } from "@/lib/utils";
import type { CommentPerson } from "@shared/comments";
import { applyMention, findMentionQuery, matchPeople, type MentionQuery } from "./mention-utils";

interface MentionTextareaProps {
  value: string;
  onChange: (value: string) => void;
  onMention: (person: CommentPerson) => void;
  onSubmit: () => void;
  people: CommentPerson[];
  label: string;
  placeholder: string;
  invalid?: boolean;
  autoFocus?: boolean;
  /** Suggestions under the box instead of over it. */
  listBelow?: boolean;
}

export function MentionTextarea({ value, onChange, onMention, onSubmit, people, label, placeholder, invalid, autoFocus, listBelow }: MentionTextareaProps) {
  const { t } = useTranslation();
  const listId = useId();
  const ref = useRef<HTMLTextAreaElement>(null);
  const [query, setQuery] = useState<MentionQuery | null>(null);
  const [active, setActive] = useState(0);
  const matches = query ? matchPeople(people, query.text) : [];
  const listOpen = matches.length > 0;
  const activeIndex = Math.min(active, matches.length - 1);

  const refresh = (text: string, caret: number) => {
    setQuery(findMentionQuery(text, caret));
    setActive(0);
  };

  const pick = (person: CommentPerson) => {
    if (!query) return;
    const next = applyMention(value, query, person.name);
    onChange(next.text);
    onMention(person);
    setQuery(null);
    requestAnimationFrame(() => {
      ref.current?.focus();
      ref.current?.setSelectionRange(next.caret, next.caret);
    });
  };

  const onKeyDown = (event: KeyboardEvent<HTMLTextAreaElement>) => {
    if (event.nativeEvent.isComposing) return;
    if (listOpen) {
      if (event.key === "ArrowDown" || event.key === "ArrowUp") {
        event.preventDefault();
        setActive((activeIndex + (event.key === "ArrowDown" ? 1 : matches.length - 1)) % matches.length);
        return;
      }
      if (event.key === "Enter" || event.key === "Tab") {
        event.preventDefault();
        pick(matches[activeIndex]);
        return;
      }
      if (event.key === "Escape") {
        event.preventDefault();
        setQuery(null);
        return;
      }
    }
    if (event.key === "Enter" && !event.shiftKey) {
      event.preventDefault();
      onSubmit();
    }
  };

  return (
    <div className="relative">
      {listOpen ? (
        <ul
          id={listId}
          role="listbox"
          aria-label={t("comments.people")}
          className={cn(
            "absolute left-0 z-10 max-h-56 w-full overflow-y-auto rounded-md border border-slate-200 bg-white p-1 shadow-lg dark:border-slate-700 dark:bg-slate-900",
            listBelow ? "top-full mt-1" : "bottom-full mb-1",
          )}
          data-testid="mention-list"
        >
          {matches.map((person, index) => (
            <li
              key={person.id}
              id={`${listId}-${index}`}
              role="option"
              aria-selected={index === activeIndex}
              // Keeps the caret in the box.
              onMouseDown={(event) => event.preventDefault()}
              onClick={() => pick(person)}
              onMouseEnter={() => setActive(index)}
              className={cn("flex cursor-pointer items-baseline gap-2 rounded px-2 py-1.5 text-sm", index === activeIndex && "bg-slate-100 dark:bg-slate-800")}
            >
              <span className="truncate font-medium text-slate-900 dark:text-slate-100">{person.name}</span>
              {person.detail ? <span className="truncate text-xs text-slate-600 dark:text-slate-400">{person.detail}</span> : null}
            </li>
          ))}
        </ul>
      ) : null}
      <Textarea
        ref={ref}
        value={value}
        onChange={(event) => {
          onChange(event.target.value);
          refresh(event.target.value, event.target.selectionStart);
        }}
        onClick={(event) => refresh(value, event.currentTarget.selectionStart)}
        onBlur={() => setQuery(null)}
        onKeyDown={onKeyDown}
        aria-label={label}
        aria-invalid={invalid}
        aria-autocomplete="list"
        aria-controls={listOpen ? listId : undefined}
        data-mention-open={listOpen ? "" : undefined}
        aria-activedescendant={listOpen ? `${listId}-${activeIndex}` : undefined}
        placeholder={placeholder}
        rows={2}
        autoFocus={autoFocus}
        className="min-h-[64px] resize-none dark:border-slate-700 dark:bg-slate-950"
        data-testid="comment-input"
      />
    </div>
  );
}
