import { Zap, CheckCircle2 } from "lucide-react";

export function RecentUpdatesContent() {
  return (
    <div className="space-y-3">
      <div className="flex items-start gap-2">
        <Zap className="h-5 w-5 text-amber-500 mt-0.5 shrink-0" />
        <p className="text-sm text-gray-700 dark:text-gray-300">
          <strong className="text-amber-600 dark:text-amber-400">
            NEW: Demo access for visitors:
          </strong>{" "}
          Shared Demo Admin and Demo Engineer logins, personal access links and website reviewers let people try CriteriaIQ, with Admin pages shown read only.
        </p>
      </div>
      <div className="flex items-start gap-2">
        <Zap className="h-5 w-5 text-amber-500 mt-0.5 shrink-0" />
        <p className="text-sm text-gray-700 dark:text-gray-300">
          <strong className="text-amber-600 dark:text-amber-400">
            NEW: Denser pages:
          </strong>{" "}
          Narrower margins and tighter tables, cards and controls fit more on every page.
        </p>
      </div>
      <div className="flex items-start gap-2">
        <CheckCircle2 className="h-5 w-5 text-green-600 mt-0.5 shrink-0" />
        <p className="text-sm text-gray-700 dark:text-gray-300">
          <strong>Also new:</strong> CriteriaIQ is open source on GitHub, Import Users gives each person their own temporary password, and a round of security hardening.
        </p>
      </div>
    </div>
  );
}
