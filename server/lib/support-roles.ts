/** Roles that work on support requests: they see every request and its internal notes. */
export const SUPPORT_STAFF_ROLES: readonly string[] = ["Admin", "Engineer", "ProServ", "Support"];

export function isSupportStaffRole(role: string | null | undefined): boolean {
  return !!role && SUPPORT_STAFF_ROLES.includes(role);
}
