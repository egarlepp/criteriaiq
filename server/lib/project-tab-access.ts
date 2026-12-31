// Applies a project's tab sharing (shared/deliverables-visibility.ts) to the
// data behind each tab. Customer, Partner and Guest users get a tab's data
// only while the tab is shared; staff are never limited here. These checks
// come on top of the project access checks in project-access.ts.
import { isUuid } from "@shared/ids";
import type { Request, RequestHandler } from "express";
import { storage } from "../storage";
import type { ProjectJourney } from "../storage/value-journey";
import { hasProjectEditAccess } from "./project-access";
import { canOpenProject } from "./project-route-access";
import { isExternalRole } from "./internal-access";
import { tabSharedWithOutsideUsers, type DeliverablesVisibility, type DeliverableTab } from "@shared/deliverables-visibility";

/** Sent when a tab is not shared; the same text whether or not the project exists. */
export const TAB_NOT_SHARED_MESSAGE = "This part of the project is not shared with you";

/** Whether a user in this role may see the tab's data on this project. */
export async function canSeeProjectTab(role: string | null | undefined, projectId: string, tab: DeliverableTab): Promise<boolean> {
  if (!isExternalRole(role)) return true;
  const project = await storage.getProjectById(projectId);
  return !!project && tabSharedWithOutsideUsers(project.deliverablesVisibility as DeliverablesVisibility | null, tab);
}

/** Edit access to the project, and to this tab of it. */
export async function hasTabEditAccess(
  userId: string,
  role: string | null | undefined,
  email: string | null | undefined,
  projectId: string,
  tab: DeliverableTab,
): Promise<boolean> {
  return (await hasProjectEditAccess(userId, role, email, projectId)) && (await canSeeProjectTab(role, projectId, tab));
}

/** Whether the signed-in user may open the project and see this tab of it. */
export async function canOpenProjectTab(req: Request, projectId: string, tab: DeliverableTab): Promise<boolean> {
  const role = (req as unknown as { session?: { user?: { role?: string | null } } }).session?.user?.role;
  return (await canOpenProject(req, projectId)) && (await canSeeProjectTab(role, projectId, tab));
}

/**
 * Route guard for a tab's routes: refuses outside users who can't open the
 * project named by the route parameter, or whose tab is not shared. Staff
 * pass; the route's own access check still applies to everyone.
 */
export function requireSharedTab(tab: DeliverableTab, param = "projectId"): RequestHandler {
  return async (req, res, next) => {
    try {
      const role = (req as unknown as { session?: { user?: { role?: string | null } } }).session?.user?.role;
      if (!isExternalRole(role)) return next();
      const projectId = req.params[param] as string;
      if (!isUuid(projectId)) {
        res.status(400).json({ message: "Invalid project ID" });
        return;
      }
      if (!(await canOpenProjectTab(req, projectId, tab))) {
        res.status(403).json({ message: TAB_NOT_SHARED_MESSAGE });
        return;
      }
      next();
    } catch (error) {
      next(error);
    }
  };
}

const NO_AGREEMENT: ProjectJourney["agreement"] = { status: "none", agreedAt: null, agreedByName: null, requestedAt: null };

/**
 * The value journey an outside user may see. Its stages are the plan's
 * phases, so a hidden MAP leaves none; hidden success criteria leave the
 * stages without their criteria, totals and the customer agreement.
 */
export function journeyForOutsideUser(journey: ProjectJourney, visibility: DeliverablesVisibility | null | undefined): ProjectJourney {
  const showPlan = tabSharedWithOutsideUsers(visibility, "map");
  const showCriteria = tabSharedWithOutsideUsers(visibility, "success-criteria");
  const stages = showPlan ? journey.stages : [];
  if (showCriteria) return { stages, agreement: journey.agreement };
  return {
    stages: stages.map((stage) => ({
      ...stage,
      agreementGate: false,
      criteria: [],
      mustHaves: { total: 0, met: 0 },
      niceToHaves: { total: 0, met: 0 },
    })),
    agreement: NO_AGREEMENT,
  };
}
