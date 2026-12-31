// Which project page tabs Customer, Partner and Guest users may see. Staff
// set this per project ("Share / Hide" on the project page) and always see
// every tab themselves. The server applies the same rule to the data behind
// each tab (server/lib/project-tab-access.ts). Assumptions & Dependencies isn't
// listed: that tab is for staff only and can't be shared.

/** Each tab, and whether it is shared until someone changes it. */
export const DELIVERABLE_TAB_DEFAULTS = {
  map: true,
  "success-criteria": true,
  artifacts: true,
  gaps: false,
  "projectiq-coach": false,
} as const satisfies Record<string, boolean>;

export type DeliverableTab = keyof typeof DELIVERABLE_TAB_DEFAULTS;

/** projects.deliverables_visibility; missing parts fall back to the defaults. */
export interface DeliverablesVisibility {
  cardVisible?: boolean;
  tabs?: Partial<Record<string, boolean>>;
}

export function isDeliverableTab(value: string): value is DeliverableTab {
  return Object.hasOwn(DELIVERABLE_TAB_DEFAULTS, value);
}

/** Whether outside users may see this tab: the deliverables area and the tab are both shared. */
export function tabSharedWithOutsideUsers(visibility: DeliverablesVisibility | null | undefined, tab: DeliverableTab): boolean {
  return (visibility?.cardVisible ?? true) && (visibility?.tabs?.[tab] ?? DELIVERABLE_TAB_DEFAULTS[tab]);
}
