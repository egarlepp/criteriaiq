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
    expect(blocked(decide("PUT", "/api/roles/3"))).toBe(true);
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
    for (const path of ["/api/admin/n8n/config", "/api/admin/ai-providers", "/api/admin/mcp/config", "/api/admin/themes", "/api/webhooks", "/api/industries", "/api/admin/announcements", "/api/scheduler/jobs/x", "/api/assessment/rulesets/1", "/api/risk/criteria/1", "/api/docs-repo-configs/1", "/api/docs-sync/sync-all"]) {
      expect(blocked(decide("PUT", path)), path).toBe(true);
    }
  });

  it("keeps real settings read-only", () => {
    expect(blocked(decide("GET", "/api/status-configs"))).toBe(false);
    expect(blocked(decide("PUT", "/api/status-configs/1"))).toBe(true);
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
    expect(checks(decide("GET", "/api/projects/42"))).toEqual([{ table: "projects", id: 42 }]);
    expect(checks(decide("PATCH", "/api/products/7"))).toEqual([{ table: "products", id: 7 }]);
    expect(checks(decide("PUT", "/api/map/tasks/9"))).toEqual([{ table: "map_tasks", id: 9 }]);
    expect(checks(decide("DELETE", "/api/gaps/5"))).toEqual([
      { table: "project_gaps", id: 5, via: { column: "project_id", table: "projects" } },
    ]);
    // Reads of project outcomes name the project; writes name the outcome.
    expect(checks(decide("GET", "/api/project-outcomes/12"))).toEqual([{ table: "projects", id: 12 }]);
    expect(checks(decide("PATCH", "/api/project-outcomes/12"))).toEqual([
      { table: "project_outcomes", id: 12, via: { column: "project_id", table: "projects" } },
    ]);
  });

  it("checks project and account ids in the query and body", () => {
    expect(checks(decide("GET", "/api/success-criteria", { query: { projectId: "8" } }))).toEqual([{ table: "projects", id: 8 }]);
    expect(checks(decide("POST", "/api/project-assumptions", { body: { projectId: 8, customerId: 3 } }))).toEqual([
      { table: "projects", id: 8 },
      { table: "customers", id: 3 },
    ]);
  });

  it("refuses changes that reach the CRM, send email or spend on AI", () => {
    expect(blocked(decide("POST", "/api/customers/3/crm-refresh"))).toBe(true);
    expect(blocked(decide("POST", "/api/email-templates/2/send-test"))).toBe(true);
    expect(blocked(decide("POST", "/api/projects/4/analyze-risk"))).toBe(true);
    expect(blocked(decide("POST", "/api/projects/4/outcome-ai-draft"))).toBe(true);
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
    expect(checks(decide("GET", "/api/files/accounts/6/documents/a.pdf"))).toEqual([{ table: "customers", id: 6 }]);
  });

  it("applies the same rules whatever the letter case of the path", () => {
    expect(blocked(decide("GET", "/api/Audit-Logins"))).toBe(true);
    expect(blocked(decide("GET", "/api/ERROR-logs"))).toBe(true);
    expect(blocked(decide("GET", "/api/USER-permissions/someone-else"))).toBe(true);
    expect(blocked(decide("POST", "/api/projects/4/Analyze-Risk"))).toBe(true);
    expect(blocked(decide("PUT", "/api/users/ME", { body: { firstName: "Mallory" } }))).toBe(true);
    expect(checks(decide("GET", "/api/PROJECTS/42"))).toEqual([{ table: "projects", id: 42 }]);
    expect(checks(decide("GET", "/api/Users/Someone-Else"))).toEqual([{ table: "users", id: "Someone-Else" }]);
    expect(checks(decide("GET", "/api/FILES/demo/Doc.pdf"))).toEqual([]);
    expect(blocked(decide("GET", "/api/FILES/system/documents/other/a.pdf"))).toBe(true);
  });

  it("reads an encoded id the way the route does", () => {
    expect(checks(decide("GET", "/api/projects/%34%32"))).toEqual([{ table: "projects", id: 42 }]);
    expect(checks(decide("GET", "/api/users/someone%2Delse"))).toEqual([{ table: "users", id: "someone-else" }]);
    expect(decide("GET", "/api/projects/%")).toEqual({ allow: false, status: 404 });
  });

  it("refuses an id a route would still parse but that isn't plain digits", () => {
    for (const id of ["42x", "042", "+42", "%2042", "42.5", "0x2a", "4e1", "0.5e1", "42%2Fx", "99999999999999999999"]) {
      expect(decide("GET", `/api/projects/${id}`), id).toEqual({ allow: false, status: 404 });
    }
    for (const projectId of ["42x", " 42", 42.5, ["42", "43"], "0x2a"]) {
      expect(decide("POST", "/api/project-assumptions", { body: { projectId } }), String(projectId)).toEqual({ allow: false, status: 404 });
      expect(decide("GET", "/api/success-criteria", { query: { projectId } }), String(projectId)).toEqual({ allow: false, status: 404 });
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
    const two = [{ table: "projects", id: 1 }, { table: "projects", id: 2 }];
    expect(checks(decide("GET", "/api/project-messages", { query: { projectIds: "1, 2" } }))).toEqual(two);
    expect(checks(decide("POST", "/api/custom-reports", { body: { projectIds: [1, "2"] } }))).toEqual(two);
    expect(checks(decide("PATCH", "/api/documents/9", { body: { accountIds: "[3]" } }))).toEqual([
      { table: "documents", id: 9 },
      { table: "customers", id: 3 },
    ]);
    expect(blocked(decide("GET", "/api/project-messages", { query: { projectIds: "1,2x" } }))).toBe(true);
    expect(blocked(decide("GET", "/api/project-messages", { query: { projectIds: Array.from({ length: 501 }, (_, i) => i + 1).join(",") } }))).toBe(true);
  });

  it("reads a list the way the route does, however it is written", () => {
    const three = [{ table: "customers", id: 3 }];
    for (const accountIds of ['["\\u0033"]', '["3"]', ["[3]"], [["3"]], '[30e-1]', "3"]) {
      expect(checks(decide("POST", "/api/documents", { body: { accountIds } })), JSON.stringify(accountIds)).toEqual(three);
    }
    for (const accountIds of ['["30e-1"]', '["3x"]', "3x", ["3x"]]) {
      expect(blocked(decide("POST", "/api/documents", { body: { accountIds } })), JSON.stringify(accountIds)).toBe(true);
    }
    for (const accountIds of ["null", "[]", "", null]) {
      expect(checks(decide("POST", "/api/documents", { body: { accountIds } }))).toEqual([]);
    }
  });

  it("checks a support request or competitor named in a form", () => {
    expect(checks(decide("POST", "/api/support-requests/upload", { body: { supportRequestId: "5" } }))).toEqual([
      { table: "support_requests", id: 5, via: { column: "customer_id", table: "customers" } },
    ]);
    expect(checks(decide("PUT", "/api/documents/9", { body: { competitorId: "4" } }))).toEqual([
      { table: "documents", id: 9 },
      { table: "competitors", id: 4 },
    ]);
  });

  it("checks routes that name the project or solution further along", () => {
    for (const path of ["/api/customer-access/7", "/api/risk/predictions/7", "/api/project-outcomes/check-required/7"]) {
      expect(checks(decide("GET", path)), path).toEqual([{ table: "projects", id: 7 }]);
    }
    expect(checks(decide("GET", "/api/criteria/by-solution/7"))).toEqual([{ table: "products", id: 7 }]);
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
    for (const path of ["/api/projects/1", "/api/gaps/1", "/api/map/steps/1", "/api/dashboard/layouts/1"]) {
      const d = decide("DELETE", path);
      for (const c of checks(d) ?? []) expect(DEMO_GUARD_TABLES.has(c.table)).toBe(true);
    }
  });
});
