// One row of MAP Management (GET /api/map/projects-summary): a project that
// has a plan, with the plan's counts and progress.

export interface MapItemCounts {
  total: number;
  completed: number;
}

export interface MapProjectSummary {
  projectId: string;
  /** Null when the plan was never named. */
  mapName: string | null;
  customerName: string;
  solutionName: string | null;
  status: string | null;
  startDate: string | null;
  endDate: string | null;
  primaryEngineer: { id: string; firstName: string | null; lastName: string | null } | null;
  phases: MapItemCounts;
  steps: MapItemCounts;
  tasks: MapItemCounts;
  /** Tasks past their due date and not complete. */
  overdueTasks: number;
  tasksWithDueDates: number;
  /** 0-100, see mapOverallProgress. */
  overallProgress: number;
}

const PROGRESS_WEIGHTS = { phases: 0.4, steps: 0.35, tasks: 0.25 } as const;

/** A plan's progress in percent: phases count for 40%, steps for 35%, tasks for 25%. */
export function mapOverallProgress(counts: Record<keyof typeof PROGRESS_WEIGHTS, MapItemCounts>): number {
  const share = ({ total, completed }: MapItemCounts) => (total > 0 ? completed / total : 0);
  return Math.round(
    (share(counts.phases) * PROGRESS_WEIGHTS.phases +
      share(counts.steps) * PROGRESS_WEIGHTS.steps +
      share(counts.tasks) * PROGRESS_WEIGHTS.tasks) * 100,
  );
}
