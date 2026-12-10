import { describe, it, expect } from "vitest";
import {
  MAX_PROJECT_REGULATIONS,
  TCC_COMMITTEE_ACV_K,
  demoAccountLogo,
  demoAccountWebsite,
  linkOutcomeGaps,
  pickDemoRegulations,
  planTapTcc,
  utcDayFromNow,
  withRegulationLines,
} from "../demo-project-details";
import { demoLoginKindForProject } from "../demo-login-placement";

const regulations = [
  { id: 1, name: "SOX", objective: "Financial reporting controls", keyRequirements: "Access reviews" },
  { id: 2, name: "HIPAA", objective: "Patient data privacy", keyRequirements: null },
  { id: 3, name: "GDPR", objective: null, keyRequirements: "Data subject rights" },
  { id: 4, name: "PCI DSS", objective: "Card data security", keyRequirements: "Segmentation" },
];

function seq(values: number[]): () => number {
  let i = 0;
  return () => values[i++ % values.length];
}

describe("demoAccountLogo", () => {
  it("is an inline SVG of the abbreviation, with its size", () => {
    const { logoUrl, logoSize } = demoAccountLogo("ACM", 0);
    expect(logoUrl.startsWith("data:image/svg+xml;base64,")).toBe(true);
    const svg = Buffer.from(logoUrl.split(",")[1], "base64").toString("utf8");
    expect(svg).toContain(">ACM</text>");
    expect(logoSize).toBe(Buffer.byteLength(svg, "utf8"));
  });

  it("keeps only letters and digits, and never breaks the markup", () => {
    const svg = Buffer.from(demoAccountLogo("<a&b>", 3).logoUrl.split(",")[1], "base64").toString("utf8");
    expect(svg).toContain(">AB</text>");
    expect(svg).not.toContain("<a&");
  });
});

describe("demoAccountWebsite", () => {
  it("names the account on the reserved .example domain", () => {
    expect(demoAccountWebsite("[demo] Smith, Jones & Lee LLC")).toBe("https://www.smith-jones-and-lee-llc.example");
    expect(demoAccountWebsite("[demo] !!!")).toBe("https://www.account.example");
  });
});

describe("pickDemoRegulations", () => {
  const links = [
    { industryId: 10, complianceRegulationId: 2, isAll: false },
    { industryId: 10, complianceRegulationId: 3, isAll: false },
    { industryId: 20, complianceRegulationId: null, isAll: true },
  ];

  it("picks only the industry's own regulations", () => {
    for (let i = 0; i < 20; i++) {
      const picked = pickDemoRegulations(10, links, regulations);
      expect(picked.length).toBeGreaterThanOrEqual(1);
      for (const r of picked) expect([2, 3]).toContain(r.id);
      expect(new Set(picked.map((r) => r.id)).size).toBe(picked.length);
    }
  });

  it("picks from every regulation when all apply, never more than the form allows", () => {
    const picked = pickDemoRegulations(20, links, regulations, seq([0.99, 0.5, 0.1, 0.7]));
    expect(picked).toHaveLength(MAX_PROJECT_REGULATIONS);
  });

  it("picks none without an industry, links or regulations", () => {
    expect(pickDemoRegulations(null, links, regulations)).toEqual([]);
    expect(pickDemoRegulations(30, links, regulations)).toEqual([]);
    expect(pickDemoRegulations(20, links, [])).toEqual([]);
  });
});

describe("withRegulationLines", () => {
  it("adds a line per regulation in the project form's format", () => {
    expect(withRegulationLines("Data stays in region.", regulations.slice(1, 3))).toBe(
      "Data stays in region.\n" +
        "HIPAA - Patient data privacy, Key Requirements: N/A\n" +
        "GDPR - N/A, Key Requirements: Data subject rights",
    );
    expect(withRegulationLines("Keep as is.", [])).toBe("Keep as is.");
  });
});

describe("planTapTcc", () => {
  const champion = { id: "u-1", name: "Dana Mary Smith" };

  it("names the champion as the TCC approver", () => {
    const tap = planTapTcc("mid", "In Progress", 100, champion);
    expect(tap).toMatchObject({ tccUseProjectUser: true, tccUserId: "u-1", tccFirstName: "Dana", tccLastName: "Mary Smith" });
  });

  it("clears only won projects, and sends big deals to the committee", () => {
    expect(planTapTcc("won", "Closed Won", 50, champion).tapTccApproved).toBe(true);
    for (const stage of ["early", "mid", "late", "lost", "other"] as const) {
      expect(planTapTcc(stage, "", 50, champion).tapTccApproved).toBe(false);
    }
    expect(planTapTcc("late", "", TCC_COMMITTEE_ACV_K, champion).tccCommitteeApproval).toBe(true);
    expect(planTapTcc("late", "", TCC_COMMITTEE_ACV_K - 1, champion).tccCommitteeApproval).toBe(false);
  });

  it("writes TAP notes once the work has started", () => {
    expect(planTapTcc("early", "", 50, champion)).toMatchObject({ engineerNotes: null, mgmtNotes: null });
    for (const stage of ["mid", "late", "won", "lost", "other"] as const) {
      const tap = planTapTcc(stage, "", 50, champion);
      expect(tap.engineerNotes).toBeTruthy();
      expect(tap.mgmtNotes).toBeTruthy();
    }
    expect(planTapTcc("lost", "Cancelled", 50, champion).mgmtNotes).toMatch(/Cancelled/);
  });
});

describe("linkOutcomeGaps", () => {
  const gaps = [
    { id: 7, criticality: "Should Have" },
    { id: 8, criticality: "Blocker" },
    { id: 9, criticality: "Blocker" },
  ];

  it("links every gap to a lost outcome, the most critical first found as primary", () => {
    expect(linkOutcomeGaps("lost", gaps)).toEqual({ linkedGapIds: [7, 8, 9], primaryGapId: 8 });
  });

  it("links nothing to other outcomes or without gaps", () => {
    expect(linkOutcomeGaps("won", gaps)).toEqual({ linkedGapIds: null, primaryGapId: null });
    expect(linkOutcomeGaps("lost", [])).toEqual({ linkedGapIds: null, primaryGapId: null });
  });
});

describe("utcDayFromNow", () => {
  it("is midnight UTC of the day ahead", () => {
    const d = utcDayFromNow(3, new Date("2026-12-10T23:30:00Z"));
    expect(d.toISOString()).toBe("2026-12-13T00:00:00.000Z");
  });
});

describe("demoLoginKindForProject", () => {
  it("puts Demo Admin with the presenter and Demo Engineer on the rest", () => {
    expect([0, 1, 2, 3].map(demoLoginKindForProject)).toEqual(["admin", "engineer", "admin", "engineer"]);
  });
});
