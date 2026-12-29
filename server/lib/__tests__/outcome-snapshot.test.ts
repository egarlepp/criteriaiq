import { describe, it, expect } from "vitest";
import { buildOutcomeSnapshot, parseAcv, type SnapshotInput } from "../outcome-snapshot";

const base = (): SnapshotInput => ({
  project: {
    status: "Closed",
    customerStatus: "Active",
    salesStage: "Closed Lost",
    opportunityAcvValue: "$120,000",
    startDate: new Date("2026-01-01T00:00:00Z"),
    endDate: new Date("2026-01-31T00:00:00Z"),
    completedDate: new Date("2026-02-10T00:00:00Z"),
  },
  criteria: [
    { status: "complete", count: 5 },
    { status: "fail", count: 2 },
    { status: "cancelled", count: 1 },
    { status: "in_progress", count: 3 },
  ],
  tasks: [
    { status: "complete", count: 4 },
    { status: "completed", count: 1 },
    { status: "open", count: 5 },
  ],
  gaps: [
    { status: "Submitted", criticality: "Blocker" },
    { status: "Working On", criticality: "High" },
    { status: "Implemented", criticality: "Blocker" },
    { status: "Workaround Available", criticality: "Medium" },
  ],
  competitors: [{ id: 7, name: "Acme" }],
});

describe("buildOutcomeSnapshot", () => {
  const now = new Date("2026-03-01T00:00:00Z");

  it("counts criteria, tasks and the gaps still open", () => {
    const s = buildOutcomeSnapshot(base(), now);
    expect(s.criteria).toMatchObject({ met: 5, failed: 2, excluded: 1 });
    expect(s.mapTasks).toEqual({ total: 10, completed: 5 });
    expect(s.gaps).toEqual({ open: 2, critical: 1 });
    expect(s.competitors).toEqual([{ id: 7, name: "Acme" }]);
    expect(s.takenAt).toBe(now.toISOString());
  });

  it("measures days from start to close, and the planned length", () => {
    const s = buildOutcomeSnapshot(base(), now);
    expect(s.daysInValidation).toBe(40);
    expect(s.plannedDays).toBe(30);
  });

  it("counts to today when the project has no completed date", () => {
    const input = base();
    input.project.completedDate = null;
    expect(buildOutcomeSnapshot(input, now).daysInValidation).toBe(59);
  });

  it("leaves dates and amount empty when the project has none", () => {
    const input = base();
    input.project.startDate = null;
    input.project.opportunityAcvValue = "";
    const s = buildOutcomeSnapshot(input, now);
    expect(s.daysInValidation).toBeNull();
    expect(s.plannedDays).toBeNull();
    expect(s.dealAmount).toBeNull();
  });

  it("parses the deal amount as entered", () => {
    expect(buildOutcomeSnapshot(base(), now).dealAmount).toBe(120000);
    expect(parseAcv("1,250,000.50 USD")).toBe(1250000.5);
    expect(parseAcv(null)).toBe(0);
  });
});
