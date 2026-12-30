// Whether a project is closed. One rule for the Account Portal on the client
// and for the `isClosed` value the server sends outside users, who never
// receive the Internal Project Status itself (server/lib/external-fields.ts).

/**
 * A project that is finished, won, lost or cancelled. Matches words, since
 * project statuses are admin-defined text.
 */
export function isClosedProjectStatus(status: string | null | undefined): boolean {
  const s = (status ?? "").toLowerCase();
  return ["closed", "won", "lost", "complete", "done", "cancel"].some((word) => s.includes(word));
}

/** Closed or not: the server's `isClosed` when it sent one, else from the status. */
export function isProjectClosed(project: { isClosed?: boolean | null; status?: string | null }): boolean {
  return project.isClosed ?? isClosedProjectStatus(project.status);
}
