# Use Case Template (self-contained)

Output to `docs/ba-specs/<topic>-usecase.md`. One use case per file unless tightly related.

```markdown
# Use Case: <UC-id> — <name>

**Actor(s):** primary <actor>, secondary <actor/system>
**Goal:** <what the primary actor wants to achieve>
**Trigger:** <event that starts the use case>
**Preconditions:** <what must be true before>
**Postconditions:** <what is true after success>
**Variant:** <region/user-type difference, or N/A>

## Main Flow
1. <actor action> → <system response>
2. ...

## Alternative Flows
- **A1 (at step n):** <condition> → <alternative steps>

## Exception Flows
- **E1 (at step n):** <failure> → <handling / recovery>

## Business Rules
- BR1: <rule that governs this use case>

## Acceptance Criteria
- AC1: Given <state>, when <action>, then <outcome>.

---
## Assumptions
- <labeled inferences>
## Open Questions
- <missing facts, owner>
## Risks
- <risks>
## Quality Checklist
- [ ] Main flow complete; at least one alternative and one exception flow considered
- [ ] Each AC is testable (Given-When-Then)
- [ ] Business rules referenced; variant named (or N/A)
- [ ] Pre/postconditions stated
```

## Quality bar
- Main flow reads as actor-action / system-response pairs.
- Exception flows cover the realistic failure points (not just the happy path).
- ACs are Given-When-Then so `ce-ba-work` can lift them into UAT and QC can trace them.
