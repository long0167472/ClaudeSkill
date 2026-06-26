# ERD / Data Modeling Template (self-contained)

Output to `docs/ba-specs/<topic>-erd.md`. Render the ERD as Mermaid `erDiagram`.

```markdown
# ERD: <topic>

## Diagram
\`\`\`mermaid
erDiagram
    CUSTOMER ||--o{ ORDER : places
    ORDER ||--|{ ORDER_LINE : contains
    ORDER ||--o| RETURN_REQUEST : "may have"
\`\`\`

## Entity Dictionary
### <ENTITY>
| Attribute | Type | Key | Required | Rule / domain |
|---|---|---|---|---|
| id | uuid | PK | Y | |
| <attr> | <type> | FK? | Y/N | <validation / allowed values> |

## Relationships
| From | To | Cardinality | Meaning | Optional? |
|---|---|---|---|---|
| ORDER | RETURN_REQUEST | 1..0..1 | an order may have a return | yes |

## Data Rules
- DR1: <integrity/lifecycle rule, e.g. "a refund cannot exceed the order total">
- **PII fields:** <list> — masked in all responses/logs.
- **Variant:** <region-specific entity/field, e.g. NEFT detail only for SIEL>

---
## Assumptions
- <labeled>
## Open Questions
- <missing facts, owner>
## Risks
- <risks>
## Quality Checklist
- [ ] Every entity has a PK; FKs identified
- [ ] Cardinality stated for each relationship (1-1 / 1-N / N-N)
- [ ] N-N relationships resolved via a junction entity
- [ ] Data rules + PII fields listed
- [ ] Mermaid erDiagram parses
```

## Quality bar
- Cardinality is explicit and matches the relationship table.
- N-N is never left unresolved — introduce the junction entity.
- PII fields are flagged for masking.
