// Outcome form v2 — mixin for DatabaseStorage. Reason codes admins manage,
// the rows the close snapshot is built from, the project's competitors and
// criteria the form offers, and the project material the AI draft reads.
// See docs/features/outcome-intelligence-system.md.
import { db } from "../db";
import { and, asc, count, desc, eq, inArray, isNull, max } from "drizzle-orm";
import {
  CancelledReasonCodeEnum,
  LostReasonCodeEnum,
  WonReasonCodeEnum,
  competitors,
  mapTasks,
  outcomeReasonCodes,
  projectCompetitors,
  projectGaps,
  projectMessages,
  projects,
  successCriteria,
  users,
} from "@shared/schema";
import type { OutcomeReasonCode } from "@shared/schema";
import type { SnapshotInput } from "../lib/outcome-snapshot";

type OutcomeTypeKey = "won" | "lost" | "cancelled";

const DEFAULT_REASON_CODES: Record<OutcomeTypeKey, readonly string[]> = {
  won: WonReasonCodeEnum.options,
  lost: LostReasonCodeEnum.options,
  cancelled: CancelledReasonCodeEnum.options,
};

/** Messages the AI draft reads, newest first. */
const AI_MESSAGE_LIMIT = 40;

export interface OutcomeFormOptions {
  competitors: Array<{ id: string; name: string }>;
  criteria: Array<{ id: string; criterion: string; status: string | null; priority: string }>;
  gaps: Array<{ id: string; gapName: string; status: string; criticality: string }>;
}

export interface OutcomeAiMaterial {
  project: {
    customerName: string;
    solutionName: string;
    opportunityName: string | null;
    businessProblem: string | null;
    customerObjective: string | null;
    notes: string | null;
    engineerNotes: string | null;
    mgmtNotes: string | null;
    currentSituation: string | null;
    feedbackComments: string | null;
    salesStage: string | null;
    updatedAt: Date | null;
  };
  criteria: Array<{ id: string; criterion: string; status: string | null; priority: string; notes: string | null }>;
  gaps: Array<{ id: string; gapName: string; status: string; criticality: string; description: string }>;
  competitors: Array<{ id: string; name: string; notes: string | null; outcomeNotes: string | null; threatLevel: string | null }>;
  messages: Array<{ id: string; body: string; createdAt: Date; authorName: string | null }>;
}

export class OutcomeFormStorageMixin {
  /**
   * Reason codes, active first by sort order. The built-in codes are added
   * the first time a type is read, so a new install starts with them and an
   * admin can rename, reorder or switch them off from there.
   */
  async listOutcomeReasonCodes(outcomeType?: OutcomeTypeKey): Promise<OutcomeReasonCode[]> {
    await this.ensureDefaultOutcomeReasonCodes();
    const where = outcomeType ? eq(outcomeReasonCodes.outcomeType, outcomeType) : undefined;
    return db
      .select()
      .from(outcomeReasonCodes)
      .where(where)
      .orderBy(asc(outcomeReasonCodes.outcomeType), asc(outcomeReasonCodes.sortOrder), asc(outcomeReasonCodes.id));
  }

  async ensureDefaultOutcomeReasonCodes(): Promise<void> {
    const rows = await db
      .select({ outcomeType: outcomeReasonCodes.outcomeType, n: count() })
      .from(outcomeReasonCodes)
      .groupBy(outcomeReasonCodes.outcomeType);
    const present = new Set(rows.filter((r) => Number(r.n) > 0).map((r) => r.outcomeType));
    const missing = (Object.keys(DEFAULT_REASON_CODES) as OutcomeTypeKey[]).filter((t) => !present.has(t));
    if (missing.length === 0) return;
    await db
      .insert(outcomeReasonCodes)
      .values(
        missing.flatMap((type) =>
          DEFAULT_REASON_CODES[type].map((code, i) => ({ outcomeType: type, code, label: null, sortOrder: (i + 1) * 10 })),
        ),
      )
      .onConflictDoNothing();
  }

  async getOutcomeReasonCode(id: string): Promise<OutcomeReasonCode | null> {
    const [row] = await db.select().from(outcomeReasonCodes).where(eq(outcomeReasonCodes.id, id)).limit(1);
    return row || null;
  }

  /** Adds a code (stored as the label typed). Null when the type already has it. */
  async createOutcomeReasonCode(outcomeType: OutcomeTypeKey, label: string): Promise<OutcomeReasonCode | null> {
    const [{ top }] = await db
      .select({ top: max(outcomeReasonCodes.sortOrder) })
      .from(outcomeReasonCodes)
      .where(eq(outcomeReasonCodes.outcomeType, outcomeType));
    const [row] = await db
      .insert(outcomeReasonCodes)
      .values({ outcomeType, code: label, label, sortOrder: (Number(top) || 0) + 10 })
      .onConflictDoNothing()
      .returning();
    return row || null;
  }

  async updateOutcomeReasonCode(
    id: string,
    data: { label?: string; isActive?: boolean; sortOrder?: number },
  ): Promise<OutcomeReasonCode | null> {
    const [row] = await db
      .update(outcomeReasonCodes)
      .set({ ...data, updatedAt: new Date() })
      .where(eq(outcomeReasonCodes.id, id))
      .returning();
    return row || null;
  }

  /** The rows buildOutcomeSnapshot() needs; null when the project is gone. */
  async getOutcomeSnapshotInput(projectId: string): Promise<SnapshotInput | null> {
    const [project] = await db
      .select({
        status: projects.status,
        customerStatus: projects.customerStatus,
        salesStage: projects.salesStage,
        opportunityAcvValue: projects.opportunityAcvValue,
        startDate: projects.startDate,
        endDate: projects.endDate,
        completedDate: projects.completedDate,
      })
      .from(projects)
      .where(eq(projects.id, projectId))
      .limit(1);
    if (!project) return null;

    const [criteria, tasks, gaps, comps] = await Promise.all([
      db
        .select({ status: successCriteria.status, count: count() })
        .from(successCriteria)
        .where(and(eq(successCriteria.projectId, projectId), eq(successCriteria.isActive, true)))
        .groupBy(successCriteria.status),
      db
        .select({ status: mapTasks.status, count: count() })
        .from(mapTasks)
        .where(eq(mapTasks.projectId, projectId))
        .groupBy(mapTasks.status),
      db
        .select({ status: projectGaps.status, criticality: projectGaps.criticality })
        .from(projectGaps)
        .where(eq(projectGaps.projectId, projectId)),
      this.getProjectCompetitorNames(projectId),
    ]);
    return {
      project,
      criteria: criteria.map((c) => ({ status: c.status, count: Number(c.count) })),
      tasks: tasks.map((t) => ({ status: t.status, count: Number(t.count) })),
      gaps,
      competitors: comps,
    };
  }

  async getProjectCompetitorNames(projectId: string): Promise<Array<{ id: string; name: string }>> {
    const rows = await db
      .select({ id: competitors.id, name: competitors.name })
      .from(projectCompetitors)
      .innerJoin(competitors, eq(competitors.id, projectCompetitors.competitorId))
      .where(eq(projectCompetitors.projectId, projectId))
      .orderBy(asc(competitors.name));
    const seen = new Set<string>();
    return rows.filter((r) => (seen.has(r.id) ? false : (seen.add(r.id), true)));
  }

  /** The competitors, criteria and gaps the outcome form offers. */
  async getOutcomeFormOptions(projectId: string): Promise<OutcomeFormOptions> {
    const [comps, criteria, gaps] = await Promise.all([
      this.getProjectCompetitorNames(projectId),
      db
        .select({
          id: successCriteria.id,
          criterion: successCriteria.criterion,
          status: successCriteria.status,
          priority: successCriteria.priority,
        })
        .from(successCriteria)
        .where(and(eq(successCriteria.projectId, projectId), eq(successCriteria.isActive, true)))
        .orderBy(asc(successCriteria.lineNumber), asc(successCriteria.id)),
      db
        .select({
          id: projectGaps.id,
          gapName: projectGaps.gapName,
          status: projectGaps.status,
          criticality: projectGaps.criticality,
        })
        .from(projectGaps)
        .where(eq(projectGaps.projectId, projectId))
        .orderBy(asc(projectGaps.createdAt), asc(projectGaps.id)),
    ]);
    return {
      competitors: comps,
      criteria: criteria.map((c) => ({ ...c, criterion: c.criterion ?? "" })),
      gaps,
    };
  }

  /** What the AI draft reads. Null when the project is gone. */
  async getOutcomeAiMaterial(projectId: string): Promise<OutcomeAiMaterial | null> {
    const [project] = await db
      .select({
        customerName: projects.customerName,
        solutionName: projects.solutionName,
        opportunityName: projects.opportunityName,
        businessProblem: projects.businessProblem,
        customerObjective: projects.customerObjective,
        notes: projects.notes,
        engineerNotes: projects.engineerNotes,
        mgmtNotes: projects.mgmtNotes,
        currentSituation: projects.currentSituation,
        feedbackComments: projects.feedbackComments,
        salesStage: projects.salesStage,
        updatedAt: projects.updatedAt,
      })
      .from(projects)
      .where(eq(projects.id, projectId))
      .limit(1);
    if (!project) return null;

    const [criteria, gaps, comps, messages] = await Promise.all([
      db
        .select({
          id: successCriteria.id,
          criterion: successCriteria.criterion,
          status: successCriteria.status,
          priority: successCriteria.priority,
          notes: successCriteria.notes,
        })
        .from(successCriteria)
        .where(and(eq(successCriteria.projectId, projectId), eq(successCriteria.isActive, true)))
        .orderBy(asc(successCriteria.lineNumber), asc(successCriteria.id)),
      db
        .select({
          id: projectGaps.id,
          gapName: projectGaps.gapName,
          status: projectGaps.status,
          criticality: projectGaps.criticality,
          description: projectGaps.description,
        })
        .from(projectGaps)
        .where(eq(projectGaps.projectId, projectId)),
      db
        .select({
          id: competitors.id,
          name: competitors.name,
          notes: projectCompetitors.notes,
          outcomeNotes: projectCompetitors.outcomeNotes,
          threatLevel: projectCompetitors.threatLevel,
        })
        .from(projectCompetitors)
        .innerJoin(competitors, eq(competitors.id, projectCompetitors.competitorId))
        .where(eq(projectCompetitors.projectId, projectId)),
      db
        .select({
          id: projectMessages.id,
          body: projectMessages.body,
          createdAt: projectMessages.createdAt,
          firstName: users.firstName,
          lastName: users.lastName,
        })
        .from(projectMessages)
        .leftJoin(users, eq(users.id, projectMessages.authorUserId))
        .where(and(eq(projectMessages.projectId, projectId), isNull(projectMessages.deletedAt)))
        .orderBy(desc(projectMessages.createdAt))
        .limit(AI_MESSAGE_LIMIT),
    ]);

    return {
      project,
      criteria: criteria.map((c) => ({ ...c, criterion: c.criterion ?? "" })),
      gaps,
      competitors: comps,
      messages: messages.map((m) => ({
        id: m.id,
        body: m.body,
        createdAt: m.createdAt,
        authorName: [m.firstName, m.lastName].filter(Boolean).join(" ").trim() || null,
      })),
    };
  }

  /** Ids among the given ones that belong to the project (form validation). */
  async filterProjectCriteriaIds(projectId: string, ids: string[]): Promise<string[]> {
    if (ids.length === 0) return [];
    const rows = await db
      .select({ id: successCriteria.id })
      .from(successCriteria)
      .where(and(eq(successCriteria.projectId, projectId), inArray(successCriteria.id, ids)));
    return rows.map((r) => r.id);
  }

  async filterProjectGapIds(projectId: string, ids: string[]): Promise<string[]> {
    if (ids.length === 0) return [];
    const rows = await db
      .select({ id: projectGaps.id })
      .from(projectGaps)
      .where(and(eq(projectGaps.projectId, projectId), inArray(projectGaps.id, ids)));
    return rows.map((r) => r.id);
  }
}
