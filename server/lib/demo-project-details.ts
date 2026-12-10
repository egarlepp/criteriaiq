// Demo Mode: account and project details a real team fills in along the
// way, kept as pure helpers so the seeder stays readable and each rule can
// be tested on its own.
//
// - Accounts get a logo (an inline SVG of their abbreviation, so nothing is
//   uploaded and no real brand is used) and a website on the reserved
//   .example domain.
// - Projects name the compliance regulations of their account's industry,
//   as the Requirements section of the project form does, and carry the TAP
//   and TCC fields (project-detail/TAPDrawer.tsx, project-form/AccessSection.tsx)
//   that fit their stage.
// - Lost outcomes link the solution gaps found in the validation, with the
//   most critical one as the primary gap (outcomes/ProjectOutcomeDialog.tsx).
//
// See docs/admin/demo-mode.md.

import type { DemoStage } from "./demo-story";

const DAY_MS = 86_400_000;

// Saturated fills that keep white initials readable.
const LOGO_COLORS = ["#1d4ed8", "#0f766e", "#7c3aed", "#b45309", "#be123c", "#047857", "#4338ca", "#0e7490"];

function escapeXml(text: string): string {
  return text.replace(/[<>&'"]/g, (c) => ({ "<": "&lt;", ">": "&gt;", "&": "&amp;", "'": "&apos;", '"': "&quot;" })[c] ?? c);
}

/** The account's logo as a data: URL (no upload, no real brand) and its size in bytes. */
export function demoAccountLogo(abbreviation: string, index: number): { logoUrl: string; logoSize: number } {
  const initials = escapeXml((abbreviation.replace(/[^A-Za-z0-9]/g, "").slice(0, 3) || "D").toUpperCase());
  const color = LOGO_COLORS[Math.abs(index) % LOGO_COLORS.length];
  const fontSize = initials.length > 2 ? 30 : 38;
  const svg =
    `<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 96 96">` +
    `<rect width="96" height="96" rx="20" fill="${color}"/>` +
    `<text x="48" y="50" text-anchor="middle" dominant-baseline="central" font-family="Arial, Helvetica, sans-serif" ` +
    `font-size="${fontSize}" font-weight="700" fill="#ffffff">${initials}</text></svg>`;
  return {
    logoUrl: `data:image/svg+xml;base64,${Buffer.from(svg, "utf8").toString("base64")}`,
    logoSize: Buffer.byteLength(svg, "utf8"),
  };
}

/** A website on the reserved .example domain, named after the account. */
export function demoAccountWebsite(accountName: string): string {
  const slug = accountName
    .replace(/^\[demo\]\s*/i, "")
    .toLowerCase()
    .replace(/&/g, " and ")
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-+|-+$/g, "")
    .slice(0, 40)
    .replace(/-+$/g, "");
  return `https://www.${slug || "account"}.example`;
}

export interface DemoRegulation {
  id: number;
  name: string;
  objective: string | null;
  keyRequirements: string | null;
}

export interface DemoIndustryRegulationLink {
  industryId: number;
  complianceRegulationId: number | null;
  isAll: boolean | null;
}

/** The project form allows at most three regulations (RequirementsSection.tsx). */
export const MAX_PROJECT_REGULATIONS = 3;

/**
 * The regulations a project in this industry would name: one to three of
 * the industry's linked regulations, or of every active one when the
 * industry is marked "all regulations apply". None when the industry has
 * no links or the install has no regulations.
 */
export function pickDemoRegulations(
  industryId: number | null | undefined,
  links: readonly DemoIndustryRegulationLink[],
  regulations: readonly DemoRegulation[],
  random: () => number = Math.random,
): DemoRegulation[] {
  if (industryId == null || regulations.length === 0) return [];
  const own = links.filter((l) => l.industryId === industryId);
  const pool = own.some((l) => l.isAll)
    ? [...regulations]
    : regulations.filter((r) => own.some((l) => l.complianceRegulationId === r.id));
  if (pool.length === 0) return [];
  const count = Math.min(pool.length, MAX_PROJECT_REGULATIONS, 1 + Math.floor(random() * MAX_PROJECT_REGULATIONS));
  // Partial Fisher-Yates: the first `count` entries are the pick.
  for (let i = 0; i < count; i++) {
    const j = i + Math.floor(random() * (pool.length - i));
    [pool[i], pool[j]] = [pool[j], pool[i]];
  }
  return pool.slice(0, count);
}

/**
 * The project's Policy Considerations with a line per regulation, in the
 * form the project form writes when a regulation is ticked.
 */
export function withRegulationLines(policy: string, regulations: readonly DemoRegulation[]): string {
  const lines = regulations.map(
    (r) => `${r.name} - ${r.objective || "N/A"}, Key Requirements: ${r.keyRequirements || "N/A"}`,
  );
  return [policy.trim(), ...lines].filter(Boolean).join("\n");
}

/** Deals at or above this ACV (in thousands) need the customer's committee to clear them. */
export const TCC_COMMITTEE_ACV_K = 250;

/**
 * The TAP and TCC fields for a project at this stage. The account's
 * champion approves Technically Cleared To Close; won projects are cleared.
 */
export function planTapTcc(
  stage: DemoStage,
  status: string,
  acvK: number,
  champion: { id: string; name: string },
): {
  tccUseProjectUser: boolean;
  tccUserId: string;
  tccFirstName: string;
  tccLastName: string;
  tccCommitteeApproval: boolean;
  tapTccApproved: boolean;
  engineerNotes: string | null;
  mgmtNotes: string | null;
} {
  const [firstName, ...rest] = champion.name.trim().split(/\s+/);
  const notes = tapNotes(stage, status);
  return {
    tccUseProjectUser: true,
    tccUserId: champion.id,
    tccFirstName: firstName ?? "",
    tccLastName: rest.join(" "),
    tccCommitteeApproval: acvK >= TCC_COMMITTEE_ACV_K,
    tapTccApproved: stage === "won",
    ...notes,
  };
}

function tapNotes(stage: DemoStage, status: string): { engineerNotes: string | null; mgmtNotes: string | null } {
  switch (stage) {
    case "early":
      return { engineerNotes: null, mgmtNotes: null };
    case "mid":
      return {
        engineerNotes: "Connectors are running in the customer's test tenant. Two must-have criteria passed; the scale test is booked for next week.",
        mgmtNotes: "On track for the readout. Pricing talks start after the scale test.",
      };
    case "late":
      return {
        engineerNotes: "Every must-have criterion passed. The readout deck and evidence export went to the champion for the TCC review.",
        mgmtNotes: "Waiting on the customer's TCC sign-off; procurement is already engaged.",
      };
    case "won":
      return {
        engineerNotes: "Technically cleared to close: every must-have criterion met in the customer's environment and the evidence export signed off.",
        mgmtNotes: "Closed won. Handed over to Professional Services for the rollout.",
      };
    case "lost":
      return status.toLowerCase().includes("cancel")
        ? {
            engineerNotes: "Stopped before the readout when the customer paused the identity program.",
            mgmtNotes: "Cancelled after the customer's reorganization; revisit next fiscal year.",
          }
        : {
            engineerNotes: "The scale test missed the sync-time target; the gap is logged for Product Management.",
            mgmtNotes: "Closed lost. Budget moved to next fiscal year.",
          };
    default:
      return {
        engineerNotes: "Paused at the customer's request. The test environment is kept so the work can restart.",
        mgmtNotes: "On hold until the customer confirms a new start date.",
      };
  }
}

const CRITICALITY_RANK: Record<string, number> = { Blocker: 0, "Must Have": 1, "Should Have": 2, "Nice to Have": 3 };

/**
 * The gaps a recorded outcome links. Only lost outcomes link gaps (the
 * outcome dialog offers them for Lost only); the most critical gap, first
 * found on a tie, is the primary one.
 */
export function linkOutcomeGaps(
  outcomeType: string,
  gaps: ReadonlyArray<{ id: number; criticality: string | null }>,
): { linkedGapIds: number[] | null; primaryGapId: number | null } {
  if (outcomeType !== "lost" || gaps.length === 0) return { linkedGapIds: null, primaryGapId: null };
  const rank = (c: string | null) => CRITICALITY_RANK[c ?? ""] ?? 4;
  const primary = gaps.reduce((best, g) => (rank(g.criticality) < rank(best.criticality) ? g : best), gaps[0]);
  return { linkedGapIds: gaps.map((g) => g.id), primaryGapId: primary.id };
}

/** Midnight UTC of the day `daysFromNow` days ahead, the way request dates are stored. */
export function utcDayFromNow(daysFromNow: number, now: Date = new Date()): Date {
  const d = new Date(now.getTime() + daysFromNow * DAY_MS);
  return new Date(Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate()));
}
