# Screen Specification Template (self-contained)

Output to `docs/ba-specs/<topic>-screen.md`. Detail level: enough for dev to build and QC to test without re-interviewing.

```markdown
# Screen Spec: <SCR-id> — <screen name>

**Purpose:** <what the screen lets the user do>
**Actor(s):** <who uses it>  **Entry points:** <how the user gets here>
**Related use cases:** <UC-ids>
**Variant:** <region/user-type difference, or N/A>

## Layout overview
<short prose or ASCII sketch of regions: header / list / detail / actions>

## Fields
| Field | Type | Required | Default | Validation | Notes (PII? masked?) |
|---|---|---|---|---|---|
| <field> | <text/date/select> | Y/N | <default> | <rule + error message> | <mask if PII> |

## States
- **Loading / empty / populated / error:** <what shows in each>
- **Per-field states:** <enabled/disabled/readonly conditions>
- **Permission states:** <what changes by role, e.g. unmasking permission>

## Actions
| Action | Trigger | Precondition | Result / next screen |
|---|---|---|---|
| <button> | <click> | <when enabled> | <outcome> |

## Validation & error handling
- <field-level and form-level rules + exact user-facing messages>

---
## Assumptions
- <labeled>
## Open Questions
- <missing facts, owner>
## Risks
- <risks>
## Quality Checklist
- [ ] Every field has type, required, validation, and error message
- [ ] All states covered (loading/empty/populated/error)
- [ ] Permission/role differences described
- [ ] PII fields marked and masked
- [ ] Each action has precondition + result
```

## Quality bar
- A dev can build the screen and a tester can derive cases from this alone.
- Validation lists the exact message, not just "validate".
