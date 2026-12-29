// The results step of Import Users: counts, one row per imported line, and
// each created user's own temporary password (shown once, with a CSV download).
import { useMemo } from "react";
import { useTranslation } from "react-i18next";
import { AlertTriangle, CheckCircle2, Download, Info, X, XCircle } from "lucide-react";

import { CopyButton } from "@/components/integrations/CopyButton";
import { toCsv } from "@/components/reports/reports-library-utils";
import { Alert, AlertDescription } from "@/components/ui/alert";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { SortableTableHead } from "@/components/ui/sortable-table";
import { sortRows, useSortState } from "@/lib/sorting";

export interface ImportResultRow {
  rowNumber: number;
  email: string;
  status: "created" | "failed" | "skipped";
  reason?: string;
  temporaryPassword?: string;
}

export interface ImportResult {
  success: boolean;
  created: number;
  failed: number;
  skipped: number;
  results: ImportResultRow[];
}

interface ImportUsersResultsProps {
  result: ImportResult;
  onClose: () => void;
}

export default function ImportUsersResults({ result, onClose }: ImportUsersResultsProps) {
  const { t } = useTranslation();
  const { sortConfig, handleSort } = useSortState();
  const rows = useMemo(() => sortRows(result.results, sortConfig), [result.results, sortConfig]);
  const withPassword = result.results.filter((row) => row.temporaryPassword);

  const downloadPasswords = () => {
    const csv = toCsv(
      [
        { key: "email", label: t("accounts.importUsers.tableHeaderEmail") },
        { key: "temporaryPassword", label: t("accounts.importUsers.tableHeaderPassword") },
      ],
      withPassword.map(({ email, temporaryPassword }) => ({ email, temporaryPassword })),
    );
    // The byte order mark makes Excel read the file as UTF-8.
    const url = URL.createObjectURL(new Blob([`\uFEFF${csv}`], { type: "text/csv;charset=utf-8" }));
    const link = document.createElement("a");
    link.href = url;
    link.download = "criteriaiq_temporary_passwords.csv";
    link.click();
    URL.revokeObjectURL(url);
  };

  const headProps = { sortConfig, onSort: handleSort, className: "h-auto p-2 text-xs" };

  return (
    <div className="space-y-4">
      <div className="flex items-center gap-3">
        {result.created > 0 && (
          <Badge className="bg-green-100 text-green-800 border-green-200 dark:bg-green-900/30 dark:text-green-300 dark:border-green-800">
            <CheckCircle2 className="h-3 w-3 mr-1" />
            {t("accounts.importUsers.createdBadge", { count: result.created })}
          </Badge>
        )}
        {result.failed > 0 && (
          <Badge className="bg-red-100 text-red-800 border-red-200 dark:bg-red-900/30 dark:text-red-300 dark:border-red-800">
            <XCircle className="h-3 w-3 mr-1" />
            {t("accounts.importUsers.failedBadge", { count: result.failed })}
          </Badge>
        )}
        {result.skipped > 0 && (
          <Badge className="bg-yellow-100 text-yellow-800 border-yellow-200 dark:bg-yellow-900/30 dark:text-yellow-300 dark:border-yellow-800">
            <AlertTriangle className="h-3 w-3 mr-1" />
            {t("accounts.importUsers.skippedBadge", { count: result.skipped })}
          </Badge>
        )}
      </div>

      {withPassword.length > 0 && (
        <Alert className="bg-blue-50 border-blue-200 dark:bg-blue-900/20 dark:border-blue-800">
          <Info className="h-4 w-4 text-blue-600 dark:text-blue-400" />
          <AlertDescription className="text-blue-800 dark:text-blue-200">
            <div className="space-y-2">
              <p className="text-sm font-medium">{t("accounts.importUsers.temporaryPasswordsTitle")}</p>
              <p className="text-xs text-blue-600 dark:text-blue-400">{t("accounts.importUsers.temporaryPasswordsHelp")}</p>
              <Button variant="outline" size="sm" onClick={downloadPasswords} data-testid="button-download-passwords">
                <Download className="h-4 w-4 mr-1" />
                {t("accounts.importUsers.downloadPasswords")}
              </Button>
            </div>
          </AlertDescription>
        </Alert>
      )}

      <div className="max-h-[250px] overflow-auto border border-gray-200 dark:border-gray-700 rounded-lg">
        <table className="w-full text-xs">
          <thead className="sticky top-0 z-10 bg-gray-50 dark:bg-gray-800">
            <tr>
              <SortableTableHead sortKey="rowNumber" {...headProps}>{t("accounts.importUsers.tableHeaderRow")}</SortableTableHead>
              <SortableTableHead sortKey="email" {...headProps}>{t("accounts.importUsers.tableHeaderEmail")}</SortableTableHead>
              <SortableTableHead sortKey="status" {...headProps}>{t("accounts.importUsers.tableHeaderStatus")}</SortableTableHead>
              {withPassword.length > 0 && (
                <SortableTableHead sortKey="temporaryPassword" {...headProps}>{t("accounts.importUsers.tableHeaderPassword")}</SortableTableHead>
              )}
              <SortableTableHead sortKey="reason" {...headProps}>{t("accounts.importUsers.tableHeaderDetails")}</SortableTableHead>
            </tr>
          </thead>
          <tbody>
            {rows.map((row) => (
              <tr key={row.rowNumber} className="border-t border-gray-200 dark:border-gray-700">
                <td className="p-2 text-gray-500 dark:text-gray-400">{row.rowNumber}</td>
                <td className="p-2 dark:text-gray-300">{row.email}</td>
                <td className="p-2">
                  {row.status === "created" && (
                    <Badge className="bg-green-100 text-green-700 dark:bg-green-900/30 dark:text-green-400 text-[10px]">{t("accounts.importUsers.statusCreated")}</Badge>
                  )}
                  {row.status === "failed" && (
                    <Badge className="bg-red-100 text-red-700 dark:bg-red-900/30 dark:text-red-400 text-[10px]">{t("accounts.importUsers.statusFailed")}</Badge>
                  )}
                  {row.status === "skipped" && (
                    <Badge className="bg-yellow-100 text-yellow-700 dark:bg-yellow-900/30 dark:text-yellow-400 text-[10px]">{t("accounts.importUsers.statusSkipped")}</Badge>
                  )}
                </td>
                {withPassword.length > 0 && (
                  <td className="p-2">
                    {row.temporaryPassword && (
                      <div className="flex items-center gap-1">
                        <code className="font-mono select-all whitespace-nowrap dark:text-gray-300">{row.temporaryPassword}</code>
                        <CopyButton
                          value={row.temporaryPassword}
                          label={t("accounts.importUsers.copyPasswordFor", { email: row.email })}
                        />
                      </div>
                    )}
                  </td>
                )}
                <td className="p-2 text-gray-500 dark:text-gray-400">{row.reason || t("accounts.importUsers.successDefault")}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      <div className="flex justify-end pt-2 border-t border-gray-200 dark:border-gray-700">
        <Button onClick={onClose}>
          <X className="h-4 w-4 mr-1" />
          {t("accounts.importUsers.close")}
        </Button>
      </div>
    </div>
  );
}
