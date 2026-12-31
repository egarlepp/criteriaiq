// The Infrastructure Discovery profile attached to a project (migration 125,
// docs/features/infrastructure-discovery.md).
//
// Forms send `infrastructureProfileId` as an id, or null / "" to detach. A newly attached profile must belong to the
// project's own account. Moving a project to another account detaches a
// profile the caller did not resend. An unchanged id is kept without a
// lookup, so deleting the profile never blocks saving the project.

import { isUuid } from "@shared/ids";
export interface ProjectInfrastructureProfileDeps {
  getInfrastructureProfileRef(id: string): Promise<{ id: string; customerId: string } | undefined>;
  /** The one account with this name, or null (see storage/_project-customer.ts). */
  resolveCustomerIdByName(name: string | null | undefined): Promise<string | null>;
}

export interface ProjectInfrastructureProfileCurrent {
  customerId: string | null;
  customerName: string | null;
  infrastructureProfileId: string | null;
}

export type ProjectInfrastructureProfileResult =
  | { ok: true; values: { infrastructureProfileId?: string | null } }
  | {
      ok: false;
      code: "invalid_infrastructure_profile" | "infrastructure_profile_not_found" | "infrastructure_profile_wrong_account";
      message: string;
    };

const INVALID_REF = Symbol("invalid ref");

/** undefined: not sent; null: detach; a string: an id; INVALID_REF: not a valid value. */
export function parseInfrastructureProfileRef(raw: unknown): string | typeof INVALID_REF | null | undefined {
  if (raw === undefined) return undefined;
  if (raw === null || raw === "") return null;
  const id = typeof raw === "string" ? raw.trim().toLowerCase() : "";
  return isUuid(id) ? id : INVALID_REF;
}

function nameKey(name: unknown): string {
  return typeof name === "string" ? name.trim().toLowerCase() : "";
}

/**
 * Checks `infrastructureProfileId` in a project body against the project's
 * current values (null when creating). Returns only the column to write.
 */
export async function resolveProjectInfrastructureProfile(
  body: Record<string, unknown>,
  current: ProjectInfrastructureProfileCurrent | null,
  deps: ProjectInfrastructureProfileDeps,
): Promise<ProjectInfrastructureProfileResult> {
  const ref = parseInfrastructureProfileRef(body.infrastructureProfileId);
  if (ref === INVALID_REF) {
    return { ok: false, code: "invalid_infrastructure_profile", message: "Invalid infrastructure profile" };
  }

  const sentCustomerId = typeof body.customerId === "string" ? body.customerId : undefined;
  const accountChanged =
    current !== null &&
    ((body.customerName !== undefined && nameKey(body.customerName) !== nameKey(current.customerName)) ||
      (sentCustomerId !== undefined && sentCustomerId !== current.customerId));

  if (ref === undefined) {
    return accountChanged && current?.infrastructureProfileId != null
      ? { ok: true, values: { infrastructureProfileId: null } }
      : { ok: true, values: {} };
  }
  if (ref === null) return { ok: true, values: { infrastructureProfileId: null } };
  if (current && !accountChanged && ref === current.infrastructureProfileId) {
    return { ok: true, values: { infrastructureProfileId: ref } };
  }

  const profile = await deps.getInfrastructureProfileRef(ref);
  if (!profile) {
    return { ok: false, code: "infrastructure_profile_not_found", message: "Infrastructure profile not found" };
  }

  let accountId: string | null;
  if (sentCustomerId !== undefined) accountId = sentCustomerId;
  else if (current && !accountChanged) accountId = current.customerId ?? (await deps.resolveCustomerIdByName(current.customerName));
  else accountId = await deps.resolveCustomerIdByName(typeof body.customerName === "string" ? body.customerName : null);

  if (accountId === null || profile.customerId !== accountId) {
    return {
      ok: false,
      code: "infrastructure_profile_wrong_account",
      message: "The infrastructure profile belongs to a different account",
    };
  }
  return { ok: true, values: { infrastructureProfileId: ref } };
}
