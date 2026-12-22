// Reviewers from your website, on the Demo Mode page (real Admins only). The
// website that keeps the reviewer list signs a single-use pass; CriteriaIQ
// keeps only its public key. Server: /api/demo/reviewer-access
// (server/lib/reviewer-pass.ts); contract in docs/admin/reviewer-access.md.
import { useState } from "react";
import { useTranslation } from "react-i18next";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { CheckCircle2, CircleSlash, Globe, Loader2, Save } from "lucide-react";
import { apiRequest } from "@/lib/queryClient";
import { showErrorToast, showSuccessToast } from "@/lib/toast-helper";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Label } from "@/components/ui/label";
import { Switch } from "@/components/ui/switch";
import { Textarea } from "@/components/ui/textarea";
import type { ReviewerAccessSettings } from "@shared/demo-visitors";
import { demoVisitorErrorText } from "./demo-visitor-error";

const K = "configuration.demoMode.reviewers";
const QUERY_KEY = ["/api/demo/reviewer-access"];

export default function ReviewerAccessCard() {
  const { t } = useTranslation();
  const qc = useQueryClient();
  // Only what the Admin changed; anything else shows the saved value.
  const [draft, setDraft] = useState<Partial<{ enabled: boolean; publicKey: string }>>({});

  const { data: saved, isLoading } = useQuery<ReviewerAccessSettings>({ queryKey: QUERY_KEY, retry: false, staleTime: 0 });
  const enabled = draft.enabled ?? saved?.enabled ?? false;
  const publicKey = draft.publicKey ?? saved?.publicKey ?? "";

  const save = useMutation({
    mutationFn: () => apiRequest("PUT", "/api/demo/reviewer-access", { enabled, publicKey }) as Promise<ReviewerAccessSettings>,
    onSuccess: (next) => {
      qc.setQueryData(QUERY_KEY, next);
      setDraft({});
      showSuccessToast(t(`${K}.saved`));
      qc.invalidateQueries({ queryKey: ["/api/demo/audit"] });
    },
    onError: (error: unknown) => showErrorToast(demoVisitorErrorText(t, error)),
  });

  const changed = !!saved && (enabled !== saved.enabled || publicKey.trim() !== (saved.publicKey ?? ""));

  return (
    <Card data-testid="reviewer-access-card">
      <CardHeader>
        <CardTitle className="flex flex-wrap items-center gap-2">
          <Globe className="h-5 w-5 text-blue-600 dark:text-blue-400" /> {t(`${K}.title`)}
          {saved && (saved.enabled ? (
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
      <CardContent className="space-y-4">
        {!saved ? (
          <p className="text-sm text-muted-foreground">{isLoading ? t("common.loading") : t(`${K}.loadFailed`)}</p>
        ) : (
          <>
            <div className="max-w-2xl space-y-1">
              <Label htmlFor="reviewer-public-key">{t(`${K}.keyLabel`)}</Label>
              <Textarea
                id="reviewer-public-key"
                value={publicKey}
                maxLength={2000}
                spellCheck={false}
                placeholder="-----BEGIN PUBLIC KEY-----"
                onChange={(e) => setDraft((d) => ({ ...d, publicKey: e.target.value }))}
                className="font-mono text-xs md:text-xs"
              />
              <p className="text-xs text-muted-foreground">{t(`${K}.keyHelp`)}</p>
            </div>
            <div className="flex items-center gap-2">
              <Switch
                id="reviewer-access-enabled"
                checked={enabled}
                onCheckedChange={(on) => setDraft((d) => ({ ...d, enabled: on }))}
              />
              <Label htmlFor="reviewer-access-enabled">{t(`${K}.enable`)}</Label>
            </div>
            <p className="text-xs text-muted-foreground">{t(`${K}.offNote`)}</p>
            <Button type="button" onClick={() => save.mutate()} disabled={!changed || save.isPending} data-testid="reviewer-access-save">
              {save.isPending ? <Loader2 className="mr-1 h-4 w-4 animate-spin" /> : <Save className="mr-1 h-4 w-4" />}
              {t("common.save")}
            </Button>
          </>
        )}
      </CardContent>
    </Card>
  );
}
