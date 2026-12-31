import {
  pgTable,
  text,
  uuid,
  varchar,
  timestamp,
  jsonb,
  index,
  boolean,
  decimal,
} from "drizzle-orm/pg-core";
import { relations } from "drizzle-orm";
import { createInsertSchema, createSelectSchema } from "drizzle-zod";
import { users } from "./auth";

export const customReports = pgTable("custom_reports", {
  id: uuid("id").primaryKey().defaultRandom(),
  name: varchar("name", { length: 255 }).notNull(),
  description: text("description"),
  reportType: varchar("report_type", { length: 50 }).notNull(),
  chartType: varchar("chart_type", { length: 50 }),
  dataSource: varchar("data_source", { length: 100 }).notNull(),
  selectedFields: jsonb("selected_fields").notNull(),
  filters: jsonb("filters"),
  sortBy: varchar("sort_by", { length: 100 }),
  sortOrder: varchar("sort_order", { length: 10 }).default("asc"),
  groupBy: varchar("group_by", { length: 100 }),
  tags: text("tags").array(),
  // Soft ref to users.id (FK dropped in migration 036).
  createdBy: varchar("created_by").notNull(),
  isShared: boolean("is_shared").default(false),
  isDemo: boolean("is_demo").default(false).notNull(),
  createdAt: timestamp("created_at").defaultNow(),
  updatedAt: timestamp("updated_at").defaultNow(),
}, (table) => [
  index("idx_custom_reports_is_demo").on(table.isDemo),
]);

export const userReportFavorites = pgTable("user_report_favorites", {
  id: uuid("id").primaryKey().defaultRandom(),
  // Soft ref to users.id (FK dropped in migration 036).
  userId: varchar("user_id").notNull(),
  reportId: uuid("report_id")
    .references(() => customReports.id)
    .notNull(),
  reportType: varchar("report_type", { length: 50 }).notNull(),
  systemReportId: varchar("system_report_id", { length: 100 }),
  createdAt: timestamp("created_at").defaultNow(),
});

export const dashboardLayouts = pgTable(
  "dashboard_layouts",
  {
    id: uuid("id").primaryKey().defaultRandom(),
    name: varchar("name", { length: 255 }).notNull(),
    description: text("description"),
    userId: varchar("user_id").references(() => users.id, {
      onDelete: "cascade",
    }),
    pageKey: varchar("page_key", { length: 50 }).notNull().default("dashboard"),
    role: varchar("role", { length: 50 }).notNull().default("All"),
    isGlobal: boolean("is_global").default(false),
    isDefault: boolean("is_default").default(false),
    // Marks a built-in dashboard seeded by `seedProtectedDashboardLayouts`.
    isProtected: boolean("is_protected").notNull().default(false),
    layoutConfig: jsonb("layout_config").notNull(),
    createdBy: varchar("created_by").references(() => users.id),
    isDemo: boolean("is_demo").default(false).notNull(),
    createdAt: timestamp("created_at").defaultNow(),
    updatedAt: timestamp("updated_at").defaultNow(),
  },
  (table) => [
    index("idx_dashboard_layouts_user").on(table.userId),
    index("idx_dashboard_layouts_global").on(table.isGlobal),
    index("idx_dashboard_layouts_lookup").on(table.pageKey, table.role),
    index("idx_dashboard_layouts_is_demo").on(table.isDemo),
  ],
);

export const metricSnapshots = pgTable(
  "metric_snapshots",
  {
    id: uuid("id").primaryKey().defaultRandom(),
    metricKey: varchar("metric_key").notNull(),
    value: decimal("value", { precision: 20, scale: 4 }).notNull(),
    snapshotDate: timestamp("snapshot_date").notNull(),
    snapshotWeek: varchar("snapshot_week"),
    metadata: jsonb("metadata"),
    createdAt: timestamp("created_at").defaultNow(),
  },
  (table) => [
    index("idx_metric_snapshots_key").on(table.metricKey),
    index("idx_metric_snapshots_date").on(table.snapshotDate),
    index("idx_metric_snapshots_key_date").on(table.metricKey, table.snapshotDate),
    index("idx_metric_snapshots_week").on(table.snapshotWeek),
  ],
);

export const dashboardLayoutsRelations = relations(
  dashboardLayouts,
  ({ one }) => ({
    user: one(users, {
      fields: [dashboardLayouts.userId],
      references: [users.id],
    }),
    creator: one(users, {
      fields: [dashboardLayouts.createdBy],
      references: [users.id],
    }),
  }),
);

export const insertMetricSnapshotSchema = createInsertSchema(metricSnapshots);
export const selectMetricSnapshotSchema = createSelectSchema(metricSnapshots);

export type CustomReport = typeof customReports.$inferSelect;
export type UserReportFavorite = typeof userReportFavorites.$inferSelect;
export type NewUserReportFavorite = typeof userReportFavorites.$inferInsert;

export type DashboardLayout = typeof dashboardLayouts.$inferSelect;
export type InsertDashboardLayout = typeof dashboardLayouts.$inferInsert;
export type MetricSnapshot = typeof metricSnapshots.$inferSelect;
export type InsertMetricSnapshot = typeof metricSnapshots.$inferInsert;
