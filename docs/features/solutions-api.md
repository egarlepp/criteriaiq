# Solutions API (v1)

A read-only, versioned endpoint that lists CriteriaIQ's solutions and their
components, so another app can keep the same catalog. ImpactIQ uses it to
import solutions as Products (Admin → Products → Import from CriteriaIQ).

Code: `server/routes/api-v1-routes.ts` (route),
`server/storage/requests.ts` (`getEvaluationRequestSolutions`),
`server/auth/apiKeyScopes.ts` (the scope rule).

## Endpoint

| Method and path | Returns |
|---|---|
| `GET /api/v1/solutions` | `{ "data": Solution[] }` |

Each solution:

| Field | Meaning |
|---|---|
| `id` | The solution's id. |
| `name` | Its name. |
| `solutionType` | Its type as set on the solution, or `null`. |
| `description` | Its description, or `null`. |
| `iconName` | Its lucide icon name (PascalCase, like `ShieldCheck`), or `null`. |
| `components` | The active components linked to it, by name: `{ id, name, description }`. |

Only active solutions and active components are listed, by name. Demo
solutions are listed only in demo mode. The uploaded graphic is not part of
this endpoint; the file route for it belongs to the evaluation requests key
scope ([evaluation-requests.md](evaluation-requests.md)).

Errors: `401` without a session or key, `403` for an outside user or a key
without the scope.

## Who can call it

- **API keys** with `projects:read` (the Read only and Read and write
  presets both include it). Send `Authorization: Bearer <key>`. A project
  summary already names each project's solution, so the catalog is covered
  by the same scope. Writes are refused for every key.
- **Internal users** with a session. Customer, Guest and Partner sessions
  are refused.

## Example

```json
{
  "data": [
    {
      "id": "3f2b8c1e-5d47-4a9b-9c06-000000000004",
      "name": "Acme Vault",
      "solutionType": "Solution",
      "description": "Keeps secrets safe",
      "iconName": "ShieldCheck",
      "components": [{ "id": "3f2b8c1e-5d47-4a9b-9c06-000000000009", "name": "Cloud", "description": null }]
    }
  ]
}
```
