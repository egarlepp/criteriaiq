import { testId } from "../../../test/ids";
import { describe, expect, it } from "vitest";
import { parseTeamRef, resolveProjectTeam, type ProjectTeamLookup } from "../project-team-fields";

const lookup: ProjectTeamLookup = {
  async getTeam(id) {
    return ({ [testId(1)]: { id: testId(1), isActive: true }, [testId(2)]: { id: testId(2), isActive: true }, [testId(3)]: { id: testId(3), isActive: false } })[id] ?? null;
  },
  async getSubteam(id) {
    return ({ [testId(10)]: { id: testId(10), teamId: testId(1) }, [testId(20)]: { id: testId(20), teamId: testId(2) } })[id] ?? null;
  },
};

describe("parseTeamRef", () => {
  it("reads ids, clears and rejects junk", () => {
    expect(parseTeamRef(undefined)).toBeUndefined();
    expect(parseTeamRef(null)).toBeNull();
    expect(parseTeamRef("")).toBeNull();
    expect(parseTeamRef("none")).toBeNull();
    expect(parseTeamRef(testId(12))).toBe(testId(12));
    for (const junk of ["1; drop", "12", 7]) expect(typeof parseTeamRef(junk)).toBe("symbol");
  });
});

describe("resolveProjectTeam", () => {
  it("writes nothing when neither field is sent", async () => {
    expect(await resolveProjectTeam({ name: "x" }, { teamId: testId(1), subteamId: testId(10) }, lookup)).toEqual({ ok: true, values: {} });
  });

  it("sets a team and subteam on create", async () => {
    expect(await resolveProjectTeam({ teamId: testId(1), subteamId: testId(10) }, null, lookup)).toEqual({
      ok: true,
      values: { teamId: testId(1), subteamId: testId(10) },
    });
  });

  it("refuses an unknown or inactive new team", async () => {
    expect(await resolveProjectTeam({ teamId: testId(99) }, null, lookup)).toMatchObject({ ok: false, code: "invalid_team" });
    expect(await resolveProjectTeam({ teamId: testId(3) }, null, lookup)).toMatchObject({ ok: false, code: "invalid_team" });
  });

  it("keeps an inactive team the project already has", async () => {
    expect(await resolveProjectTeam({ teamId: testId(3) }, { teamId: testId(3), subteamId: null }, lookup)).toEqual({
      ok: true,
      values: { teamId: testId(3) },
    });
  });

  it("refuses a subteam from another team", async () => {
    expect(await resolveProjectTeam({ teamId: testId(1), subteamId: testId(20) }, null, lookup)).toMatchObject({
      ok: false,
      code: "invalid_subteam",
    });
    expect(await resolveProjectTeam({ subteamId: testId(10) }, null, lookup)).toMatchObject({ ok: false, code: "invalid_subteam" });
  });

  it("clears the old subteam when the team changes", async () => {
    expect(await resolveProjectTeam({ teamId: testId(2) }, { teamId: testId(1), subteamId: testId(10) }, lookup)).toEqual({
      ok: true,
      values: { teamId: testId(2), subteamId: null },
    });
  });

  it("clears both when the team is cleared", async () => {
    expect(await resolveProjectTeam({ teamId: null }, { teamId: testId(1), subteamId: testId(10) }, lookup)).toEqual({
      ok: true,
      values: { teamId: null, subteamId: null },
    });
  });
});
