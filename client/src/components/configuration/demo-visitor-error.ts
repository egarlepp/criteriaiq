import type { TFunction } from "i18next";
import { isApiError } from "@/lib/queryClient";

/** The reader's-language message for a refused /api/demo visitor or reviewer-access call. */
export function demoVisitorErrorText(t: TFunction, error: unknown): string {
  const details = isApiError(error) ? error.details : null;
  const code = details && typeof details === "object" ? (details as { errorCode?: unknown }).errorCode : null;
  return t(`configuration.demoMode.visitors.errors.${typeof code === "string" ? code : "visitor_failed"}`, {
    defaultValue: t("configuration.demoMode.visitors.errors.visitor_failed"),
  });
}
