# Staff Comments and @Mentions

Staff discuss a project, a gap, a success criterion or a MAP task in
comments. Customers, Partners and Guests never see comments and are never
told about them. The conversation with the customer is project messages, see
[Project Page](project-page.md).

Code: `client/src/components/comments/` (button, drawer, mention box),
`server/routes/comments-routes.ts` (routes), `server/storage/comments.ts`
(queries), `server/services/comment-notifications.ts` (who is told) and
`shared/comments.ts` (types, validation, links).

## Using comments

| Where | Button |
|---|---|
| Project | Project header, next to TAP |
| Success criterion | End of the row on the Success Criteria tab |
| Gap | Next to the gap's name on the Gap Analysis tab, for gaps logged on this project |
| MAP task | The task's detail pane in the MAP drawer. The task row shows the button once there are comments |

The button shows the number of comments and opens a drawer. Enter posts and
Shift+Enter adds a line. Replies are one level deep. Comments are plain text
of up to 4,000 characters and can't be edited.

The author or an Admin can delete a comment. Its text, mentions and
notifications are erased. A deleted comment that has replies stays as a
"deleted" line so the replies keep their place.

Comments go with their record: deleting or archiving the project, or deleting
the gap, criterion or task, deletes them. A gap's comments follow it to
another project.

## Mentions

Typing `@` lists active staff who can open the project. The server checks the
same rule and refuses anyone else. A demo login sees demo people only.
Mentions work in comments, not in notes, because customers can read project
notes.

## Who is told

| Notification | Who |
|---|---|
| `comment_mention` | The people mentioned |
| `comment_reply` | Everyone who wrote in the thread |
| `comment_posted` | For a new thread: the MAP task's staff assignees, otherwise the project's primary engineer |

One person gets one notification per comment, the first that applies. The
author gets none. The notification opens the item with its comments showing
(`?tab=gaps&comments=gap:<id>`). See
[Personal Notifications](personal-notifications.md).

## Keeping comments internal

- Every route needs a signed-in staff member who can open the project, and is
  on the staff-only list described in
  [Outside User Access](outside-user-access.md). API keys are refused.
- The page draws no button and requests nothing for outside users.
- Notifications go to staff only. The bell, the unread count and the daily
  digest also hide comment notifications from anyone whose role later becomes
  an outside one.
- Comments are left out of the activity log, live updates, webhooks and AI
  prompts, because outside users or systems can receive those.

## Data

`comments` (`shared/schema/misc.ts`, migration `141_comments.sql`):
`project_id`, at most one of `gap_id`, `criterion_id` and `map_task_id`,
`parent_id`, `author_user_id`, `body`, `mentioned_user_ids`, `created_at`,
`deleted_at`. With no item id, the comment is on the project.

## Routes

| Route | Purpose |
|---|---|
| `GET /api/projects/:projectId/comments?targetType=&targetId=` | One item's comments |
| `POST /api/projects/:projectId/comments` | Post a comment or a reply |
| `DELETE /api/projects/:projectId/comments/:commentId` | Delete (author or Admin) |
| `GET /api/projects/:projectId/comments/counts` | Number of comments per item |
| `GET /api/projects/:projectId/comments/people` | Staff who can be mentioned |

Tests: `server/__tests__/comments-db.test.ts` and
`client/src/components/comments/__tests__/comments.test.tsx`.
