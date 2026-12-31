// @vitest-environment node
//
// Outside users receive approved fields only. The expected lists below are
// written out in full on purpose: sending one more field to a customer has to
// be a decision, so it must also be added here.

import { getTableColumns } from "drizzle-orm";
import { describe, expect, it, vi } from "vitest";
import { customers, mapTemplates, products, projects, successCriteria, users } from "@shared/schema";
import {
  customerForViewer, mapTemplateForViewer, personForViewer, productForViewer, projectForViewer, projectsForViewer,
} from "../external-fields";

const OUTSIDE = ["Customer", "Guest", "Partner"] as const;

/** A row with every column of a table set to a recognizable value. */
function fullRow(table: Parameters<typeof getTableColumns>[0]): Record<string, unknown> {
  return Object.fromEntries(Object.keys(getTableColumns(table)).map((key) => [key, `secret:${key}`]));
}

const person = { ...fullRow(users), permission: "Edit", userId: "u1", userEmail: "u1@example.com" };

const project = {
  ...fullRow(projects),
  status: "Closed Won",
  endDate: new Date("2026-06-30T00:00:00Z"),
  primarySe: person,
  specialistSe: null,
  accountRepresentative: person,
  opportunityEngineer: person,
  supportingSalesEngineers: [person],
  additionalSupportingTeam: [person],
  customerUsers: [person],
  additionalAccess: [person],
  successCriteria: [fullRow(successCriteria)],
  customerAccess: [{ id: 1, projectId: 1, userEmail: "u1@example.com", permission: "Edit", createdAt: "x" }],
  activityLogs: [{ details: "Status changed", user: person }],
  products: [{ id: 1, name: "Firewall" }],
  uploadedFiles: [],
  customerLogoLive: null,
  statusConfig: { name: "Closed Won", color: "#fff" },
  statusChange: { by: "Dana Lee", at: "2026-11-01" },
  customerStatusChange: null,
  competitorNames: ["Acme"],
  competitorCount: 1,
  auditCount: "4",
};

const PRODUCT_KEYS = [
  "abbreviation", "createdAt", "description", "documentationLinkId", "id", "isActive", "name", "solutionIcon",
  "solutionIconName", "solutionType", "tags", "updatedAt",
];
const MAP_TEMPLATE_KEYS = [
  "createdAt", "description", "icon", "id", "isActive", "name", "scope", "solutionIds", "updatedAt",
];

const PROJECT_KEYS = [
  "accountRepresentative", "accountRepresentativeId", "additionalAccess", "additionalSupportingTeam", "businessProblem",
  "complianceRegulations", "customerAccess", "customerArtifacts", "customerId", "customerLogo", "customerLogoLive",
  "customerName", "customerObjective", "customerStatus", "customerUsers", "deliverablesVisibility", "endDate",
  "endDateBadge", "environment", "id", "industry", "isClosed", "name", "notes", "opportunityEngineer",
  "opportunityEngineerId", "policyConsiderations", "primaryEngineerId", "primarySe", "products", "projectLinks",
  "scheduleByTaskOwner", "solutionDescription", "solutionName", "specialistEngineerId", "specialistSe", "startDate",
  "successCriteria", "supportingEngineers", "supportingSalesEngineers", "tags", "tccCommitteeApproval", "tccFirstName",
  "tccLastName", "type", "updatedAt", "uploadedFiles",
];
const PERSON_KEYS = [
  "department", "email", "firstName", "id", "isActive", "isApproved", "lastName", "permission", "profileImageUrl",
  "role", "stakeholderTypes", "title", "userEmail", "userId",
];
const CRITERION_KEYS = [
  "actionItem", "componentName", "criterion", "expectedOutcome", "id", "isActive", "lineNumber", "mapPhaseId",
  "priority", "productName", "projectId", "status", "valueMappingName",
];
const CUSTOMER_KEYS = [
  "abbreviation", "accountEngineerId", "accountName", "accountRepresentativeId", "contactUsers", "id", "industryId",
  "isActive", "isPartner", "logoSize", "logoUrl", "productInterests", "region", "website",
];

const keys = (value: unknown) => Object.keys(value as object).sort();

describe("projectForViewer", () => {
  it.each(OUTSIDE)("sends a %s only the approved fields", (role) => {
    const shown = projectForViewer(role, project) as Record<string, any>;
    expect(keys(shown)).toEqual([...PROJECT_KEYS, ...(role === "Partner" ? ["salesStage"] : [])].sort());
    for (const entry of [
      shown.primarySe, shown.accountRepresentative, shown.opportunityEngineer, shown.supportingSalesEngineers[0],
      shown.additionalSupportingTeam[0], shown.customerUsers[0], shown.additionalAccess[0],
    ]) {
      expect(keys(entry)).toEqual(PERSON_KEYS);
    }
    expect(shown.specialistSe).toBeNull();
    expect(keys(shown.successCriteria[0])).toEqual(CRITERION_KEYS);
    expect(keys(shown.customerAccess[0])).toEqual(["id", "permission", "projectId", "userEmail"]);
    expect(JSON.stringify(shown)).not.toContain("Closed Won");
  });

  it("treats a missing role as outside", () => {
    expect(projectForViewer(undefined, project)).not.toHaveProperty("status");
  });

  it("leaves staff rows unchanged", () => {
    expect(projectForViewer("Engineer", project)).toBe(project);
    expect(projectsForViewer("Admin", [project])[0]).toBe(project);
  });

  it("says whether the project is closed and passes the status to the badge picker", () => {
    const badge = { badgeText: "Overdue", badgeColor: "#f00", icon: null };
    const badgeFor = vi.fn(() => badge);
    expect(projectForViewer("Customer", project, badgeFor)).toMatchObject({ isClosed: true, endDateBadge: badge });
    expect(badgeFor).toHaveBeenCalledWith(project.endDate, "Closed Won");
    expect(projectForViewer("Customer", { id: 1, status: "In Progress" })).toEqual({ id: 1, isClosed: false, endDateBadge: null });
  });

  it("keeps stored access entries, which are not people rows", () => {
    const shown = projectForViewer("Guest", { id: 1, customerUsers: [{ userId: "u1", permission: "View" }], customerId: 3 });
    expect(shown).toMatchObject({ customerUsers: [{ userId: "u1", permission: "View" }], customerId: 3 });
  });

  it("doesn't change the original row", () => {
    projectsForViewer("Customer", [project]);
    expect(project.mgmtNotes).toBe("secret:mgmtNotes");
    expect(project.primarySe).toBe(person);
  });
});

describe("customerForViewer", () => {
  const account = { ...fullRow(customers), contactUsers: [{ userId: "u1", stakeholderTypes: ["Project Admin"], crmId: "003" }] };

  it.each(OUTSIDE)("sends a %s only the approved fields", (role) => {
    const shown = customerForViewer(role, account) as { contactUsers: unknown[] };
    expect(keys(shown)).toEqual(CUSTOMER_KEYS);
    expect(shown.contactUsers).toEqual([{ userId: "u1", stakeholderTypes: ["Project Admin"] }]);
  });

  it("leaves staff rows unchanged", () => {
    expect(customerForViewer("Sales", account)).toBe(account);
  });
});

describe("personForViewer", () => {
  it.each(OUTSIDE)("sends a %s names and contact details, not account data", (role) => {
    expect(keys(personForViewer(role, person))).toEqual(PERSON_KEYS);
  });

  it("leaves staff rows unchanged", () => {
    expect(personForViewer("Admin", person)).toBe(person);
  });
});

describe("productForViewer", () => {
  const product = { ...fullRow(products), creatorFirstName: "Dana", creatorLastName: "Lee", creatorEmail: "dana@example.com" };

  it.each([...OUTSIDE, null])("sends %s no creator details", (role) => {
    expect(keys(productForViewer(role, product))).toEqual(PRODUCT_KEYS);
  });

  it("leaves staff rows unchanged", () => {
    expect(productForViewer("Engineer", product)).toBe(product);
  });
});

describe("mapTemplateForViewer", () => {
  const template = { ...fullRow(mapTemplates), createdByUser: person, updatedByUser: person, usageCount: 3 };

  it.each(OUTSIDE)("sends a %s no creator, account or usage", (role) => {
    expect(keys(mapTemplateForViewer(role, template))).toEqual(MAP_TEMPLATE_KEYS);
  });

  it("leaves staff rows unchanged", () => {
    expect(mapTemplateForViewer("Admin", template)).toBe(template);
  });
});
