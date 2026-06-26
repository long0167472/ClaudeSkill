# Test Result Report Template (self-contained)

## Per-case result block

```markdown
## <TC_ID>: <summary>

**Status:** ✅ PASS / ❌ FAIL / 🔍 NEED TEST / ⊘ SKIP / 🚫 BLOCKED
**Variant:** <Global | variant>

**Expected vs Actual:**
- Expected: <what should happen>
- Actual: <what happened — for code mode, what the implementation does>

**Evidence / Code refs:** <screenshot, log excerpt, tool output | file:line, function>
**Duration:** <time spent>
**Notes:** <retest notes / root-cause hypothesis / [SKIP] reason + re-test trigger>
```

## Aggregate summary

```markdown
## Execution Summary

### Overall
- Total: N
- Pass: a ✅   Fail: b ❌   Need Test: c 🔍   Skip: d ⊘   Blocked: e 🚫
- Pass rate: XX%   (a / (a+b))

### By Category
| Category | Pass | Fail | Need Test | Skip | Blocked | Total | Pass Rate |
|----------|------|------|-----------|------|---------|-------|-----------|
| GUI      |      |      |           |      |         |       |           |
| VAL      |      |      |           |      |         |       |           |
| FUNC     |      |      |           |      |         |       |           |
| INT      |      |      |           |      |         |       |           |
| DATA     |      |      |           |      |         |       |           |
| SEC      |      |      |           |      |         |       |           |

### By Variant (if variants exist)
| Variant | Pass | Fail | Total | Pass Rate |
|---------|------|------|-------|-----------|
|         |      |      |       |           |
```

## Execution metrics block

```markdown
## Execution Metrics
- Execution mode: code | manual
- Total time / effort: X engineer-hours
- Start → End: <dates>
- Environment: <staging/dev/local; tool & versions>
- Test data: <synthetic | production-like>
- Variants tested: <list>
- Blockers: <none | list>
```

## Variant comparison (only when variants diverge)

```markdown
## Variant-Specific Findings
| Test | <Variant A> | <Variant B> | Notes |
|------|-------------|-------------|-------|
| TC_001 | ✅ Pass | ❌ Fail | Variant B issue: ... |
```

## metrics.json shape

```json
{
  "feature": "...",
  "execution_mode": "code|manual",
  "total": 0, "pass": 0, "fail": 0, "need_test": 0, "skip": 0, "blocked": 0,
  "pass_rate": "XX%",
  "effort_hours": 0,
  "environment": "...",
  "variants": { "A": { "pass": 0, "fail": 0 } },
  "bugs": { "critical": 0, "high": 0, "medium": 0, "low": 0 }
}
```
