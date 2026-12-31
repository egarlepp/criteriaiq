// Who may see and change the shared Artifacts library: documents, links and
// code scripts. Internal staff see and edit everything. External users
// (Customer, Guest, Partner) only read active items that are not tied to
// another account, a project they can't open, a competitor, or an internal-only type (nor someone
// else's rich-text pictures and support attachments), and may only
// delete documents they uploaded themselves.
import { storage } from "../storage";
import { isExternalRole } from "./internal-access";
import { getExternalUserAccountIds } from "./customer-access";
import { filterProjectsForViewer } from "./project-list-access";

// Item types written for staff (competitive and deal notes). Never shown to
// external users, whatever the item's account scope says.
export const INTERNAL_ONLY_LIBRARY_TYPES: ReadonlySet<string> = new Set([
  "Internal Notes",
  "Win/Loss Info",
  "Battlecard",
]);

export interface LibraryItem {
  isActive?: boolean | null;
  accountIds?: string[] | null;
  customerId?: string | null;
  competitorId?: string | null;
  /** The project an item was added to, when there is one. */
  projectId?: string | null;
  documentType?: string | null;
  linkType?: string | null;
  /** Documents only: the file's storage key and who uploaded it. */
  gcsPath?: string | null;
  uploadedByUserId?: string | null;
}

// Files that belong to no account: pictures pasted into rich text, and
// attachments on a support request with no account. They are stored as
// documents but are not library items, so outside users see only their own.
const UPLOADER_ONLY_PREFIXES = ["system/rich-text/", "system/support-attachments/"];

export interface LibraryViewer {
  userId: string;
  external: boolean;
  /** Accounts an external viewer belongs to. Empty for internal viewers. */
  accountIds: ReadonlySet<string>;
  /** Projects whose Artifacts tab is not shared. Empty for internal viewers. */
  hiddenArtifactProjectIds: ReadonlySet<string>;
  /** Projects an external viewer may open. Empty for internal viewers. */
  openProjectIds: ReadonlySet<string>;
}

interface SessionRequest {
  session?: { user?: { id?: string; role?: string | null; email?: string | null } };
}

export async function getLibraryViewer(req: SessionRequest): Promise<LibraryViewer> {
  const user = req.session?.user;
  const userId = user?.id ?? "";
  const external = !user?.role || isExternalRole(user.role);
  if (!external) return { userId, external, accountIds: new Set(), hiddenArtifactProjectIds: new Set(), openProjectIds: new Set() };
  const accountIds = userId ? await getExternalUserAccountIds(userId, user?.email) : [];
  const hiddenArtifactProjectIds = new Set(await storage.getProjectIdsWithHiddenArtifacts());
  const projects = userId ? filterProjectsForViewer(await storage.getProjectAccessRows(), userId, user?.role, user?.email) : [];
  return {
    userId,
    external,
    accountIds: new Set(accountIds),
    hiddenArtifactProjectIds,
    openProjectIds: new Set(projects.map((project) => project.id)),
  };
}

export function canViewLibraryItem(viewer: LibraryViewer, item: LibraryItem): boolean {
  if (!viewer.external) return true;
  if (item.isActive === false) return false;
  if (UPLOADER_ONLY_PREFIXES.some((prefix) => item.gcsPath?.startsWith(prefix))) {
    return item.uploadedByUserId === viewer.userId;
  }
  if (item.projectId != null && viewer.hiddenArtifactProjectIds.has(item.projectId)) return false;
  if (item.competitorId != null) return false;
  if (item.documentType && INTERNAL_ONLY_LIBRARY_TYPES.has(item.documentType)) return false;
  if (item.linkType && INTERNAL_ONLY_LIBRARY_TYPES.has(item.linkType)) return false;
  if (item.customerId != null && !viewer.accountIds.has(item.customerId)) return false;
  if (Array.isArray(item.accountIds) && item.accountIds.length > 0) {
    return item.accountIds.some((id) => viewer.accountIds.has(id));
  }
  // Tied to a project but to no account: only for people on that project.
  if (item.projectId != null && item.customerId == null) return viewer.openProjectIds.has(item.projectId);
  return true;
}

export function filterLibraryItems<T extends LibraryItem>(viewer: LibraryViewer, items: T[]): T[] {
  if (!viewer.external) return items;
  return items.filter((item) => canViewLibraryItem(viewer, item));
}

/** External users may delete only a document they uploaded and can still see. */
export function canDeleteDocument(
  viewer: LibraryViewer,
  document: LibraryItem,
): boolean {
  if (!viewer.external) return true;
  return document.uploadedByUserId === viewer.userId && canViewLibraryItem(viewer, document);
}
