// Who gets a live MAP update. The answer is worked out for each update, not
// kept from when the browser connected, so a new project, a change in access
// or a MAP that stops being shared counts right away. The rules are the ones
// GET /api/projects/:projectId/map applies: the person can open the project,
// and for Customer, Partner and Guest users its MAP tab is shared.
import { storage } from "../storage";
import { loadUserAuthState } from "../auth/session-revocation";
import { tabSharedWithOutsideUsers } from "@shared/deliverables-visibility";
import { isExternalRole } from "./internal-access";
import { filterProjectsForViewer } from "./project-list-access";

export interface LiveViewer {
  id: string;
  email: string | null | undefined;
}

/**
 * The connected people who may receive an update to this project's MAP, with
 * the role each has now. Deactivated users are left out.
 */
export async function mapLiveAudience(projectId: number, viewers: LiveViewer[]): Promise<Map<string, string>> {
  const audience = new Map<string, string>();
  if (viewers.length === 0) return audience;
  const project = await storage.getProjectMapAccessRow(projectId);
  if (!project) return audience;
  const shared = tabSharedWithOutsideUsers(project.deliverablesVisibility, "map");

  await Promise.all(
    viewers.map(async ({ id, email }) => {
      const { role, allowed } = await loadUserAuthState(id);
      if (!allowed || !role) return;
      if (isExternalRole(role) && !shared) return;
      if (filterProjectsForViewer([project], id, role, email).length > 0) audience.set(id, role);
    }),
  );
  return audience;
}
