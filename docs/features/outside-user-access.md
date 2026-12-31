# Outside User Access

Customers, Partners and Guests are outside users. They may call only the API
routes on an approved list. Every other route belongs to staff, including any
new route nobody has classified yet.

## How it works

`externalAccessGuard` in `server/auth/external-access-guard.ts` runs before
every route. For a signed-in outside user it compares the request's method and
path with `EXTERNAL_ROUTES`:

- The list covers what outside users open: sign-in, the Account Portal, the
  project page with its MAP and Assumptions & Dependencies, and My Settings.
- A route parameter such as `:id` matches digits only, so an approved
  `/api/projects/:id` doesn't also open `/api/projects/export`.
- Staff, API keys and people who aren't signed in are not affected.
- View As is covered. The Admin gets the answers the viewed person would get.

The list decides which routes can be called. Each route still decides which
records and fields to send, using:

| Question | Helper |
|---|---|
| Can this person open the project? | `requireProjectAccess`, `canOpenProject` in `server/lib/project-route-access.ts` |
| Which accounts are theirs? | `getExternalUserAccountIds` in `server/lib/customer-access.ts` |
| Which fields may they receive? | the approved field lists in `server/lib/external-fields.ts` |
| Which library items? | `server/lib/library-access.ts` |
| Which MAP templates? | `server/lib/map-template-access.ts` |

## Logging and enforcing

The environment variable `EXTERNAL_ACCESS_GUARD` sets what happens on a route
that isn't approved:

| Value | Result |
|---|---|
| not set, or `log` | The request goes through. The role and route are recorded once a day in Admin › Error Log, with "Outside user access" as the context. |
| `enforce` | The request gets a 403 with code `EXTERNAL_ROUTE_NOT_APPROVED`, and is recorded the same way. |

A record names the role and the route's shape (`GET /api/projects/:id/audit`),
never the person or the record's id. At most 200 are saved per day.

Before switching to `enforce`, open Admin › Error Log and look at what was
recorded. A route an outside user needs goes on the list; anything else can be
refused. To exercise the pages yourself, use [View As](view-as.md) with a
Customer, a Partner and a Guest.

The list wins over Role Management. Granting an outside role a staff section
doesn't open that section's routes once the guard enforces.

## Adding a route

1. Decide who calls it. If an outside user's page does, add it to
   `EXTERNAL_ROUTES` exactly as it is registered. Otherwise add it to
   `server/auth/__tests__/staff-only-routes.txt`.
2. For an approved route, check the record with the helpers above and send only
   approved fields.
3. Run `npm run test:db`.

`server/__tests__/external-access-db.test.ts` fails when a route is in neither
list or in both. It also fills every internal field and a second account with
marked values, calls every GET route as each outside role with the guard
enforcing, and fails if a marked value comes back.
