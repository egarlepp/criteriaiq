// Which MAP templates a viewer may use. Staff see every template. Outside users
// (Customer, Guest, Partner) see active ones that are for everyone or for one
// of their own accounts; a template can name an account in customerId.
import { getExternalUserAccountIds } from "./customer-access";
import { isExternalRole } from "./internal-access";

export interface MapTemplateScope {
  customerId?: number | null;
  isActive?: boolean | null;
}

interface SessionRequest {
  session?: { user?: { id?: string; role?: string | null; email?: string | null } };
}

/** A check for one request, so a list looks the viewer's accounts up once. */
export async function mapTemplateFilter(req: SessionRequest): Promise<(template: MapTemplateScope) => boolean> {
  const user = req.session?.user;
  if (user?.role && !isExternalRole(user.role)) return () => true;
  const accountIds = new Set(user?.id ? await getExternalUserAccountIds(user.id, user.email) : []);
  return (template) => template.isActive !== false && (template.customerId == null || accountIds.has(template.customerId));
}
