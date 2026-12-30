# Report Fields & Filters

Every report on [Reports](scheduled-reports-calendar.md) (the built-in ones,
saved custom reports and scheduled report emails) is a list of fields plus
optional filters, run against projects. This doc covers the field catalog,
the filters and the query executor, and how to extend them.

> **Audience:** developers extending the reportable surface (new fields
> or sources) and admins understanding what reports can do.

Saved reports live in the `custom_reports` table
([`shared/schema/dashboard.ts`](../../shared/schema/dashboard.ts)):
`selectedFields` + `filters` (both JSONB), `tags`, `isDemo`. The app has no
screen for writing one. Demo Mode seeds a few; they can be run, scheduled,
starred and deleted. Built-in reports are fixed definitions in
[`shared/system-reports.ts`](../../shared/system-reports.ts).

---

## Field catalog (server-driven registry)

Available fields come from a server-side registry in
[`server/lib/report-fields.ts`](../../server/lib/report-fields.ts),
served via `GET /api/report-fields` (the Schedule Report dialog uses it to
label a saved report's filters). Each field carries:

```
{ field, label, type, source, description, example }
```

- `type` is `string | number | date | boolean | array` (decides which
  filter operators apply).
- `source` is the group the field belongs to (e.g. "Projects",
  "Customers").
- `example` is pulled **live from the database** at request time
  (`buildAvailableReportFieldsWithExamples`), with a graceful fallback to
  no-example if the query fails.

The registry is built from a `REPORT_TABLES` array. Each registration
declares its `source` label, the Drizzle `table`, the `include` list of
columns to expose, per-column `overrides` (label, type, description),
and (for non-base sources) a `joinFromProjects` clause.

**Currently registered sources:** **Projects** (the base table),
**Customers** (joined by `customerName`), and **Validation Criteria**
(per-project `success_criteria` rows, joined on `projectId`). Validation
Criteria is one-to-many: selecting one of its fields returns one row per
criterion with the parent project columns repeating. **Teams** exposes the project's owning team and subteam
(`teamName` from `teams`, `subteamName` from `subteams`, each joined on
the project's `teamId` / `subteamId`; see [Teams](teams.md)). Two table
registrations share the one "Teams" group. Additional sources (MAP Tasks, Gaps, Products, …) follow the
same registration recipe — see "Adding a source" below.

---

## Filters

Operators, enforced server-side in `report-fields.ts`:
`equals`, `not_equals`, `contains` (strings only), `greater_than` /
`less_than` (numbers/dates), `in` / `not_in` (array of values). Each
filter is coerced to the field's type and incompatible combinations are
skipped with a logged reason rather than failing the whole query.

---

## Query execution

`runReportQuery` in
[`server/storage/custom-reports.ts`](../../server/storage/custom-reports.ts)
runs every report: Run on the Reports page, built-in reports and scheduled
sends. It:

1. Builds a base query from `projects`, leftJoining `users` (for the
   `primaryEngineer` virtual field) and `customers` (for the
   Customers source fields).
2. **Dynamically injects leftJoins** for any *other* source referenced by
   the report's selected fields or filters. `getDynamicJoinRegistrations()`
   looks up which sources are referenced and injects only their
   `joinFromProjects` clauses, so unused sources are never joined.
3. Translates the filters into Drizzle `WHERE` conditions via
   `buildReportFilterConditions`, and limits rows to the current mode
   (demo projects in Demo Mode, real ones otherwise).
4. Projects each result row down to the selected fields via
   `projectReportRow`, warning once per unknown field instead of silently
   emitting null.

Filters reference fields through the registry, so a filter on any
registered field resolves to the correct joined column without
hardcoding. Aliased includes (`{ column, alias }`) let two sources
expose a same-named column without colliding, e.g.
`successCriteria.status` registers as `criterionStatus`.

---

## Permissions

Reports read every project with no account scoping, so every report route
requires an internal user. Saved reports are listed and deleted by their
creator (`createdBy`).

---

## Adding a source

1. **Import the table** from `@shared/schema` into `report-fields.ts`.
2. **Append a `REPORT_TABLES` registration** with the `source` label,
   `include` column list, per-column `overrides`, and a
   `joinFromProjects` clause (the `eq(...)` join condition from the base
   `projects` row). If a project can have many rows in the source, the
   report returns one row per child with the project columns repeated.
3. **Use `{ column, alias }` includes** for any column whose bare name
   would collide with an already-registered field (e.g.
   `successCriteria.status` → `criterionStatus`).

**Projects column coverage** includes the analytically useful columns
`opportunityName`, `salesStage`, `forecastCategory`,
`customerObjective`, `mapTemplateName`, etc. — while leaving
operational/freeform blobs (`notes`, `mgmtNotes`,
`riskPredictionData`) out.

---

## Related files

| Concern | File |
|---|---|
| Field registry + filter execution | [`server/lib/report-fields.ts`](../../server/lib/report-fields.ts) |
| Query executor | [`server/storage/custom-reports.ts`](../../server/storage/custom-reports.ts) |
| Filter labels in the Schedule dialog | [`client/src/components/analytics/report-filter-helpers.ts`](../../client/src/components/analytics/report-filter-helpers.ts) |
| API routes | [`server/routes/audit-and-reports-routes.ts`](../../server/routes/audit-and-reports-routes.ts): `/api/report-fields`, `/api/custom-reports`, `/api/built-in-reports` |
| Saved-report schema | [`shared/schema/dashboard.ts`](../../shared/schema/dashboard.ts), `customReports` table |
