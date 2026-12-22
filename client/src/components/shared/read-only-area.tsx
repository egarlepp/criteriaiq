import { useLayoutEffect, useRef, type MouseEvent, type ReactNode } from "react";
import { useTranslation } from "react-i18next";
import { Eye } from "lucide-react";
import { useAuth } from "@/hooks/useAuth";

const CONTROLS = [
  "button",
  "input",
  "select",
  "textarea",
  "[contenteditable='true']",
  "[role='switch']",
  "[role='checkbox']",
  "[role='combobox']",
  // A dialog trigger can be a plain element around its button. With only the
  // button inert, the click would land on that element and open the dialog.
  "[aria-haspopup='dialog']",
].join(",");

/**
 * Controls that only change what is on screen stay live: tabs, expanders
 * (a combobox also has aria-expanded, but it holds a value), table headers
 * and anything inside `data-view-control` (filters, paging).
 */
const VIEW_CONTROLS = [
  "[role='tab']",
  "[aria-expanded]:not([aria-haspopup]):not([role='combobox'])",
  "th *",
  "[data-view-control]",
  "[data-view-control] *",
].join(",");

/** Marks every control in `root` that changes something as inert. */
export function lockControls(root: ParentNode): void {
  for (const el of root.querySelectorAll<HTMLElement>(CONTROLS)) {
    const locked = !el.matches(VIEW_CONTROLS);
    if (el.hasAttribute("inert") !== locked) el.toggleAttribute("inert", locked);
  }
}

/**
 * Shows a settings page without letting the viewer change it: every control
 * is grayed out and can't be clicked or focused, apart from the view
 * controls above, and a note says why. It works on the rendered page rather
 * than through a prop on each control, so a new control on a wrapped page is
 * covered without anyone remembering to. It is only the look: the API
 * refuses the change too (server/lib/demo-login-guard.ts).
 */
export function ReadOnlyArea({ children }: { children: ReactNode }) {
  const { t } = useTranslation();
  const rootRef = useRef<HTMLDivElement>(null);

  useLayoutEffect(() => {
    const root = rootRef.current;
    if (!root) return;
    lockControls(root);
    const observer = new MutationObserver(() => lockControls(root));
    observer.observe(root, { childList: true, subtree: true, attributeFilter: ["role", "aria-haspopup", "data-view-control"] });
    return () => observer.disconnect();
  }, []);

  // A label still activates its control when the control itself is inert.
  const keepLabelsQuiet = (event: MouseEvent<HTMLDivElement>) => {
    const label = event.target instanceof Element ? event.target.closest("label") : null;
    if (label?.control?.closest("[inert]")) event.preventDefault();
  };

  return (
    <div className="space-y-4">
      <div
        role="note"
        className="flex items-start gap-2 rounded-md border border-blue-200 bg-blue-50 px-3 py-2 text-sm text-blue-800 dark:border-blue-800 dark:bg-blue-950/40 dark:text-blue-200"
        data-testid="read-only-note"
      >
        <Eye className="mt-0.5 h-4 w-4 shrink-0" />
        <span>{t("admin.demoReadOnly.note")}</span>
      </div>
      <div
        ref={rootRef}
        onClickCapture={keepLabelsQuiet}
        onDragStartCapture={(event) => event.preventDefault()}
        className="[&_[inert]]:cursor-not-allowed [&_[inert]:not(:disabled)]:opacity-40 [&_[inert]_[inert]:not(:disabled)]:opacity-100 [&_[inert]]:grayscale"
        data-testid="read-only-area"
      >
        {children}
      </div>
    </div>
  );
}

/** ReadOnlyArea for a demo login; everyone else gets the page as it is. */
export function DemoLoginReadOnly({ readOnly = true, children }: { readOnly?: boolean; children: ReactNode }) {
  const { user } = useAuth();
  return user?.demoLogin && readOnly ? <ReadOnlyArea>{children}</ReadOnlyArea> : <>{children}</>;
}
