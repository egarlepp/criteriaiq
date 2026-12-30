/**
 * Registry of every protected built-in dashboard the application
 * seeds on first install (Task #555 + Task #562).
 *
 * Task #555 introduced the `is_protected` column on
 * `dashboard_layouts`, the partial unique index on
 * `(page_key, role) WHERE is_protected`, and the seed-once-then-stamp
 * helper for the Overview dashboard. That plumbing is generic — the
 * same machinery happily seeds a built-in default for any other page
 * without further schema work. This module is the canonical list of
 * those (name, pageKey, role, description, layoutConfig) tuples and
 * is consumed by `seedProtectedDashboardLayouts`.
 *
 * Adding a new built-in dashboard:
 *   1. Define a `DEFAULT_*_LAYOUT_NAME`, `DEFAULT_*_PAGE_KEY`,
 *      `DEFAULT_*_ROLE`, and `DEFAULT_*_LAYOUT_CONFIG` constant
 *      (mirroring the Overview shape so the renderer's `sections`
 *      contract is satisfied).
 *   2. Append a `PROTECTED_DASHBOARD_SEEDS` entry pointing at those
 *      constants. The seeder iterates the array, so no further
 *      wiring is required.
 */
import {
  DEFAULT_OVERVIEW_LAYOUT_NAME,
  DEFAULT_OVERVIEW_PAGE_KEY,
  DEFAULT_OVERVIEW_ROLE,
  DEFAULT_OVERVIEW_LAYOUT_CONFIG,
} from "./default-overview-dashboard";

// ---------------------------------------------------------------------------
// Canonical list of every protected dashboard. The seeder iterates
// this array on every boot — append new entries here, no other
// changes required.
// ---------------------------------------------------------------------------
export interface ProtectedDashboardSeed {
  name: string;
  pageKey: string;
  role: string;
  description: string;
  layoutConfig: Record<string, unknown>;
}

export const PROTECTED_DASHBOARD_SEEDS: readonly ProtectedDashboardSeed[] = [
  {
    name: DEFAULT_OVERVIEW_LAYOUT_NAME,
    pageKey: DEFAULT_OVERVIEW_PAGE_KEY,
    role: DEFAULT_OVERVIEW_ROLE,
    description: "Built-in Overview dashboard seeded on first install (Task #555).",
    layoutConfig: DEFAULT_OVERVIEW_LAYOUT_CONFIG as unknown as Record<string, unknown>,
  },
];
