// Building blocks of the outcome form: the close snapshot strip, 1-5 score
// buttons, choice chips and the AI suggestion marks.
import type { ReactNode } from "react";
import { useTranslation } from "react-i18next";
import { Sparkles, FileText, MessageSquare, ListChecks, AlertTriangle, Swords, Briefcase, SearchX } from "lucide-react";
import { cn } from "@/lib/utils";
import type { OutcomeSnapshot, AiDraftSource, AiDraftSuggestion } from "@shared/outcome-form";

function SnapshotCard({ label, value, sub }: { label: string; value: string; sub?: string }) {
  return (
    <div className="rounded-md border border-border bg-muted/40 px-3 py-2 dark:bg-muted/20">
      <div className="text-[11px] font-medium text-muted-foreground">{label}</div>
      <div className="text-sm font-semibold text-foreground">{value}</div>
      {sub && <div className="text-[11px] text-muted-foreground">{sub}</div>}
    </div>
  );
}

/** What the project looked like at close, filled in by the app. */
export function OutcomeSnapshotStrip({ snapshot }: { snapshot: OutcomeSnapshot }) {
  const { t, i18n } = useTranslation();
  const dash = t("outcomes.form.snapshot.none");
  const money =
    snapshot.dealAmount !== null && snapshot.dealAmount > 0
      ? new Intl.NumberFormat(i18n.language, { style: "currency", currency: "USD", maximumFractionDigits: 0 }).format(
          snapshot.dealAmount,
        )
      : dash;
  const scored = snapshot.criteria.total - snapshot.criteria.excluded;
  return (
    <div className="grid grid-cols-2 gap-2 sm:grid-cols-3">
      <SnapshotCard
        label={t("outcomes.form.snapshot.criteria")}
        value={scored > 0 ? t("outcomes.form.snapshot.ofTotal", { done: snapshot.criteria.met, total: scored }) : dash}
        sub={snapshot.criteria.failed > 0 ? t("outcomes.form.snapshot.failed", { count: snapshot.criteria.failed }) : undefined}
      />
      <SnapshotCard
        label={t("outcomes.form.snapshot.gaps")}
        value={String(snapshot.gaps.open)}
        sub={snapshot.gaps.critical > 0 ? t("outcomes.form.snapshot.critical", { count: snapshot.gaps.critical }) : undefined}
      />
      <SnapshotCard
        label={t("outcomes.form.snapshot.mapTasks")}
        value={
          snapshot.mapTasks.total > 0
            ? t("outcomes.form.snapshot.ofTotal", { done: snapshot.mapTasks.completed, total: snapshot.mapTasks.total })
            : dash
        }
      />
      <SnapshotCard
        label={t("outcomes.form.snapshot.days")}
        value={snapshot.daysInValidation !== null ? String(snapshot.daysInValidation) : dash}
        sub={snapshot.plannedDays !== null ? t("outcomes.form.snapshot.planned", { count: snapshot.plannedDays }) : undefined}
      />
      <SnapshotCard label={t("outcomes.form.snapshot.dealAmount")} value={money} />
      <SnapshotCard label={t("outcomes.form.snapshot.salesStage")} value={snapshot.salesStage || dash} />
    </div>
  );
}

/** A 1-5 score. Starts empty; clicking the chosen step again clears it. */
export function ScoreSteps({
  label,
  help,
  value,
  stepLabels,
  onChange,
}: {
  label: string;
  help: string;
  value: number | null;
  stepLabels: string[];
  onChange: (value: number | null) => void;
}) {
  return (
    <div className="space-y-1.5">
      <div className="flex items-baseline justify-between gap-2">
        <span className="text-sm font-medium">{label}</span>
        {value !== null && <span className="text-xs text-muted-foreground">{stepLabels[value - 1]}</span>}
      </div>
      <div className="flex gap-1" role="radiogroup" aria-label={label}>
        {[1, 2, 3, 4, 5].map((step) => (
          <button
            key={step}
            type="button"
            role="radio"
            aria-checked={value === step}
            title={stepLabels[step - 1]}
            onClick={() => onChange(value === step ? null : step)}
            className={cn(
              "h-8 flex-1 rounded-md border text-sm font-medium transition-colors",
              value !== null && step <= value
                ? "border-primary bg-primary text-primary-foreground"
                : "border-border bg-background text-muted-foreground hover:bg-muted dark:hover:bg-muted/60",
            )}
          >
            {step}
          </button>
        ))}
      </div>
      <p className="text-xs text-muted-foreground">{help}</p>
    </div>
  );
}

/** A choice chip for reasons, competitors, gaps and criteria. */
export function ChoiceChip({
  selected,
  onClick,
  children,
  tone = "default",
  disabled,
}: {
  selected: boolean;
  onClick: () => void;
  children: ReactNode;
  tone?: "default" | "danger";
  disabled?: boolean;
}) {
  return (
    <button
      type="button"
      aria-pressed={selected}
      disabled={disabled}
      onClick={onClick}
      className={cn(
        "inline-flex items-center gap-1 rounded-full border px-3 py-1 text-xs font-medium transition-colors disabled:cursor-not-allowed disabled:opacity-50",
        selected && tone === "default" && "border-primary bg-primary/10 text-primary dark:bg-primary/20",
        selected && tone === "danger" && "border-red-500 bg-red-50 text-red-700 dark:border-red-400 dark:bg-red-950/40 dark:text-red-300",
        !selected && "border-border bg-background text-foreground hover:bg-muted dark:hover:bg-muted/60",
      )}
    >
      {children}
    </button>
  );
}

/** Marks a field the AI filled in and the person hasn't changed. */
export function AiTag() {
  const { t } = useTranslation();
  return (
    <span className="inline-flex items-center gap-1 rounded-full bg-violet-100 px-2 py-0.5 text-[10px] font-semibold uppercase tracking-wide text-violet-700 dark:bg-violet-950/50 dark:text-violet-300">
      <Sparkles className="h-3 w-3" />
      {t("outcomes.form.ai.tag")}
    </span>
  );
}

const SOURCE_ICONS: Record<AiDraftSource["kind"], typeof FileText> = {
  project_note: FileText,
  engineer_note: FileText,
  management_note: FileText,
  message: MessageSquare,
  criterion: ListChecks,
  gap: AlertTriangle,
  competitor: Swords,
  crm: Briefcase,
};

/** "Why:" under an AI-filled field, with the records it read. */
export function WhyLine({ suggestion, sources }: { suggestion: AiDraftSuggestion; sources: AiDraftSource[] }) {
  const { t, i18n } = useTranslation();
  // Project notes and the CRM stage carry a key as their label; people and records carry a name.
  const sourceName = (s: AiDraftSource) => {
    if (s.kind === "message") return s.label || t("outcomes.form.ai.sources.message");
    if (s.kind === "criterion" || s.kind === "gap" || s.kind === "competitor") return s.label;
    return t(`outcomes.form.ai.sources.${s.label}`, { defaultValue: s.label });
  };
  const used = suggestion.sourceIds
    .map((id) => sources.find((s) => s.id === id))
    .filter((s): s is AiDraftSource => Boolean(s));
  return (
    <div className="rounded-md border-l-2 border-violet-400 bg-violet-50 px-3 py-2 text-xs text-violet-900 dark:border-violet-500 dark:bg-violet-950/30 dark:text-violet-200">
      <span className="font-semibold">{t("outcomes.form.ai.why")}</span> {suggestion.why}
      {used.length > 0 && (
        <div className="mt-1 flex flex-wrap gap-1">
          {used.map((s) => {
            const Icon = SOURCE_ICONS[s.kind];
            return (
              <span
                key={s.id}
                className="inline-flex items-center gap-1 rounded bg-white/70 px-1.5 py-0.5 text-[11px] text-violet-800 dark:bg-violet-900/40 dark:text-violet-200"
              >
                <Icon className="h-3 w-3" />
                {sourceName(s)}
                {s.date && ` · ${new Date(s.date).toLocaleDateString(i18n.language)}`}
              </span>
            );
          })}
        </div>
      )}
    </div>
  );
}

/** The AI looked and found nothing to go on for this field. */
export function NoEvidenceNote() {
  const { t } = useTranslation();
  return (
    <p className="flex items-center gap-1 text-xs text-muted-foreground">
      <SearchX className="h-3 w-3" />
      {t("outcomes.form.ai.noEvidence")}
    </p>
  );
}

/** A labeled section of the form, with an optional AI tag. */
export function FormField({
  label,
  help,
  aiTagged,
  children,
}: {
  label: string;
  help?: string;
  aiTagged?: boolean;
  children: ReactNode;
}) {
  return (
    <div className="space-y-2">
      <div className="flex items-center gap-2">
        <span className="text-sm font-medium">{label}</span>
        {aiTagged && <AiTag />}
      </div>
      {help && <p className="-mt-1 text-xs text-muted-foreground">{help}</p>}
      {children}
    </div>
  );
}
