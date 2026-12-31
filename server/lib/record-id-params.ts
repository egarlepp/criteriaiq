import type { Express } from "express";
import { isUuid } from "@shared/ids";

/** Route parameters that name a database record by its UUID. */
const RECORD_ID_PARAMS = [
  "id",
  "projectId",
  "customerId",
  "productId",
  "solutionId",
  "criteriaId",
  "outcomeId",
  "taskId",
  "subteamId",
  "accountId",
  "docId",
  "linkId",
  "spaceId",
  "tagId",
  "dateId",
  "itemId",
  "pocId",
  "commentId",
] as const;

/** Routes whose `:id` is not a UUID: people, and connections kept in a config file. */
const OTHER_ID_PATHS = /^\/api\/(?:(?:admin|archive|demo)\/users|db-connections)\//i;

/**
 * Answers 404 when a record id in the URL is not a UUID. Postgres raises an
 * error when a malformed id reaches a uuid column, so without this check a
 * mistyped link would look like a server failure instead of "not found".
 */
export function registerRecordIdParams(app: Express): void {
  for (const name of RECORD_ID_PARAMS) {
    app.param(name, (req, res, next, value: string) => {
      if (isUuid(value) || OTHER_ID_PATHS.test(req.path)) return next();
      res.status(404).json({ message: "Not found" });
    });
  }
}
