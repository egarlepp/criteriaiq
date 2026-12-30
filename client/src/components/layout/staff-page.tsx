import type { ReactNode } from "react";
import { Redirect } from "wouter";
import { useAuth } from "@/hooks/useAuth";

// Matches server/lib/internal-access.ts EXTERNAL_ROLES.
const EXTERNAL_ROLES: ReadonlySet<string> = new Set(["Customer", "Guest", "Partner"]);

/**
 * Wraps a page built on staff-only data (the main dashboard, Create
 * Project). Customer, Guest and Partner users go to the Account Portal,
 * their home page; the server refuses them the data either way.
 */
export function StaffPage({ children }: { children: ReactNode }) {
  const { user } = useAuth();
  if (EXTERNAL_ROLES.has(user?.role ?? "")) {
    // Keep the query: /?profile=… opens My Settings over whatever page is showing.
    return <Redirect to={`/account${window.location.search}`} replace />;
  }
  return <>{children}</>;
}
