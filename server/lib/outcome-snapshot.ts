// Builds the project snapshot taken when a project closes (OutcomeSnapshot,
// shared/outcome-form.ts) from rows server/storage/outcome-form.ts reads.
// Pure, so the counting rules are tested without a database.
import type { OutcomeSnapshot } from "@shared/outcome-form";
import { countCriteria, countDone } from "./project-summary";

/** Gap statuses that no longer leave the customer without the capability. */
const RESOLVED_GAP_STATUSES = new Set(["Implemented", "Workaround Available"]);
const CRITICAL_GAP = "Blocker";
const DAY_MS = 86_400_000;

/** A project's Opportunity ACV as entered ("$120,000", "120000"), as a number; 0 when blank. */
export function parseAcv(value: string | null | undefined): number {
  if (!value) return 0;
  const n = parseFloat(value.replace(/[^0-9.\-]/g, ""));
  return Number.isFinite(n) ? n : 0;
}

export interface SnapshotInput {
  project: {
    status: string | null;
    customerStatus: string | null;
    salesStage: string | null;
    opportunityAcvValue: string | null;
    startDate: Date | null;
    endDate: Date | null;
    completedDate: Date | null;
  };
  criteria: Array<{ status: string | null; count: number }>;
  tasks: Array<{ status: string | null; count: number }>;
  gaps: Array<{ status: string; criticality: string }>;
  competitors: Array<{ id: string; name: string }>;
}

function days(from: Date | null, to: Date | null): number | null {
  if (!(from instanceof Date) || !(to instanceof Date)) return null;
  const n = Math.round((to.getTime() - from.getTime()) / DAY_MS);
  return n >= 0 ? n : null;
}

export function buildOutcomeSnapshot(input: SnapshotInput, now = new Date()): OutcomeSnapshot {
  const { project } = input;
  const openGaps = input.gaps.filter((g) => !RESOLVED_GAP_STATUSES.has(g.status));
  const amount = parseAcv(project.opportunityAcvValue);
  const tasks = countDone(input.tasks.map((t) => ({ projectId: "", ...t })));
  return {
    takenAt: now.toISOString(),
    status: project.status,
    customerStatus: project.customerStatus,
    salesStage: project.salesStage,
    dealAmount: amount > 0 ? amount : null,
    criteria: countCriteria(input.criteria.map((c) => ({ projectId: "", ...c }))),
    gaps: { open: openGaps.length, critical: openGaps.filter((g) => g.criticality === CRITICAL_GAP).length },
    mapTasks: tasks,
    daysInValidation: days(project.startDate, project.completedDate ?? now),
    plannedDays: days(project.startDate, project.endDate),
    competitors: input.competitors,
  };
}
