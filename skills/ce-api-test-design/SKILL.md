---
name: ce-api-test-design
description: "Design an executable API test collection from API documentation or controller source. Covers authentication, request/response schema validation, error handling, data integrity (create→read→update→delete), and variant testing, with chained assertions and environment files. Produces a Postman/REST collection plus a run guide. Use when the user says 'design API tests', 'create a Postman collection', 'test these endpoints', or 'API test suite'."
argument-hint: "[api docs or controller source path] [test-plan] [lang:en|vi]"
---

# Design API Tests

`ce-api-test-design` turns **API documentation or controller source** into an importable API test collection with validation scripts. It is the API-focused branch of the QC pipeline: a test plan tells it which endpoints matter; it produces a runnable suite.

**When directly invoked, always produce a collection (or a precise blocker).** If the API surface can't be located, say so rather than inventing endpoints.

This skill is **self-contained**. Its collection template, assertion patterns, and coverage checklist live under its own `assets/` and `references/`. It never reads from or links to an external method pack — the knowledge is internalized so the skill is portable.

**Pipeline position:** `ce-test-plan` (prioritize endpoints) → **`ce-api-test-design`** → `ce-execute-test` (run, in `mode:manual` with the collection output). It designs the suite; it does not run it.

---

## Arguments

Whole string is one value — parse it; there is no `$ARGUMENTS_1`/`_2`.

<arguments>#$ARGUMENTS</arguments>

Extract: **flags** (`lang:`, `mode:headless`), **paths** (API docs / OpenAPI/Swagger / controller source; optional test plan), **free text** (which domain/endpoints, auth method). **Defaults:** `lang:en`, interactive.

**If no API source is provided, ask** (blocking tool): "Where are the APIs defined? Share API docs, an OpenAPI/Swagger file, or the controller source — and the auth method (token/session/key)." Wait for the reply.

### Input edge cases
- **OpenAPI/Swagger provided** — derive endpoints, schemas, and error codes directly from the spec; the collection should mirror its tags/paths.
- **Controller source only** — enumerate routes from the route declarations; read each handler to infer required vs optional params and the response shape.
- **Mixed request styles** — distinguish REST (`type=http`) from JSON-RPC-style endpoints; their body shapes differ and must not be conflated.
- **Auth method unknown** — ask once; default to bearer-token if unanswerable and note the assumption in the run guide.

---

## Modes

| Mode | When | Behavior |
|------|------|----------|
| **Interactive** (default) | No `mode:headless` | Ask scope/auth/format questions one at a time. |
| **Headless** | `mode:headless` / invoked by another skill | No questions; infer from source, build the collection, emit the summary. |

## Language
English instructions; `lang:vi` emits the run guide in Vietnamese. Request names stay action-based English. Default `lang:en`.

## Interaction Method
Platform blocking-question tool (`AskUserQuestion` in Claude Code — `ToolSearch select:AskUserQuestion` if needed; `request_user_input` Codex; `ask_user` Gemini/Pi); fall back to a numbered chat list if unavailable/errors. One question at a time. Skip in headless.

---

## Core Principles

1. **Request validity** — correct method, headers, auth, body schema per endpoint.
2. **Response validity** — status code, schema compliance, field presence + types.
3. **Data integrity** — data flows correctly across endpoints (create→read→update→delete chain).
4. **Error handling** — 400/401/403/404/500 return the expected shape; errors do not leak sensitive data or stack traces.
5. **Security** — auth/authz enforced per endpoint; sensitive fields absent from responses/logs.
6. **Variant completeness** — region/user-type/config variants tested (separate collections or env switching).
7. **Runnable** — chained variables + environment files mean the collection runs without manual reshaping.

## Collection Quality Bar

The suite is ready when it imports and runs without manual surgery:
- Setup/Auth folder logs in and stores the token in a variable.
- Each prioritized endpoint has happy-path + error cases with assertions.
- Assertions check status, schema/field types, and no-sensitive-data-leak.
- A create→read→update→delete chain shares IDs via collection variables.
- Environment files hold base URL / token / IDs; the JSON parses.

---

## Support Files (read on demand)

- `assets/postman-collection-template.md` — Collection v2.1.0 JSON shapes (REST + JSON-RPC styles), path-variable handling, auth header patterns, pre/post-request assertion scripts, environment-file shape, and naming conventions. **Read in Phase 3–5.**
- `references/api-coverage-checklist.md` — per-endpoint scenario checklist + collection verification checklist. **Read in Phase 2 and re-checked in Phase 6.**

---

## Workflow

### Phase 1: Load API surface
From docs or source, enumerate endpoints: path, method, request type (REST vs JSON-RPC), auth, params, request/response schema, error codes. Identify the auth mechanism and the dependency order between endpoints (what must be created before it can be read/updated/deleted).

### Phase 2: Design scenarios per endpoint
Read `references/api-coverage-checklist.md`. For each endpoint (prioritized by the plan if provided) design: authentication tests, request-validation tests, response-validation tests, error-handling tests, the data-integrity chain, variant tests, and integration chains.

### Phase 3: Structure the collection
Read `assets/postman-collection-template.md`. Mirror the source structure: Collection → controller/domain folders → feature groups → requests. Add a Setup/Auth folder that logs in and stores the token in a variable.

### Phase 4: Add assertion scripts
For each request add post-request assertions (status code, schema/field presence + types, no sensitive-data leakage) and pre/post scripts that chain created IDs into later requests.

### Phase 5: Environment management
Create environment files (base URL, auth token, IDs) for each config/variant.

### Phase 6: Verify & write
Re-run the verification checklist (all prioritized endpoints have happy + error cases; JSON valid; importable; data-integrity chain present). Validate the JSON parses. Write the collection JSON + environment files + a run guide under `docs/api-tests/` (repo-relative; create dir). Confirm with absolute paths.

### Phase 7: Handoff
Print the one-line summary (endpoint count, request count, variants). In interactive mode, present the menu via the blocking tool and **fire it**: continue to `ce-execute-test` (invoked via `Skill`), or done. In headless mode, emit the summary and end.

---

## Worked Example (abridged)

Input: controller source for `/items`, bearer auth.

`docs/api-tests/items-collection.json` structure:
```
Items APIs
├── Setup & Authentication → Login (stores {{auth_token}})
├── Items
│   ├── POST Create (valid / missing-required-400 / unauthorized-401)
│   ├── GET by id (valid / 404 / 401)
│   ├── PUT Update (valid / immutable-field)
│   └── DELETE (valid)
└── Data Integrity → Create→Read→Update→Delete (chained {{createdId}})
```
Create assertion: `pm.test("status 201", …)`, `expect(d).to.have.property("id")`, `expect(text).to.not.include("password")`, then `pm.collectionVariables.set("createdId", d.id)`.
Summary: `Endpoints 4 · Requests 12 · Variants none · auth✓ validation✓ errors✓ integrity✓`.

---

## What It Captures
- An importable collection covering auth, validation, errors, data integrity, and variants per endpoint.

## What It Creates
- `docs/api-tests/<domain>-collection.json` + environment files + a run guide.

## Common Mistakes to Avoid

| ❌ Wrong | ✅ Correct |
|----------|-----------|
| Same body shape for REST and JSON-RPC | Distinguish styles; JSON-RPC uses `{id,jsonrpc,method,params}` |
| `{id}` or `{{id}}` path variables | Postman `:id` defined in `url.variable` |
| Only happy-path requests | Happy + 400/401/403/404/500 per endpoint |
| No data-integrity chain | Create→Read→Update→Delete sharing a variable |
| Asserting only status code | Also schema, field types, no-sensitive-leak |
| Collection that won't import | Validate JSON parses before writing |

---

## Auto-Invoke

<auto_invoke>
<trigger_phrases> - "design API tests" - "create a Postman collection" - "test these endpoints" - "API test suite" - "tạo Postman collection" </trigger_phrases>
<manual_override> Use `/ce-api-test-design [api docs|source] [plan] [lang:..]` to run directly. </manual_override>
</auto_invoke>

---

## Output

### Headless
```
✓ API test collection designed (headless)
Files: docs/api-tests/<domain>-collection.json (+ env files, run guide)
Endpoints: N   Requests: M   Variants: <list or none>
Coverage: auth ✓ validation ✓ errors ✓ data-integrity ✓
API test collection designed
```

### Interactive
Same summary + next-step menu (→ `ce-execute-test` / done), fired via `Skill`.

---

## Success Criteria

✅ All prioritized endpoints have happy path + error validation.
✅ Request + response schema validation present (required fields, types).
✅ Auth/authz tests included; no sensitive data in responses.
✅ Data-integrity chain (create→read→update→delete) present and variable-chained.
✅ Variant tests (or N/A).
✅ Pre/post scripts chain requests; environment files configured.
✅ JSON valid and importable; files written under `docs/api-tests/`; next step fired in interactive mode.
