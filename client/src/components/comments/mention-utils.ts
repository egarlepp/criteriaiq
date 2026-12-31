import type { CommentPerson } from "@shared/comments";

const MAX_SUGGESTIONS = 8;

export interface MentionQuery {
  /** Where the "@" is. */
  start: number;
  /** The caret: the end of what was typed after it. */
  end: number;
  text: string;
}

/** The "@..." being typed at the caret. The "@" must start a word, so an email address doesn't count. */
export function findMentionQuery(value: string, caret: number): MentionQuery | null {
  const before = value.slice(0, caret);
  const match = /(?:^|[\s(])@([^@\n]{0,40})$/.exec(before);
  return match ? { start: caret - match[1].length - 1, end: caret, text: match[1] } : null;
}

/** People whose name has a word starting with each typed word. */
export function matchPeople(people: readonly CommentPerson[], text: string): CommentPerson[] {
  const wanted = text.toLowerCase().split(/\s+/).filter(Boolean);
  // "@Ann Lee " with the space is a finished mention, not a search.
  if (wanted.length > 0 && /\s$/.test(text)) return [];
  return people
    .filter((person) => {
      const words = person.name.toLowerCase().split(/\s+/);
      return wanted.every((part) => words.some((word) => word.startsWith(part)));
    })
    .slice(0, MAX_SUGGESTIONS);
}

export function applyMention(value: string, query: MentionQuery, name: string): { text: string; caret: number } {
  const inserted = `@${name} `;
  return {
    text: value.slice(0, query.start) + inserted + value.slice(query.end).replace(/^ /, ""),
    caret: query.start + inserted.length,
  };
}

/** Ids of the picked people whose "@Name" is still in the text. */
export function mentionedIds(body: string, picked: readonly CommentPerson[]): string[] {
  return [...new Set(picked.filter((person) => body.includes(`@${person.name}`)).map((person) => person.id))];
}
