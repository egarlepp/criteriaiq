import pg from "pg";

/** The same server and credentials, pointed at another database. */
export function withDatabase(url: string, database: string): string {
  const next = new URL(url);
  next.pathname = `/${database}`;
  return next.toString();
}

/** Run one statement that can't sit in a transaction (CREATE/DROP DATABASE). */
export async function runAdminStatement(url: string, statement: string): Promise<void> {
  const client = new pg.Client({ connectionString: url });
  await client.connect();
  try {
    await client.query(statement);
  } finally {
    await client.end();
  }
}

declare module "vitest" {
  export interface ProvidedContext {
    dbTestServerUrl: string;
    dbTestPrefix: string;
  }
}
