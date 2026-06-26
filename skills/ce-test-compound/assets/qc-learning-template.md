# QC Learning Document Template (self-contained)

```markdown
---
title: "<Feature> — QC learnings, <cycle>"
feature: "<feature>"
cycle: "<sprint/date>"
date: "YYYY-MM-DD"
categories: [coverage-gap, recurring-bug-pattern, process-improvement]
module: "<module>"
tags: ["..."]
metrics:
  total_cases: 0
  pass_rate: "XX%"
  coverage_pct: "XX%"
  bugs: { critical: 0, high: 0, medium: 0, low: 0 }
  effort_hours: 0
---

# QC Learnings — <Feature> (<cycle>)

## Execution Summary
- Cases: N (pass XX%, fail …)   Coverage: XX%   Bugs: <by severity>   Effort: X h
- Variants tested: <list>

## Learnings
### L1 — <short title>  · category: <coverage-gap | …>
- **Missed:** <what the test work missed>
- **Root cause:** <why — ambiguous AC / overlooked variant / thin plan / generation blind spot>
- **Corrective guidance:** <reusable rule for next generation/review>
- **Evidence:** <case IDs / bug IDs / review note>
[repeat per learning]

## Recurring Patterns
- <pattern> — seen in <where>; rule to catch it next time: <rule>

## Gap Analysis
- **Requirement gaps:** <ambiguities that caused test confusion>
- **Solution gaps:** <design details that weren't testable as written>
- **Test-strategy gaps:** <what the plan/coverage missed>

## Recommendations (prioritized)
1. **For QC:** <action> — why
2. **For dev handoff:** <action> — why
3. **For requirements/BA:** <action> — why

## Cross-references
- Related code-fix learnings → ce-compound: <docs/solutions/... if any>
- Related prior QC learnings: <docs/test-learnings/...>
```

Cross-cycle trend: keep the `metrics` frontmatter consistent across cycles so coverage %,
pass rate, and bug distribution can be compared over time.
```
