import { describe, expect, it } from "vitest";
import { demoLoginAdminTabReadOnly, demoLoginCanView } from "../demo-login";

describe("demo login Admin pages", () => {
  it("leaves only the pages that edit demo rows open to changes", () => {
    for (const tab of ["workflow-automation", "email-templates", "support-requests"]) expect(demoLoginAdminTabReadOnly(tab), tab).toBe(false);
    for (const tab of [null, "configuration", "salesforce-configuration", "webhooks", "appearance", "a-page-added-later"]) {
      expect(demoLoginAdminTabReadOnly(tab), String(tab)).toBe(true);
    }
  });

  it("hides sign-in, logs and access keys", () => {
    for (const section of ["config.login-history", "config.login-management", "config.api-keys", "communications.email-logs"]) {
      expect(demoLoginCanView(section), section).toBe(false);
    }
    expect(demoLoginCanView("config.n8n")).toBe(true);
  });
});
