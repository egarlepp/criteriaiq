// Fills every table that belongs to a project or an account with one row whose
// text is a marker, so a test can look for that marker in what a route sends.
// Works from the schema, so a new table or column is covered without editing it.

import { randomUUID } from "node:crypto";
import { is } from "drizzle-orm";
import { getTableConfig, PgTable, type PgColumn } from "drizzle-orm/pg-core";
import { db } from "../../db";
import * as schema from "@shared/schema";

export interface MarkedAccount {
  projectId: string;
  customerId: string;
  /** A staff member who works on the project. */
  staffUserId: string;
  marker: string;
  /** Marker for the rows these need but that belong to no account, by table name. */
  sharedMarker: (table: string) => string;
}

type Row = Record<string, unknown>;
const OWNER_COLUMN = /^(project_id|customer_id|account_id)$/;
/** Rows about signing in, or copies of deleted records: made by the app only. */
const SKIPPED = /^(users|projects|customers|archived_.*)$/;

/** Column names in the database, by the property Drizzle uses for them. */
export function columnsOf(table: PgTable): Array<[string, PgColumn]> {
  return Object.entries(table).filter((entry): entry is [string, PgColumn] =>
    getTableConfig(table).columns.includes(entry[1] as PgColumn));
}

export function isText(column: PgColumn): boolean {
  return column.columnType === "PgText" || column.columnType === "PgVarchar";
}

/** Inserts the rows; returns each table's first row and the tables that refused one. */
export async function seedMarkedRows(account: MarkedAccount): Promise<{ rows: Map<string, Row>; failed: string[] }> {
  const rows = new Map<string, Row>();
  const failed: string[] = [];
  const known: Record<string, unknown> = {
    projects: account.projectId,
    customers: account.customerId,
    users: account.staffUserId,
  };

  async function parentId(table: PgTable, depth: number): Promise<unknown> {
    const { name } = getTableConfig(table);
    if (name in known) return known[name];
    const row = await seed(table, depth + 1);
    return row?.id ?? null;
  }

  async function seed(table: PgTable, depth = 0): Promise<Row | null> {
    const config = getTableConfig(table);
    const done = rows.get(config.name);
    if (done) return done;
    if (depth > 5) return null;
    const parents = new Map(config.foreignKeys.map((key) => {
      const { columns, foreignTable } = key.reference();
      return [columns[0]?.name ?? "", foreignTable as PgTable];
    }));
    const owned = config.columns.some((column) => OWNER_COLUMN.test(column.name));
    const marker = owned ? account.marker : account.sharedMarker(config.name);
    const values: Row = {};
    for (const [property, column] of columnsOf(table)) {
      const required = column.notNull && !column.hasDefault;
      const parent = parents.get(column.name);
      if (parent) {
        if (getTableConfig(parent).name !== config.name) values[property] = await parentId(parent, depth);
      } else if (column.name === "project_id") values[property] = account.projectId;
      else if (/^(customer_id|account_id)$/.test(column.name) && column.columnType === "PgUUID") values[property] = account.customerId;
      else if (/user_id$/.test(column.name) && isText(column)) values[property] = account.staffUserId;
      else if (column.hasDefault) continue;
      else if (isText(column)) {
        const length = (column as PgColumn & { length?: number }).length ?? 200;
        const unique = !owned || column.isUnique || column.primary ? `-${account.projectId}` : "";
        values[property] = `${marker}${unique}`.slice(0, length);
      } else if (!required) continue;
      else if (column.columnType === "PgNumeric" || column.dataType === "number") values[property] = column.dataType === "number" ? 1 : "1";
      else if (column.dataType === "boolean") values[property] = false;
      else if (column.dataType === "date") values[property] = new Date();
      else if (column.dataType === "json") values[property] = [];
      else if (column.columnType === "PgUUID") values[property] = randomUUID();
      else values[property] = new Date().toISOString().slice(0, 10);
    }
    try {
      const [row] = (await db.insert(table).values(values as never).returning()) as Row[];
      if (!row) return null;
      rows.set(config.name, row);
      return row;
    } catch (error) {
      const cause = (error as { cause?: Error }).cause ?? (error as Error);
      failed.push(`${config.name}: ${cause.message}`);
      return null;
    }
  }

  const tables = Object.values(schema).filter((value): value is PgTable => is(value, PgTable));
  for (const table of new Set(tables)) {
    const { name, columns } = getTableConfig(table);
    if (!SKIPPED.test(name) && columns.some((column) => OWNER_COLUMN.test(column.name))) await seed(table);
  }
  return { rows, failed };
}
