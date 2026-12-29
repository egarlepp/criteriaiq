// Outcome settings: the reasons people pick from on the outcome form, per
// outcome type. Admins add, rename (their own reasons), switch off and
// reorder them. Built-in reasons can't be renamed; their names are translated.
import { useState } from "react";
import { useTranslation } from "react-i18next";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Switch } from "@/components/ui/switch";
import { apiRequest, ApiError } from "@/lib/queryClient";
import { showErrorToast, showSuccessToast } from "@/lib/toast-helper";
import { ArrowDown, ArrowUp, Check, ListTree, Pencil, Plus, X, Trophy, KeyboardOff, CalendarX } from "lucide-react";
import { cn } from "@/lib/utils";
import { reasonCodeName, type OutcomeReasonCodeRow, type OutcomeType } from "@/components/outcomes/outcome-form-data";

const TYPES: Array<{ value: OutcomeType; icon: typeof Trophy }> = [
  { value: "won", icon: Trophy },
  { value: "lost", icon: KeyboardOff },
  { value: "cancelled", icon: CalendarX },
];

const QUERY_KEY = ["outcome-reason-codes"];

export function OutcomeReasonCodesCard() {
  const { t } = useTranslation();
  const queryClient = useQueryClient();
  const [type, setType] = useState<OutcomeType>("won");
  const [newLabel, setNewLabel] = useState("");
  const [editing, setEditing] = useState<{ id: number; label: string } | null>(null);

  const { data: codes = [] } = useQuery<OutcomeReasonCodeRow[]>({
    queryKey: QUERY_KEY,
    queryFn: () => apiRequest("GET", "/api/outcome-reason-codes"),
  });
  const rows = codes.filter((c) => c.outcomeType === type).sort((a, b) => a.sortOrder - b.sortOrder);

  const refresh = () => {
    queryClient.invalidateQueries({ queryKey: QUERY_KEY });
    queryClient.invalidateQueries({ queryKey: ["project-outcome-form"] });
  };

  const onError = (error: Error) => {
    const code = error instanceof ApiError ? (error.details as { errorCode?: string } | undefined)?.errorCode : undefined;
    showErrorToast(
      t("outcomes.reasonCodes.errorTitle"),
      t(code === "reason_code_exists" ? "outcomes.reasonCodes.exists" : "outcomes.reasonCodes.saveFailed"),
    );
  };

  const createMutation = useMutation({
    mutationFn: (label: string) => apiRequest("POST", "/api/outcome-reason-codes", { outcomeType: type, label }),
    onSuccess: () => {
      setNewLabel("");
      refresh();
      showSuccessToast(t("outcomes.reasonCodes.addedTitle"), t("outcomes.reasonCodes.addedDescription"));
    },
    onError,
  });

  const updateMutation = useMutation({
    mutationFn: ({ id, data }: { id: number; data: Record<string, unknown> }) =>
      apiRequest("PATCH", `/api/outcome-reason-codes/${id}`, data),
    onSuccess: () => {
      setEditing(null);
      refresh();
    },
    onError,
  });

  /** Swaps a reason with its neighbor; sort orders are renumbered in steps of 10. */
  const move = async (index: number, delta: -1 | 1) => {
    const target = index + delta;
    if (target < 0 || target >= rows.length) return;
    const order = [...rows];
    [order[index], order[target]] = [order[target], order[index]];
    try {
      await Promise.all(
        order
          .map((row, i) => ({ row, sortOrder: (i + 1) * 10 }))
          .filter(({ row, sortOrder }) => row.sortOrder !== sortOrder)
          .map(({ row, sortOrder }) => apiRequest("PATCH", `/api/outcome-reason-codes/${row.id}`, { sortOrder })),
      );
    } catch (error) {
      onError(error as Error);
    } finally {
      refresh();
    }
  };

  const add = () => {
    const label = newLabel.trim();
    if (label) createMutation.mutate(label);
  };

  return (
    <Card>
      <CardHeader>
        <CardTitle className="flex items-center gap-2">
          <ListTree className="h-5 w-5 text-purple-600 dark:text-purple-400" />
          {t("outcomes.reasonCodes.title")}
        </CardTitle>
        <CardDescription>{t("outcomes.reasonCodes.description")}</CardDescription>
      </CardHeader>
      <CardContent className="space-y-4">
        <div className="flex flex-wrap gap-2" role="tablist">
          {TYPES.map(({ value, icon: Icon }) => (
            <button
              key={value}
              type="button"
              role="tab"
              aria-selected={type === value}
              onClick={() => {
                setType(value);
                setEditing(null);
              }}
              className={cn(
                "inline-flex items-center gap-1.5 rounded-full border px-3 py-1 text-sm font-medium transition-colors",
                type === value
                  ? "border-primary bg-primary/10 text-primary dark:bg-primary/20"
                  : "border-border bg-background text-foreground hover:bg-muted dark:hover:bg-muted/60",
              )}
            >
              <Icon className="h-4 w-4" />
              {t(`outcomes.reasonCodes.types.${value}`)}
            </button>
          ))}
        </div>

        <ul className="divide-y divide-border rounded-md border border-border">
          {rows.map((row, i) => {
            const isEditing = editing?.id === row.id;
            return (
              <li key={row.id} className="flex items-center gap-2 px-3 py-2">
                {isEditing ? (
                  <Input
                    autoFocus
                    value={editing.label}
                    maxLength={100}
                    onChange={(e) => setEditing({ id: row.id, label: e.target.value })}
                    onKeyDown={(e) => {
                      if (e.key === "Enter" && editing.label.trim()) {
                        updateMutation.mutate({ id: row.id, data: { label: editing.label.trim() } });
                      }
                      if (e.key === "Escape") setEditing(null);
                    }}
                    className="h-8 flex-1"
                  />
                ) : (
                  <span className={cn("flex-1 text-sm", !row.isActive && "text-muted-foreground line-through")}>
                    {reasonCodeName(t, row.code, row.label)}
                    {row.label === null && (
                      <span className="ml-2 text-xs text-muted-foreground">{t("outcomes.reasonCodes.builtIn")}</span>
                    )}
                  </span>
                )}
                {isEditing ? (
                  <>
                    <Button
                      size="icon"
                      variant="ghost"
                      className="h-8 w-8"
                      aria-label={t("outcomes.reasonCodes.save")}
                      title={t("outcomes.reasonCodes.save")}
                      disabled={!editing.label.trim() || updateMutation.isPending}
                      onClick={() => updateMutation.mutate({ id: row.id, data: { label: editing.label.trim() } })}
                    >
                      <Check className="h-4 w-4" />
                    </Button>
                    <Button
                      size="icon"
                      variant="ghost"
                      className="h-8 w-8"
                      aria-label={t("outcomes.reasonCodes.cancel")}
                      title={t("outcomes.reasonCodes.cancel")}
                      onClick={() => setEditing(null)}
                    >
                      <X className="h-4 w-4" />
                    </Button>
                  </>
                ) : (
                  row.label !== null && (
                    <Button
                      size="icon"
                      variant="ghost"
                      className="h-8 w-8"
                      aria-label={t("outcomes.reasonCodes.rename")}
                      title={t("outcomes.reasonCodes.rename")}
                      onClick={() => setEditing({ id: row.id, label: row.label ?? "" })}
                    >
                      <Pencil className="h-4 w-4" />
                    </Button>
                  )
                )}
                <Button
                  size="icon"
                  variant="ghost"
                  className="h-8 w-8"
                  aria-label={t("outcomes.reasonCodes.moveUp")}
                  title={t("outcomes.reasonCodes.moveUp")}
                  disabled={i === 0}
                  onClick={() => move(i, -1)}
                >
                  <ArrowUp className="h-4 w-4" />
                </Button>
                <Button
                  size="icon"
                  variant="ghost"
                  className="h-8 w-8"
                  aria-label={t("outcomes.reasonCodes.moveDown")}
                  title={t("outcomes.reasonCodes.moveDown")}
                  disabled={i === rows.length - 1}
                  onClick={() => move(i, 1)}
                >
                  <ArrowDown className="h-4 w-4" />
                </Button>
                <Switch
                  checked={row.isActive}
                  aria-label={t("outcomes.reasonCodes.active")}
                  title={t(row.isActive ? "outcomes.reasonCodes.turnOff" : "outcomes.reasonCodes.turnOn")}
                  onCheckedChange={(checked) => updateMutation.mutate({ id: row.id, data: { isActive: checked } })}
                />
              </li>
            );
          })}
        </ul>

        <div className="flex gap-2">
          <Input
            value={newLabel}
            maxLength={100}
            placeholder={t("outcomes.reasonCodes.addPlaceholder")}
            onChange={(e) => setNewLabel(e.target.value)}
            onKeyDown={(e) => e.key === "Enter" && add()}
            className="h-9"
          />
          <Button onClick={add} disabled={!newLabel.trim() || createMutation.isPending} className="flex items-center gap-2">
            <Plus className="h-4 w-4" />
            {t("outcomes.reasonCodes.add")}
          </Button>
        </div>
        <p className="text-xs text-muted-foreground">{t("outcomes.reasonCodes.help")}</p>
      </CardContent>
    </Card>
  );
}
