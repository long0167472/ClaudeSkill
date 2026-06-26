# UAT Scenarios — <feature>

Each scenario traces to a story/use-case AC so QC coverage is traceable into `ce-test-plan`.

| UAT | Traces to (AC/UC) | Type | Given | When | Then |
|---|---|---|---|---|---|
| UAT1 | S1/AC1 | happy | <state> | <action> | <expected> |
| UAT2 | S1/AC2 | negative | <state> | <invalid action> | <rejection + message> |
| UAT3 | S1/AC3 | variant: SIEL | <India context> | <action> | <NEFT outcome> |
| UAT4 | S1/AC3 | variant: SEA/US | <context> | <action> | <original-method outcome> |
| UAT5 | S1 | edge/boundary | <boundary state> | <action> | <expected> |

## Coverage notes
- Every AC has ≥1 UAT scenario.
- Each behavior variant has its own scenario (don't collapse SIEL and SEA/US).
- Negative + boundary scenarios included where the story has failure/limits.
- PII shown masked in expected results.

## Execution Log
| Date | Handed off to | Items | Open / blockers |
|---|---|---|---|
| YYYY-MM-DD | dev (ce-plan) / QC (ce-test-plan) | <stories/UAT> | <open P1, pending decisions> |
