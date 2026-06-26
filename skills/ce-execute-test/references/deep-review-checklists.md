# Deep Review Checklists (self-contained) — for `mode:code`

The failure mode to avoid: confirming a case as Pass because "the function exists".
Determine each result by tracing real behavior against the case's Expected Results.
A case passes only when **all** applicable checks below hold; otherwise it is Fail
(Partial → Fail) or Need Test (cannot be confirmed by code reading alone).

## Data-flow tracing (apply to Functional/Integration cases)

Trace the full path; the case fails at the first broken link:
1. **Frontend collect** — form data gathered correctly.
2. **Frontend validate** — required/format/business checks before send.
3. **Request** — correct endpoint, method, payload shape, headers/auth.
4. **Backend receive** — route exists, auth check, params parsed.
5. **Backend process** — business logic, calculations, state transitions correct.
6. **Persist** — correct model/table/columns, relationships, constraints, transaction handling.
7. **Response** — success/error shape correct.
8. **Frontend update** — success updates UI; error shows a clear message.

## GUI cases
- [ ] Element exists with the right selector/id
- [ ] Visible only under the correct condition (`t-if`/`v-if`/`*ngIf`/CSS)
- [ ] Correct disabled/enabled and readonly/editable state
- [ ] Label / placeholder / help text / required indicator correct
- [ ] Layout/position correct; accessibility attributes present
- [ ] Event handler actually attached

## Validation cases
- [ ] Frontend: input type, min/max, pattern, required, custom validators, trigger event
- [ ] Backend: controller validation + model constraints present
- [ ] Edge cases: null, empty, whitespace trimmed, special characters
- [ ] Injection safety: SQLi / XSS prevented
- [ ] Data-type/length/range limits enforced
- [ ] Error messages correct and clear

## Functional cases
- [ ] Full data flow intact (see tracing above)
- [ ] Business logic / calculations verified against the expected formula
- [ ] State transitions correct (valid + invalid blocked)
- [ ] Side effects handled (related records, notifications, cache, audit trail)
- [ ] Error handling: try/catch, user-friendly message, logging, rollback

## Integration cases
- [ ] Correct endpoint, request and response format
- [ ] Error handling on dependency failure
- [ ] Timeout handled; retry logic where required; fallback values
- [ ] Data synchronization / consistency maintained

## Security cases
- [ ] Authentication / token / session check present
- [ ] Authorization: role-based + resource-ownership checks
- [ ] Input sanitization (SQLi/XSS/CSRF/path traversal)
- [ ] Sensitive/personal data encrypted/masked; logs free of sensitive data

## State-management cases
- [ ] Initial state / defaults / reset correct
- [ ] Updates correct; immutability respected; side effects handled
- [ ] Transitions follow the state machine; invalid transitions prevented; persistence correct

## Retest-notes format (record per Fail/Partial/Need-Test case)
```
✅ Implemented: <what exists> at <file:line / function>
❌ Missing: <what is absent>; expected at <location>; impact: <why it matters>
⚠️ Needs verification: <what> — reason manual run is required
📍 Code refs: file / lines / functions
💡 Suggestion: <how to fix>, when known
```
