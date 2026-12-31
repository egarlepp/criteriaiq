// Route-level project checks built on hasProjectAccess (project-access.ts):
// a guard for routes whose path names a project, a check for a project id
// that arrives another way (body, or a row the route loads), and the set of
// projects a viewer may open, for routes that list rows from many projects.
import { isUuid } from "@shared/ids";
import type { Request, RequestHandler } from "express";
import { storage } from "../storage";
import { hasProjectAccess } from "./project-access";
import { isExternalRole } from "./internal-access";
import { filterProjectsForViewer, PROJECT_LIST_RESTRICTED_ROLES } from "./project-list-access";

interface SessionUser {
  id: string;
  role?: string | null;
  email?: string | null;
}

function sessionUser(req: Request): SessionUser | undefined {
  return (req as unknown as { session?: { user?: SessionUser } }).session?.user;
}

/** Whether the signed-in user may open this project. */
export async function canOpenProject(req: Request, projectId: string): Promise<boolean> {
  const user = sessionUser(req);
  if (!user?.id || !user.role) return false;
  return hasProjectAccess(user.id, user.role, user.email, projectId);
}

/**
 * Whether the signed-in user may open the project a row belongs to. A row
 * with no project passes, so use it only on staff routes.
 */
export async function canOpenRowProject(req: Request, projectId: string | null | undefined): Promise<boolean> {
  return projectId == null || canOpenProject(req, projectId);
}

/**
 * Route guard: refuses anyone who can't open the project named by the route
 * parameter. Answers 403 for a missing project too, so ids can't be probed.
 */
export function requireProjectAccess(param = "id"): RequestHandler {
  return async (req, res, next) => {
    try {
      const projectId = req.params[param] as string;
      if (!isUuid(projectId)) {
        res.status(400).json({ message: "Invalid project ID" });
        return;
      }
      if (!(await canOpenProject(req, projectId))) {
        res.status(403).json({ message: "Access denied" });
        return;
      }
      next();
    } catch (error) {
      next(error);
    }
  };
}

/**
 * The ids of the projects this user may open, or null when their role sees
 * every project.
 */
export async function openableProjectIds(req: Request): Promise<ReadonlySet<string> | null> {
  const user = sessionUser(req);
  if (!user?.id || !user.role) return new Set();
  if (!PROJECT_LIST_RESTRICTED_ROLES.has(user.role)) return null;
  const rows = await storage.getProjectAccessRows();
  return new Set(filterProjectsForViewer(rows, user.id, user.role, user.email).map((row) => row.id));
}

/** Whether the signed-in user is a Customer, Partner or Guest. */
export function isExternalViewer(req: Request): boolean {
  return isExternalRole(sessionUser(req)?.role);
}
