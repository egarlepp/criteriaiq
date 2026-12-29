// Data shapes and helpers for the outcome form (ProjectOutcomeDialog) and the
// reason codes settings card. See docs/features/outcome-intelligence-system.md.
import type { TFunction } from "i18next";
import type { OutcomeSnapshot, AiDraftField } from "@shared/outcome-form";

export type OutcomeType = "won" | "lost" | "cancelled";

export interface OutcomeReasonCodeRow {
  id: number;
  outcomeType: OutcomeType;
  code: string;
  /** Null for a built-in code, whose name the app translates. */
  label: string | null;
  sortOrder: number;
  isActive: boolean;
}

/** GET /api/projects/:id/outcome-form */
export interface OutcomeFormData {
  snapshot: OutcomeSnapshot | null;
  competitors: Array<{ id: number; name: string }>;
  criteria: Array<{ id: number; criterion: string; status: string | null; priority: string }>;
  gaps: Array<{ id: number; gapName: string; status: string; criticality: string }>;
  reasonCodes: OutcomeReasonCodeRow[];
  aiAvailable: boolean;
}

/** The outcome as the form reads it back (GET /api/project-outcomes/project/:id). */
export interface ExistingOutcome {
  id: number;
  outcomeType: OutcomeType;
  validationInfluence: string | null;
  primaryReasonCode: string;
  secondaryReasonCodes: string[] | null;
  competitorIds: number[] | null;
  winningCompetitorId: number | null;
  linkedGapIds: number[] | null;
  primaryGapId: number | null;
  linkedCriteriaIds: number[] | null;
  technicalFitScore: number | null;
  tccApproved: boolean | null;
  politicalAlignmentScore: number | null;
  painRating: number | null;
  executiveSummary: string | null;
  closeSnapshot: OutcomeSnapshot | null;
}

// Built-in codes are stored in English (reports group by them); only their
// names are translated, via outcomes.reasons.<key>.
const REASON_LABEL_KEYS: Record<string, string> = {
  "Technical Fit": "technicalFit",
  Pricing: "pricing",
  Relationship: "relationship",
  "Competitive Displacement": "competitiveDisplacement",
  "Business Need": "businessNeed",
  Other: "other",
  "Technical Gap": "technicalGap",
  "Competitive Loss": "competitiveLoss",
  "No Decision": "noDecision",
  "Internal Politics": "internalPolitics",
  "Budget Constraints": "budgetConstraints",
  Timing: "timing",
  "Budget Cut": "budgetCut",
  "Project Deprioritized": "projectDeprioritized",
  "Stakeholder Change": "stakeholderChange",
  "Merger/Acquisition": "mergerAcquisition",
  "Vendor Consolidation": "vendorConsolidation",
};

/** A reason code's name: an admin's own name, else the translated built-in name, else the code. */
export function reasonCodeName(t: TFunction, code: string, label?: string | null): string {
  if (label) return label;
  const key = REASON_LABEL_KEYS[code];
  return key ? t(`outcomes.reasons.${key}`) : code;
}

/**
 * Which drafted fields the person kept as the AI wrote them and which they
 * changed, for the outcome's aiAssist record.
 */
export function aiAssistSummary(
  drafted: AiDraftField[],
  untouched: ReadonlySet<AiDraftField>,
  meta: { provider: string; model: string },
) {
  return {
    drafted,
    kept: drafted.filter((f) => untouched.has(f)),
    edited: drafted.filter((f) => !untouched.has(f)),
    provider: meta.provider.slice(0, 50),
    model: meta.model.slice(0, 100),
  };
}
