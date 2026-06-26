# Test Plan Template (self-contained)

Fill in; omit clearly-inapplicable sections (e.g. Regression for a purely additive feature).
`lang:vi` translates headings/prose; keep IDs and on-screen labels as-is.

```markdown
# Test Plan — <Feature> (<Ticket-ID>)

**Version:** 1.0  |  **Owner:** <QC name>  |  **Date:** <YYYY-MM-DD>  |  **Status:** Draft / Active / Archived

## Scope
### What to Test
- Core flows: ...
- Acceptance criteria: AC-1, AC-2, ...
- Edge / boundary: ...
- Variants: <Global | A | B | both>
- Integration points: ...
- Sensitive-data handling: <yes — what | n/a>

### Out of Scope
- <item> — <one-line reason>

## Test Approach
- **Test types:** <Functional | Regression | Smoke | Exploratory | UAT | API | Performance — list applicable>
- **Techniques:** <Boundary value analysis | Equivalence partitioning | Decision table | State transition | Error guessing>
- **Tools:** <Jira / Xray | Postman | k6 | Browser DevTools | other>

## Environment & Resource
- **Environment:** <name, e.g. Staging / UAT>
- **Browser / OS:** <e.g. Chrome 125+, Firefox latest / macOS 14, Windows 11>
- **System version / build:** <build tag or sprint>
- **Test data:** <what data must be prepared — accounts, records, states>
- **Access / permissions:** <roles or accounts needed>
- **Assigned QC:** <name(s)>

## Entry Criteria
- [ ] Feature deployed to test environment
- [ ] Test data and accounts prepared
- [ ] Requirement / AC document approved by PO
- [ ] No unresolved P0 blockers from prior sprint affecting this scope
- [ ] <any additional project-specific conditions>

## Exit Criteria
- [ ] All P0 test cases executed and passed
- [ ] No open Blocker or Critical bugs
- [ ] P1 bugs triaged; remaining items accepted by PO
- [ ] Regression scope executed to agreed depth
- [ ] Test summary published on Jira/Confluence

## Completion Criteria
| Metric | Target |
|--------|--------|
| Overall pass rate | ≥ <X>% |
| P0 open bugs | 0 |
| P1 open bugs | ≤ <Y> |
| Acceptance criteria covered | 100% |
| Regression cases executed | ≥ <Z>% |

## Schedule & Milestone
- **Estimated effort:** X hours
- **Test start:** <YYYY-MM-DD>
- **Test end / sign-off target:** <YYYY-MM-DD>
- **Milestones:**
  - Test environment ready: ...
  - Smoke pass: ...
  - Full cycle done: ...
  - Bug fix + retest window: ...

## Prioritization
### P0 — must pass before release
- ... (happy path, acceptance criteria, sensitive-data masking, variant-critical behavior)
### P1 — important, can defer
- ... (edge cases, error scenarios, secondary variants, integration)
### P2 — deferrable
- ... (advanced edge cases, smoke of unchanged areas)

## Variant Testing (if applicable)
| Feature | Variant A | Variant B | Difference |
|---------|-----------|-----------|------------|

## Change Risk (if bugfix/modification)
| Group | Top axis | Score / note | Risk |
|-------|----------|--------------|------|
**Overall risk:** Low / Medium / High / Very High — <reason>
**Hotspots:** <shared utils / base classes / contract changes>

## Regression Scope (if bugfix/modification)
**Depth:** Narrow / Medium / Wide
### Impact map
- Direct: ...
- Indirect: ...
### Regression cases
| Area | Priority | Test type | Trace reason |
|------|----------|-----------|--------------|
### OUT of scope (intentional)
| Area | Reason |
|------|--------|

## Risk & Assumptions
- **Risks:** <what could block or delay testing>
- **Assumptions:** <what is assumed true — flag to confirm with BA/Dev>
- **Dependencies:** <external systems, other teams, data feeds>

## Known Issues to Exclude
- <BUG-ID>: <desc> → [SKIP] until <trigger / re-test sprint>

## Version History
| Version | Date | Author | Change |
|---------|------|--------|--------|
| 1.0 | <YYYY-MM-DD> | <name> | Initial draft |

**Update triggers:** Update this document when requirements change, scope expands, or new risks are identified. Owner is responsible for keeping it current throughout the sprint.
```
