// What outside users (Customer, Guest, Partner) receive of a project, an
// account, a person, a solution or a MAP template. These are approved lists: a field that isn't named
// here is left out of the response, so a new column stays internal until
// someone adds it. Staff get the row unchanged.
//
// Two values replace the Internal Project Status for outside users:
// `isClosed` and `endDateBadge` (docs/features/account-portal.md).
import { isClosedProjectStatus } from "@shared/project-status";
import { tabSharedWithOutsideUsers, type DeliverablesVisibility, type DeliverableTab } from "@shared/deliverables-visibility";
import type { EndDateBadgePicker } from "./end-date-badge";
import { isExternalRole } from "./internal-access";

type Row = Record<string, unknown>;

/** People on a project, and the user list (GET /api/users). */
export const EXTERNAL_PERSON_FIELDS = [
  "id",
  "firstName",
  "lastName",
  "email",
  "title",
  "role",
  "department",
  "stakeholderTypes",
  "profileImageUrl",
  // The people pickers list only active, approved users.
  "isActive",
  "isApproved",
  // Access entries (customerUsers, additionalAccess).
  "userId",
  "userEmail",
  "permission",
] as const;

export const EXTERNAL_CRITERION_FIELDS = [
  "id",
  "projectId",
  "productName",
  "criterion",
  "expectedOutcome",
  "actionItem",
  "status",
  "isActive",
  "lineNumber",
  "componentName",
  "valueMappingName",
  "priority",
  "mapPhaseId",
  "solutionIcon",
  "solutionIconName",
] as const;

export const EXTERNAL_ACCESS_ROW_FIELDS = ["id", "projectId", "userId", "userEmail", "permission"] as const;

/** Project fields sent as they are. */
export const EXTERNAL_PROJECT_FIELDS = [
  "id",
  "name",
  "customerName",
  "customerId",
  "businessProblem",
  "customerObjective",
  "solutionName",
  "solutionDescription",
  "solutionIcon",
  "products",
  "policyConsiderations",
  "complianceRegulations",
  "notes",
  "industry",
  "environment",
  "type",
  "tags",
  "customerStatus",
  "startDate",
  "endDate",
  "updatedAt",
  "customerLogo",
  "customerLogoLive",
  "customerArtifacts",
  "uploadedFiles",
  "projectLinks",
  "deliverablesVisibility",
  "scheduleByTaskOwner",
  // Who works on it (ids; the people themselves are below).
  "primaryEngineerId",
  "specialistEngineerId",
  "supportingEngineers",
  "accountRepresentativeId",
  "opportunityEngineerId",
  // The approver named in the project header.
  "tccFirstName",
  "tccLastName",
  "tccCommitteeApproval",
] as const;

/** Project fields that hold a person or a list of people. */
export const EXTERNAL_PROJECT_PEOPLE_FIELDS = [
  "primarySe",
  "specialistSe",
  "accountRepresentative",
  "opportunityEngineer",
  "supportingSalesEngineers",
  "additionalSupportingTeam",
  "customerUsers",
  "additionalAccess",
] as const;

/** Partners also see where the deal stands; Customers and Guests don't. */
export const PARTNER_PROJECT_FIELDS = ["salesStage"] as const;

export const EXTERNAL_CUSTOMER_FIELDS = [
  "id",
  "accountName",
  "abbreviation",
  "industryId",
  "region",
  "productInterests",
  "website",
  "logoUrl",
  "logoSize",
  "accountRepresentativeId",
  "accountEngineerId",
  "isActive",
  "isPartner",
] as const;

/** Project fields that belong to a tab, left out while the tab isn't shared. */
export const TAB_PROJECT_FIELDS = {
  "success-criteria": ["successCriteria"],
  artifacts: ["customerArtifacts", "uploadedFiles", "projectLinks"],
} as const satisfies Partial<Record<DeliverableTab, readonly string[]>>;

/** A project's assumption or dependency; its notes and validation check stay with staff. */
export const EXTERNAL_ASSUMPTION_FIELDS = [
  "id",
  "projectId",
  "assumptionId",
  "dependencyId",
  "title",
  "description",
  "categoryId",
  "solutionId",
  "solutionIds",
  "projectSolutionIds",
  "status",
  "owner",
  "dueDate",
  // Worked out here: a badge can depend on the Internal Project Status.
  "dueDateBadge",
  "successCriteriaId",
  "successCriteriaIds",
  "showOnSuccessCriteria",
  "assignedUserIds",
  "assignedCustomerEmails",
  "assignedTeams",
  "isActive",
] as const;

/** A solution. Who created it, with their email, stays with staff. */
export const EXTERNAL_PRODUCT_FIELDS = [
  "id",
  "name",
  "abbreviation",
  "description",
  "solutionType",
  "solutionIcon",
  "solutionIconName",
  "tags",
  "isActive",
  "documentationLinkId",
  "createdAt",
  "updatedAt",
] as const;

/** A MAP template, for the picker on a project the outside user may edit. */
export const EXTERNAL_MAP_TEMPLATE_FIELDS = [
  "id",
  "name",
  "description",
  "icon",
  "scope",
  "solutionIds",
  "isActive",
  "createdAt",
  "updatedAt",
] as const;

const EXTERNAL_CATEGORY_FIELDS = ["id", "name", "icon"] as const;

const EXTERNAL_ACCOUNT_CONTACT_FIELDS = ["userId", "userEmail", "stakeholderTypes"] as const;

function seesEverything(role: string | null | undefined): boolean {
  return !!role && !isExternalRole(role);
}

function pick(row: Row, fields: readonly string[]): Row {
  const out: Row = {};
  for (const field of fields) if (field in row) out[field] = row[field];
  return out;
}

/** Applies a field list to one object or to each object of a list; ids and nulls pass. */
function pickNested(value: unknown, fields: readonly string[]): unknown {
  if (Array.isArray(value)) return value.map((entry) => pickNested(entry, fields));
  if (value !== null && typeof value === "object") return pick(value as Row, fields);
  return value;
}

function externalProject(role: string | null | undefined, project: Row, badgeFor?: EndDateBadgePicker): Row {
  const out = pick(project, EXTERNAL_PROJECT_FIELDS);
  if (role === "Partner") Object.assign(out, pick(project, PARTNER_PROJECT_FIELDS));
  for (const field of EXTERNAL_PROJECT_PEOPLE_FIELDS) {
    if (field in project) out[field] = pickNested(project[field], EXTERNAL_PERSON_FIELDS);
  }
  if ("successCriteria" in project) out.successCriteria = pickNested(project.successCriteria, EXTERNAL_CRITERION_FIELDS);
  if ("customerAccess" in project) out.customerAccess = pickNested(project.customerAccess, EXTERNAL_ACCESS_ROW_FIELDS);

  // Data behind a tab staff have not shared (shared/deliverables-visibility.ts).
  const visibility = project.deliverablesVisibility as DeliverablesVisibility | null | undefined;
  for (const [tab, fields] of Object.entries(TAB_PROJECT_FIELDS)) {
    if (tabSharedWithOutsideUsers(visibility, tab as DeliverableTab)) continue;
    for (const field of fields) delete out[field];
  }

  const status = project.status as string | null | undefined;
  out.isClosed = isClosedProjectStatus(status);
  out.endDateBadge = badgeFor?.(project.endDate as Date | string | null | undefined, status) ?? null;
  return out;
}

/** `badgeFor` comes from endDateBadgePicker(); only outside users need it. */
export function projectForViewer(role: string | null | undefined, project: object, badgeFor?: EndDateBadgePicker): object {
  return seesEverything(role) ? project : externalProject(role, project as Row, badgeFor);
}

export function projectsForViewer(role: string | null | undefined, projects: object[], badgeFor?: EndDateBadgePicker): object[] {
  return seesEverything(role) ? projects : projects.map((project) => externalProject(role, project as Row, badgeFor));
}

export function customerForViewer(role: string | null | undefined, customer: object): object {
  if (seesEverything(role)) return customer;
  const row = customer as Row;
  const out = pick(row, EXTERNAL_CUSTOMER_FIELDS);
  if ("contactUsers" in row) out.contactUsers = pickNested(row.contactUsers, EXTERNAL_ACCOUNT_CONTACT_FIELDS);
  return out;
}

export function assumptionForViewer(role: string | null | undefined, item: object): object {
  if (seesEverything(role)) return item;
  const row = item as Row;
  return { ...pick(row, EXTERNAL_ASSUMPTION_FIELDS), category: pickNested(row.category, EXTERNAL_CATEGORY_FIELDS) };
}

export function personForViewer(role: string | null | undefined, person: object): object {
  return seesEverything(role) ? person : pick(person as Row, EXTERNAL_PERSON_FIELDS);
}

/** Also what the sign-in page gets, where nobody is signed in: pass no role. */
export function productForViewer(role: string | null | undefined, product: object): object {
  return seesEverything(role) ? product : pick(product as Row, EXTERNAL_PRODUCT_FIELDS);
}

export function mapTemplateForViewer(role: string | null | undefined, template: object): object {
  return seesEverything(role) ? template : pick(template as Row, EXTERNAL_MAP_TEMPLATE_FIELDS);
}
