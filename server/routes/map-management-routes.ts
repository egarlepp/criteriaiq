// MAP management / analytics routes (Phase 8 extraction #9e).
//
// Final live MAP slice — two read paths:
//   GET  /api/map/projects-summary                         (MAP Management: one row per plan)
//   GET  /api/projects/:projectId/map/assignment-analytics (workload distribution)
//
// Plus the four backward-compatibility stubs that surfaced when the
// deprecated mapAssignments table was retired (they each return
// `deprecated: true` and exist solely so old clients don't 404):
//   POST   /api/projects/:projectId/map/assignments/bulk
//   DELETE /api/projects/:projectId/map/assignments/bulk
//   POST   /api/projects/:projectId/map/assignments
//   GET    /api/projects/:projectId/map/assignments
import { isUuid } from "@shared/ids";
import type { Express } from "express";
import { sql, inArray } from "drizzle-orm";
import { storage } from "../storage";
import { isAuthenticated } from "../auth/simpleAuth";
import { teams, users } from "@shared/schema";
import { hasProjectAccess } from "../lib/project-access";
import { requireInternalUser } from "../lib/internal-access";
import { filterProjectsForViewer } from "../lib/project-list-access";
import { isUpcoming, upcomingLimits } from "../services/map-scheduling";
import { isMapItemComplete, mapItemStatusSchema } from "@shared/map-status";
import { mapOverallProgress, type MapProjectSummary } from "@shared/map-summary";

export function registerMapManagementRoutes(app: Express) {
  // Backward-compat stubs for the retired mapAssignments table.
  app.post("/api/projects/:projectId/map/assignments/bulk", isAuthenticated, async (req, res) => {
    res.json({ success: true, assignmentsCreated: 0, assignments: [], deprecated: true, message: "Assignments are now managed directly through entity update endpoints" });
  });

  app.delete("/api/projects/:projectId/map/assignments/bulk", isAuthenticated, async (req, res) => {
    res.json({ success: true, assignmentsDeleted: 0, deprecated: true, message: "Assignments are now managed directly through entity update endpoints" });
  });

  app.post("/api/projects/:projectId/map/assignments", isAuthenticated, async (req, res) => {
    res.json({ success: true, deprecated: true, message: "Use entity update endpoints instead" });
  });

  app.get("/api/projects/:projectId/map/assignments", isAuthenticated, async (req, res) => {
    res.json({ assignments: [], deprecated: true, message: "Assignments are now stored in entity columns" });
  });

  // MAP Management: every project with a plan that the viewer may open, with
  // the plan's counts and progress. Staff only, like the page.
  app.get("/api/map/projects-summary", isAuthenticated, requireInternalUser, async (req: any, res) => {
    try {
      const { id: userId, role, email } = req.session.user;
      const projects = filterProjectsForViewer(await storage.listProjectsWithMap(), userId, role, email);
      const counts = await storage.getMapCounts(projects.map((project) => project.id), new Date());

      const summaries: MapProjectSummary[] = projects.map((project) => {
        const mapCounts = counts.get(project.id)!;
        return {
          projectId: project.id,
          mapName: project.mapName,
          customerName: project.customerName,
          solutionName: project.solutionName,
          status: project.status,
          startDate: project.startDate?.toISOString() ?? null,
          endDate: project.endDate?.toISOString() ?? null,
          primaryEngineer: project.primaryEngineerId
            ? { id: project.primaryEngineerId, firstName: project.primaryEngineerFirstName, lastName: project.primaryEngineerLastName }
            : null,
          ...mapCounts,
          overallProgress: mapOverallProgress(mapCounts),
        };
      });
      res.json(summaries);
    } catch (error) {
      console.error("Error fetching MAP summaries:", error);
      res.status(500).json({ message: "Failed to fetch MAP summaries" });
    }
  });

  // Get comprehensive assignment tracking analytics for a project
  app.get("/api/projects/:projectId/map/assignment-analytics", isAuthenticated, requireInternalUser, async (req: any, res) => {
    try {
      const projectId = req.params.projectId as string;
      const userId = req.session.user.id;
      const userRole = req.session.user.role;
      const userEmail = req.session.user.email;

      if (!isUuid(projectId)) {
        return res.status(400).json({ message: "Invalid project ID" });
      }

      // Check if user has access to this project
      const hasAccess = await hasProjectAccess(userId, userRole, userEmail, projectId);
      if (!hasAccess) {
        return res.status(403).json({ message: "Access denied - insufficient project permissions" });
      }

      // Get MAP data - phases, steps, and tasks with assignment fields
      const { phases, steps, tasks } = await storage.getProjectMap(projectId);

      // Helper function to check if a value is empty (null, undefined, empty string, or display placeholders)
      const isEmpty = (value: any): boolean => {
        return !value || value === '' || value === 'N/A' || value === 'Unassigned';
      };

      // Helper function to check if an entity has any assignments
      const hasAssignments = (entity: any): boolean => {
        return !isEmpty(entity.teamOwned) ||
               !isEmpty(entity.assignedToCustomerUserId) ||
               !isEmpty(entity.assignedToTeamId) ||
               !isEmpty(entity.assignedToUserId) ||
               !isEmpty(entity.additionalInternalUserId);
      };

      // Collect all unique user IDs and load user details
      const userIds = new Set<string>();

      // Extract user IDs from phases
      phases.forEach(phase => {
        if (!isEmpty(phase.assignedToCustomerUserId)) userIds.add(phase.assignedToCustomerUserId as string);
        if (!isEmpty(phase.assignedToUserId)) userIds.add(phase.assignedToUserId as string);
        if (!isEmpty(phase.additionalInternalUserId)) userIds.add(phase.additionalInternalUserId as string);
      });

      // Extract user IDs from steps
      steps.forEach(step => {
        if (!isEmpty(step.assignedToCustomerUserId)) userIds.add(step.assignedToCustomerUserId as string);
        if (!isEmpty(step.assignedToUserId)) userIds.add(step.assignedToUserId as string);
        if (!isEmpty(step.additionalInternalUserId)) userIds.add(step.additionalInternalUserId as string);
      });

      // Extract user IDs from tasks
      tasks.forEach(task => {
        if (!isEmpty(task.assignedToCustomerUserId)) userIds.add(task.assignedToCustomerUserId as string);
        if (!isEmpty(task.assignedToUserId)) userIds.add(task.assignedToUserId as string);
        if (!isEmpty(task.additionalInternalUserId)) userIds.add(task.additionalInternalUserId as string);
      });

      // Fetch user details for all assigned users
      const userDetailsMap = new Map();
      if (userIds.size > 0) {
        const userDetails = await storage.db
          .select({
            id: users.id,
            firstName: users.firstName,
            lastName: users.lastName,
            email: users.email,
            role: users.role,
          })
          .from(users)
          .where(sql`${users.id} IN (${sql.join(Array.from(userIds).map(id => sql`${id}`), sql`, `)})`);

        userDetails.forEach(user => {
          userDetailsMap.set(user.id, user);
        });
      }

      // Internal teams that own items ("Our team") get their own workload row,
      // keyed "team:<id>" so they never collide with a user id. The client
      // shows the team name and a Team badge from isTeam/teamName.
      const teamIds = new Set<string>();
      [...phases, ...steps, ...tasks].forEach(entity => {
        if (typeof entity.assignedToTeamId === 'string') teamIds.add(entity.assignedToTeamId);
      });
      if (teamIds.size > 0) {
        const teamRows = await storage.db
          .select({ id: teams.id, name: teams.name })
          .from(teams)
          .where(inArray(teams.id, Array.from(teamIds)));
        teamRows.forEach(team => {
          userDetailsMap.set(`team:${team.id}`, {
            id: `team:${team.id}`,
            firstName: team.name,
            lastName: '',
            email: null,
            role: null,
            isTeam: true,
            teamName: team.name,
          });
        });
      }

      // Group assignments by user
      const userWorkloads = new Map<string, {
        user: any;
        totalAssignments: number;
        phases: number;
        steps: number;
        tasks: number;
        completedItems: number;
        pendingItems: number;
        overdueItems: number;
        upcomingDeadlines: number;
        assignments: any[];
      }>();

      const now = new Date();
      // Upcoming: due within UPCOMING_WORKING_DAYS working days on each person's calendar.
      const upcomingLimit = await upcomingLimits(Array.from(userIds), now);

      // Helper to process entity assignments for a user
      const processEntityAssignment = (
        userId: string,
        entity: any,
        entityType: 'map_phase' | 'map_step' | 'map_task'
      ) => {
        const user = userDetailsMap.get(userId);
        if (!user) return;

        if (!userWorkloads.has(userId)) {
          userWorkloads.set(userId, {
            user,
            totalAssignments: 0,
            phases: 0,
            steps: 0,
            tasks: 0,
            completedItems: 0,
            pendingItems: 0,
            overdueItems: 0,
            upcomingDeadlines: 0,
            assignments: []
          });
        }

        const workload = userWorkloads.get(userId)!;

        // Add assignment details
        workload.assignments.push({
          entityType,
          entityId: entity.id,
          entityName: entity.name || entity.title || `${entityType} ${entity.id}`,
          entityStatus: entity.status,
          entityDueDate: entity.dueDate,
          entityDescription: entity.description
        });

        // Update counters
        workload.totalAssignments++;

        // Count by type
        if (entityType === 'map_phase') workload.phases++;
        else if (entityType === 'map_step') workload.steps++;
        else if (entityType === 'map_task') workload.tasks++;

        // Count by status
        if (isMapItemComplete(entity.status)) {
          workload.completedItems++;
        } else {
          workload.pendingItems++;
        }

        // Check for overdue items
        if (entity.dueDate && new Date(entity.dueDate) < now && !isMapItemComplete(entity.status)) {
          workload.overdueItems++;
        }

        // Check for upcoming deadlines (within UPCOMING_WORKING_DAYS working days)
        if (isUpcoming(entity.dueDate, now, upcomingLimit.get(userId))) {
          workload.upcomingDeadlines++;
        }
      };

      // Process all phases
      phases.forEach(phase => {
        if (!isEmpty(phase.assignedToCustomerUserId)) {
          processEntityAssignment(phase.assignedToCustomerUserId as string, phase, 'map_phase');
        }
        if (!isEmpty(phase.assignedToUserId)) {
          processEntityAssignment(phase.assignedToUserId as string, phase, 'map_phase');
        }
        if (!isEmpty(phase.additionalInternalUserId)) {
          processEntityAssignment(phase.additionalInternalUserId as string, phase, 'map_phase');
        }
        if (typeof phase.assignedToTeamId === 'string') {
          processEntityAssignment(`team:${phase.assignedToTeamId}`, phase, 'map_phase');
        }
      });

      // Process all steps
      steps.forEach(step => {
        if (!isEmpty(step.assignedToCustomerUserId)) {
          processEntityAssignment(step.assignedToCustomerUserId as string, step, 'map_step');
        }
        if (!isEmpty(step.assignedToUserId)) {
          processEntityAssignment(step.assignedToUserId as string, step, 'map_step');
        }
        if (!isEmpty(step.additionalInternalUserId)) {
          processEntityAssignment(step.additionalInternalUserId as string, step, 'map_step');
        }
        if (typeof step.assignedToTeamId === 'string') {
          processEntityAssignment(`team:${step.assignedToTeamId}`, step, 'map_step');
        }
      });

      // Process all tasks
      tasks.forEach(task => {
        if (!isEmpty(task.assignedToCustomerUserId)) {
          processEntityAssignment(task.assignedToCustomerUserId as string, task, 'map_task');
        }
        if (!isEmpty(task.assignedToUserId)) {
          processEntityAssignment(task.assignedToUserId as string, task, 'map_task');
        }
        if (!isEmpty(task.additionalInternalUserId)) {
          processEntityAssignment(task.additionalInternalUserId as string, task, 'map_task');
        }
        if (typeof task.assignedToTeamId === 'string') {
          processEntityAssignment(`team:${task.assignedToTeamId}`, task, 'map_task');
        }
      });

      // Convert map to array and calculate distribution metrics
      const userWorkloadArray = Array.from(userWorkloads.values());

      // Calculate workload distribution statistics
      const totalAssignments = userWorkloadArray.reduce((sum, w) => sum + w.totalAssignments, 0);
      const averageWorkload = totalAssignments / Math.max(userWorkloadArray.length, 1);
      const maxWorkload = Math.max(...userWorkloadArray.map(w => w.totalAssignments), 0);
      const minWorkload = userWorkloadArray.length > 0 ? Math.min(...userWorkloadArray.map(w => w.totalAssignments)) : 0;

      // Identify workload balance issues
      const overloadedUsers = userWorkloadArray.filter(w => w.totalAssignments > averageWorkload * 1.5);
      const underloadedUsers = userWorkloadArray.filter(w => w.totalAssignments < averageWorkload * 0.5);

      // Calculate assignment distribution by entity type - count entities with ANY assignment
      const entityDistribution = {
        phases: {
          total: phases.length,
          assigned: phases.filter(p => hasAssignments(p)).length,
          unassigned: phases.filter(p => !hasAssignments(p)).length
        },
        steps: {
          total: steps.length,
          assigned: steps.filter(s => hasAssignments(s)).length,
          unassigned: steps.filter(s => !hasAssignments(s)).length
        },
        tasks: {
          total: tasks.length,
          assigned: tasks.filter(t => hasAssignments(t)).length,
          unassigned: tasks.filter(t => !hasAssignments(t)).length
        }
      };

      // For assignment timeline metrics, we can't track "recent assignments" without timestamps
      // So we'll use updatedAt as a proxy for assignment changes
      const weekAgo = new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000);
      const recentlyUpdatedEntities = [
        ...phases.filter(p => hasAssignments(p) && p.updatedAt && new Date(p.updatedAt) >= weekAgo),
        ...steps.filter(s => hasAssignments(s) && s.updatedAt && new Date(s.updatedAt) >= weekAgo),
        ...tasks.filter(t => hasAssignments(t) && t.updatedAt && new Date(t.updatedAt) >= weekAgo)
      ];

      const assignmentAnalytics = {
        projectId,
        userWorkloads: userWorkloadArray.sort((a, b) => b.totalAssignments - a.totalAssignments),
        distributionMetrics: {
          totalUsers: userWorkloadArray.length,
          totalAssignments,
          averageWorkload: Math.round(averageWorkload * 100) / 100,
          maxWorkload,
          minWorkload,
          workloadSpread: maxWorkload - minWorkload,
          balanceScore: totalAssignments > 0 ? Math.max(0, 100 - (((maxWorkload - minWorkload) / Math.max(averageWorkload, 1)) * 25)) : 100
        },
        workloadBalance: {
          isBalanced: overloadedUsers.length === 0 && underloadedUsers.length === 0,
          overloadedUsers: overloadedUsers.map(u => ({
            userId: u.user.id,
            name: `${u.user.firstName || ''} ${u.user.lastName || ''}`.trim() || u.user.email,
            assignments: u.totalAssignments,
            overloadRatio: Math.round((u.totalAssignments / Math.max(averageWorkload, 1)) * 100) / 100
          })),
          underloadedUsers: underloadedUsers.map(u => ({
            userId: u.user.id,
            name: `${u.user.firstName || ''} ${u.user.lastName || ''}`.trim() || u.user.email,
            assignments: u.totalAssignments,
            underloadRatio: Math.round((u.totalAssignments / Math.max(averageWorkload, 1)) * 100) / 100
          }))
        },
        entityDistribution,
        assignmentTimeline: {
          recentAssignments: recentlyUpdatedEntities.length,
          totalOverdueItems: userWorkloadArray.reduce((sum, w) => sum + w.overdueItems, 0),
          totalUpcomingDeadlines: userWorkloadArray.reduce((sum, w) => sum + w.upcomingDeadlines, 0),
          completionRate: Math.round((userWorkloadArray.reduce((sum, w) => sum + w.completedItems, 0) / Math.max(totalAssignments, 1)) * 100)
        },
        lastUpdated: new Date().toISOString()
      };

      res.json(assignmentAnalytics);
    } catch (error: any) {
      console.error("Error fetching assignment analytics:", error);
      res.status(500).json({ message: "Failed to fetch assignment analytics" });
    }
  });
}
