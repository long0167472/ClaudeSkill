# Coverage Checklist (self-contained)

Run in Phase 1 to frame applicable categories, and again in Phase 4 to confirm nothing
was missed. For every applicable item, there must be a generated case or an explicit
N/A reason. Items obviously irrelevant to the feature are skipped (record why).

## GUI (UI/UX)
- [ ] CRUD entry points present (Create / Read / Update / Delete)
- [ ] Form validation messages display correctly
- [ ] Success / error messages display correctly
- [ ] Navigation between screens
- [ ] Button states (enabled/disabled by business rule)
- [ ] Field visibility/hidden by condition
- [ ] Data display formatting (dates, numbers, currency)
- [ ] Required-field indicators
- [ ] Default/changed UI state rendering
- [ ] Tab order / focus, zoom in/out without breaking layout

## Validation (field + cross-field)
- [ ] Each field has its own validation case
- [ ] Required / empty handling
- [ ] Min/Max length
- [ ] Valid data type (text, number, email, date)
- [ ] Boundary values (just below/at/above limits)
- [ ] Whitespace trimming, special characters
- [ ] Cross-field: conditional-required (A required when B = X)
- [ ] Cross-field: mutually exclusive
- [ ] Cross-field: at-least-one of a group
- [ ] Cross-field: parent → child dropdown filtering
- [ ] Cross-field: cascade reset + revalidate on parent change
- [ ] Cross-field: range comparison (start ≤ end)
- [ ] Cross-field: composite uniqueness (e.g. Customer + SKU + Date)
- [ ] Derived/readonly computed fields
- [ ] State/transition constraints (field valid only in a given status)
- [ ] Client ↔ server rule parity
- [ ] Error message clarity (names the field + how to fix)

## Functional (business logic)
- [ ] Happy path (positive)
- [ ] Negative path (error shown, no crash)
- [ ] Alternative / branch flows
- [ ] Calculations (verify formula, not just presence)
- [ ] State-machine transitions (valid + invalid)
- [ ] Conditional logic
- [ ] Side effects (related records, notifications, audit trail)

## Integration
- [ ] Cross-module effects (change here → effect in dependent module)
- [ ] API contract (endpoint, request/response shape)
- [ ] Error handling when a dependency fails
- [ ] Data synchronization / consistency across systems

## Data
- [ ] Default values
- [ ] Persistence (save then reload)
- [ ] Filter / search
- [ ] Sort
- [ ] Pagination (list views)
- [ ] No duplicate records on repeated action
- [ ] Import / export (if present)

## Security
- [ ] Access control (only permitted users reach the screen/action)
- [ ] Data-level isolation (cannot see/edit another user's/tenant's data)
- [ ] Input sanitization (XSS, SQL injection)
- [ ] Sensitive/personal data masked in responses, logs, and exports
- [ ] Error messages do not leak sensitive values

## Business Flow (end-to-end)
- [ ] End-to-end workflow per requirement
- [ ] Approval workflows (if any)
- [ ] Status transitions follow the state machine
- [ ] Pre-conditions and post-conditions
- [ ] Cascading effects when data changes

## Traceability
- [ ] Every acceptance criterion → ≥1 case
- [ ] Every solution flow → ≥1 case
- [ ] Any criterion/flow with no case is flagged (gap) or explicitly deferred
