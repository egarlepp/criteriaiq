// Personal access links on the Demo Mode page (real Admins only). An Admin
// makes a link per person; it opens the Demo Admin with no password or MFA
// and Login History shows the person's name. The list also holds the reviewers
// the website sent (ReviewerAccessCard), who can be signed out here but are
// added and removed on the website only.
// Server: /api/demo/visitors (server/lib/demo-visitors.ts).
import { useState } from "react";
import { useTranslation } from "react-i18next";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { CheckCircle2, CircleSlash, Clock, Copy, Globe, Info, Link2, Link2Off, Loader2, LogOut, PauseCircle, Plus } from "lucide-react";
import { apiRequest } from "@/lib/queryClient";
import { sortRows, useUrlSortState } from "@/lib/sorting";
import { showErrorToast, showSuccessToast } from "@/lib/toast-helper";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Checkbox } from "@/components/ui/checkbox";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { SortableTableHead } from "@/components/ui/sortable-table";
import { ResponsiveTableActionsMenu } from "@/components/ui/table-actions-menu";
import { ConfirmationDialog } from "@/components/ui/confirmation-dialog";
import {
  DEFAULT_VISITOR_LINK_DAYS,
  VISITOR_LINK_DAY_CHOICES,
  VISITOR_NAME_MAX,
  visitorLinkUrl,
  type DemoVisitorStatus,
  type DemoVisitorView,
  type VisitorLinkSettings,
} from "@shared/demo-visitors";
import { demoVisitorErrorText } from "./demo-visitor-error";

const K = "configuration.demoMode.visitors";

const LINKS_KEY = ["/api/demo/visitor-links"];

/** `paused`: a link that would work if personal links were turned on. */
type ShownStatus = DemoVisitorStatus | "paused";

const STATUS: Record<ShownStatus, { icon: typeof Clock; label: string; tone: string }> = {
  active: {
    icon: CheckCircle2,
    label: `${K}.statusActive`,
    tone: "border-emerald-300 text-emerald-700 dark:border-emerald-700 dark:text-emerald-300",
  },
  paused: {
    icon: PauseCircle,
    label: `${K}.statusPaused`,
    tone: "border-amber-300 text-amber-700 dark:border-amber-700 dark:text-amber-300",
  },
  expired: { icon: Clock, label: `${K}.statusExpired`, tone: "text-muted-foreground" },
  revoked: {
    icon: CircleSlash,
    label: `${K}.statusRevoked`,
    tone: "border-red-300 text-red-700 dark:border-red-700 dark:text-red-300",
  },
};

export default function DemoVisitorsCard() {
  const { t, i18n } = useTranslation();
  const qc = useQueryClient();
  const [sort, handleSort] = useUrlSortState("demoVisitors");
  const [name, setName] = useState("");
  const [days, setDays] = useState<number>(DEFAULT_VISITOR_LINK_DAYS);
  const [made, setMade] = useState<{ name: string; url: string } | null>(null);
  const [pending, setPending] = useState<DemoVisitorView | null>(null);

  const visitorsQ = useQuery<DemoVisitorView[]>({ queryKey: ["/api/demo/visitors"], retry: false, staleTime: 0 });

  const linksQ = useQuery<VisitorLinkSettings>({ queryKey: LINKS_KEY, retry: false, staleTime: 0 });
  const linksOn = linksQ.data?.enabled ?? false;
  const shownStatus = (row: DemoVisitorView): ShownStatus =>
    row.source === "link" && row.status === "active" && linksQ.data && !linksOn ? "paused" : row.status;

  const refresh = () => {
    qc.invalidateQueries({ queryKey: ["/api/demo/visitors"] });
    qc.invalidateQueries({ queryKey: ["/api/demo/audit"] });
  };
  const onError = (error: unknown) => showErrorToast(demoVisitorErrorText(t, error));

  const toggleLinks = useMutation({
    mutationFn: (enabled: boolean) => apiRequest("PUT", "/api/demo/visitor-links", { enabled }) as Promise<VisitorLinkSettings>,
    onSuccess: (next) => {
      qc.setQueryData(LINKS_KEY, next);
      setMade(null);
      showSuccessToast(t(next.enabled ? `${K}.turnedOn` : `${K}.turnedOff`));
      refresh();
    },
    onError,
  });

  const create = useMutation({
    mutationFn: () => apiRequest("POST", "/api/demo/visitors", { name: name.trim(), days }) as Promise<{ name: string; token: string }>,
    onSuccess: (link) => {
      setMade({ name: link.name, url: visitorLinkUrl(window.location.origin, link.token) });
      setName("");
      refresh();
    },
    onError,
  });

  const revoke = useMutation({
    mutationFn: (row: DemoVisitorView) => apiRequest("POST", `/api/demo/visitors/${row.id}/revoke`),
    onSuccess: (_data, row) => {
      showSuccessToast(t(row.source === "link" ? `${K}.revokeDone` : `${K}.signOutDone`));
      refresh();
    },
    onError,
  });

  const copy = (url: string) =>
    navigator.clipboard.writeText(url).then(
      () => showSuccessToast(t("configuration.demoMode.loginsCopied")),
      () => showErrorToast(t("configuration.demoMode.loginsCopyFailed")),
    );

  const dateFormat = new Intl.DateTimeFormat(i18n.language, { dateStyle: "medium", timeStyle: "short" });
  const date = (iso: string) => dateFormat.format(new Date(iso));
  const rows = sortRows(visitorsQ.data ?? [], sort, {
    name: (r) => r.name,
    status: (r) => t(STATUS[shownStatus(r)].label),
    ends: (r) => r.revokedAt ?? r.expiresAt,
    lastUsed: (r) => r.lastUsedAt ?? "",
    uses: (r) => r.useCount,
  });
  const website = pending?.source === "website";

  return (
    <Card data-testid="demo-visitors-card">
      <CardHeader>
        <CardTitle className="flex flex-wrap items-center gap-2">
          <Link2 className="h-5 w-5 text-blue-600 dark:text-blue-400" /> {t(`${K}.title`)}
          {linksQ.data && (linksOn ? (
            <Badge variant="outline" className="gap-1 border-emerald-300 text-emerald-700 dark:border-emerald-700 dark:text-emerald-300">
              <CheckCircle2 className="h-3.5 w-3.5" /> {t(`${K}.on`)}
            </Badge>
          ) : (
            <Badge variant="outline" className="gap-1 text-muted-foreground">
              <CircleSlash className="h-3.5 w-3.5" /> {t(`${K}.off`)}
            </Badge>
          ))}
        </CardTitle>
        <CardDescription>{t(`${K}.description`)}</CardDescription>
      </CardHeader>
      <CardContent className="space-y-3">
        <div className="flex items-start gap-2 rounded-md border border-blue-200 bg-blue-50 p-3 text-sm text-blue-900 dark:border-blue-800 dark:bg-blue-950/40 dark:text-blue-100">
          <Info className="mt-0.5 h-4 w-4 shrink-0" />
          <span>{t(`${K}.limits`)}</span>
        </div>

        <div className="flex items-start gap-2">
          <Checkbox
            id="demo-visitor-links-enabled"
            className="mt-0.5"
            checked={linksOn}
            disabled={!linksQ.data || toggleLinks.isPending}
            onCheckedChange={(on) => toggleLinks.mutate(on === true)}
            data-testid="demo-visitor-links-toggle"
          />
          <div className="space-y-0.5">
            <Label htmlFor="demo-visitor-links-enabled">{t(`${K}.enable`)}</Label>
            <p className="text-xs text-muted-foreground">{t(`${K}.enableHint`)}</p>
          </div>
        </div>

        {linksOn && <form
          className="flex flex-wrap items-end gap-3"
          onSubmit={(e) => {
            e.preventDefault();
            if (name.trim() && !create.isPending) create.mutate();
          }}
        >
          <div className="space-y-1">
            <Label htmlFor="demo-visitor-name">{t(`${K}.nameLabel`)}</Label>
            <Input
              id="demo-visitor-name"
              value={name}
              maxLength={VISITOR_NAME_MAX}
              autoComplete="off"
              placeholder={t(`${K}.namePlaceholder`)}
              onChange={(e) => setName(e.target.value)}
              className="w-64"
            />
          </div>
          <div className="space-y-1">
            <Label htmlFor="demo-visitor-days">{t(`${K}.expiresLabel`)}</Label>
            <Select value={String(days)} onValueChange={(v) => setDays(Number(v))}>
              <SelectTrigger id="demo-visitor-days" className="w-36">
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                {VISITOR_LINK_DAY_CHOICES.map((d) => (
                  <SelectItem key={d} value={String(d)}>{t(`${K}.days${d}`)}</SelectItem>
                ))}
              </SelectContent>
            </Select>
          </div>
          <Button type="submit" disabled={!name.trim() || create.isPending} data-testid="demo-visitor-create">
            {create.isPending ? <Loader2 className="mr-1 h-4 w-4 animate-spin" /> : <Plus className="mr-1 h-4 w-4" />}
            {t(`${K}.create`)}
          </Button>
        </form>}

        {made && (
          <div
            role="status"
            className="space-y-2 rounded-md border border-emerald-300 bg-emerald-50 p-3 text-sm text-emerald-900 dark:border-emerald-700 dark:bg-emerald-950/40 dark:text-emerald-100"
            data-testid="demo-visitor-made"
          >
            <p className="font-medium">{t(`${K}.createdTitle`, { name: made.name })}</p>
            <div className="flex flex-wrap items-center gap-2">
              <code className="min-w-0 flex-1 break-all rounded border border-emerald-300 bg-white px-2 py-1 text-xs text-gray-900 dark:border-emerald-700 dark:bg-gray-900 dark:text-gray-100">
                {made.url}
              </code>
              <Button type="button" size="sm" variant="outline" onClick={() => copy(made.url)}>
                <Copy className="mr-1 h-3.5 w-3.5" /> {t(`${K}.copy`)}
              </Button>
            </div>
            <p className="text-xs">{t(`${K}.createdNote`, { name: made.name })}</p>
          </div>
        )}

        <div className="border rounded-md overflow-x-auto">
          <table className="w-full text-sm">
            <thead className="bg-muted/50">
              <tr>
                {(["name", "status", "ends", "lastUsed", "uses"] as const).map((key) => (
                  <SortableTableHead key={key} sortKey={key} sortConfig={sort} onSort={handleSort} className="h-auto px-3 py-2 whitespace-nowrap">
                    {t(`${K}.col${key[0].toUpperCase()}${key.slice(1)}`)}
                  </SortableTableHead>
                ))}
                <SortableTableHead sortable={false} className="h-auto px-3 py-2 text-right">
                  <span className="sr-only">{t("common.actions")}</span>
                </SortableTableHead>
              </tr>
            </thead>
            <tbody>
              {rows.map((row) => {
                const status = STATUS[shownStatus(row)];
                return (
                  <tr key={row.id} className="border-t align-middle" data-testid={`demo-visitor-row-${row.id}`}>
                    <td className="px-3 py-2">
                      <div className="font-medium text-foreground">{row.name}</div>
                      <div className="flex items-center gap-1 text-xs text-muted-foreground">
                        {row.source === "website"
                          ? <><Globe className="h-3 w-3" /> {t(`${K}.fromWebsite`)}</>
                          : row.createdByName && t(`${K}.madeBy`, { name: row.createdByName })}
                      </div>
                    </td>
                    <td className="px-3 py-2">
                      <Badge variant="outline" className={`gap-1 whitespace-nowrap ${status.tone}`}>
                        <status.icon className="h-3.5 w-3.5" /> {t(status.label)}
                      </Badge>
                    </td>
                    <td className="px-3 py-2 text-muted-foreground whitespace-nowrap">{date(row.revokedAt ?? row.expiresAt)}</td>
                    <td className="px-3 py-2 text-muted-foreground whitespace-nowrap">
                      {row.lastUsedAt ? date(row.lastUsedAt) : t(`${K}.never`)}
                    </td>
                    <td className="px-3 py-2 text-muted-foreground">{row.useCount}</td>
                    <td className="px-3 py-2 text-right">
                      <ResponsiveTableActionsMenu
                        actions={[{
                          id: "revoke",
                          label: t(row.source === "link" ? `${K}.revoke` : `${K}.signOut`),
                          icon: row.source === "link" ? Link2Off : LogOut,
                          variant: "destructive",
                          hidden: row.status !== "active",
                          disabled: revoke.isPending,
                          onClick: () => setPending(row),
                        }]}
                      />
                    </td>
                  </tr>
                );
              })}
              {rows.length === 0 && (
                <tr>
                  <td colSpan={6} className="px-3 py-4 text-center text-muted-foreground">
                    {visitorsQ.isLoading ? t("common.loading") : t(visitorsQ.isError ? `${K}.loadFailed` : `${K}.empty`)}
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      </CardContent>

      <ConfirmationDialog
        open={pending !== null}
        onOpenChange={(open) => { if (!open) setPending(null); }}
        title={t(website ? `${K}.signOutTitle` : `${K}.revokeTitle`, { name: pending?.name ?? "" })}
        description={t(website ? `${K}.signOutDescription` : `${K}.revokeDescription`)}
        confirmLabel={t(website ? `${K}.signOut` : `${K}.revoke`)}
        variant="destructive"
        onConfirm={() => {
          if (pending) revoke.mutate(pending);
          setPending(null);
        }}
      />
    </Card>
  );
}
