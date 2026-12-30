// Layout of the built-in Home and Support dashboards
// (client/src/components/dashboard/dashboard-renderer.tsx).
//
//   GET /api/dashboard-layout    signed in; ?page=<key>&role=<role> → that page's layout
//
// Read-only on purpose: the layouts are shared by every user and seeded on
// boot from server/lib/default-protected-dashboards.ts, so changing one is a
// code change.
import type { Express } from "express";
import { db } from "../db";
import { dashboardLayouts } from "@shared/schema";
import { eq, and } from "drizzle-orm";
import { isAuthenticated } from "../auth/simpleAuth";

export function registerDashboardRoutes(app: Express) {
  app.get("/api/dashboard-layout", isAuthenticated, async (req, res) => {
    try {
      const { page, role } = req.query;
      const targetPage = page?.toString() || "overview";
      const userRole = role?.toString() || req.user?.role || "All";

      const [roleSpecificLayout] = await db.select().from(dashboardLayouts).where(and(eq(dashboardLayouts.pageKey, targetPage), eq(dashboardLayouts.role, userRole))).limit(1);
      if (roleSpecificLayout) return res.json({ activeLayoutId: roleSpecificLayout.id, config: roleSpecificLayout.layoutConfig, isProtected: !!roleSpecificLayout.isProtected, name: roleSpecificLayout.name });

      const [defaultLayout] = await db.select().from(dashboardLayouts).where(and(eq(dashboardLayouts.pageKey, targetPage), eq(dashboardLayouts.role, "All"))).limit(1);
      if (defaultLayout) return res.json({ activeLayoutId: defaultLayout.id, config: defaultLayout.layoutConfig, isProtected: !!defaultLayout.isProtected, name: defaultLayout.name });

      return res.json({ config: null });
    } catch (error) {
      console.error("Error fetching dashboard layout:", error);
      res.status(500).json({ message: "Failed to fetch layout" });
    }
  });
}
