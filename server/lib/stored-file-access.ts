// Who may open a stored file through GET /api/files/<key>.
//
// The object key's folder decides the rule:
//   - login-screen branding: anyone, before sign-in
//   - other branding, email designs, solution icons, Flight Deck banners:
//     any signed-in user
//   - account logos: internal staff, and outside users of that account or of
//     one of its projects
//   - everything else: through the file's documents row, with the same rule
//     as GET /api/documents/:id (library-access.ts)
// A key that matches none of these is refused.
import { isUuid } from "@shared/ids";
import path from "path";
import { storage } from "../storage";
import { canViewLibraryItem, getLibraryViewer, type LibraryViewer } from "./library-access";

// The two branding slots the login screen shows before a session exists.
const PUBLIC_PREFIXES = ["system/branding/login_logo/", "system/branding/login_bg/"] as const;

// App chrome and shared pictures, not tied to an account.
const SHARED_PREFIXES = [
  "system/branding/",
  "system/email-assets/",
  "system/flight-deck/",
  "system/solution-icons/",
] as const;

const startsWithAny = (key: string, prefixes: readonly string[]) => prefixes.some((p) => key.startsWith(p));

/** The object key from Express's wildcard param, which is already URL-decoded. */
export function storedFileKey(param: string | string[] | undefined): string {
  return Array.isArray(param) ? param.join("/") : (param ?? "");
}

/**
 * True for a key in the one form the upload helpers write. Other spellings
 * of a path (`a//b`, `a/./b`, `a/../b`, backslashes) can reach the same file
 * on disk while missing the folder rules below, so they are refused.
 */
export function isCanonicalFileKey(key: string): boolean {
  if (!key || key.startsWith("/") || key.endsWith("/")) return false;
  if (key.includes("\\") || key.includes("\0") || path.win32.isAbsolute(key)) return false;
  if (key.split("/").includes("..")) return false;
  return path.posix.normalize(key) === key;
}

export function isPublicStoredFile(key: string): boolean {
  return isCanonicalFileKey(key) && startsWithAny(key, PUBLIC_PREFIXES);
}

type SignedInRequest = Parameters<typeof getLibraryViewer>[0];

/** The viewer's accounts, plus the accounts of projects shared with them. */
async function sharesAccount(viewer: LibraryViewer, accountIds: string[]): Promise<boolean> {
  if (!viewer.external) return true;
  if (accountIds.length === 0) return false;
  if (accountIds.some((id) => viewer.accountIds.has(id))) return true;
  const projectAccounts = await storage.getAccessibleCustomerIds(viewer.userId);
  return accountIds.some((id) => projectAccounts.includes(id));
}

/** May this signed-in user open the file stored under `key`? */
export async function canOpenStoredFile(req: SignedInRequest, key: string): Promise<boolean> {
  if (!req.session?.user?.id || !isCanonicalFileKey(key)) return false;
  if (startsWithAny(key, SHARED_PREFIXES)) return true;

  const viewer = await getLibraryViewer(req);

  const accountLogo = /^accounts\/([0-9a-f-]{36})\/logo\//.exec(key);
  if (accountLogo) return isUuid(accountLogo[1]) && sharesAccount(viewer, [accountLogo[1]]);
  // A logo uploaded while creating the account has no account id in its key.
  if (key.startsWith("accounts/logos/")) {
    return !viewer.external || sharesAccount(viewer, await storage.getAccountIdsByLogoKey(key));
  }

  const documents = await storage.getDocumentsByObjectKey(key);
  if (documents.length > 0) {
    return documents.some((doc) => !doc.deletedAt && canViewLibraryItem(viewer, doc));
  }
  // POST /api/support-requests/upload stores a file with no documents row.
  const supportFile = /^accounts\/([0-9a-f-]{36})\/support-attachments\//.exec(key);
  if (supportFile) return !viewer.external || viewer.accountIds.has(supportFile[1]);
  return !viewer.external && key.startsWith("system/support-attachments/");
}
