# Regression Scope Checklist (self-contained)

Mark each: ✔ / ✖ / N/A. Used in Phase 4 to ensure the impact map and out-of-scope
reasoning are complete.

## Input & context
- [ ] Have the changed-file list or diff (or explicitly noted it's missing → assumptions recorded)
- [ ] Have story/PR description or acceptance criteria
- [ ] Change type identified (bugfix / feature / refactor / perf / security / chore)

## Classification & hotspots
- [ ] Files grouped by layer (UI / backend / data / integration / config)
- [ ] Shared modules, base classes, common utilities flagged
- [ ] Contract changes checked (API signature, schema, computed field, workflow state)

## Impact map
- [ ] **Direct** impact listed (screens/APIs/reports/batch touching changed files)
- [ ] **Indirect** impact listed (callers, inheritance, events, cron, dependent computed fields)
- [ ] For each contract change: marked breaking or non-breaking

## Regression scope
- [ ] Each in-scope area has a priority (P0/P1/P2) and a trace reason from the diff/dependency
- [ ] Regression depth chosen: Narrow / Medium / Wide (with justification)
- [ ] **OUT-of-scope** areas listed, each with a one-line reason (avoid over-testing)

## Packaging
- [ ] Assumptions and points needing BA/Dev confirmation recorded
- [ ] Residual risks (rollback, legacy data, migration) noted

## Depth guidance
- **Narrow** — isolated change, few dependents → test changed component + direct callers.
- **Medium** — shared component used by multiple features → test all features using it.
- **Wide** — central/high-fan-in service → comprehensive regression across dependent areas.
