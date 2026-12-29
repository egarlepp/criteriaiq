// The outcome form (form v2): the project's close snapshot, what decided the
// deal and why, with an optional AI draft of the "why" fields that the person
// reviews before saving. See docs/features/outcome-intelligence-system.md.
import { useEffect, useMemo, useState } from "react";
import { useTranslation } from "react-i18next";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Button } from "@/components/ui/button";
import { Textarea } from "@/components/ui/textarea";
import { Checkbox } from "@/components/ui/checkbox";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { apiRequest, ApiError } from "@/lib/queryClient";
import { showErrorToast, showSuccessToast } from "@/lib/toast-helper";
import { Trophy, KeyboardOff, CalendarX, BookCheck, X, Sparkles, RotateCcw, Eraser, Loader2, Star } from "lucide-react";
import {
  MAX_SECONDARY_REASONS,
  VALIDATION_INFLUENCE,
  scoreToStep,
  stepToScore,
  type AiDraftField,
  type AiDraftResponse,
} from "@shared/outcome-form";
import { CRITERION_STATUS_BUCKETS } from "@shared/project-summary";
import {
  aiAssistSummary,
  reasonCodeName,
  type ExistingOutcome,
  type OutcomeFormData,
  type OutcomeType,
} from "./outcome-form-data";
import { ChoiceChip, FormField, NoEvidenceNote, OutcomeSnapshotStrip, ScoreSteps, WhyLine } from "./OutcomeFormParts";

interface ProjectOutcomeDialogProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  projectId: number;
  projectName: string;
  outcomeType: OutcomeType;
  existingOutcome?: ExistingOutcome | null;
}

interface FormValues {
  validationInfluence: string | null;
  primaryReasonCode: string;
  secondaryReasonCodes: string[];
  competitorIds: number[];
  winningCompetitorId: number | null;
  linkedGapIds: number[];
  primaryGapId: number | null;
  linkedCriteriaIds: number[];
  fitStep: number | null;
  tccApproved: boolean;
  alignmentStep: number | null;
  painStep: number | null;
  executiveSummary: string;
}

const EMPTY: FormValues = {
  validationInfluence: null,
  primaryReasonCode: "",
  secondaryReasonCodes: [],
  competitorIds: [],
  winningCompetitorId: null,
  linkedGapIds: [],
  primaryGapId: null,
  linkedCriteriaIds: [],
  fitStep: null,
  tccApproved: false,
  alignmentStep: null,
  painStep: null,
  executiveSummary: "",
};

function fromExisting(o: ExistingOutcome): FormValues {
  return {
    validationInfluence: o.validationInfluence,
    primaryReasonCode: o.primaryReasonCode ?? "",
    secondaryReasonCodes: o.secondaryReasonCodes ?? [],
    competitorIds: o.competitorIds ?? [],
    winningCompetitorId: o.winningCompetitorId,
    linkedGapIds: o.linkedGapIds ?? [],
    primaryGapId: o.primaryGapId,
    linkedCriteriaIds: o.linkedCriteriaIds ?? [],
    fitStep: scoreToStep(o.technicalFitScore, 100),
    tccApproved: o.tccApproved ?? false,
    alignmentStep: scoreToStep(o.politicalAlignmentScore, 100),
    painStep: scoreToStep(o.painRating, 10),
    executiveSummary: o.executiveSummary ?? "",
  };
}

/** Whether a draftable field is still empty, so a new draft may fill it. */
function isEmpty(values: FormValues, field: AiDraftField): boolean {
  const v = values[field as keyof FormValues];
  if (Array.isArray(v)) return v.length === 0;
  return v === null || v === "" || v === undefined;
}

const toggle = <T,>(list: T[], item: T) => (list.includes(item) ? list.filter((x) => x !== item) : [...list, item]);

// Success criteria statuses that count as failed (CRITERION_STATUS_BUCKETS).
const CRITERION_FAILED = new Set(
  Object.entries(CRITERION_STATUS_BUCKETS)
    .filter(([, bucket]) => bucket === "failed")
    .map(([status]) => status),
);

export function ProjectOutcomeDialog({
  open,
  onOpenChange,
  projectId,
  projectName,
  outcomeType,
  existingOutcome,
}: ProjectOutcomeDialogProps) {
  const { t, i18n } = useTranslation();
  const queryClient = useQueryClient();
  const isLost = outcomeType === "lost";

  const [values, setValues] = useState<FormValues>(EMPTY);
  const [draft, setDraft] = useState<AiDraftResponse | null>(null);
  // Fields the AI filled in and the person hasn't changed since.
  const [aiFields, setAiFields] = useState<Set<AiDraftField>>(new Set());
  // Every field an AI draft filled in during this edit.
  const [drafted, setDrafted] = useState<AiDraftField[]>([]);
  const [showAllCriteria, setShowAllCriteria] = useState(false);

  const { data: form } = useQuery<OutcomeFormData>({
    queryKey: ["project-outcome-form", projectId],
    queryFn: () => apiRequest("GET", `/api/projects/${projectId}/outcome-form`),
    enabled: open,
  });

  useEffect(() => {
    if (!open) return;
    setValues(existingOutcome ? fromExisting(existingOutcome) : EMPTY);
    setDraft(null);
    setAiFields(new Set());
    setDrafted([]);
    setShowAllCriteria(false);
  }, [existingOutcome, open]);

  /** Sets a field the person changed; it is no longer the AI's answer. */
  const setField = <K extends keyof FormValues>(key: K, value: FormValues[K]) => {
    setValues((v) => ({ ...v, [key]: value }));
    if ((aiFields as Set<string>).has(key)) {
      setAiFields((s) => {
        const next = new Set(s);
        next.delete(key as AiDraftField);
        return next;
      });
    }
  };

  const reasonCodes = useMemo(
    () =>
      (form?.reasonCodes ?? []).filter(
        (r) =>
          r.outcomeType === outcomeType &&
          (r.isActive || r.code === values.primaryReasonCode || values.secondaryReasonCodes.includes(r.code)),
      ),
    [form?.reasonCodes, outcomeType, values.primaryReasonCode, values.secondaryReasonCodes],
  );
  const reasonName = (code: string) =>
    reasonCodeName(t, code, reasonCodes.find((r) => r.code === code)?.label ?? null);

  const draftMutation = useMutation({
    mutationFn: (): Promise<AiDraftResponse> =>
      apiRequest("POST", `/api/projects/${projectId}/outcome-ai-draft`, {
        outcomeType,
        language: i18n.language,
      }),
    onSuccess: (result) => {
      // Fill only fields that are empty or still the AI's own answer; a field
      // the person wrote or changed is never overwritten.
      const filled: AiDraftField[] = [];
      setValues((current) => {
        const next = { ...current };
        for (const [key, value] of Object.entries(result.values) as Array<[AiDraftField, unknown]>) {
          const blank = value === undefined || value === null || (Array.isArray(value) && value.length === 0);
          if (blank || (!aiFields.has(key) && !isEmpty(current, key))) continue;
          (next as Record<string, unknown>)[key] = value;
          filled.push(key);
        }
        return next;
      });
      setDraft(result);
      setAiFields((s) => new Set([...s, ...filled]));
      setDrafted((d) => Array.from(new Set([...d, ...filled])));
    },
    onError: (error: Error) => {
      const details = error instanceof ApiError ? (error.details as { errorCode?: string } | undefined) : undefined;
      const status = error instanceof ApiError ? error.status : undefined;
      const code =
        details?.errorCode === "ai_not_configured"
          ? "notConfigured"
          : status === 429
            ? "rateLimited"
            : "failed";
      showErrorToast(t("outcomes.form.ai.errorTitle"), t(`outcomes.form.ai.errors.${code}`));
    },
  });

  const clearAi = () => {
    setValues((v) => {
      const next = { ...v };
      for (const field of aiFields) {
        (next as Record<string, unknown>)[field] = (EMPTY as unknown as Record<string, unknown>)[field];
      }
      return next;
    });
    setDrafted((d) => d.filter((f) => !aiFields.has(f)));
    setAiFields(new Set());
    setDraft(null);
  };

  const invalidateOutcomes = () => {
    queryClient.invalidateQueries({ queryKey: ["project-outcome", projectId] });
    queryClient.invalidateQueries({ queryKey: ["project-outcome-request", projectId] });
    queryClient.invalidateQueries({ queryKey: ["project-outcome-form", projectId] });
    queryClient.invalidateQueries({ queryKey: ["project-outcomes"] });
    queryClient.invalidateQueries({ queryKey: ["outcome-statistics"] });
    queryClient.invalidateQueries({ queryKey: ["missing-outcomes"] });
  };

  const saveMutation = useMutation({
    mutationFn: (data: Record<string, unknown>) =>
      existingOutcome
        ? apiRequest("PATCH", `/api/project-outcomes/${existingOutcome.id}`, data)
        : apiRequest("POST", "/api/project-outcomes", data),
    onSuccess: () => {
      if (existingOutcome) {
        showSuccessToast(t("outcomes.dialog.updatedTitle"), t("outcomes.dialog.updatedDescription"));
      } else {
        showSuccessToast(t("outcomes.dialog.capturedTitle"), t("outcomes.dialog.capturedDescription"));
      }
      invalidateOutcomes();
      onOpenChange(false);
    },
    onError: () => {
      showErrorToast(
        t("outcomes.dialog.errorTitle"),
        t(existingOutcome ? "outcomes.dialog.updateFailed" : "outcomes.dialog.captureFailed"),
      );
    },
  });

  const handleSubmit = () => {
    if (!values.primaryReasonCode) {
      showErrorToast(t("outcomes.dialog.requiredTitle"), t("outcomes.dialog.reasonRequired"));
      return;
    }
    const competitorIds = Array.from(
      new Set([...values.competitorIds, ...(values.winningCompetitorId ? [values.winningCompetitorId] : [])]),
    );
    const data: Record<string, unknown> = {
      projectId,
      outcomeType,
      validationInfluence: values.validationInfluence,
      primaryReasonCode: values.primaryReasonCode,
      secondaryReasonCodes: values.secondaryReasonCodes.filter((c) => c !== values.primaryReasonCode),
      competitorIds,
      winningCompetitorId: isLost ? values.winningCompetitorId : null,
      linkedGapIds: isLost && values.linkedGapIds.length > 0 ? values.linkedGapIds : null,
      primaryGapId: isLost ? values.primaryGapId : null,
      linkedCriteriaIds: isLost ? values.linkedCriteriaIds : [],
      technicalFitScore: stepToScore(values.fitStep, 100),
      tccApproved: values.tccApproved,
      politicalAlignmentScore: stepToScore(values.alignmentStep, 100),
      painRating: stepToScore(values.painStep, 10),
      executiveSummary: values.executiveSummary.trim() || null,
    };
    if (draft && drafted.length > 0) {
      data.aiAssist = aiAssistSummary(drafted, aiFields, draft);
    }
    if (existingOutcome) delete data.projectId;
    saveMutation.mutate(data);
  };

  const snapshot = existingOutcome?.closeSnapshot ?? form?.snapshot ?? null;
  const competitors = form?.competitors ?? [];
  const gaps = form?.gaps ?? [];
  const criteria = form?.criteria ?? [];
  const failedCriteria = criteria.filter((c) => c.status && CRITERION_FAILED.has(c.status.toLowerCase()));
  const shownCriteria = showAllCriteria ? criteria : failedCriteria.length > 0 ? failedCriteria : criteria.slice(0, 12);

  // AI marks for a field: its tag, its "Why" line, or "nothing found".
  const ai = (field: AiDraftField) => {
    const suggestion = draft?.suggestions[field];
    return {
      tagged: aiFields.has(field),
      why: suggestion && aiFields.has(field) ? <WhyLine suggestion={suggestion} sources={draft.sources} /> : null,
      none: draft?.noEvidence.includes(field) && isEmpty(values, field) ? <NoEvidenceNote /> : null,
    };
  };

  const icon =
    outcomeType === "won" ? (
      <Trophy className="h-5 w-5 text-green-500 dark:text-green-400" />
    ) : outcomeType === "lost" ? (
      <KeyboardOff className="h-5 w-5 text-red-500 dark:text-red-400" />
    ) : (
      <CalendarX className="h-5 w-5 text-amber-500 dark:text-amber-400" />
    );

  const fitLabels = [1, 2, 3, 4, 5].map((n) => t(`outcomes.form.scores.fit.${n}`));
  const alignmentLabels = [1, 2, 3, 4, 5].map((n) => t(`outcomes.form.scores.alignment.${n}`));
  const painLabels = [1, 2, 3, 4, 5].map((n) => t(`outcomes.form.scores.pain.${n}`));

  const influence = ai("validationInfluence");
  const primary = ai("primaryReasonCode");
  const secondary = ai("secondaryReasonCodes");
  const comps = ai("competitorIds");
  const winner = ai("winningCompetitorId");
  const gapAi = ai("linkedGapIds");
  const critAi = ai("linkedCriteriaIds");
  const summary = ai("executiveSummary");
  const isPending = saveMutation.isPending;

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="max-h-[90vh] max-w-3xl overflow-y-auto">
        <DialogHeader>
          <DialogTitle className="flex items-center gap-2">
            {icon}
            {t(`outcomes.dialog.title.${outcomeType}`)}
          </DialogTitle>
          <DialogDescription>{t("outcomes.dialog.description", { project: projectName })}</DialogDescription>
        </DialogHeader>

        <div className="space-y-6 py-2">
          {form?.aiAvailable && (
            <div className="flex flex-wrap items-center gap-3 rounded-lg border border-violet-200 bg-violet-50 px-4 py-3 dark:border-violet-800 dark:bg-violet-950/30">
              <Sparkles className="h-5 w-5 shrink-0 text-violet-600 dark:text-violet-300" />
              <div className="min-w-0 flex-1 text-sm text-violet-900 dark:text-violet-100">
                <div className="font-medium">
                  {draft ? t("outcomes.form.ai.bannerDrafted", { count: aiFields.size }) : t("outcomes.form.ai.bannerTitle")}
                </div>
                <div className="text-xs text-violet-800/80 dark:text-violet-200/80">
                  {draft ? t("outcomes.form.ai.bannerDraftedHelp") : t("outcomes.form.ai.bannerHelp")}
                </div>
              </div>
              <div className="flex gap-2">
                {draft && aiFields.size > 0 && (
                  <Button type="button" variant="outline" size="sm" onClick={clearAi} className="flex items-center gap-1">
                    <Eraser className="h-4 w-4" />
                    {t("outcomes.form.ai.clear")}
                  </Button>
                )}
                <Button
                  type="button"
                  size="sm"
                  onClick={() => draftMutation.mutate()}
                  disabled={draftMutation.isPending}
                  className="flex items-center gap-1 bg-violet-600 text-white hover:bg-violet-700 dark:bg-violet-600 dark:hover:bg-violet-500"
                >
                  {draftMutation.isPending ? (
                    <Loader2 className="h-4 w-4 animate-spin" />
                  ) : draft ? (
                    <RotateCcw className="h-4 w-4" />
                  ) : (
                    <Sparkles className="h-4 w-4" />
                  )}
                  {draftMutation.isPending
                    ? t("outcomes.form.ai.drafting")
                    : draft
                      ? t("outcomes.form.ai.draftAgain")
                      : t("outcomes.form.ai.draft")}
                </Button>
              </div>
            </div>
          )}

          {snapshot && (
            <FormField label={t("outcomes.form.snapshot.title")} help={t("outcomes.form.snapshot.help")}>
              <OutcomeSnapshotStrip snapshot={snapshot} />
            </FormField>
          )}

          <FormField label={t("outcomes.form.influence.label")} aiTagged={influence.tagged}>
            <div className="flex flex-wrap gap-2">
              {VALIDATION_INFLUENCE.map((value) => (
                <ChoiceChip
                  key={value}
                  selected={values.validationInfluence === value}
                  onClick={() =>
                    setField("validationInfluence", values.validationInfluence === value ? null : value)
                  }
                >
                  {t(`outcomes.form.influence.${value}`)}
                </ChoiceChip>
              ))}
            </div>
            {influence.why}
            {influence.none}
          </FormField>

          <FormField label={t("outcomes.dialog.primaryReason")} aiTagged={primary.tagged}>
            <Select value={values.primaryReasonCode} onValueChange={(v) => setField("primaryReasonCode", v)}>
              <SelectTrigger>
                <SelectValue placeholder={t("outcomes.dialog.primaryReasonPlaceholder")} />
              </SelectTrigger>
              <SelectContent>
                {reasonCodes.map((r) => (
                  <SelectItem key={r.id} value={r.code}>
                    {reasonCodeName(t, r.code, r.label)}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
            {primary.why}
            {primary.none}
          </FormField>

          <FormField
            label={t("outcomes.form.secondary.label")}
            help={t("outcomes.form.secondary.help", { count: MAX_SECONDARY_REASONS })}
            aiTagged={secondary.tagged}
          >
            <div className="flex flex-wrap gap-2">
              {reasonCodes
                .filter((r) => r.code !== values.primaryReasonCode)
                .map((r) => {
                  const selected = values.secondaryReasonCodes.includes(r.code);
                  return (
                    <ChoiceChip
                      key={r.id}
                      selected={selected}
                      disabled={!selected && values.secondaryReasonCodes.length >= MAX_SECONDARY_REASONS}
                      onClick={() => setField("secondaryReasonCodes", toggle(values.secondaryReasonCodes, r.code))}
                    >
                      {reasonName(r.code)}
                    </ChoiceChip>
                  );
                })}
            </div>
            {secondary.why}
            {secondary.none}
          </FormField>

          <FormField
            label={t(isLost ? "outcomes.form.competitors.labelLost" : "outcomes.form.competitors.label")}
            help={competitors.length === 0 ? t("outcomes.form.competitors.none") : undefined}
            aiTagged={comps.tagged || winner.tagged}
          >
            {competitors.length > 0 && (
              <div className="flex flex-wrap gap-2">
                {competitors.map((c) => (
                  <ChoiceChip
                    key={c.id}
                    selected={values.competitorIds.includes(c.id) || values.winningCompetitorId === c.id}
                    onClick={() => {
                      const inDeal = values.competitorIds.includes(c.id) || values.winningCompetitorId === c.id;
                      setField("competitorIds", toggle(values.competitorIds, c.id));
                      if (inDeal && values.winningCompetitorId === c.id) setField("winningCompetitorId", null);
                    }}
                  >
                    {c.name}
                  </ChoiceChip>
                ))}
              </div>
            )}
            {isLost && competitors.length > 0 && (
              <div className="flex items-center gap-2 pt-1">
                <span className="text-xs text-muted-foreground">{t("outcomes.form.competitors.winner")}</span>
                <Select
                  value={values.winningCompetitorId ? String(values.winningCompetitorId) : "none"}
                  onValueChange={(v) => setField("winningCompetitorId", v === "none" ? null : Number(v))}
                >
                  <SelectTrigger className="h-8 w-56">
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="none">{t("outcomes.form.competitors.noWinner")}</SelectItem>
                    {competitors.map((c) => (
                      <SelectItem key={c.id} value={String(c.id)}>
                        {c.name}
                      </SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              </div>
            )}
            {/* One Why line: the winner's on a lost deal when the AI named one, else the deal's. */}
            {competitors.length > 0 && (winner.why ?? comps.why)}
            {competitors.length > 0 && !winner.why && comps.none}
          </FormField>

          {isLost && gaps.length > 0 && (
            <FormField label={t("outcomes.form.gaps.label")} help={t("outcomes.form.gaps.help")} aiTagged={gapAi.tagged}>
              <div className="flex flex-wrap gap-2">
                {gaps.map((g) => {
                  const selected = values.linkedGapIds.includes(g.id);
                  const isPrimary = values.primaryGapId === g.id;
                  return (
                    <span key={g.id} className="inline-flex items-center gap-1">
                      <ChoiceChip
                        selected={selected}
                        tone="danger"
                        onClick={() => {
                          setField("linkedGapIds", toggle(values.linkedGapIds, g.id));
                          if (selected && isPrimary) setField("primaryGapId", null);
                        }}
                      >
                        {g.gapName}
                      </ChoiceChip>
                      {selected && (
                        <button
                          type="button"
                          aria-pressed={isPrimary}
                          title={t("outcomes.form.gaps.markPrimary")}
                          aria-label={t("outcomes.form.gaps.markPrimary")}
                          onClick={() => setField("primaryGapId", isPrimary ? null : g.id)}
                          className="rounded p-0.5 text-muted-foreground hover:text-amber-500 dark:hover:text-amber-400"
                        >
                          <Star
                            className={
                              isPrimary ? "h-4 w-4 fill-amber-400 text-amber-500 dark:fill-amber-400 dark:text-amber-400" : "h-4 w-4"
                            }
                          />
                        </button>
                      )}
                    </span>
                  );
                })}
              </div>
              {gapAi.why}
              {gapAi.none}
            </FormField>
          )}

          {isLost && criteria.length > 0 && (
            <FormField label={t("outcomes.form.criteria.label")} help={t("outcomes.form.criteria.help")} aiTagged={critAi.tagged}>
              <div className="flex flex-wrap gap-2">
                {shownCriteria.map((c) => (
                  <ChoiceChip
                    key={c.id}
                    tone="danger"
                    selected={values.linkedCriteriaIds.includes(c.id)}
                    onClick={() => setField("linkedCriteriaIds", toggle(values.linkedCriteriaIds, c.id))}
                  >
                    {c.criterion.length > 60 ? `${c.criterion.slice(0, 57)}…` : c.criterion}
                  </ChoiceChip>
                ))}
              </div>
              {shownCriteria.length < criteria.length && (
                <button
                  type="button"
                  onClick={() => setShowAllCriteria(true)}
                  className="text-xs font-medium text-primary hover:underline"
                >
                  {t("outcomes.form.criteria.showAll", { count: criteria.length })}
                </button>
              )}
              {critAi.why}
              {critAi.none}
            </FormField>
          )}

          <div className="grid gap-5 sm:grid-cols-2">
            <ScoreSteps
              label={t("outcomes.dialog.technicalFit")}
              help={t("outcomes.dialog.technicalFitHelp")}
              value={values.fitStep}
              stepLabels={fitLabels}
              onChange={(v) => setField("fitStep", v)}
            />
            <ScoreSteps
              label={t("outcomes.dialog.politicalAlignment")}
              help={t("outcomes.dialog.politicalAlignmentHelp")}
              value={values.alignmentStep}
              stepLabels={alignmentLabels}
              onChange={(v) => setField("alignmentStep", v)}
            />
            <ScoreSteps
              label={t("outcomes.dialog.pain.label")}
              help={t("outcomes.dialog.pain.help")}
              value={values.painStep}
              stepLabels={painLabels}
              onChange={(v) => setField("painStep", v)}
            />
            <div className="space-y-1.5">
              <span className="text-sm font-medium">{t("outcomes.dialog.tcc")}</span>
              <div className="flex items-center gap-3 pt-1.5">
                <Checkbox
                  id="tcc-approved"
                  checked={values.tccApproved}
                  onCheckedChange={(checked) => setField("tccApproved", checked === true)}
                />
                <label htmlFor="tcc-approved" className="cursor-pointer text-sm font-medium leading-none">
                  {t("outcomes.dialog.tccYes")}
                </label>
              </div>
              <p className="text-xs text-muted-foreground">{t("outcomes.dialog.tccHelp")}</p>
            </div>
          </div>
          <p className="-mt-3 text-xs text-muted-foreground">{t("outcomes.form.scores.scoreHelp")}</p>

          <FormField label={t("outcomes.dialog.executiveSummary")} aiTagged={summary.tagged}>
            <Textarea
              value={values.executiveSummary}
              onChange={(e) => setField("executiveSummary", e.target.value)}
              placeholder={t("outcomes.dialog.executiveSummaryPlaceholder")}
              className="h-24 resize-none"
            />
            {summary.why}
            {summary.none}
          </FormField>
        </div>

        <DialogFooter>
          <Button
            variant="outline"
            onClick={() => onOpenChange(false)}
            disabled={isPending}
            className="flex items-center gap-2"
          >
            <X className="h-4 w-4" />
            {t("outcomes.dialog.cancel")}
          </Button>
          <Button
            onClick={handleSubmit}
            disabled={isPending || !values.primaryReasonCode}
            className="flex items-center gap-2"
          >
            <BookCheck className="h-4 w-4" />
            {isPending
              ? t("outcomes.dialog.saving")
              : existingOutcome
                ? t("outcomes.dialog.update")
                : t("outcomes.dialog.capture")}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
