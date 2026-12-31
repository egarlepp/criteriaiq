import { testId } from "../../../test/ids";
import { describe, it, expect } from "vitest";
import { decideDemoLoginRequest, DEMO_GUARD_TABLES, type DemoLoginDecision } from "../demo-login-guard";

const ME = "visitor-1";
const decide = (method: string, path: string, extra: { query?: Record<string, unknown>; body?: unknown } = {}) =>
  decideDemoLoginRequest({ method, path, userId: ME, ...extra });
const blocked = (d: DemoLoginDecision) => !d.allow;
const checks = (d: DemoLoginDecision) => (d.allow ? d.checks : null);

describe("decideDemoLoginRequest", () => {
  it("refuses people, teams, roles and Demo Mode changes", () => {
    expect(blocked(decide("POST", "/api/users"))).toBe(true);
    expect(blocked(decide("POST", "/api/teams"))).toBe(true);
    expect(blocked(decide("PUT", `/api/roles/${testId(3)}`))).toBe(true);
    expect(blocked(decide("POST", "/api/demo/wipe"))).toBe(true);
    expect(blocked(decide("GET", "/api/demo/logins"))).toBe(true);
  });

  it("still lets the banner read Demo Mode status", () => {
    expect(decide("GET", "/api/demo/status")).toEqual({ allow: true, checks: [] });
  });

  it("refuses pages that show real records or secrets", () => {
    for (const path of ["/api/audit-logins", "/api/archive/projects", "/api/email-logs", "/api/system/secrets", "/api/admin/backup/list", "/api/view-as/options", "/api/salesforce/opportunities"]) {
      expect(blocked(decide("GET", path))).toBe(true);
    }
    expect(blocked(decide("GET", "/api/error-logs"))).toBe(true);
    expect(blocked(decide("POST", "/api/error-logs"))).toBe(false);
  });

  it("doesn't send connection settings, only whether Outlook is set up", () => {
    for (const path of ["/api/email-configuration", "/api/admin/hubspot", "/api/admin/impactiq", "/api/admin/outlook-signin", "/api/admin/rate-limit", "/api/admin/api-keys"]) {
      expect(blocked(decide("GET", path)), path).toBe(true);
    }
    expect(blocked(decide("GET", "/api/email-configuration/outlook-status"))).toBe(false);
    expect(blocked(decide("GET", "/api/admin/integrations/status"))).toBe(false);
  });

  it("refuses changes on every page a demo login sees grayed out", () => {
    for (const path of ["/api/admin/n8n/config", "/api/admin/ai-providers", "/api/admin/mcp/config", "/api/admin/themes", "/api/webhooks", "/api/industries", "/api/admin/announcements", "/api/scheduler/jobs/x", `/api/assessment/rulesets/${testId(1)}`, `/api/risk/criteria/${testId(1)}`, `/api/docs-repo-configs/${testId(1)}`, "/api/docs-sync/sync-all"]) {
      expect(blocked(decide("PUT", path)), path).toBe(true);
    }
  });

  it("keeps real settings read-only", () => {
    expect(blocked(decide("GET", "/api/status-configs"))).toBe(false);
    expect(blocked(decide("PUT", `/api/status-configs/${testId(1)}`))).toBe(true);
    expect(blocked(decide("POST", "/api/email-configuration"))).toBe(true);
    expect(blocked(decide("POST", "/api/email-automation/config"))).toBe(true);
  });

  it("blocks password changes and profile edits but allows display preferences", () => {
    expect(blocked(decide("POST", "/api/users/me/password"))).toBe(true);
    expect(blocked(decide("PUT", "/api/users/me", { body: { firstName: "Mallory" } }))).toBe(true);
    expect(decide("PUT", "/api/users/me", { body: { theme: "dark", preferredLocale: "de-DE" } })).toEqual({ allow: true, checks: [] });
  });

  it("allows sign-in and MFA enrollment", () => {
    expect(blocked(decide("POST", "/api/login"))).toBe(false);
    expect(blocked(decide("POST", "/api/mfa/totp/setup"))).toBe(false);
    expect(blocked(decide("POST", "/api/logout"))).toBe(false);
  });

  it("keeps a visitor with a link or a pass off the shared account's sign-in and MFA", () => {
    const visit = (path: string) => decideDemoLoginRequest({ method: "POST", path, userId: ME, visitor: true });
    for (const path of ["/api/login", "/api/mfa/totp/setup", "/api/webauthn/register/options"]) {
      expect(blocked(visit(path)), path).toBe(true);
    }
    expect(blocked(visit("/api/logout"))).toBe(false);
  });

  it("checks that a record named in the path is demo data", () => {
    expect(checks(decide("GET", `/api/projects/${testId(42)}`))).toEqual([{ table: "projects", id: testId(42) }]);
    expect(checks(decide("PATCH", `/api/products/${testId(7)}`))).toEqual([{ table: "products", id: testId(7) }]);
    expect(checks(decide("PUT", `/api/map/tasks/${testId(9)}`))).toEqual([{ table: "map_tasks", id: testId(9) }]);
    expect(checks(decide("DELETE", `/api/gaps/${testId(5)}`))).toEqual([
      { table: "project_gaps", id: testId(5), via: { column: "project_id", table: "projects" } },
    ]);
    // Reads of project outcomes name the project; writes name the outcome.
    expect(checks(decide("GET", `/api/project-outcomes/${testId(12)}`))).toEqual([{ table: "projects", id: testId(12) }]);
    expect(checks(decide("PATCH", `/api/project-outcomes/${testId(12)}`))).toEqual([
      { table: "project_outcomes", id: testId(12), via: { column: "project_id", table: "projects" } },
    ]);
  });

  it("checks project and account ids in the query and body", () => {
    expect(checks(decide("GET", "/api/success-criteria", { query: { projectId: testId(8) } }))).toEqual([{ table: "projects", id: testId(8) }]);
    expect(checks(decide("POST", "/api/project-assumptions", { body: { projectId: testId(8), customerId: testId(3) } }))).toEqual([
      { table: "projects", id: testId(8) },
      { table: "customers", id: testId(3) },
    ]);
  });

  it("refuses changes that reach the CRM, send email or spend on AI", () => {
    expect(blocked(decide("POST", `/api/customers/${testId(3)}/crm-refresh`))).toBe(true);
    expect(blocked(decide("POST", `/api/email-templates/${testId(2)}/send-test`))).toBe(true);
    expect(blocked(decide("POST", `/api/projects/${testId(4)}/analyze-risk`))).toBe(true);
    expect(blocked(decide("POST", `/api/projects/${testId(4)}/outcome-ai-draft`))).toBe(true);
    expect(blocked(decide("POST", "/api/outcome-reason-codes"))).toBe(true);
    expect(blocked(decide("POST", "/api/tags/system/reset-defaults"))).toBe(true);
  });

  it("lets the visitor read only their own permissions and demo people", () => {
    expect(blocked(decide("GET", "/api/user-permissions"))).toBe(true);
    expect(blocked(decide("GET", "/api/user-permissions/someone-else"))).toBe(true);
    expect(decide("GET", `/api/user-permissions/${ME}`)).toEqual({ allow: true, checks: [] });
    expect(checks(decide("GET", "/api/users/someone-else"))).toEqual([{ table: "users", id: "someone-else" }]);
    expect(blocked(decide("PUT", "/api/users/someone-else"))).toBe(true);
  });

  it("serves only demo, branding and the visitor's own files", () => {
    expect(decide("GET", "/api/files/demo/documents/a.pdf")).toEqual({ allow: true, checks: [] });
    expect(decide("GET", `/api/files/system/documents/${ME}/a.pdf`)).toEqual({ allow: true, checks: [] });
    expect(decide("GET", "/api/files/system/documents/other/a.pdf")).toEqual({ allow: false, status: 404 });
    expect(checks(decide("GET", `/api/files/accounts/${testId(6)}/documents/a.pdf`))).toEqual([{ table: "customers", id: testId(6) }]);
  });

  it("applies the same rules whatever the letter case of the path", () => {
    expect(blocked(decide("GET", "/api/Audit-Logins"))).toBe(true);
    expect(blocked(decide("GET", "/api/ERROR-logs"))).toBe(true);
    expect(blocked(decide("GET", "/api/USER-permissions/someone-else"))).toBe(true);
    expect(blocked(decide("POST", `/api/projects/${testId(4)}/Analyze-Risk`))).toBe(true);
    expect(blocked(decide("PUT", "/api/users/ME", { body: { firstName: "Mallory" } }))).toBe(true);
    expect(checks(decide("GET", `/api/PROJECTS/${testId(42)}`))).toEqual([{ table: "projects", id: testId(42) }]);
    expect(checks(decide("GET", "/api/Users/Someone-Else"))).toEqual([{ table: "users", id: "Someone-Else" }]);
    expect(checks(decide("GET", "/api/FILES/demo/Doc.pdf"))).toEqual([]);
    expect(blocked(decide("GET", "/api/FILES/system/documents/other/a.pdf"))).toBe(true);
  });

  it("reads an encoded id the way the route does", () => {
    expect(checks(decide("GET", `/api/projects/%30${testId(42).slice(1)}`))).toEqual([{ table: "projects", id: testId(42) }]);
    expect(checks(decide("GET", "/api/users/someone%2Delse"))).toEqual([{ table: "users", id: "someone-else" }]);
    expect(decide("GET", "/api/projects/%")).toEqual({ allow: false, status: 404 });
  });

  it("refuses an id Postgres would still read but that isn't in the usual form", () => {
    const id = "abcdef00-0000-4000-8000-000000000042";
    const spellings = [id.toUpperCase(), id.replaceAll("-", ""), `{${id}}`, ` ${id}`, "abcd-ef00-0000-4000-8000-0000-0000-0042"];
    for (const spelling of spellings) {
      expect(decide("GET", `/api/projects/${encodeURIComponent(spelling)}`), spelling).toEqual({ allow: false, status: 404 });
      expect(decide("POST", "/api/project-assumptions", { body: { projectId: spelling } }), spelling).toEqual({ allow: false, status: 404 });
      expect(decide("GET", "/api/success-criteria", { query: { projectId: spelling } }), spelling).toEqual({ allow: false, status: 404 });
    }
  });

  it("leaves words and empty values alone", () => {
    for (const path of ["/api/projects", "/api/tags/system", "/api/customers/crm-suggestions", "/api/email-templates/key/welcome"]) {
      expect(checks(decide("GET", path)), path).toEqual([]);
    }
    for (const projectId of [null, undefined, "", "all", "null", 0]) {
      expect(checks(decide("GET", "/api/success-criteria", { query: { projectId } }))).toEqual([]);
    }
  });

  it("checks every project and account in a list", () => {
    const two = [{ table: "projects", id: testId(1) }, { table: "projects", id: testId(2) }];
    expect(checks(decide("GET", "/api/project-messages", { query: { projectIds: `${testId(1)}, ${testId(2)}` } }))).toEqual(two);
    expect(checks(decide("POST", "/api/custom-reports", { body: { projectIds: [testId(1), testId(2)] } }))).toEqual(two);
    expect(checks(decide("PATCH", `/api/documents/${testId(9)}`, { body: { accountIds: JSON.stringify([testId(3)]) } }))).toEqual([
      { table: "documents", id: testId(9) },
      { table: "customers", id: testId(3) },
    ]);
    expect(blocked(decide("GET", "/api/project-messages", { query: { projectIds: `${testId(1)},${testId(2).replaceAll("-", "")}` } }))).toBe(true);
    expect(blocked(decide("GET", "/api/project-messages", { query: { projectIds: Array.from({ length: 501 }, (_, i) => testId(i + 1)).join(",") } }))).toBe(true);
  });

  it("reads a list the way the route does, however it is written", () => {
    const three = [{ table: "customers", id: testId(3) }];
    const id = testId(3);
    for (const accountIds of [`["\\u0030${id.slice(1)}"]`, JSON.stringify([id]), [JSON.stringify([id])], [[id]], id]) {
      expect(checks(decide("POST", "/api/documents", { body: { accountIds } })), JSON.stringify(accountIds)).toEqual(three);
    }
    const bare = id.replaceAll("-", "");
    for (const accountIds of [JSON.stringify([bare]), bare, [bare]]) {
      expect(blocked(decide("POST", "/api/documents", { body: { accountIds } })), JSON.stringify(accountIds)).toBe(true);
    }
    for (const accountIds of ["null", "[]", "", null]) {
      expect(checks(decide("POST", "/api/documents", { body: { accountIds } }))).toEqual([]);
    }
  });

  it("checks a support request or competitor named in a form", () => {
    expect(checks(decide("POST", "/api/support-requests/upload", { body: { supportRequestId: testId(5) } }))).toEqual([
      { table: "support_requests", id: testId(5), via: { column: "customer_id", table: "customers" } },
    ]);
    expect(checks(decide("PUT", `/api/documents/${testId(9)}`, { body: { competitorId: testId(4) } }))).toEqual([
      { table: "documents", id: testId(9) },
      { table: "competitors", id: testId(4) },
    ]);
  });

  it("checks routes that name the project or solution further along", () => {
    for (const path of [`/api/customer-access/${testId(7)}`, `/api/risk/predictions/${testId(7)}`, `/api/project-outcomes/check-required/${testId(7)}`]) {
      expect(checks(decide("GET", path)), path).toEqual([{ table: "projects", id: testId(7) }]);
    }
    expect(checks(decide("GET", `/api/criteria/by-solution/${testId(7)}`))).toEqual([{ table: "products", id: testId(7) }]);
  });

  it("keeps a demo login to its own MFA and passkeys", () => {
    for (const [method, path] of [
      ["GET", "/api/mfa/status/someone-else"],
      ["GET", "/api/webauthn/credentials/someone-else"],
      ["POST", "/api/webauthn/register/begin/someone-else"],
      ["POST", "/api/webauthn/Register/finish/someone-else"],
    ]) {
      expect(blocked(decide(method, path)), path).toBe(true);
    }
    expect(checks(decide("GET", `/api/mfa/status/${ME}`))).toEqual([]);
    expect(checks(decide("GET", `/api/webauthn/credentials/${ME}`))).toEqual([]);
    expect(checks(decide("POST", "/api/webauthn/register/begin"))).toEqual([]);
    expect(checks(decide("DELETE", "/api/webauthn/credentials/Key-1"))).toEqual([
      { table: "webauthn_credentials", id: "Key-1", ownerId: ME },
    ]);
  });

  it("only puts known table names into SQL", () => {
    for (const path of [`/api/projects/${testId(1)}`, `/api/gaps/${testId(1)}`, `/api/map/steps/${testId(1)}`]) {
      const d = decide("DELETE", path);
      for (const c of checks(d) ?? []) expect(DEMO_GUARD_TABLES.has(c.table)).toBe(true);
    }
  });
});
