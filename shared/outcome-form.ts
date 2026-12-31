// Outcome form v2: types shared by the outcome dialog, its routes and the
// AI draft. See docs/features/outcome-intelligence-system.md.
import { z } from "zod";

/** "Did the validation decide this deal?" */
export const VALIDATION_INFLUENCE = ["decided", "contributed", "no_effect", "unknown"] as const;
export type ValidationInfluence = (typeof VALIDATION_INFLUENCE)[number];
export const ValidationInfluenceEnum = z.enum(VALIDATION_INFLUENCE);

/** Most other reasons an outcome can carry besides the primary one. */
export const MAX_SECONDARY_REASONS = 3;

/**
 * What the project looked like when it closed. Taken by the server when the
 * close is detected and copied onto the outcome when it is saved; never
 * typed in. Every field may be null when the project had no such data.
 */
export interface OutcomeSnapshot {
  takenAt: string;
  status: string | null;
  customerStatus: string | null;
  salesStage: string | null;
  /** The project's Opportunity ACV as entered, parsed to a number. */
  dealAmount: number | null;
  criteria: { total: number; met: number; failed: number; open: number; excluded: number };
  gaps: { open: number; critical: number };
  mapTasks: { total: number; completed: number };
  /** Days from start date to close; plannedDays from start to end date. */
  daysInValidation: number | null;
  plannedDays: number | null;
  competitors: Array<{ id: string; name: string }>;
}

/** Form fields the AI may draft. */
export const AI_DRAFT_FIELDS = [
  "validationInfluence",
  "primaryReasonCode",
  "secondaryReasonCodes",
  "winningCompetitorId",
  "competitorIds",
  "linkedGapIds",
  "linkedCriteriaIds",
  "executiveSummary",
] as const;
export type AiDraftField = (typeof AI_DRAFT_FIELDS)[number];
export const AiDraftFieldEnum = z.enum(AI_DRAFT_FIELDS);

/** Where a suggestion came from, for the "Why" line under a field. */
export interface AiDraftSource {
  id: string;
  kind: "project_note" | "engineer_note" | "management_note" | "message" | "criterion" | "gap" | "competitor" | "crm";
  label: string;
  date: string | null;
}

export interface AiDraftSuggestion {
  /** One short sentence, quoting the source where it can. */
  why: string;
  sourceIds: string[];
}

export interface AiDraftResponse {
  values: {
    validationInfluence?: ValidationInfluence;
    primaryReasonCode?: string;
    secondaryReasonCodes?: string[];
    winningCompetitorId?: string | null;
    competitorIds?: string[];
    linkedGapIds?: string[];
    linkedCriteriaIds?: string[];
    executiveSummary?: string;
  };
  /** Keyed by field; a field with no entry had no evidence and stays blank. */
  suggestions: Partial<Record<AiDraftField, AiDraftSuggestion>>;
  sources: AiDraftSource[];
  /** Fields the AI found nothing for. */
  noEvidence: AiDraftField[];
  model: string;
  provider: string;
}

/**
 * Saved on the outcome: which fields the AI drafted, and of those which
 * the person kept as drafted and which they changed. Lets the analytics
 * count only answers a person confirmed or wrote.
 */
export const aiAssistSchema = z.object({
  drafted: z.array(AiDraftFieldEnum).max(AI_DRAFT_FIELDS.length),
  kept: z.array(AiDraftFieldEnum).max(AI_DRAFT_FIELDS.length),
  edited: z.array(AiDraftFieldEnum).max(AI_DRAFT_FIELDS.length),
  provider: z.string().max(50).optional(),
  model: z.string().max(100).optional(),
});
export type AiAssist = z.infer<typeof aiAssistSchema>;

/**
 * The form shows 1 to 5 for each score. Stored values keep the scales the
 * Quadrant Analysis reads (fit and alignment 1-100, pain 1-10).
 */
export function scoreToStep(value: number | null | undefined, max: 100 | 10): number | null {
  if (value === null || value === undefined || value <= 0) return null;
  return Math.min(5, Math.max(1, Math.round((value / max) * 5)));
}

export function stepToScore(step: number | null, max: 100 | 10): number | null {
  if (step === null) return null;
  return Math.round((step / 5) * max);
}
