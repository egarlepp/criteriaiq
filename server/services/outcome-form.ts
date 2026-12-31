// Outcome form v2 services: the project snapshot taken at close and the AI
// draft of an outcome's "why" fields. See
// docs/features/outcome-intelligence-system.md.
import { storage } from "../storage";
import { aiService } from "../ai/ai-service";
import type { OutcomeSnapshot, AiDraftResponse } from "@shared/outcome-form";
import { buildOutcomeSnapshot } from "../lib/outcome-snapshot";
import { buildDraftPrompt, parseDraft, type DraftOutcomeType } from "../lib/outcome-ai-draft";

/** The project as it is now, as a close snapshot. Null when the project is gone. */
export async function takeOutcomeSnapshot(projectId: string, now = new Date()): Promise<OutcomeSnapshot | null> {
  const input = await storage.getOutcomeSnapshotInput(projectId);
  return input ? buildOutcomeSnapshot(input, now) : null;
}

/**
 * The snapshot to show and save for a project: the one taken when its close
 * was detected, else one taken now (a project recorded before it closed, or
 * closed before snapshots existed).
 */
export async function snapshotForOutcome(projectId: string): Promise<OutcomeSnapshot | null> {
  const request = await storage.getOutcomeRequest(projectId);
  return request?.snapshot ?? (await takeOutcomeSnapshot(projectId));
}

export class AiDraftUnavailableError extends Error {
  constructor() {
    super("No AI provider is configured");
  }
}

/** Reason codes offered for the type, as { code, label } with built-ins in English. */
async function activeReasonCodes(outcomeType: DraftOutcomeType): Promise<Array<{ code: string; label: string }>> {
  const rows = await storage.listOutcomeReasonCodes(outcomeType);
  return rows.filter((r) => r.isActive).map((r) => ({ code: r.code, label: r.label ?? r.code }));
}

/**
 * Drafts the outcome's "why" fields from the project's notes, messages,
 * criteria, gaps and competitors. One AI call; nothing is stored.
 */
export async function draftOutcomeWithAi(
  projectId: string,
  outcomeType: DraftOutcomeType,
  language: string,
): Promise<AiDraftResponse | null> {
  if (!(await aiService.isConfigured())) throw new AiDraftUnavailableError();
  const material = await storage.getOutcomeAiMaterial(projectId);
  if (!material) return null;
  const ctx = { outcomeType, language, reasonCodes: await activeReasonCodes(outcomeType), material };
  const prompt = buildDraftPrompt(ctx);
  const reply = await aiService.chat(
    [
      { role: "system", content: prompt.system },
      { role: "user", content: prompt.user },
    ],
    { temperature: 0.2, maxTokens: 2000 },
  );
  return parseDraft(reply.content, ctx, prompt.sources, { model: reply.model, provider: reply.provider });
}
