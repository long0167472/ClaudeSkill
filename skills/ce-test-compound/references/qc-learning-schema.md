# QC Learning Schema (self-contained)

## Frontmatter
```yaml
---
title: "<feature> — QC learnings, <cycle/sprint>"
feature: "<feature>"
cycle: "<sprint/date>"
date: "YYYY-MM-DD"
categories: [coverage-gap, recurring-bug-pattern, process-improvement]   # one or more
module: "<module/component>"
tags: ["<keyword>", "<keyword>"]
metrics:
  total_cases: 0
  pass_rate: "XX%"
  coverage_pct: "XX%"
  bugs: { critical: 0, high: 0, medium: 0, low: 0 }
  effort_hours: 0
---
```
Quote any value containing `:` or a leading `#` to keep YAML parser-safe.

## Categories
- **coverage-gap** — a case/category was missed. Record: what was missed, root cause, corrective guidance.
- **ambiguous-requirement** — a requirement was unclear and caused a test gap or wrong expectation. Record the signature + how it should be clarified.
- **recurring-bug-pattern** — the same class of bug recurs (e.g. missing backend validation mirrored on frontend). Record the pattern + a generation/review rule to catch it.
- **fragile-area** — a module that is flaky/time-dependent/high-bug. Record why + extra-care guidance.
- **process-improvement** — workflow/handoff/tooling change for QC.
- **tooling** — test-tool or environment learning.

## Routing rule (QC vs ce-compound)
- If the learning is **how the code bug was fixed** (root cause in code, the patch) → that belongs in **`ce-compound`** (`docs/solutions/`). Do not duplicate here.
- If the learning is **how the testing can improve** (what QC missed and why, corrective guidance, patterns, process) → it belongs **here** (`docs/test-learnings/`).
- A single cycle can produce both; send each to its correct store and cross-reference by name.

## Coverage-gap learning must include
1. **Missed:** which case/category (e.g. "boundary cases for the discount field").
2. **Root cause:** why it was missed (ambiguous AC / overlooked variant / thin plan / generation blind spot).
3. **Corrective guidance:** the reusable rule to prevent recurrence (e.g. "when a numeric field has a documented max, always generate at/above/below-boundary cases"). This is the part future `ce-generate-testcase`/`ce-test-review` runs should heed.
