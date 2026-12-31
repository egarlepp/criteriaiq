# Support Request Emails

CriteriaIQ emails people about support and feature requests, the ones opened
from the header's Support form and worked on in Admin › Support Requests.

Code: `server/services/support-request-emails.ts` picks who gets each email,
`server/email/email.ts` writes it, and `server/routes/support-requests-routes.ts`
starts it. An email that fails never fails the request itself.

## Who gets what

| When | Who | What |
|---|---|---|
| A request is submitted | Every Admin, Engineer, ProServ and Support user | Type, priority, subject, submitter, account, description and a link to Support Requests |
| Its status changes | The person who submitted it | Old and new status, who changed it, the assignee and a summary |
| Its status changes | The assignee | The same, plus the internal notes and the link |

- Nobody is emailed about something they did themselves.
- People who are inactive, not approved or have email turned off are skipped,
  and so is a submitter who can no longer open the account.
- Internal notes go only to Admin, Engineer, ProServ and Support users, and only
  when the same update changed them. Everyone else's email has no notes and no
  link, because only those roles can open the Support Requests page.
- A change to the notes or the assignee alone sends no email. The assignee
  still gets an [in-app notification](personal-notifications.md).
- Demo Mode sends nothing.

## Setup

Emails need an enabled mail server in Admin › Integrations › Overview › Email
Configuration. The link uses
`PUBLIC_APP_URL`; without it, links point to `http://localhost:5000`. Every
attempt is in the email log, with the type `support_request_new` or
`support_request_update`.

## Tests

`server/__tests__/support-request-emails-db.test.ts` (`npm run test:db`) runs the
real routes and database with a stand-in mail server.
