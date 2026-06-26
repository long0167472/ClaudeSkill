# Domain & Process Analysis — <topic>

**Date:** YYYY-MM-DD  **BA:** <name>  **Source:** <meeting record / requirement path>
**Scope note:** <"full analysis" | "scoped from thin input">
**Prior knowledge consulted:** <ba-knowledge files reused, or "pending research agent">

---

## 1. Domain Glossary
| Term | Meaning (in this domain) | Notes / variant |
|---|---|---|
| <term> | <meaning> | <region/team difference> |

## 2. Actor Map
| Actor | Human/System | Goal / Responsibility | Authority notes |
|---|---|---|---|
| <actor> | <H/S> | <goal> | <e.g. unmasking permission> |

## 3. Business Objects & States
- **<object>:** states <a → b → c>; relationships <…>

## 4. Process Map — As-Is
<Mermaid flowchart or swimlane when 4+ steps / branching>
- **Steps:** <ordered>
- **Handoffs:** <where work passes between actors>
- **Bottlenecks:** <…>
- **Exception paths:** <failure → handling>
- **Pain points:** <…>

## 5. Process Map — To-Be
- **Changed steps:** <added/removed/automated>
- **Pain resolved:** <which As-Is issue each change addresses>
- **New exception handling:** <…>

## 6. Variant Overlay
| Variant | Where flow diverges | Difference |
|---|---|---|
| SIEL India / SEA-US / <other> | <step> | <how> |

## 7. Use-Case List (shape only — detail in ce-ba-spec)
| UC | Actor | Goal | Trigger |
|---|---|---|---|
| UC1 | <actor> | <user goal> | <what starts it> |

---

## Assumptions
- <inferred facts — labeled>

## Open Questions
| # | Question | Owner | Blocks spec? |
|---|---|---|---|
| Q1 | <missing fact> | <owner> | yes/no |

## Risks
- <domain/process risks>

## Quality Checklist
- [ ] Glossary, actors, As-Is, To-Be, use-case list all present and separated
- [ ] Bottlenecks/handoffs/exceptions named in As-Is
- [ ] Each variant named with its difference (or N/A)
- [ ] Use-case list is shape-only (no detailed flows)
- [ ] Every missing fact is an Open Question, not a silent assumption
