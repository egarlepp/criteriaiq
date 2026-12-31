// Emails about support and feature requests, sent straight from the routes.
//
//   • new request      → every Admin, Engineer, ProServ and Support user
//   • status change    → the person who submitted it and the assignee
//
// Same rules as the in-app notifications (services/notifications.ts): never
// the person who did it, nobody inactive or not approved, and nobody who can't
// open the account. sendEmail() also skips anyone who turned email off, and
// sends nothing in Demo Mode. See docs/features/support-request-emails.md.
import { storage } from "../storage";
import { sendNewSupportRequestNotification, sendSupportRequestUpdateNotification } from "../email/email";
import { hasCustomerAccess } from "../lib/customer-access";
import { isSupportStaffRole } from "../lib/support-roles";
import type { SupportRequest, User } from "@shared/schema";

const fullName = (user: Pick<User, "firstName" | "lastName" | "email">): string =>
  [user.firstName, user.lastName].filter(Boolean).join(" ") || user.email || "";

type Reachable = User & { email: string };
const isReachable = (user: User | undefined): user is Reachable =>
  !!user?.email && user.isActive !== false && user.isApproved !== false && user.receiveEmails !== false;

async function describe(request: SupportRequest) {
  const customer = request.customerId ? await storage.getCustomer(request.customerId) : undefined;
  return {
    id: request.id,
    type: request.type,
    priority: request.priority,
    subject: request.title,
    description: request.description,
    submitterName: request.submittedByName,
    submitterEmail: request.submittedByEmail,
    customerName: customer?.accountName,
  };
}

/** Sends all, so that one address that fails doesn't stop the others. */
async function deliver(requestId: string, sends: Array<Promise<boolean>>): Promise<void> {
  for (const result of await Promise.allSettled(sends)) {
    if (result.status === "rejected") console.error(`[support-emails] Request ${requestId}: an email failed:`, result.reason);
  }
}

/** Tells the internal team about a new request. Never throws. */
export async function emailNewSupportRequest(request: SupportRequest): Promise<void> {
  try {
    const recipients = (await storage.getAllUsers())
      .filter(isReachable)
      .filter((user) => isSupportStaffRole(user.role) && user.id !== request.submittedByUserId);
    const details = await describe(request);
    await deliver(request.id, recipients.map((user) => sendNewSupportRequestNotification(details, user.email)));
  } catch (error) {
    console.error(`[support-emails] Couldn't email about new request ${request.id}:`, error);
  }
}

/** Tells the submitter and the assignee that the status changed. Never throws. */
export async function emailSupportRequestStatusChange(before: SupportRequest, after: SupportRequest, actorUserId: string): Promise<void> {
  if (after.status === before.status) return;
  try {
    const actor = await storage.getUser(actorUserId);
    const assignee = after.assignedToUserId ? await storage.getUser(after.assignedToUserId) : undefined;
    const details = {
      ...(await describe(after)),
      oldStatus: before.status,
      newStatus: after.status,
      assignedToName: assignee ? fullName(assignee) : undefined,
      updatedByName: actor ? fullName(actor) : "CriteriaIQ",
    };
    // The internal notes, when this update changed them, go only to the roles
    // that may read them in the app.
    const note = after.internalNotes !== before.internalNotes ? after.internalNotes || undefined : undefined;

    const ids = [...new Set([before.submittedByUserId, after.assignedToUserId])].filter((id): id is string => !!id && id !== actorUserId);
    const sends: Array<Promise<boolean>> = [];
    for (const id of ids) {
      const user = id === assignee?.id ? assignee : await storage.getUser(id);
      if (!isReachable(user)) continue;
      if (after.customerId && !(await hasCustomerAccess(user.id, user.role, after.customerId))) continue;
      const isStaff = isSupportStaffRole(user.role);
      sends.push(
        sendSupportRequestUpdateNotification(
          { ...details, ...(isStaff && note ? { updateNote: note } : {}) },
          { email: user.email, name: fullName(user), isSubmitter: id === before.submittedByUserId, canOpenRequest: isStaff },
        ),
      );
    }
    await deliver(after.id, sends);
  } catch (error) {
    console.error(`[support-emails] Couldn't email about the status of request ${after.id}:`, error);
  }
}
