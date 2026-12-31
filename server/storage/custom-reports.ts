// Custom Reports + User Report Favorites — mixin for DatabaseStorage
// (Phase 7 #21).
//
// Two related concerns under one mixin:
//
//   Custom Reports operations    (list, run and delete saved reports)
//   User report favorites        (per-user star/favorite toggle on
//                                 reports — separate junction table)
//
// Demo isolation gating is on the list and query paths, so demo sessions
// can't see production-tenant data.
import { db } from "../db";
import { eq, and, desc, type SQL } from "drizzle-orm";
import { applyDemoFilter } from "../lib/demo-storage";
import { projectCustomerJoin } from "./_project-customer";
import {
  buildAvailableReportFields,
  buildAvailableReportFieldsWithExamples,
  buildReportFilterConditions,
  formatFilterSkipWarning,
  getDynamicJoinRegistrations,
  projectReportRow,
} from "../lib/report-fields";
import {
  users,
  projects,
  customers,
  customReports,
  userReportFavorites,
} from "@shared/schema";
import type { CustomReport } from "@shared/schema";

// Single legacy virtual field — left in place for reports that still
// reference the pre-relations `primaryEngineer` joined-name shorthand.
// Anything new should be registered in server/lib/report-fields.ts.
const legacyVirtualReportFields: Record<string, (row: Record<string, any>) => unknown> = {
  primaryEngineer: (row) => {
    const user = row?.users;
    if (!user) return null;
    const first = user.firstName || "";
    const last = user.lastName || "";
    const joined = `${first} ${last}`.trim();
    return joined.length > 0 ? joined : null;
  },
};

export class CustomReportsStorageMixin {
  // Custom Reports operations
  async getCustomReports(userId: string): Promise<CustomReport[]> {
    // Task #723 — demo isolation
    return await db.select().from(customReports)
      .where(and(eq(customReports.createdBy, userId), applyDemoFilter(customReports)))
      .orderBy(desc(customReports.createdAt));
  }

  // User report favorites methods
  async getUserReportFavorites(userId: string) {
    return await db.select().from(userReportFavorites)
      .where(eq(userReportFavorites.userId, userId));
  }

  async addReportToFavorites(userId: string, reportId: string | null, reportType: 'system' | 'custom', systemReportId?: string) {
    try {
      return await db.insert(userReportFavorites).values({
        userId,
        // reportId is .notNull() in the schema but live data permits NULL for
        // system reports (which use systemReportId instead).
        reportId: (reportType === 'custom' ? reportId : null) as string,
        reportType,
        systemReportId: reportType === 'system' ? systemReportId : null,
      });
    } catch (error) {
      // If it's already favorited, ignore the error
      if ((error as { code?: string }).code === '23505') { // Unique constraint violation
        return null;
      }
      throw error;
    }
  }

  async removeReportFromFavorites(userId: string, reportId: string | null, reportType: 'system' | 'custom', systemReportId?: string) {
    const whereConditions = [eq(userReportFavorites.userId, userId), eq(userReportFavorites.reportType, reportType)];
    
    if (reportType === 'custom') {
      if (!reportId) return;
      whereConditions.push(eq(userReportFavorites.reportId, reportId));
    } else if (systemReportId !== undefined) {
      whereConditions.push(eq(userReportFavorites.systemReportId, systemReportId));
    }

    return await db.delete(userReportFavorites)
      .where(and(...whereConditions));
  }

  async deleteCustomReport(reportId: string, userId: string): Promise<void> {
    await db
      .delete(customReports)
      .where(and(eq(customReports.id, reportId), eq(customReports.createdBy, userId)));
  }

  async executeCustomReport(reportId: string, userId: string): Promise<any> {
    // Get the report configuration - allow any user to execute any report for now
    const [report] = await db.select().from(customReports)
      .where(eq(customReports.id, reportId));

    if (!report) {
      throw new Error('Report not found');
    }

    const filteredResults = await this.runReportQuery(
      Array.isArray(report.selectedFields) ? (report.selectedFields as string[]) : [],
      report.filters,
      { limit: 100, context: `executeCustomReport: report ${reportId}` },
    );

    return {
      data: filteredResults,
      metadata: {
        reportName: report.name,
        executedAt: new Date(),
        recordCount: filteredResults.length,
        outputType: 'table'
      }
    };
  }

  /**
   * Run a report definition (selected fields + saved filters) against
   * projects and return one row per result keyed by field name. Shared by
   * Run Report and scheduled report delivery. Only projects in the current
   * request's mode are read (demo projects in Demo Mode, real ones
   * otherwise; background jobs are never in demo). `extraConditions` lets
   * the caller narrow further, e.g. a scheduled report's date window.
   */
  async runReportQuery(
    selectedFields: string[],
    filters: unknown,
    options: { limit: number; context: string; extraConditions?: SQL[] },
  ): Promise<Array<Record<string, unknown>>> {
    if (selectedFields.length === 0) {
      throw new Error('No fields selected for this report');
    }

    // Pull projects with their joined users (for legacy primaryEngineer
    // virtual field) and customers (for the Customers source fields).
    //
    // The `: any` widening on `query` is intentional: in `.$dynamic()`
    // mode `.leftJoin()` keeps narrowing its return type as joins are
    // added, which TypeScript can't reconcile inside the conditional
    // loop below. The result is consumed downstream as
    // `Record<string, any>` rows by `projectReportRow` anyway, so the
    // loss of structural typing in this builder expression is safe.
    let query: any = db.select().from(projects)
      .leftJoin(users, eq(projects.primaryEngineerId, users.id))
      .leftJoin(customers, projectCustomerJoin).$dynamic();

    // Dynamically inject leftJoins for any additional source the report
    // references via selectedFields or filters (e.g. Validation Criteria).
    // Sources without a `joinFromProjects` declaration (Projects itself,
    // plus the hardcoded users + customers joins above) are skipped.
    // One-to-many sources cause row-per-child fan-out — documented in the
    // UI on each affected field group.
    const dynamicJoins = getDynamicJoinRegistrations(
      selectedFields,
      Array.isArray(filters) ? (filters as { field?: string }[]) : [],
    );
    for (const reg of dynamicJoins) {
      if (reg.joinFromProjects) {
        query = query.leftJoin(reg.table as any, reg.joinFromProjects.on);
      }
    }

    // Apply the saved filters with the registry-driven helper, so a saved
    // "EMEA only" report runs as "EMEA only". The helper accepts `unknown` and
    // validates each entry, so the JSONB column can be passed through as-is.
    const warnedExecutorSkips = new Set<string>();
    const whereConditions = buildReportFilterConditions(filters, {
      onSkip: (filter, reason) => {
        const key = `${filter.field}|${filter.operator}|${reason}`;
        if (warnedExecutorSkips.has(key)) return;
        warnedExecutorSkips.add(key);
        console.warn(formatFilterSkipWarning(options.context, filter, reason));
      },
      onError: (_filter, error) => {
        console.warn('Filter application error:', error);
      },
    });
    query = query.where(and(applyDemoFilter(projects), ...whereConditions, ...(options.extraConditions ?? [])));

    const allResults = (await query.limit(options.limit)) as Array<Record<string, any>>;

    // Dedup unknown-field warnings: a stale report could otherwise log the
    // same field name once per row.
    const warnedUnknownFields = new Set<string>();
    return allResults.map((row: Record<string, any>) =>
      projectReportRow(row, selectedFields, {
        onUnknownField: (field) => {
          if (warnedUnknownFields.has(field)) return;
          warnedUnknownFields.add(field);
          console.warn(
            `[reports] ${options.context} requested unknown field "${field}" - emitting null. Update server/lib/report-fields.ts to register it.`,
          );
        },
        virtualFields: legacyVirtualReportFields,
      }),
    );
  }

  async getAvailableReportFields(): Promise<any> {
    try {
      return await buildAvailableReportFieldsWithExamples(db);
    } catch (error) {
      console.warn(
        "Falling back to report fields without example values:",
        error instanceof Error ? error.message : error,
      );
      return buildAvailableReportFields();
    }
  }
}
