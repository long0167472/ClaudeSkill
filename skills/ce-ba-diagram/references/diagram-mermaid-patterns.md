# Sequence / Activity Diagram Patterns (self-contained)

Output to `docs/ba-specs/<topic>-diagram.md`. Always pair the diagram with a prose explanation and assumptions — a diagram alone is not a spec.

## Sequence diagram
```markdown
\`\`\`mermaid
sequenceDiagram
    actor CS as CS Agent
    participant API
    participant FraudSvc as Fraud Service
    CS->>API: submit return request
    API->>FraudSvc: check(orderId, amount)
    alt amount > threshold
        FraudSvc-->>API: needs manual review
        API-->>CS: pending fraud approval
    else within limit
        FraudSvc-->>API: cleared
        API-->>CS: return accepted
    end
\`\`\`
```
Use for interactions across actors/systems and request/response ordering. Always include `alt`/`opt` for branch + failure paths.

## Activity diagram (flowchart)
```markdown
\`\`\`mermaid
flowchart TD
    A[Start: return requested] --> B{Has receipt?}
    B -- yes --> C[Validate order]
    B -- no --> D[Verify via phone + email]
    C --> E{Amount > limit?}
    D --> E
    E -- yes --> F[Fraud review]
    E -- no --> G[Process refund]
    F --> G
    G --> H[End]
\`\`\`
```
Use for a single actor's workflow with decisions/branches. Mark decision diamonds and end states.

## Explanation block (required)
- **What the diagram shows:** <one paragraph>
- **Actors/systems:** <list>
- **Key branches:** <decision points and their conditions>
- **Variant:** <region/user-type difference, or N/A>

## Quality bar
- Every diagram has failure/alternate branches, not just the happy path.
- Mermaid parses (validate fenced block syntax).
- Prose explanation + assumptions accompany the diagram.
