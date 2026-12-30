// How far the signed-in user may go with a project's MAP from the Account
// Portal. Decides what to show only: the server checks every request.
import { tabSharedWithOutsideUsers, type DeliverablesVisibility } from "@shared/deliverables-visibility";

export type ProjectAccessLevel = "edit" | "view" | "read" | "none";

/** An access entry as the API returns it: a person (id, email) or the stored row (userId, userEmail). */
interface AccessEntry {
  id?: string | null;
  userId?: string | null;
  email?: string | null;
  userEmail?: string | null;
  permission?: string | null;
}

interface AccessProject {
  customerUsers?: unknown;
  additionalAccess?: unknown;
  deliverablesVisibility?: DeliverablesVisibility | null;
}

interface AccessViewer {
  id: string;
  email?: string | null;
  role?: string | null;
}

const OUTSIDE_ROLES = ["customer", "partner", "guest"];
const LEVELS: readonly string[] = ["edit", "view", "read", "none"] satisfies ProjectAccessLevel[];

function entryLevel(entries: unknown, viewer: AccessViewer): ProjectAccessLevel | null {
  if (!Array.isArray(entries)) return null;
  const email = viewer.email?.trim().toLowerCase();
  const entry = (entries as Array<AccessEntry | null>).find(
    (e) => !!e && (e.id === viewer.id || e.userId === viewer.id || (!!email && (e.email ?? e.userEmail)?.trim().toLowerCase() === email)),
  );
  const level = entry?.permission?.toLowerCase() ?? "";
  return LEVELS.includes(level) ? (level as ProjectAccessLevel) : null;
}

/** Staff may edit. Outside users get their permission on the project, and nothing while its MAP isn't shared. */
export function mapAccessLevel(project: AccessProject, viewer: AccessViewer | null | undefined): ProjectAccessLevel {
  if (!viewer) return "none";
  if (!OUTSIDE_ROLES.includes(viewer.role?.toLowerCase() ?? "")) return "edit";
  if (!tabSharedWithOutsideUsers(project.deliverablesVisibility, "map")) return "none";
  return entryLevel(project.customerUsers, viewer) ?? entryLevel(project.additionalAccess, viewer) ?? "none";
}
