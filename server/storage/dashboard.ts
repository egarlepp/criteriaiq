// System Settings (fiscal year configuration, etc.): mixin for
// DatabaseStorage. A key/value store with the user who last changed each key.
import { db } from "../db";
import { eq } from "drizzle-orm";
import { systemSettings } from "@shared/schema";
import type { SystemSetting } from "@shared/schema";

export class DashboardStorageMixin {
  // System Settings operations (Fiscal Configuration)
  async getSystemSetting(key: string): Promise<SystemSetting | undefined> {
    const [setting] = await db.select()
      .from(systemSettings)
      .where(eq(systemSettings.key, key));
    return setting;
  }

  async upsertSystemSetting(key: string, value: any, updatedBy?: string, description?: string): Promise<SystemSetting> {
    const existing = await this.getSystemSetting(key);
    
    if (existing) {
      const [updated] = await db.update(systemSettings)
        .set({
          value,
          updatedBy: updatedBy ?? existing.updatedBy,
          description: description ?? existing.description,
          updatedAt: new Date(),
        })
        .where(eq(systemSettings.key, key))
        .returning();
      return updated;
    } else {
      const [created] = await db.insert(systemSettings)
        .values({
          key,
          value,
          updatedBy,
          description,
          createdAt: new Date(),
          updatedAt: new Date(),
        })
        .returning();
      return created;
    }
  }
}
