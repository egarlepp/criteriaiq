import { CUSTOMER_STATUS_NEUTRAL_FALLBACK } from "@/lib/customerStatusUtils";

// Minimal structural shapes used by these helpers. They intentionally
// mirror only the fields these helpers read so they are usable from
// either the Drizzle row type or the JSON payload.
interface StatusConfigLike {
  id?: number;
  name: string;
  color?: string | null;
  icon?: string | null;
}

interface CustomerStatusConfigLike extends StatusConfigLike {
  isActive?: boolean | null;
}

export function getCustomerStatusConfig(
  customerStatusConfigs: CustomerStatusConfigLike[] | undefined,
  name: string,
) {
  return (
    customerStatusConfigs?.find((c) => c.name === name) ||
    CUSTOMER_STATUS_NEUTRAL_FALLBACK
  );
}

export function getStatusConfig(statusConfigs: StatusConfigLike[] | undefined, name: string) {
  return statusConfigs?.find(
    (c) => c.name.toLowerCase() === name.toLowerCase(),
  );
}

export function getNormalizedStatusValue(
  statusConfigs: StatusConfigLike[] | undefined,
  status: string | undefined,
): string {
  if (!status) return "all-statuses";
  const matchingConfig = statusConfigs?.find(
    (c) => c.name.toLowerCase() === status.toLowerCase(),
  );
  return matchingConfig?.name || status;
}
