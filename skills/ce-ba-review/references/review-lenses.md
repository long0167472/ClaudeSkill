# BA Review Lenses (self-contained)

Five lenses, each a read-only agent. This file is the orchestrator's brief: what each lens hunts, which artifacts it applies to, and the severity rubric all lenses share.

## Applicability matrix
| Lens | Use case | Screen spec | ERD | BRD/PRD/SRS | Analysis |
|---|---|---|---|---|---|
| requirement-clarity | ✓ | ✓ | – | ✓ | ✓ |
| process-consistency | ✓ | – | – | ✓ | ✓ |
| data-model | – | ✓ (fields) | ✓ | ✓ | ✓ |
| technical-handoff | ✓ | ✓ | ✓ | ✓ | – |
| uat-testability | ✓ | ✓ | – | ✓ | – |

Lenses marked – are N/A; the orchestrator records them as "N/A: <reason>".

## What each lens hunts
- **requirement-clarity** — ambiguity, vague terms ("fast", "user-friendly"), unstated actors, missing conditions, conflicting statements, undefined variants.
- **process-consistency** — broken flow logic, missing exception/alternate paths, unhandled handoffs, As-Is/To-Be contradictions, dangling states.
- **data-model** — missing entities/attrs, wrong/unstated cardinality, unresolved N-N, missing PII flags, fields referenced in screens but absent from the ERD.
- **technical-handoff** — anything a dev cannot build from: missing validation rules, undefined error messages, no API/data contract, region logic too vague to implement.
- **uat-testability** — acceptance criteria not testable (not Given-When-Then), no observable outcome, missing negative/edge scenarios, no UAT-able pass/fail.

## Severity rubric (shared by all lenses)
- **P1 — must fix before handoff.** The artifact would cause wrong implementation, a missed region/PII rule, or an untestable feature. Dev/QC would build or test the wrong thing.
- **P2 — should fix.** Real gap that creates rework or back-and-forth, but not blocking; a reasonable dev/tester could proceed with a clarifying question.
- **P3 — nice to have.** Polish, consistency, wording — improves quality without changing outcome.

## Finding shape (each lens returns text, not files)
```
[P1|P2|P3] <lens> — <location/section>: <issue>. Suggested fix: <concrete change>.
```
