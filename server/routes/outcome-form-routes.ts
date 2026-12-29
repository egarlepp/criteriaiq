// Outcome form v2 routes (docs/features/outcome-intelligence-system.md):
//
//   GET    /api/projects/:id/outcome-form        project access
//   POST   /api/projects/:id/outcome-ai-draft    project edit access, rate limited
//   GET    /api/outcome-reason-codes             signed in, internal
//   POST   /api/outcome-reason-codes             Admin
//   PATCH  /api/outcome-reason-codes/:id         Admin
//
// Like the outcome routes, outside users (Customer, Guest, Partner) never
// reach these: the AI draft reads deal notes and internal messages.
import type { Express, Request } from "express";
import { rateLimit } from "express-rate-limit";
import { z } from "zod";
import { storage } from "../storage";
import { isAuthenticated } from "../auth/simpleAuth";
import { requireInternalUser } from "../lib/internal-access";
import { requireAdmin } from "../lib/section-permissions";
import { hasProjectAccess, hasProjectEditAccess } from "../lib/project-access";
import { createOutcomeReasonCodeSchema, updateOutcomeReasonCodeSchema, OutcomeTypeEnum } from "@shared/schema";
import { aiService } from "../ai/ai-service";
import { AiDraftUnavailableError, draftOutcomeWithAi, snapshotForOutcome } from "../services/outcome-form";

type SessionUser = { id: string; role?: string | null; email?: string | null };

function sessionUser(req: Request): SessionUser {
  return (req as unknown as { session: { user: SessionUser } }).session.user;
}

function parseId(value: unknown): number | null {
  const id = typeof value === "string" ? Number(value) : NaN;
  return Number.isInteger(id) && id > 0 ? id : null;
}

const draftBodySchema = z.object({
  outcomeType: OutcomeTypeEnum,
  // A BCP 47 tag such as "de-DE"; only letters, digits and hyphens.
  language: z.string().regex(/^[A-Za-z]{2,3}(-[A-Za-z0-9]{2,8})*$/).max(20).default("en-US"),
});

// Each draft is one paid AI call; a person needs a handful at most.
const draftLimiter = rateLimit({
  windowMs: 10 * 60 * 1000,
  limit: 20,
  standardHeaders: true,
  legacyHeaders: false,
  keyGenerator: (req) => `outcome-ai-draft:${sessionUser(req)?.id ?? "anonymous"}`,
  message: { message: "Too many AI drafts. Try again in a few minutes.", errorCode: "ai_draft_rate_limited" },
});

export function registerOutcomeFormRoutes(app: Express) {
  app.get("/api/projects/:id/outcome-form", isAuthenticated, requireInternalUser, async (req, res) => {
    try {
      const projectId = parseId(req.params.id);
      if (!projectId) return res.status(400).json({ message: "Invalid project ID" });
      const user = sessionUser(req);
      if (!(await hasProjectAccess(user.id, user.role, user.email, projectId))) {
        return res.status(403).json({ message: "You do not have access to this project" });
      }
      const [snapshot, options, reasonCodes, aiAvailable] = await Promise.all([
        snapshotForOutcome(projectId),
        storage.getOutcomeFormOptions(projectId),
        storage.listOutcomeReasonCodes(),
        aiService.isConfigured().catch(() => false),
      ]);
      res.json({ snapshot, ...options, reasonCodes, aiAvailable });
    } catch (error) {
      console.error("Error fetching outcome form data:", error);
      res.status(500).json({ message: "Failed to fetch outcome form data" });
    }
  });

  app.post(
    "/api/projects/:id/outcome-ai-draft",
    isAuthenticated,
    requireInternalUser,
    draftLimiter,
    async (req, res) => {
      try {
        const projectId = parseId(req.params.id);
        if (!projectId) return res.status(400).json({ message: "Invalid project ID" });
        const parsed = draftBodySchema.safeParse(req.body ?? {});
        if (!parsed.success) return res.status(400).json({ message: "Invalid request", errors: parsed.error.issues });
        const user = sessionUser(req);
        if (!(await hasProjectEditAccess(user.id, user.role, user.email, projectId))) {
          return res.status(403).json({ message: "You do not have permission to edit this project" });
        }
        const draft = await draftOutcomeWithAi(projectId, parsed.data.outcomeType, parsed.data.language);
        if (!draft) return res.status(404).json({ message: "Project not found" });
        res.json(draft);
      } catch (error) {
        if (error instanceof AiDraftUnavailableError) {
          return res.status(409).json({ message: error.message, errorCode: "ai_not_configured" });
        }
        console.error("Error drafting outcome with AI:", error);
        res.status(502).json({ message: "The AI draft failed", errorCode: "ai_draft_failed" });
      }
    },
  );

  app.get("/api/outcome-reason-codes", isAuthenticated, requireInternalUser, async (_req, res) => {
    try {
      res.json(await storage.listOutcomeReasonCodes());
    } catch (error) {
      console.error("Error fetching outcome reason codes:", error);
      res.status(500).json({ message: "Failed to fetch reason codes" });
    }
  });

  app.post("/api/outcome-reason-codes", isAuthenticated, requireAdmin, async (req, res) => {
    try {
      const parsed = createOutcomeReasonCodeSchema.safeParse(req.body);
      if (!parsed.success) return res.status(400).json({ message: "Invalid reason code", errors: parsed.error.issues });
      await storage.ensureDefaultOutcomeReasonCodes();
      const row = await storage.createOutcomeReasonCode(parsed.data.outcomeType, parsed.data.label);
      if (!row) return res.status(409).json({ message: "That reason already exists", errorCode: "reason_code_exists" });
      res.status(201).json(row);
    } catch (error) {
      console.error("Error creating outcome reason code:", error);
      res.status(500).json({ message: "Failed to create reason code" });
    }
  });

  app.patch("/api/outcome-reason-codes/:id", isAuthenticated, requireAdmin, async (req, res) => {
    try {
      const id = parseId(req.params.id);
      if (!id) return res.status(400).json({ message: "Invalid reason code ID" });
      const parsed = updateOutcomeReasonCodeSchema.safeParse(req.body);
      if (!parsed.success) return res.status(400).json({ message: "Invalid reason code", errors: parsed.error.issues });
      const existing = await storage.getOutcomeReasonCode(id);
      if (!existing) return res.status(404).json({ message: "Reason code not found" });
      // A built-in code's name is translated by the app; only codes an admin added are renamed.
      if (parsed.data.label !== undefined && existing.label === null) {
        return res.status(400).json({ message: "Built-in reasons can't be renamed", errorCode: "reason_code_builtin" });
      }
      res.json(await storage.updateOutcomeReasonCode(id, parsed.data));
    } catch (error) {
      console.error("Error updating outcome reason code:", error);
      res.status(500).json({ message: "Failed to update reason code" });
    }
  });
}
